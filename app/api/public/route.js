import { NextResponse } from 'next/server';
import { anonClient, adminClient, hasSupabase } from '../../../lib/supabase';
import { rateLimited, clean } from '../../../lib/admin';
import { findMatches } from '../../../lib/match';

// Public writes: nominate / vote / comment / note. Honeypot + length caps +
// rate limit. Nominations appear immediately (freeform, per Bryan); Bryan can
// delete as admin.
//
// Duplicate check (Dec 28, 2026): every nomination is matched against the
// checklist and the queue before anything is inserted, so the same film
// can't be queued twice under variant spellings. Strong queue match becomes
// a vote; strong checklist match Bryan has ticked seen is refused with a
// note offer; strong unticked checklist match queues under the canonical
// title/year linked to the checklist row; close-but-uncertain matches come
// back as candidates for a "did you mean" choice. Pitches stay Bryan-only.
export async function POST(req) {
  if (rateLimited(req)) return NextResponse.json({ error: 'slow down' }, { status: 429 });
  const b = await req.json().catch(() => ({}));
  if (b.website) return NextResponse.json({ ok: true }); // honeypot: silently drop bots
  const name = clean(b.name, 60);
  if (!hasSupabase) return NextResponse.json({ ok: true, demo: true });
  const sb = anonClient();
  // Reads for matching use the service role when available (anon can't read
  // pitches/comments since the privacy pass); writes stay anon + RLS, except
  // linking a new queue row to its checklist item, which anon may not set.
  const reader = adminClient() || sb;
  const fingerprint = clean(b.fingerprint, 128) || null;

  if (b.type === 'nominate') {
    const title = clean(b.title, 200).replace(/\s+/g, ' ');
    if (!title) return NextResponse.json({ error: 'title required' }, { status: 400 });
    const year = Number.isInteger(b.year) && b.year >= 1888 && b.year <= 2100 ? b.year : null;
    const pitch = clean(b.pitch, 500);
    const urgency = ['drop-everything', 'top-52', 'can-wait'].includes(b.urgency) ? b.urgency : null;

    const [checklist, queue] = await Promise.all([
      reader.from('checklist_items').select('id,title,year,seen'),
      reader.from('queue_movies').select('id,title,year,checklist_item_id'),
    ]);
    const matches = (checklist.error || queue.error)
      ? []
      : findMatches(title, year, checklist.data || [], queue.data || []);

    // The submitter picked a candidate from the did-you-mean list.
    let chosen = null;
    if (b.matchChoice?.id) {
      chosen = matches.find((m) => m.id === b.matchChoice.id && m.kind === b.matchChoice.kind) || null;
    }
    const strong = chosen || matches.find((m) => m.strength === 'strong');

    if (!strong && !b.confirmDifferent) {
      const uncertain = matches.filter((m) => m.strength === 'uncertain');
      if (uncertain.length) {
        return NextResponse.json({
          ok: false, needsConfirm: true,
          candidates: uncertain.map(({ kind, id, title: t, year: y, seen }) => ({ kind, id, title: t, year: y, seen })),
        });
      }
    }

    if (strong) {
      // Already ticked seen (checklist match, or queue entry linked to a
      // ticked checklist row): don't queue it again.
      const seenMatch = strong.seen ? strong
        : matches.find((m) => m.kind === 'checklist' && m.seen && m.strength === 'strong');
      if (seenMatch) {
        return NextResponse.json({
          ok: false, seen: true, matchedTitle: seenMatch.title, matchedYear: seenMatch.year,
          message: `Bryan's already seen ${seenMatch.title}${seenMatch.year ? ` (${seenMatch.year})` : ''}.`,
        });
      }
      if (strong.kind === 'queue') {
        // Duplicate becomes a vote + nomination pitch on the existing entry.
        await sb.from('votes').insert({ queue_movie_id: strong.id, voter_name: name, voter_fingerprint: fingerprint });
        await sb.from('nominations').insert({ queue_movie_id: strong.id, name, pitch, urgency });
        return NextResponse.json({
          ok: true, duplicate: true, id: strong.id, matchedTitle: strong.title,
          message: `Already in the queue — your vote counted for ${strong.title}.`,
        });
      }
      // Unticked checklist film: queue it under its canonical title/year,
      // linked to the checklist row (unless it's somehow already queued).
      const alreadyQueued = (queue.data || []).find((m) => m.checklist_item_id === strong.id);
      if (alreadyQueued) {
        await sb.from('votes').insert({ queue_movie_id: alreadyQueued.id, voter_name: name, voter_fingerprint: fingerprint });
        await sb.from('nominations').insert({ queue_movie_id: alreadyQueued.id, name, pitch, urgency });
        return NextResponse.json({
          ok: true, duplicate: true, id: alreadyQueued.id, matchedTitle: alreadyQueued.title,
          message: `Already in the queue — your vote counted for ${alreadyQueued.title}.`,
        });
      }
      const writer = adminClient() || sb;
      const { data, error } = await writer.from('queue_movies')
        .insert({ title: strong.title, year: strong.year, pitch, added_by: name, checklist_item_id: strong.id })
        .select('id').single();
      if (error) return NextResponse.json({ error: error.message }, { status: 400 });
      await sb.from('nominations').insert({ queue_movie_id: data.id, name, pitch, urgency });
      return NextResponse.json({
        ok: true, id: data.id, matchedTitle: strong.title,
        message: `On the marquee: ${strong.title} is in the queue below.`,
      });
    }

    const { data, error } = await sb.from('queue_movies')
      .insert({ title, year, pitch, added_by: name }).select('id').single();
    if (error) return NextResponse.json({ error: error.message }, { status: 400 });
    await sb.from('nominations').insert({ queue_movie_id: data.id, name, pitch, urgency });
    return NextResponse.json({ ok: true, id: data.id, message: `On the marquee: ${title} is in the queue below.` });
  }
  if (b.type === 'vote') {
    const { error } = await sb.from('votes').insert({ queue_movie_id: b.movieId, voter_name: name, voter_fingerprint: fingerprint });
    if (error && !/duplicate|unique/i.test(error.message)) return NextResponse.json({ error: error.message }, { status: 400 });
    return NextResponse.json({ ok: true });
  }
  if (b.type === 'comment') {
    const body = clean(b.body, 600);
    if (!body) return NextResponse.json({ error: 'comment required' }, { status: 400 });
    const { error } = await sb.from('comments').insert({ queue_movie_id: b.movieId, author: name, body });
    if (error) return NextResponse.json({ error: error.message }, { status: 400 });
    return NextResponse.json({ ok: true });
  }
  if (b.type === 'note') {
    // Standalone note to Bryan (e.g. about a film he's already seen).
    // Bryan-only: anon can insert, nobody public can read (see dedup.sql).
    const body = clean(b.body, 600);
    if (!body) return NextResponse.json({ error: 'note required' }, { status: 400 });
    const { error } = await sb.from('bryan_notes')
      .insert({ name, title: clean(b.title, 200), body });
    if (error) return NextResponse.json({ error: error.message }, { status: 400 });
    return NextResponse.json({ ok: true, message: 'Note sent to Bryan.' });
  }
  return NextResponse.json({ error: 'unknown type' }, { status: 400 });
}
