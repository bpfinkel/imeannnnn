import { NextResponse } from 'next/server';
import { adminClient } from '../../../lib/supabase';
import { isAdmin, clean } from '../../../lib/admin';

// Bryan-only: tick seen, tier, watch context, watched/rating, featured, delete.
export async function POST(req) {
  if (!isAdmin(req)) return NextResponse.json({ error: 'admin only' }, { status: 401 });
  const b = await req.json().catch(() => ({}));
  const sb = adminClient();
  if (!sb) return NextResponse.json({ ok: true, demo: true });
  let r;
  switch (b.action) {
    case 'tick':
      r = await sb.from('checklist_items').update({ seen: Boolean(b.seen) }).eq('id', b.id); break;
    case 'tier':
      r = await sb.from('queue_movies').update({ tier: b.tier }).eq('id', b.id); break;
    case 'context':
      r = await sb.from('queue_movies').update({ watch_context: b.watchContext }).eq('id', b.id); break;
    case 'watched':
      r = await sb.from('queue_movies').update({
        status: b.watched ? 'watched' : 'queued',
        watched_at: b.watched ? new Date().toISOString() : null,
        bryan_rating: b.rating || null, bryan_note: clean(b.note, 1000),
      }).eq('id', b.id); break;
    case 'featured':
      await sb.from('queue_movies').update({ featured: false }).eq('featured', true);
      r = await sb.from('queue_movies').update({ featured: true }).eq('id', b.id); break;
    case 'delete':
      r = await sb.from('queue_movies').delete().eq('id', b.id); break;
    default:
      return NextResponse.json({ error: 'unknown action' }, { status: 400 });
  }
  if (r?.error) return NextResponse.json({ error: r.error.message }, { status: 400 });
  return NextResponse.json({ ok: true });
}
