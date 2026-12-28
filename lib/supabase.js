import { createClient } from '@supabase/supabase-js';
import seed from './seed.json';

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const anon = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
const service = process.env.SUPABASE_SERVICE_ROLE_KEY;
export const hasSupabase = Boolean(url && anon);
export const anonClient = () => createClient(url, anon, { auth: { persistSession: false } });
export const adminClient = () => (url && service ? createClient(url, service, { auth: { persistSession: false } }) : null);

export async function loadData() {
  if (!hasSupabase) return { ...seed, demo: true };
  const sb = anonClient();
  const [checklist, queue, votes, comments] = await Promise.all([
    sb.from('checklist_items').select('*').order('year').order('title'),
    sb.from('queue_movies').select('*').order('created_at'),
    sb.from('votes').select('queue_movie_id,voter_name'),
    sb.from('comments').select('*').order('created_at'),
  ]);
  if (checklist.error || queue.error) return { ...seed, demo: true, error: 'supabase-unavailable' };
  const q = queue.data.map((m) => ({
    ...m,
    votes: (votes.data || []).filter((v) => v.queue_movie_id === m.id),
    comments: (comments.data || []).filter((c) => c.queue_movie_id === m.id),
  }));
  return { checklist: checklist.data, queue: q, demo: false };
}
