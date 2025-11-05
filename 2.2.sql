-- CREATE TYPE scoring AS ENUM ('star', 'good', 'average' , 'bad');

-- CREATE TABLE players (
-- 	player_name text,
-- 	height text,
-- 	college text,
-- 	country text, 
-- 	draft_year text,
-- 	draft_round text,
-- 	draft_number text,
-- 	season_stats season_stats[],
-- 	scoring scoring,
-- 	years_since_last_season integer,
-- 	current_season integer,
-- 	primary key(player_name, current_season)
-- );

INSERT INTO players (
    player_name,
    height,
    college,
    country,
    draft_year,
    draft_round,
    season_stats,
	scoring,
	years_since_last_season,
    current_season
) 
WITH yesterday AS (
	SELECT * 
	FROM players
	WHERE current_season = 2000
)
,
today AS (
	SELECT * 
	FROM player_seasons
	WHERE season = 2001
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
	CASE 
		WHEN today.season is not null THEN
			CASE 
				WHEN today.pts > 20 THEN 'star'
				WHEN today.pts > 15 THEN 'good'
				WHEN today.pts > 10 THEN 'average'
				ELSE 'bad' END::scoring
		ELSE yesterday.scoring
	END as scoring,
	CASE 
		WHEN today.season is not null THEN 0
		ELSE yesterday.years_since_last_season + 1
	END as years_since_last_season,
	COALESCE(today.season,yesterday.current_season +1 ) as current_season
FROM today 
FULL OUTER JOIN yesterday ON yesterday.player_name = today.player_name;

SELECT 
	player_name,
    (season_stats[1]::season_stats).season AS first_season_year,
    (season_stats[1]::season_stats).pts    AS first_season_pts,
    (season_stats[cardinality(season_stats)]::season_stats).season AS last_season_year,
    (season_stats[cardinality(season_stats)]::season_stats).pts    AS last_season_pts,
	CONCAT(
    ROUND(
        COALESCE(
            (
                ((season_stats[cardinality(season_stats)])::season_stats).pts * 100.0
                / NULLIF(((season_stats[1])::season_stats).pts, 0)
            )::numeric,
            1
        ),
        2
    ),
    ' %'
) AS total_dynamic
FROM players 
WHERE 
current_season = 2001 
-- AND player_name = 'Michael Jordan'
ORDER BY ROUND(
        COALESCE(
            (
                ((season_stats[cardinality(season_stats)])::season_stats).pts * 100.0
                / NULLIF(((season_stats[1])::season_stats).pts, 0)
            )::numeric,
            1
        ),
        2
    ) desc 
;


