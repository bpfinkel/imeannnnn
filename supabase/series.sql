-- Series completeness pass (Dec 28, 2026, Bryan's request): every mainline
-- theatrical entry of any series represented on the checklist/queue,
-- including hated Part IIIs (Godfather Part III explicitly). Stored as
-- 'series:<slug>' tags in checklist_items.sources; one row per film,
-- existing ticks never touched. Idempotent: safe to re-run.
-- Judgment calls: all 25 Eon James Bond films; full MCU (37 films
-- 2008-2025) and Fox X-Men/Deadpool (13) as series; Star Wars saga
-- 9 + Rogue One/Solo; spinoffs included where mainline-adjacent
-- (Puss in Boots, Hobbs & Shaw, Ocean's Eight, The Jesus Rolls,
-- Hobbit trilogy, Oz/Wonka prequels, Ghostbusters 2016). Excluded:
-- direct-to-video sequels, remakes (Karate Kid 2010, Longest Yard
-- 2005, Charlie and the Chocolate Factory), TV movies, non-Eon Bond,
-- Alien vs. Predator crossovers, animated Batman. Streaming mainline
-- sequels included (Coming 2 America, Axel F, Happy Gilmore 2,
-- Knives Out sequels). Scream 7 (2026) included as released.

-- psycho (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:psycho'], seen from (values
  ('Psycho', 1960, false),
  ('Psycho II', 1983, false),
  ('Psycho III', 1986, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:psycho' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:psycho'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- dollars (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:dollars'], seen from (values
  ('A Fistful of Dollars', 1964, false),
  ('For a Few Dollars More', 1965, false),
  ('The Good, the Bad and the Ugly', 1966, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:dollars' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:dollars'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- godfather (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:godfather'], seen from (values
  ('The Godfather', 1972, false),
  ('The Godfather: Part II', 1974, false),
  ('The Godfather: Part III', 1990, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:godfather' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:godfather'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- rocky-creed (9)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:rocky-creed'], seen from (values
  ('Rocky', 1976, false),
  ('Rocky II', 1979, false),
  ('Rocky III', 1982, false),
  ('Rocky IV', 1985, false),
  ('Rocky V', 1990, false),
  ('Rocky Balboa', 2006, false),
  ('Creed', 2015, false),
  ('Creed II', 2018, false),
  ('Creed III', 2023, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:rocky-creed' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:rocky-creed'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- star-wars (13)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:star-wars'], seen from (values
  ('Star Wars: Episode I - The Phantom Menace', 1999, false),
  ('Star Wars: Episode II - Attack of the Clones', 2002, false),
  ('Star Wars: Episode III - Revenge of the Sith', 2005, false),
  ('Solo: A Star Wars Story', 2018, false),
  ('Rogue One: A Star Wars Story', 2016, false),
  ('Star Wars', 1977, false),
  ('Star Wars: Episode V - The Empire Strikes Back', 1980, false),
  ('Star Wars: Episode VI - Return of the Jedi', 1983, false),
  ('Star Wars: Episode VII - The Force Awakens', 2015, false),
  ('Star Wars: Episode VIII - The Last Jedi', 2017, false),
  ('Star Wars: Episode IX - The Rise of Skywalker', 2019, false),
  ('The Mandalorian and Grogu', 2026, false),
  ('Star Wars: The Clone Wars', 2008, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:star-wars' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:star-wars'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- alien (7)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:alien'], seen from (values
  ('Alien', 1979, false),
  ('Aliens', 1986, false),
  ('Alien 3', 1992, false),
  ('Alien Resurrection', 1997, false),
  ('Prometheus', 2012, false),
  ('Alien: Covenant', 2017, false),
  ('Alien: Romulus', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:alien' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:alien'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- bad-news-bears (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:bad-news-bears'], seen from (values
  ('The Bad News Bears', 1976, false),
  ('The Bad News Bears in Breaking Training', 1977, false),
  ('The Bad News Bears Go to Japan', 1978, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:bad-news-bears' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:bad-news-bears'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- airplane (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:airplane'], seen from (values
  ('Airplane!', 1980, false),
  ('Airplane II: The Sequel', 1982, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:airplane' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:airplane'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- caddyshack (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:caddyshack'], seen from (values
  ('Caddyshack', 1980, false),
  ('Caddyshack II', 1988, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:caddyshack' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:caddyshack'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- shining (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:shining'], seen from (values
  ('The Shining', 1980, false),
  ('Doctor Sleep', 2019, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:shining' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:shining'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- arthur (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:arthur'], seen from (values
  ('Arthur', 1981, false),
  ('Arthur 2: On the Rocks', 1988, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:arthur' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:arthur'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- indiana-jones (5)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:indiana-jones'], seen from (values
  ('Raiders of the Lost Ark', 1981, false),
  ('Indiana Jones and the Temple of Doom', 1984, false),
  ('Indiana Jones and the Last Crusade', 1989, false),
  ('Indiana Jones and the Kingdom of the Crystal Skull', 2008, false),
  ('Indiana Jones and the Dial of Destiny', 2023, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:indiana-jones' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:indiana-jones'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- vacation (5)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:vacation'], seen from (values
  ('National Lampoon''s Vacation', 1983, false),
  ('National Lampoon''s European Vacation', 1985, false),
  ('National Lampoon''s Christmas Vacation', 1989, false),
  ('Vegas Vacation', 1997, false),
  ('Vacation', 2015, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:vacation' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:vacation'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- beverly-hills-cop (4)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:beverly-hills-cop'], seen from (values
  ('Beverly Hills Cop', 1984, false),
  ('Beverly Hills Cop II', 1987, false),
  ('Beverly Hills Cop III', 1994, false),
  ('Beverly Hills Cop: Axel F', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:beverly-hills-cop' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:beverly-hills-cop'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- ghostbusters (5)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:ghostbusters'], seen from (values
  ('Ghostbusters', 1984, false),
  ('Ghostbusters II', 1989, false),
  ('Ghostbusters', 2016, false),
  ('Ghostbusters: Afterlife', 2021, false),
  ('Ghostbusters: Frozen Empire', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:ghostbusters' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:ghostbusters'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- karate-kid (5)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:karate-kid'], seen from (values
  ('The Karate Kid', 1984, false),
  ('The Karate Kid Part II', 1986, false),
  ('The Karate Kid Part III', 1989, false),
  ('The Next Karate Kid', 1994, false),
  ('Karate Kid: Legends', 2025, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:karate-kid' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:karate-kid'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- terminator (6)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:terminator'], seen from (values
  ('The Terminator', 1984, false),
  ('Terminator 2: Judgment Day', 1991, false),
  ('Terminator 3: Rise of the Machines', 2003, false),
  ('Terminator Salvation', 2009, false),
  ('Terminator Genisys', 2015, false),
  ('Terminator: Dark Fate', 2019, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:terminator' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:terminator'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- back-to-the-future (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:back-to-the-future'], seen from (values
  ('Back to the Future', 1985, false),
  ('Back to the Future Part II', 1989, false),
  ('Back to the Future Part III', 1990, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:back-to-the-future' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:back-to-the-future'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- top-gun (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:top-gun'], seen from (values
  ('Top Gun', 1986, false),
  ('Top Gun: Maverick', 2022, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:top-gun' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:top-gun'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- beetlejuice (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:beetlejuice'], seen from (values
  ('Beetlejuice', 1988, false),
  ('Beetlejuice Beetlejuice', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:beetlejuice' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:beetlejuice'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- coming-to-america (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:coming-to-america'], seen from (values
  ('Coming to America', 1988, false),
  ('Coming 2 America', 2021, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:coming-to-america' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:coming-to-america'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- die-hard (5)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:die-hard'], seen from (values
  ('Die Hard', 1988, false),
  ('Die Hard 2', 1990, false),
  ('Die Hard with a Vengeance', 1995, false),
  ('Live Free or Die Hard', 2007, false),
  ('A Good Day to Die Hard', 2013, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:die-hard' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:die-hard'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- batman (8)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:batman'], seen from (values
  ('Batman', 1989, false),
  ('Batman Returns', 1992, false),
  ('Batman Forever', 1995, false),
  ('Batman & Robin', 1997, false),
  ('Batman Begins', 2005, false),
  ('The Dark Knight', 2008, false),
  ('The Dark Knight Rises', 2012, false),
  ('The Batman', 2022, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:batman' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:batman'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- home-alone (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:home-alone'], seen from (values
  ('Home Alone', 1990, false),
  ('Home Alone 2: Lost in New York', 1992, false),
  ('Home Alone 3', 1997, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:home-alone' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:home-alone'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- waynes-world (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:waynes-world'], seen from (values
  ('Wayne''s World', 1992, false),
  ('Wayne''s World 2', 1993, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:waynes-world' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:waynes-world'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- mighty-ducks (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:mighty-ducks'], seen from (values
  ('The Mighty Ducks', 1992, false),
  ('D2: The Mighty Ducks', 1994, false),
  ('D3: The Mighty Ducks', 1996, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:mighty-ducks' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:mighty-ducks'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- lion-king (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:lion-king'], seen from (values
  ('The Lion King', 1994, false),
  ('Mufasa: The Lion King', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:lion-king' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:lion-king'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- speed (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:speed'], seen from (values
  ('Speed', 1994, false),
  ('Speed 2: Cruise Control', 1997, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:speed' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:speed'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- james-bond (25)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:james-bond'], seen from (values
  ('Dr. No', 1962, false),
  ('From Russia with Love', 1963, false),
  ('Goldfinger', 1964, false),
  ('Thunderball', 1965, false),
  ('You Only Live Twice', 1967, false),
  ('On Her Majesty''s Secret Service', 1969, false),
  ('Diamonds Are Forever', 1971, false),
  ('Live and Let Die', 1973, false),
  ('The Man with the Golden Gun', 1974, false),
  ('The Spy Who Loved Me', 1977, false),
  ('Moonraker', 1979, false),
  ('For Your Eyes Only', 1981, false),
  ('Octopussy', 1983, false),
  ('A View to a Kill', 1985, false),
  ('The Living Daylights', 1987, false),
  ('Licence to Kill', 1989, false),
  ('GoldenEye', 1995, false),
  ('Tomorrow Never Dies', 1997, false),
  ('The World Is Not Enough', 1999, false),
  ('Die Another Day', 2002, false),
  ('Casino Royale', 2006, false),
  ('Quantum of Solace', 2008, false),
  ('Skyfall', 2012, false),
  ('Spectre', 2015, false),
  ('No Time to Die', 2021, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:james-bond' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:james-bond'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- toy-story (6)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:toy-story'], seen from (values
  ('Toy Story', 1995, false),
  ('Toy Story 2', 1999, false),
  ('Toy Story 3', 2010, false),
  ('Toy Story 4', 2019, false),
  ('Toy Story 5', 2026, false),
  ('Lightyear', 2022, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:toy-story' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:toy-story'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- scream (7)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:scream'], seen from (values
  ('Scream', 1996, false),
  ('Scream 2', 1997, false),
  ('Scream 3', 2000, false),
  ('Scream 4', 2011, false),
  ('Scream', 2022, false),
  ('Scream VI', 2023, false),
  ('Scream 7', 2026, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:scream' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:scream'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- space-jam (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:space-jam'], seen from (values
  ('Space Jam', 1996, false),
  ('Space Jam: A New Legacy', 2021, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:space-jam' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:space-jam'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- austin-powers (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:austin-powers'], seen from (values
  ('Austin Powers: International Man of Mystery', 1997, false),
  ('Austin Powers: The Spy Who Shagged Me', 1999, false),
  ('Austin Powers in Goldmember', 2002, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:austin-powers' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:austin-powers'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- men-in-black (4)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:men-in-black'], seen from (values
  ('Men in Black', 1997, false),
  ('Men in Black II', 2002, false),
  ('Men in Black 3', 2012, false),
  ('Men in Black: International', 2019, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:men-in-black' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:men-in-black'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- matrix (4)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:matrix'], seen from (values
  ('The Matrix', 1999, false),
  ('The Matrix Reloaded', 2003, false),
  ('The Matrix Revolutions', 2003, false),
  ('The Matrix Resurrections', 2021, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:matrix' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:matrix'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- american-pie (4)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:american-pie'], seen from (values
  ('American Pie', 1999, false),
  ('American Pie 2', 2001, false),
  ('American Wedding', 2003, false),
  ('American Reunion', 2012, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:american-pie' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:american-pie'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- meet-the-parents (4)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:meet-the-parents'], seen from (values
  ('Meet the Parents', 2000, false),
  ('Meet the Fockers', 2004, false),
  ('Little Fockers', 2010, false),
  ('Focker In-Law', 2026, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:meet-the-parents' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:meet-the-parents'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- oceans (4)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:oceans'], seen from (values
  ('Ocean''s Eleven', 2001, false),
  ('Ocean''s Twelve', 2004, false),
  ('Ocean''s Thirteen', 2007, false),
  ('Ocean''s Eight', 2018, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:oceans' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:oceans'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- shrek (6)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:shrek'], seen from (values
  ('Shrek', 2001, false),
  ('Shrek 2', 2004, false),
  ('Shrek the Third', 2007, false),
  ('Shrek Forever After', 2010, false),
  ('Puss in Boots', 2011, false),
  ('Puss in Boots: The Last Wish', 2022, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:shrek' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:shrek'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- spider-man-raimi (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:spider-man-raimi'], seen from (values
  ('Spider-Man', 2002, false),
  ('Spider-Man 2', 2004, false),
  ('Spider-Man 3', 2007, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:spider-man-raimi' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:spider-man-raimi'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- spider-man-amazing (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:spider-man-amazing'], seen from (values
  ('The Amazing Spider-Man', 2012, false),
  ('The Amazing Spider-Man 2', 2014, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:spider-man-amazing' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:spider-man-amazing'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- lord-of-the-rings (7)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:lord-of-the-rings'], seen from (values
  ('The Hobbit: An Unexpected Journey', 2012, false),
  ('The Hobbit: The Desolation of Smaug', 2013, false),
  ('The Hobbit: The Battle of the Five Armies', 2014, false),
  ('The Lord of the Rings: The Fellowship of the Ring', 2001, false),
  ('The Lord of the Rings: The Two Towers', 2002, false),
  ('The Lord of the Rings: The Return of the King', 2003, false),
  ('The Lord of the Rings: The War of the Rohirrim', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:lord-of-the-rings' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:lord-of-the-rings'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- finding-nemo (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:finding-nemo'], seen from (values
  ('Finding Nemo', 2003, false),
  ('Finding Dory', 2016, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:finding-nemo' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:finding-nemo'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- anchorman (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:anchorman'], seen from (values
  ('Anchorman: The Legend of Ron Burgundy', 2004, false),
  ('Anchorman 2: The Legend Continues', 2013, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:anchorman' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:anchorman'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- hannibal-lecter (5)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:hannibal-lecter'], seen from (values
  ('Manhunter', 1986, false),
  ('The Silence of the Lambs', 1991, false),
  ('Hannibal', 2001, false),
  ('Red Dragon', 2002, false),
  ('Hannibal Rising', 2007, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:hannibal-lecter' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:hannibal-lecter'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- terms-of-endearment (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:terms-of-endearment'], seen from (values
  ('Terms of Endearment', 1983, false),
  ('The Evening Star', 1996, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:terms-of-endearment' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:terms-of-endearment'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- romancing-the-stone (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:romancing-the-stone'], seen from (values
  ('Romancing the Stone', 1984, false),
  ('The Jewel of the Nile', 1985, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:romancing-the-stone' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:romancing-the-stone'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- spinal-tap (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:spinal-tap'], seen from (values
  ('This Is Spinal Tap', 1984, false),
  ('Spinal Tap II: The End Continues', 2025, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:spinal-tap' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:spinal-tap'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- dirty-dancing (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:dirty-dancing'], seen from (values
  ('Dirty Dancing', 1987, false),
  ('Dirty Dancing: Havana Nights', 2004, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:dirty-dancing' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:dirty-dancing'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- major-league (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:major-league'], seen from (values
  ('Major League', 1989, false),
  ('Major League II', 1994, false),
  ('Major League: Back to the Minors', 1998, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:major-league' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:major-league'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- dumb-and-dumber (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:dumb-and-dumber'], seen from (values
  ('Dumb and Dumber', 1994, false),
  ('Dumb and Dumberer: When Harry Met Lloyd', 2003, false),
  ('Dumb and Dumber To', 2014, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:dumb-and-dumber' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:dumb-and-dumber'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- babe (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:babe'], seen from (values
  ('Babe', 1995, false),
  ('Babe: Pig in the City', 1998, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:babe' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:babe'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- happy-gilmore (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:happy-gilmore'], seen from (values
  ('Happy Gilmore', 1996, false),
  ('Happy Gilmore 2', 2025, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:happy-gilmore' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:happy-gilmore'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- big-lebowski (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:big-lebowski'], seen from (values
  ('The Big Lebowski', 1998, false),
  ('The Jesus Rolls', 2019, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:big-lebowski' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:big-lebowski'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- gladiator (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:gladiator'], seen from (values
  ('Gladiator', 2000, false),
  ('Gladiator II', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:gladiator' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:gladiator'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- zoolander (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:zoolander'], seen from (values
  ('Zoolander', 2001, false),
  ('Zoolander 2', 2016, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:zoolander' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:zoolander'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- vengeance-trilogy (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:vengeance-trilogy'], seen from (values
  ('Sympathy for Mr. Vengeance', 2002, false),
  ('Oldboy', 2003, false),
  ('Lady Vengeance', 2005, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:vengeance-trilogy' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:vengeance-trilogy'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- kill-bill (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:kill-bill'], seen from (values
  ('Kill Bill: Vol. 1', 2003, false),
  ('Kill Bill: Vol. 2', 2004, false),
  ('Kill Bill: The Whole Bloody Affair', 2006, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:kill-bill' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:kill-bill'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- avatar (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:avatar'], seen from (values
  ('Avatar', 2009, false),
  ('Avatar: The Way of Water', 2022, false),
  ('Avatar: Fire and Ash', 2025, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:avatar' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:avatar'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- hangover (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:hangover'], seen from (values
  ('The Hangover', 2009, false),
  ('The Hangover Part II', 2011, false),
  ('The Hangover Part III', 2013, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:hangover' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:hangover'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- jump-street (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:jump-street'], seen from (values
  ('21 Jump Street', 2012, false),
  ('22 Jump Street', 2014, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:jump-street' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:jump-street'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- frozen (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:frozen'], seen from (values
  ('Frozen', 2013, false),
  ('Frozen II', 2019, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:frozen' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:frozen'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- inside-out (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:inside-out'], seen from (values
  ('Inside Out', 2015, false),
  ('Inside Out 2', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:inside-out' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:inside-out'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- mad-max (5)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:mad-max'], seen from (values
  ('Mad Max', 1979, false),
  ('Mad Max 2: The Road Warrior', 1981, false),
  ('Mad Max Beyond Thunderdome', 1985, false),
  ('Mad Max: Fury Road', 2015, false),
  ('Furiosa: A Mad Max Saga', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:mad-max' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:mad-max'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- joker (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:joker'], seen from (values
  ('Joker', 2019, false),
  ('Joker: Folie à Deux', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:joker' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:joker'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- knives-out (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:knives-out'], seen from (values
  ('Knives Out', 2019, false),
  ('Glass Onion: A Knives Out Mystery', 2022, false),
  ('Wake Up Dead Man: A Knives Out Mystery', 2025, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:knives-out' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:knives-out'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- dune (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:dune'], seen from (values
  ('Dune', 2021, false),
  ('Dune: Part Two', 2024, false),
  ('Dune: Part Three', 2026, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:dune' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:dune'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- wicked (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:wicked'], seen from (values
  ('Wicked', 2024, false),
  ('Wicked: For Good', 2025, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:wicked' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:wicked'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- fast-and-furious (11)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:fast-and-furious'], seen from (values
  ('The Fast and the Furious', 2001, false),
  ('2 Fast 2 Furious', 2003, false),
  ('The Fast and the Furious: Tokyo Drift', 2006, false),
  ('Fast & Furious', 2009, false),
  ('Fast Five', 2011, false),
  ('Fast & Furious 6', 2013, false),
  ('Furious 7', 2015, false),
  ('The Fate of the Furious', 2017, false),
  ('Fast & Furious Presents: Hobbs & Shaw', 2019, false),
  ('F9: The Fast Saga', 2021, false),
  ('Fast X', 2023, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:fast-and-furious' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:fast-and-furious'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- jurassic (7)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:jurassic'], seen from (values
  ('Jurassic Park', 1993, false),
  ('The Lost World: Jurassic Park', 1997, false),
  ('Jurassic Park III', 2001, false),
  ('Jurassic World', 2015, false),
  ('Jurassic World: Fallen Kingdom', 2018, false),
  ('Jurassic World Dominion', 2022, false),
  ('Jurassic World Rebirth', 2025, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:jurassic' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:jurassic'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- wizard-of-oz (3)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:wizard-of-oz'], seen from (values
  ('The Wizard of Oz', 1939, false),
  ('Return to Oz', 1985, false),
  ('Oz the Great and Powerful', 2013, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:wizard-of-oz' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:wizard-of-oz'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- wonka (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:wonka'], seen from (values
  ('Willy Wonka & the Chocolate Factory', 1971, false),
  ('Wonka', 2023, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:wonka' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:wonka'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- monty-python (4)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:monty-python'], seen from (values
  ('And Now for Something Completely Different', 1971, false),
  ('Monty Python and the Holy Grail', 1975, true),
  ('Monty Python''s Life of Brian', 1979, false),
  ('Monty Python''s The Meaning of Life', 1983, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:monty-python' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:monty-python'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- monsterverse (5)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:monsterverse'], seen from (values
  ('Godzilla', 2014, false),
  ('Kong: Skull Island', 2017, false),
  ('Godzilla: King of the Monsters', 2019, false),
  ('Godzilla vs. Kong', 2021, false),
  ('Godzilla x Kong: The New Empire', 2024, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:monsterverse' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:monsterverse'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- city-of-god (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:city-of-god'], seen from (values
  ('City of God', 2002, false),
  ('City of Men', 2007, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:city-of-god' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:city-of-god'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- spider-verse (2)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:spider-verse'], seen from (values
  ('Spider-Man: Into the Spider-Verse', 2018, false),
  ('Spider-Man: Across the Spider-Verse', 2023, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:spider-verse' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:spider-verse'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- x-men (13)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:x-men'], seen from (values
  ('X-Men', 2000, false),
  ('X2: X-Men United', 2003, false),
  ('X-Men: The Last Stand', 2006, false),
  ('X-Men Origins: Wolverine', 2009, false),
  ('X-Men: First Class', 2011, false),
  ('The Wolverine', 2013, false),
  ('X-Men: Days of Future Past', 2014, false),
  ('Deadpool', 2016, false),
  ('X-Men: Apocalypse', 2016, false),
  ('Logan', 2017, false),
  ('Deadpool 2', 2018, false),
  ('Dark Phoenix', 2019, false),
  ('The New Mutants', 2020, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:x-men' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:x-men'] end,
  seen = public.checklist_items.seen or excluded.seen;

-- mcu (39)
insert into public.checklist_items (title, year, sources, seen)
select title, year, array['series:mcu'], seen from (values
  ('Iron Man', 2008, false),
  ('The Incredible Hulk', 2008, false),
  ('Iron Man 2', 2010, false),
  ('Thor', 2011, false),
  ('Captain America: The First Avenger', 2011, false),
  ('The Avengers', 2012, false),
  ('Iron Man 3', 2013, false),
  ('Thor: The Dark World', 2013, false),
  ('Captain America: The Winter Soldier', 2014, false),
  ('Guardians of the Galaxy', 2014, false),
  ('Avengers: Age of Ultron', 2015, false),
  ('Ant-Man', 2015, false),
  ('Captain America: Civil War', 2016, false),
  ('Doctor Strange', 2016, false),
  ('Guardians of the Galaxy Vol. 2', 2017, false),
  ('Spider-Man: Homecoming', 2017, false),
  ('Thor: Ragnarok', 2017, false),
  ('Black Panther', 2018, false),
  ('Avengers: Infinity War', 2018, false),
  ('Ant-Man and the Wasp', 2018, false),
  ('Captain Marvel', 2019, false),
  ('Avengers: Endgame', 2019, false),
  ('Spider-Man: Far from Home', 2019, false),
  ('Black Widow', 2021, false),
  ('Shang-Chi and the Legend of the Ten Rings', 2021, false),
  ('Eternals', 2021, false),
  ('Spider-Man: No Way Home', 2021, false),
  ('Doctor Strange in the Multiverse of Madness', 2022, false),
  ('Thor: Love and Thunder', 2022, false),
  ('Black Panther: Wakanda Forever', 2022, false),
  ('Ant-Man and the Wasp: Quantumania', 2023, false),
  ('Guardians of the Galaxy Vol. 3', 2023, false),
  ('The Marvels', 2023, false),
  ('Deadpool & Wolverine', 2024, false),
  ('Captain America: Brave New World', 2025, false),
  ('Thunderbolts*', 2025, false),
  ('The Fantastic Four: First Steps', 2025, false),
  ('Spider-Man: Brand New Day', 2026, false),
  ('Avengers: Doomsday', 2026, false)
) as v(title, year, seen)
on conflict (title, year) do update set
  sources = case when 'series:mcu' = any(public.checklist_items.sources)
    then public.checklist_items.sources
    else public.checklist_items.sources || array['series:mcu'] end,
  seen = public.checklist_items.seen or excluded.seen;
