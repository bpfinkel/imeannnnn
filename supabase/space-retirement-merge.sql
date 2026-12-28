-- Space retirement reconciliation (Dec 28, 2026): merge Space-only sports
-- titles (Esquire's 50 Best Sports Movies) into the site, which already had
-- its own Rotten Tomatoes-based sports 50. Union, no duplicates, ticks kept.
-- All 16 new titles were unticked in the Space; The Big Lebowski was ticked
-- and already in the checklist, it only gains the sports tag.
-- Idempotent: safe to re-run; existing ticks are never touched.

insert into public.checklist_items (title, year, sources)
select title, year, array['sports'] from (values
  ('Kill the Umpire', 1950),
  ('Rollerball', 1975),
  ('Victory', 1981),
  ('Bloodsport', 1988),
  ('The Mighty Ducks', 1992),
  ('Happy Gilmore', 1996),
  ('Space Jam', 1996),
  ('The Big Lebowski', 1998),
  ('Rounders', 1998),
  ('Bring It On', 2000),
  ('Love & Basketball', 2000),
  ('Talladega Nights: The Ballad of Ricky Bobby', 2006),
  ('The Fast and the Furious: Tokyo Drift', 2006),
  ('The Way Back', 2020),
  ('The Iron Claw', 2023),
  ('Challengers', 2024),
  ('Marty Supreme', 2025)
) as v(title, year)
on conflict (title, year) do update
  set sources = case
    when 'sports' = any (public.checklist_items.sources)
      then public.checklist_items.sources
    else public.checklist_items.sources || array['sports']
  end;
