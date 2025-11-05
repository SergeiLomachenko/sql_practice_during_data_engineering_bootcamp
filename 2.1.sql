-- SELECT * FROM player_seasons;

-- CREATE type season_stats AS (
-- 	season INTEGER, 
-- 	gp integer,
-- 	pts real,
-- 	reb real,
-- 	ast real
-- );

-- CREATE TABLE players (
-- 	player_name text,
-- 	height text,
-- 	college text,
-- 	country text, 
-- 	draft_year text,
-- 	draft_round text,
-- 	draft_number text,
-- 	season_stats season_stats[],
-- 	current_season integer,
-- 	primary key(player_name, current_season)
-- )

INSERT INTO players (
    player_name,
    height,
    college,
    country,
    draft_year,
    draft_round,
    season_stats,
    current_season
) 
WITH yesterday AS (
	SELECT * 
	FROM players
	WHERE current_season = 2003
)
,
today AS (
	SELECT * 
	FROM player_seasons
	WHERE season = 2004
)

-- SELECT * FROM yesterday 
-- FULL OUTER JOIN today ON yesterday.player_name = today.player_name 

SELECT 
	coalesce(today.player_name, yesterday.player_name) as player_name,
	coalesce(today.height, yesterday.height) as height,
	coalesce(today.college, yesterday.college) as college,
	coalesce(today.country, yesterday.country) as country,
	coalesce(today.draft_year, yesterday.draft_year) as draft_year,
	coalesce(today.draft_round, yesterday.draft_round) as draft_round,
	CASE 
	WHEN yesterday.season_stats IS NULL 
	THEN ARRAY[ROW(today.season, today.gp, today.pts, today.reb, today.ast)]::season_stats[]
	WHEN today.season is not null 
	THEN yesterday.season_stats || ARRAY[ROW(today.season, today.gp, today.pts, today.reb, today.ast)]::season_stats[]
	ELSE yesterday.season_stats
	END as season_stats,
	COALESCE(today.season,yesterday.current_season +1 ) as current_season
FROM today 
FULL OUTER JOIN yesterday ON yesterday.player_name = today.player_name;

WITH unnested AS 
(SELECT player_name, UNNEST(season_stats)::season_stats as season_stats 
FROM players 
WHERE current_season = 2001
AND player_name = 'Michael Jordan')

SELECT player_name, (season_stats::season_stats).* 
FROM unnested;

DROP TABLE players; 
