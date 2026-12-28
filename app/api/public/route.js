import { NextResponse } from 'next/server';
import { anonClient, hasSupabase } from '../../../lib/supabase';
import { rateLimited, clean } from '../../../lib/admin';

// Public writes: nominate / vote / comment. Honeypot + length caps + rate limit.
// Nominations appear immediately (freeform, per Bryan); Bryan can delete as admin.
export async function POST(req) {
  if (rateLimited(req)) return NextResponse.json({ error: 'slow down' }, { status: 429 });
  const b = await req.json().catch(() => ({}));
  if (b.website) return NextResponse.json({ ok: true }); // honeypot: silently drop bots
  const name = clean(b.name, 60);
  if (!hasSupabase) return NextResponse.json({ ok: true, demo: true });
  const sb = anonClient();
  if (b.type === 'nominate') {
    const title = clean(b.title, 200);
    if (!title) return NextResponse.json({ error: 'title required' }, { status: 400 });
    const year = Number.isInteger(b.year) && b.year >= 1888 && b.year <= 2100 ? b.year : null;
    const pitch = clean(b.pitch, 500);
    // Duplicate title becomes a vote instead of a second row.
    const { data: existing } = await sb.from('queue_movies').select('id').ilike('title', title).limit(1);
    if (existing?.length) {
      await sb.from('votes').insert({ queue_movie_id: existing[0].id, voter_name: name, voter_fingerprint: clean(b.fingerprint, 128) || null });
      return NextResponse.json({ ok: true, duplicate: true });
    }
    const { data, error } = await sb.from('queue_movies')
      .insert({ title, year, pitch, added_by: name }).select('id').single();
    if (error) return NextResponse.json({ error: error.message }, { status: 400 });
    await sb.from('nominations').insert({ queue_movie_id: data.id, name, pitch, urgency: ['drop-everything','top-52','can-wait'].includes(b.urgency) ? b.urgency : null });
    return NextResponse.json({ ok: true, id: data.id });
  }
  if (b.type === 'vote') {
    const { error } = await sb.from('votes').insert({ queue_movie_id: b.movieId, voter_name: name, voter_fingerprint: clean(b.fingerprint, 128) || null });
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
  return NextResponse.json({ error: 'unknown type' }, { status: 400 });
}
