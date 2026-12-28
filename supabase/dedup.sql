-- Duplicate-check pass (Dec 28, 2026): link queue entries to the checklist
-- film they are, merge true duplicates, and add Bryan-only standalone notes.
-- Idempotent: safe to re-run. Audit at the time: queue 61, checklist 618.
-- Found: one true in-queue duplicate ("Million dollar babie" by Asher vs
-- "Million Dollar Baby" by Your son), one already-seen title queued
-- ("Anchorman" = Anchorman: The Legend of Ron Burgundy, ticked seen), and
-- 48 queue entries that are checklist blanks under variant spelling/casing
-- or with no year. "Vacation" (Courtney) is left unlinked: it exactly
-- matches Vacation (2015) but may mean National Lampoon's Vacation (1983),
-- which is already queued separately. Distinct sequels are untouched.

alter table public.queue_movies
  add column if not exists checklist_item_id uuid
  references public.checklist_items(id) on delete set null;
create index if not exists queue_movies_checklist_item_idx
  on public.queue_movies (checklist_item_id);
-- Public may read the link (it is just "this queue card is that checklist row").
grant select (checklist_item_id) on public.queue_movies to anon, authenticated;

-- Standalone notes to Bryan (e.g. about a film he has already seen).
-- Bryan-only: anon can insert, no public read (privacy pass rules).
create table if not exists public.bryan_notes (
  id uuid primary key default gen_random_uuid(),
  name text not null default '' check (char_length(name) <= 60),
  title text not null default '' check (char_length(title) <= 200),
  body text not null check (char_length(body) between 1 and 600),
  created_at timestamptz not null default now()
);
alter table public.bryan_notes enable row level security;
drop policy if exists "public note to bryan" on public.bryan_notes;
create policy "public note to bryan" on public.bryan_notes for insert with check (true);
revoke select on public.bryan_notes from anon, authenticated;

-- Merge the true duplicate: "Million dollar babie" (Asher, 2004, pitch
-- "My mom recommended it") into "Million Dollar Baby" (Your son).
-- Votes/nominations/comments move; pitch is preserved on the canonical row
-- if it has none. Guarded by title so re-running is a no-op.
do $$
declare dup uuid; canon uuid;
begin
  select id into dup from public.queue_movies where title = 'Million dollar babie';
  select id into canon from public.queue_movies where title = 'Million Dollar Baby';
  if dup is not null and canon is not null then
    delete from public.votes v where v.queue_movie_id = dup
      and exists (select 1 from public.votes w
                  where w.queue_movie_id = canon
                    and w.voter_fingerprint is not null
                    and w.voter_fingerprint = v.voter_fingerprint);
    update public.votes set queue_movie_id = canon where queue_movie_id = dup;
    update public.nominations set queue_movie_id = canon where queue_movie_id = dup;
    update public.comments set queue_movie_id = canon where queue_movie_id = dup;
    update public.queue_movies c
       set pitch = case when c.pitch = '' then d.pitch else c.pitch end,
           year = coalesce(c.year, d.year)
      from public.queue_movies d where c.id = canon and d.id = dup;
    delete from public.queue_movies where id = dup;
  end if;
end $$;

-- "Anchorman" (Jared) is Anchorman: The Legend of Ron Burgundy (2004),
-- already ticked seen. Preserve the nomination as a Bryan-only note and
-- remove it from the queue. Guarded so re-running does not duplicate notes.
insert into public.bryan_notes (name, title, body)
select added_by, 'Anchorman: The Legend of Ron Burgundy',
       'Nominated from the queue before duplicate checking; Bryan has already seen it.'
       || case when pitch <> '' then ' Pitch: ' || pitch else '' end
from public.queue_movies q
where q.title = 'Anchorman'
  and not exists (select 1 from public.bryan_notes n
                  where n.title = 'Anchorman: The Legend of Ron Burgundy'
                    and n.name = q.added_by);
delete from public.queue_movies where title = 'Anchorman';

-- Link queue entries to their checklist film and canonicalize title/year.

update public.queue_movies set checklist_item_id = 'b4b1771a-4f0f-5df0-b4e8-2e7a1d7c4847', title = 'It''s a Wonderful Life', year = 1946 where id = '5e2ba4a3-2098-5b96-b0d5-8e7078d6b230'; -- It's a Wonderful Life
update public.queue_movies set checklist_item_id = '31046d83-c171-4920-8e7e-09ce4f536e72', title = 'The Wizard of Oz', year = 1939 where id = '5e427e4c-d7f8-585d-ad43-2cf9cfee54a2'; -- The Wizard of Oz
update public.queue_movies set checklist_item_id = '62ab943a-a681-50aa-9bcd-04cab316be4e', title = 'Ghostbusters', year = 1984 where id = '432fd9b3-0f4d-5c80-bbd9-660758ece48a'; -- Ghostbusters
update public.queue_movies set checklist_item_id = 'e671c072-5753-5a3a-9b65-0a859e150f93', title = 'The Goonies', year = 1985 where id = '7c59beb1-8294-5da4-8367-ff01311a3588'; -- The Goonies
update public.queue_movies set checklist_item_id = '874d296b-298f-5ccf-810c-44ef283a2ba0', title = 'Caddyshack', year = 1980 where id = '1e035dd6-d89f-5a84-8187-41ef7588df51'; -- Caddyshack
update public.queue_movies set checklist_item_id = 'ad376372-786e-5cd6-b553-f570b6d7d3f8', title = 'The Breakfast Club', year = 1985 where id = '7c100cb5-d542-5c09-8a97-09251d8d31c9'; -- The Breakfast Club
update public.queue_movies set checklist_item_id = 'a7a97be9-c5b3-4a3a-a593-c8ab4e086ba6', title = 'Willy Wonka & the Chocolate Factory', year = 1971 where id = '2a874eea-a56e-5b2b-ac97-802f70b5c378'; -- Willy Wonka & the Chocolate Factory
update public.queue_movies set checklist_item_id = 'd6cb4b59-3743-529e-89d9-a7a0709dff73', title = 'The Karate Kid', year = 1984 where id = 'f07e1883-f4ff-58bd-b810-0ba43234ed29'; -- The Karate Kid
update public.queue_movies set checklist_item_id = '90a84e1a-d0c6-5701-ad6c-b4802cad310b', title = 'Beetlejuice', year = 1988 where id = '93f7e2e6-65ed-5a97-a663-58220f8f005f'; -- Beetlejuice
update public.queue_movies set checklist_item_id = 'b7979076-32b9-5e7e-ae23-9e81a998f5df', title = 'The Princess Bride', year = 1987 where id = '342226e4-5c32-535d-83e0-8e6e1ddd6950'; -- The Princess Bride
update public.queue_movies set checklist_item_id = 'ae27e1f7-a561-55f9-9c64-2b0595b3a598', title = 'National Lampoon''s Vacation', year = 1983 where id = '9a6e3705-d870-5f58-841f-fb8d9ee81d8b'; -- National Lampoon's Vacation
update public.queue_movies set checklist_item_id = '39b438d9-8332-42e2-9276-32c04b838395', title = 'Monty Python''s The Meaning of Life', year = 1983 where id = 'ded4e015-b4a8-5426-9557-4d605269ca73'; -- Monty Python's The Meaning of Life
update public.queue_movies set checklist_item_id = '889924ab-26fb-4652-af83-89ef9ed162ad', title = 'And Now for Something Completely Different', year = 1971 where id = '95468ae0-622f-56e5-871d-700d5a903ac3'; -- And Now for Something Completely Different
update public.queue_movies set checklist_item_id = 'b19f1be8-7c5b-5e0b-bb5d-914174dce9a9', title = 'Pulp Fiction', year = 1994 where id = '39339bac-a0a1-5f06-814f-857e50f6eec3'; -- Pulp Fiction
update public.queue_movies set checklist_item_id = 'feb38239-de45-5864-ab00-9466681dd6ab', title = 'The Godfather', year = 1972 where id = 'c381c75b-13d6-5841-a8e8-0677bcb1a0df'; -- The Godfather
update public.queue_movies set checklist_item_id = '9b02099c-d29f-5130-b411-9849d66e9542', title = 'Heat', year = 1995 where id = '71c74901-d50f-486b-9857-1027400b0400'; -- Heat
update public.queue_movies set checklist_item_id = 'c4e89943-fe6e-44a0-b231-0a35ad504ec3', title = 'Kong: Skull Island', year = 2017 where id = '13c2515f-5786-4166-affe-dee96cdd4611'; -- Kong skull island
update public.queue_movies set checklist_item_id = '538a37e8-d289-430a-ab40-8962cbc60f55', title = 'Godzilla vs. Kong', year = 2021 where id = 'd5e9100c-b717-4694-b168-d6f912c47492'; -- Godzilla vs kong
update public.queue_movies set checklist_item_id = '1982f410-a053-435e-ae2c-af80ef8326f9', title = 'Godzilla x Kong: The New Empire', year = 2024 where id = 'dd05c5fc-7817-460c-a5d5-296727bbf079'; -- Godzilla x Kong:  the new empire
update public.queue_movies set checklist_item_id = 'ed845072-4526-470c-99e0-af771bcb93ed', title = 'Raging Bull', year = 1980 where id = '2a294f23-1c71-4cca-9963-4b381b6617d9'; -- Raging bull
update public.queue_movies set checklist_item_id = '2d551464-0712-48a8-a9c4-e3724d66e446', title = 'Rocky', year = 1976 where id = 'bff157b1-7c46-4637-905f-619eb93812f7'; -- Rocky
update public.queue_movies set checklist_item_id = '8a96dd2c-bec6-5cfd-b93b-da3456d59952', title = 'Spider-Man: No Way Home', year = 2021 where id = 'd539ce9f-4750-4390-9253-220b0d493618'; -- Spider-Man: No Way Home
update public.queue_movies set checklist_item_id = '18b37005-28b7-55b5-9910-c27da8fe614c', title = 'Dune', year = 2021 where id = 'a1e494b1-f132-48ea-823c-1c0e77bafc1d'; -- Dune
update public.queue_movies set checklist_item_id = '97b36caf-068b-5f32-bf12-6a86fc18b6c6', title = 'Top Gun: Maverick', year = 2022 where id = '076806be-7fed-4cfc-9096-3a7ce934c25e'; -- Top Gun: Maverick
update public.queue_movies set checklist_item_id = 'adb18a82-a099-5b3b-99a9-e709c0a877d8', title = 'Oppenheimer', year = 2023 where id = '08710a81-ae84-463d-b92a-57a37c47b4df'; -- Oppenheimer
update public.queue_movies set checklist_item_id = '2631de4e-7aa2-5144-bb0b-b695242873f0', title = 'Spider-Man: Across the Spider-Verse', year = 2023 where id = '01c51b0e-1064-44d9-92ec-f5b26ba1c6e2'; -- Spider-Man: Across the Spider-Verse
update public.queue_movies set checklist_item_id = '33497f15-8315-539c-9cf3-8ba0266b5a03', title = 'Wicked', year = 2024 where id = 'a330cb58-9f26-4885-a917-f4520424e160'; -- Wicked
update public.queue_movies set checklist_item_id = 'b9db9db7-8d84-4c81-8247-09c778cf5872', title = 'Marty Supreme', year = 2025 where id = 'e95cf811-9f67-4679-8b1e-c2c3f3e0d216'; -- Marty Supreme
update public.queue_movies set checklist_item_id = '65843f7e-993b-47c9-8165-f47995f0cb33', title = 'Major League', year = 1989 where id = '4a319e95-d8ea-4b6e-838a-85615f95022d'; -- Major League
update public.queue_movies set checklist_item_id = '42228565-9e06-4d81-beb5-799ee5f984b7', title = 'The Fast and the Furious: Tokyo Drift', year = 2006 where id = '8223187e-6ab9-46ee-aa90-2cddd1a1ce48'; -- The Fast and the Furious: Tokyo Drift
update public.queue_movies set checklist_item_id = 'fe62a5dd-f95a-5a3c-bbbf-0cb68e6266d5', title = 'Million Dollar Baby', year = 2004 where id = 'ff3a058c-cb05-4261-b993-1394cf7f550c'; -- Million Dollar Baby
update public.queue_movies set checklist_item_id = 'd171d8aa-5170-5a94-9ab7-9a8c994d0c18', title = 'Pretty Woman', year = 1990 where id = 'faef5894-ee6c-4e3f-b362-be35cbe3ab3d'; -- Pretty Woman
update public.queue_movies set checklist_item_id = '390374e8-832d-5395-8e7c-65a598238406', title = 'Crazy Rich Asians', year = 2018 where id = '1eb0899a-06f6-4a9c-9c0d-bf0d4c4fea0c'; -- Crazy Rich Asians
update public.queue_movies set checklist_item_id = 'c5484583-4275-5d45-8416-ec96c4d00587', title = 'The Prestige', year = 2006 where id = '51c7d431-e498-4627-bb78-b9097140ed7c'; -- The Prestige
update public.queue_movies set checklist_item_id = '119cdcd7-8dfb-5b5f-b14e-0bde52d5ccd3', title = 'GoldenEye', year = 1995 where id = 'fcf6c20d-90b6-4807-ae6e-d43227e4a8db'; -- GoldenEye
update public.queue_movies set checklist_item_id = '4826bd51-efd8-5574-9a6e-6aa5db7c4332', title = 'Psycho', year = 1960 where id = 'bf6496e0-5d3b-4c40-a8b2-f0c707bd4d75'; -- Psycho
update public.queue_movies set checklist_item_id = '42007cc7-d448-5f3e-b0de-a26f5882d644', title = 'Airplane!', year = 1980 where id = 'd1790030-2579-4b93-b671-7806b09b3b59'; -- Airplane!
update public.queue_movies set checklist_item_id = 'd77ef513-927c-5406-a2ed-ff8f4248fdf9', title = 'Planes, Trains and Automobiles', year = 1987 where id = 'cd945f82-f3be-4f64-b316-a060ae6e33ce'; -- Planes, Trains and Automobiles
update public.queue_movies set checklist_item_id = '7d8d1b8d-f73d-5fd4-bc46-54d665d47d20', title = 'Memento', year = 2000 where id = 'd65957a6-192e-4870-ace1-f3a17e4ba07b'; -- Memento
update public.queue_movies set checklist_item_id = 'a6b7dd99-630d-56ee-9522-6f406bd34fc1', title = 'Eternal Sunshine of the Spotless Mind', year = 2004 where id = '9c66571d-72e9-4ae0-8ec1-6860b983394a'; -- Eternal Sunshine of the Spotless Mind
update public.queue_movies set checklist_item_id = '453ffe9c-dbd7-462e-9380-7ae0b4fe673c', title = 'Iron Man', year = 2008 where id = '189b03eb-c5af-4e4e-977b-7d845415ed37'; -- Iron Man
update public.queue_movies set checklist_item_id = '2628fd93-f565-5212-8d79-2379c8829ffc', title = 'Inglourious Basterds', year = 2009 where id = '73edcbf6-5e9f-429e-96cd-6026484b9446'; -- Inglourious Basterds
update public.queue_movies set checklist_item_id = '86f657e4-1cb9-5db5-aef0-a2486ae4ee4d', title = 'American Hustle', year = 2013 where id = '85b698b4-6498-4066-ae0c-fcb470e3549b'; -- American Hustle
update public.queue_movies set checklist_item_id = 'fd3c34c2-81ea-550f-a069-8363e72695e4', title = 'Rear Window', year = 1954 where id = '3d4d7563-f07b-4f6d-a85c-66ab1baa54e6'; -- Rear Window
update public.queue_movies set checklist_item_id = 'c2866506-e0f0-5164-8904-c173b5e047d3', title = 'The Godfather: Part II', year = 1974 where id = '79acecbb-0c7f-4613-a05f-cc5b263bd511'; -- The Godfather: Part II
update public.queue_movies set checklist_item_id = '8cea49a1-d882-5e8d-9751-e9db12a6acc1', title = '12 Angry Men', year = 1957 where id = '2b7fbd1d-6a1e-411e-96f2-41a3c9f387af'; -- 12 Angry Men
update public.queue_movies set checklist_item_id = '1d34ad7f-5e19-5251-9f67-ab46d5ca9ccb', title = 'Scent of a Woman', year = 1992 where id = '4d4de9fa-4a84-46dc-99d2-9e3f2e51b3ed'; -- Scent of a Woman
update public.queue_movies set checklist_item_id = '7eec64e5-7397-51d8-a068-11b318fe70a9', title = 'Schindler''s List', year = 1993 where id = '3151b88a-13eb-4f20-a0c2-3756d86bcc8b'; -- Schindler's List
