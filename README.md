# IMDB: I Mean, Damnit, Bryan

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
Commentary is Bryan-only (Dec 28, 2026, `supabase/privacy.sql`): nomination pitches,
comments/notes, and Bryan's verdict note/rating are stripped server-side in
`/api/data` for non-admin visitors, and the anon key has no read access to them
at all (no select on `comments`/`nominations`; column-level grants on
`queue_movies`/`votes`). Public sees titles, years, tiers, nominator/voter names,
and vote counts, and can still nominate (pitch stored for Bryan), vote, and send
Bryan a note. Row-level security: the public (anon key) can insert nominations,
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

## Launch status
Live Dec 28, 2026 at https://imeannnnn.vercel.app. Schema and seed were applied via the
Supabase Management API (checklist 307, ticked 121, queue 25, votes 17, comments 2,
featured: Pulp Fiction), env vars are set in Vercel for production, preview, and
development, and pushes to `main` auto-deploy. Still open: custom domain (optional)
and circulating the announcement with the site link.

## Sports section (Dec 28, 2026)
50 greatest-sports-movies titles, drawn primarily from Rotten Tomatoes' 150 Best
Sports Movies of All Time (adjusted Tomatometer), plus King Richard and Air.
Stored as a `sports` tag in `checklist_items.sources` (`supabase/sports.sql`,
idempotent) — one row per film, so the Sports section and decade sections share
the same `seen` tick. 8 titles already existed and were tagged; 42 were added
(checklist 307 -> 349), all starting unticked except Bryan's existing ticks.

## Space retirement (Dec 28, 2026)
bryanfinkel.com is the only source of truth; the Muse Space was retired after
a full reconciliation. The Space's Esquire sports list was merged into the
site's sports tag (`supabase/space-retirement-merge.sql`, idempotent): 16
titles added, The Big Lebowski tagged. Final counts at retirement: checklist
365, ticked 121, Sports 67 (5 ticked), queue 29, votes 19, comments 2.
Bryan ticks via the admin passcode login on the site (ADMIN_PASSCODE in Vercel
env vars).

## Series completeness (Dec 28, 2026)
At Bryan's request, every mainline theatrical entry of any series represented
on the checklist/queue is now its own checklist row, tagged `series:<slug>`
in `checklist_items.sources` (`supabase/series.sql`, idempotent, ticks never
touched). 78 series, 348 tagged rows, 253 titles added (checklist 365 -> 618,
ticked 140 -> 141 with Monty Python and the Holy Grail, confirmed seen).
Includes Godfather Part III and Back to the Future II/III. Judgment calls:
all 25 Eon Bond films; full MCU (39 films through Avengers: Doomsday, 2026)
and Fox X-Men/Deadpool (13) as series; Star Wars saga + Rogue One/Solo/
Mandalorian and Grogu; spinoffs where mainline-adjacent (Puss in Boots,
Hobbs & Shaw, Ocean's Eight, Hobbit, Oz/Wonka prequels, Ghostbusters 2016);
streaming mainline sequels included (Coming 2 America, Axel F, Happy
Gilmore 2, Knives Out sequels). Excluded: direct-to-video sequels, remakes
(Karate Kid 2010, Charlie and the Chocolate Factory), TV movies, non-Eon
Bond, Alien vs. Predator crossovers, animated Batman.

## Duplicate checking (Dec 28, 2026)
Nominations are matched against the checklist and queue before insertion
(`lib/match.js`, shared client + server; `supabase/dedup.sql`). Normalization
(case, punctuation, articles, numeral/roman sequel markers) plus fuzzy
scoring with a sequel guard (Godfather never matches Part II). Strong queue
match becomes a vote ("Already in the queue — your vote counted"); a film
Bryan has ticked seen is refused with an offer to send him a private note
(`bryan_notes`, Bryan-only like pitches/comments); an unticked checklist
film queues under its canonical title/year linked via
`queue_movies.checklist_item_id`; close-but-uncertain matches get a
"Did you mean X (year)?" choice with a "No, it's different" escape. The
server enforces the same logic, so API submissions can't create duplicates.
Audit merge: "Million dollar babie" folded into Million Dollar Baby;
"Anchorman" (already seen) moved to a Bryan note; 48 queue entries linked
to their checklist rows. "Vacation" left unlinked (2015 film vs National
Lampoon's Vacation ambiguity).
