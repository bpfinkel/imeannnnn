# IMDB: I Mean, Damn It, Bryan

Bryan's 2027 resolution: 52 movies he should have seen, one a week, mostly on planes.
Public site matching the Muse Space `movies-i-should-see-in-2027` (marquee/ticket design,
Bebas Neue + Public Sans, cream/red/amber).

## Stack
Next.js (App Router) on Vercel + Supabase Postgres (`IMeanDamnitBryan`,
ref `txnauefxkxhquvmhimby`, us-west-2). No relation to the RSBC Supabase project.

## Data model (`supabase/schema.sql`, seed in `supabase/seed.sql`)
- `checklist_items` — 307 merged titles (IMDb Top 100 + popular canon + award winners
  1980-2025), decade derived from year, `seen` = Bryan's tick, award badges, IMDb rank.
- `queue_movies` — nominations queue: tier, watch context, status, rating/verdict, featured.
- `nominations`, `votes` (one per browser fingerprint), `comments`, `settings` (goal 52).

## Permissions
Row-level security: the public (anon key) can read everything and insert nominations,
votes, and comments. New queue rows must start unranked/queued (enforced in policy).
Ticks, tiers, watch context, watched, featured, and deletes are Bryan-only: the server
uses the service-role key after a passcode login (`ADMIN_PASSCODE`, httpOnly signed
cookie). Simpler than Supabase Auth magic link for a single admin; rotate the passcode
in Vercel env vars if it leaks. Spam: honeypot field, length caps (DB + API), per-IP
rate limit in the API routes; nominations appear immediately, Bryan deletes as admin.

## Env vars (Vercel project `imeannnnn`)
- `NEXT_PUBLIC_SUPABASE_URL` = https://txnauefxkxhquvmhimby.supabase.co
- `NEXT_PUBLIC_SUPABASE_ANON_KEY` (public; RLS protects writes)
- `SUPABASE_SERVICE_ROLE_KEY` (server-only secret)
- `ADMIN_PASSCODE`, `ADMIN_SECRET` (server-only)

Without env vars the site renders bundled seed data (`lib/seed.json`, generated from the
Space Dec 28, 2026) in preview mode, so it builds and demos before Supabase is wired.

## Remaining launch steps
1. Apply `supabase/schema.sql` then `supabase/seed.sql` in the Supabase SQL editor
   (or via Management API once a personal access token is available).
2. Set the env vars above in Vercel.
3. Deploy (push to `main` auto-deploys via the linked Vercel project).
4. Decide on a custom domain (optional; default `imeannnnn.vercel.app` works).
5. Circulate the announcement with the site link (draft in project notes).
