-- IMDB: I Mean, Damn It, Bryan — relational schema + row-level security.
-- Apply in the Supabase SQL editor (project IMeanDamnitBryan), then run seed.sql.
-- Public (anon key): read everything; insert nominations, votes, comments, queue movies.
-- Admin (Bryan): writes go through the Next.js server with the service-role key,
-- which bypasses RLS, gated by the ADMIN_PASSCODE cookie. No public update/delete.

create extension if not exists pgcrypto;

create table if not exists public.checklist_items (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 200),
  year int not null check (year between 1888 and 2100),
  imdb_rank int check (imdb_rank between 1 and 100),
  sources text[] not null default '{}',       -- 'imdb-top-100' | 'popular-canon'
  awards text[] not null default '{}',        -- e.g. 'Oscar Best Picture'
  seen boolean not null default false,        -- Bryan's lifetime tick
  created_at timestamptz not null default now(),
  unique (title, year)
);

create table if not exists public.queue_movies (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 200),
  year int check (year between 1888 and 2100),  -- optional: contributors may not know it
  runtime_min int check (runtime_min between 1 and 600),
  pitch text not null default '' check (char_length(pitch) <= 500),
  added_by text not null default '' check (char_length(added_by) <= 60),
  tier text not null default 'unranked' check (tier in ('must','soon','someday','unranked')),
  watch_context text not null default 'any' check (watch_context in ('plane','home','any')),
  status text not null default 'queued' check (status in ('queued','watched')),
  bryan_rating int check (bryan_rating between 1 and 5),
  bryan_note text not null default '' check (char_length(bryan_note) <= 1000),
  watched_at timestamptz,
  featured boolean not null default false,     -- Tonight's feature
  created_at timestamptz not null default now()
);
-- One featured film at a time.
create unique index if not exists queue_movies_one_featured
  on public.queue_movies (featured) where featured;

create table if not exists public.nominations (
  id uuid primary key default gen_random_uuid(),
  queue_movie_id uuid not null references public.queue_movies(id) on delete cascade,
  name text not null default '' check (char_length(name) <= 60),
  pitch text not null default '' check (char_length(pitch) <= 500),
  urgency text check (urgency in ('drop-everything','top-52','can-wait')),
  created_at timestamptz not null default now()
);

create table if not exists public.votes (
  id uuid primary key default gen_random_uuid(),
  queue_movie_id uuid not null references public.queue_movies(id) on delete cascade,
  voter_name text not null default '' check (char_length(voter_name) <= 60),
  voter_fingerprint text check (char_length(voter_fingerprint) <= 128),
  created_at timestamptz not null default now()
);
create unique index if not exists votes_one_per_fingerprint
  on public.votes (queue_movie_id, voter_fingerprint) where voter_fingerprint is not null;

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  queue_movie_id uuid not null references public.queue_movies(id) on delete cascade,
  author text not null default '' check (char_length(author) <= 60),
  body text not null check (char_length(body) between 1 and 600),
  created_at timestamptz not null default now()
);

create table if not exists public.settings (
  key text primary key,
  value jsonb not null
);
insert into public.settings (key, value) values ('goal_2027', '52'::jsonb)
  on conflict (key) do nothing;

alter table public.checklist_items enable row level security;
alter table public.queue_movies    enable row level security;
alter table public.nominations     enable row level security;
alter table public.votes           enable row level security;
alter table public.comments        enable row level security;
alter table public.settings        enable row level security;

-- Public read.
create policy "public read checklist" on public.checklist_items for select using (true);
create policy "public read queue"     on public.queue_movies    for select using (true);
create policy "public read noms"      on public.nominations     for select using (true);
create policy "public read votes"     on public.votes           for select using (true);
create policy "public read comments"  on public.comments        for select using (true);
create policy "public read settings"  on public.settings        for select using (true);

-- Public write: nominate / vote / comment only. New queue rows must start
-- unranked and queued, so the public cannot set tiers or mark watched.
create policy "public nominate" on public.queue_movies for insert
  with check (tier = 'unranked' and status = 'queued' and featured = false
              and bryan_rating is null and watched_at is null);
create policy "public nomination record" on public.nominations for insert with check (true);
create policy "public vote"    on public.votes    for insert with check (true);
create policy "public comment" on public.comments for insert with check (true);

-- No public update/delete policies: ticks, tiers, watch context, watched,
-- featured, and deletes are admin-only via the service-role key on the server.
