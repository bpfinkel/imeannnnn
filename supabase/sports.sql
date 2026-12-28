-- Sports section (Dec 28, 2026): 50 greatest-sports-movies titles as a
-- 'sports' tag in checklist_items.sources, not duplicate rows. One row per
-- film, one shared `seen` tick across its decade section and Sports.
-- Source: drawn primarily from Rotten Tomatoes' 150 Best Sports Movies of
-- All Time (adjusted Tomatometer), plus King Richard and Air as recent canon.
-- Idempotent: safe to re-run; existing ticks are never touched.

insert into public.checklist_items (title, year, sources)
select title, year, array['sports'] from (values
  ('National Velvet', 1944),
  ('The Pride of the Yankees', 1942),
  ('The Hustler', 1961),
  ('Rocky', 1976),
  ('The Bad News Bears', 1976),
  ('Slap Shot', 1977),
  ('Breaking Away', 1979),
  ('The Longest Yard', 1974),
  ('Raging Bull', 1980),
  ('Caddyshack', 1980),
  ('Chariots of Fire', 1981),
  ('The Natural', 1984),
  ('The Karate Kid', 1984),
  ('Hoosiers', 1986),
  ('The Color of Money', 1986),
  ('Bull Durham', 1988),
  ('Eight Men Out', 1988),
  ('Field of Dreams', 1989),
  ('Major League', 1989),
  ('A League of Their Own', 1992),
  ('White Men Can''t Jump', 1992),
  ('The Sandlot', 1993),
  ('Rudy', 1993),
  ('Cool Runnings', 1993),
  ('Hoop Dreams', 1994),
  ('Jerry Maguire', 1996),
  ('When We Were Kings', 1996),
  ('Tin Cup', 1996),
  ('He Got Game', 1998),
  ('Remember the Titans', 2000),
  ('Ali', 2001),
  ('Bend It Like Beckham', 2002),
  ('Seabiscuit', 2003),
  ('Friday Night Lights', 2004),
  ('Miracle', 2004),
  ('Million Dollar Baby', 2004),
  ('Dodgeball: A True Underdog Story', 2004),
  ('The Wrestler', 2008),
  ('The Blind Side', 2009),
  ('Invictus', 2009),
  ('The Fighter', 2010),
  ('Moneyball', 2011),
  ('Warrior', 2011),
  ('Rush', 2013),
  ('Creed', 2015),
  ('I, Tonya', 2017),
  ('Ford v Ferrari', 2019),
  ('King Richard', 2021),
  ('Air', 2023),
  ('F1', 2025)
) as v(title, year)
on conflict (title, year) do update
  set sources = case
    when 'sports' = any (public.checklist_items.sources)
      then public.checklist_items.sources
    else public.checklist_items.sources || array['sports']
  end;
