import { createClient } from '@supabase/supabase-js';
import seed from './seed.json';

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const anon = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
const service = process.env.SUPABASE_SERVICE_ROLE_KEY;
export const hasSupabase = Boolean(url && anon);
export const anonClient = () => createClient(url, anon, { auth: { persistSession: false } });
export const adminClient = () => (url && service ? createClient(url, service, { auth: { persistSession: false } }) : null);

// Commentary is Bryan-only (Dec 28, 2026): nomination pitches, comments, and
// Bryan's verdict note/rating never leave the server for non-admin visitors.
// Public keeps titles, years, tiers, nominator/voter names, and vote counts.
function redact(data, admin) {
  if (admin) return data;
  return {
    ...data,
    queue: (data.queue || []).map((m) => {
      const { pitch, bryan_note, bryan_rating, comments, ...rest } = m;
      return { ...rest, comments: [] };
    }),
  };
}

export async function loadData(admin = false) {
  if (!hasSupabase) return redact({ ...seed, demo: true }, admin);
  // Server-side reads use the service role when available: anon no longer has
  // read access to pitches/comments/notes (see supabase/privacy.sql), and the
  // redaction above decides what each visitor actually receives.
  const sb = adminClient() || anonClient();
  const [checklist, queue, votes, comments] = await Promise.all([
    sb.from('checklist_items').select('*').order('year').order('title'),
    sb.from('queue_movies').select('*').order('created_at'),
    sb.from('votes').select('queue_movie_id,voter_name'),
    sb.from('comments').select('*').order('created_at'),
  ]);
  if (checklist.error || queue.error) return redact({ ...seed, demo: true, error: 'supabase-unavailable' }, admin);
  const q = queue.data.map((m) => ({
    ...m,
    votes: (votes.data || []).filter((v) => v.queue_movie_id === m.id),
    comments: (comments.data || []).filter((c) => c.queue_movie_id === m.id),
  }));
  return redact({ checklist: checklist.data, queue: q, demo: false }, admin);
}
