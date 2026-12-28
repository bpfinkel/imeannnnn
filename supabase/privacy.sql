-- Privacy pass (Dec 28, 2026): commentary and notes are Bryan-only.
-- Nomination pitches, comments, and Bryan's verdict note/rating must not be
-- readable with the public anon key, not just hidden by the Next.js API.
-- The server reads with the service role and redacts per visitor
-- (lib/supabase.js); public writes (nominate/vote/comment) still work.
-- Idempotent: safe to re-run.

-- Comments and nomination records: no public read at all.
drop policy if exists "public read comments" on public.comments;
drop policy if exists "public read noms" on public.nominations;
revoke select on public.comments from anon, authenticated;
revoke select on public.nominations from anon, authenticated;

-- Queue: public may read the card fields, not pitch / verdict columns.
revoke select on public.queue_movies from anon, authenticated;
grant select (id, title, year, runtime_min, added_by, tier, watch_context,
              status, watched_at, featured, created_at)
  on public.queue_movies to anon, authenticated;

-- Votes: names are social proof; fingerprints are not.
revoke select on public.votes from anon, authenticated;
grant select (id, queue_movie_id, voter_name, created_at)
  on public.votes to anon, authenticated;
