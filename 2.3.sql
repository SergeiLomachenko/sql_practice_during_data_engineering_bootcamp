-- SELECT 
-- 	game_id, 
-- 	team_id, 
-- 	player_id,
-- 	count(1)
-- FROM game_details 
-- GROUP BY 1,2,3
-- HAVING count(1) > 1;

-- WITH dedupted AS 
-- (
-- SELECT 
-- 	g.game_date_est,
-- 	g.season,
-- 	g.home_team_id,
-- 	g.visitor_team_id,
-- 	gd.*,
-- 	row_number() over(partition BY gd.game_id, gd.team_id, gd.player_id ORDER BY g.game_date_est) as row_num
-- FROM game_details gd
-- JOIN games g on g.game_id = gd.game_id 
-- )

-- SELECT 
-- 	game_date_est as dim_game_date,
-- 	season as dim_season,
-- 	-- home_team_id,
-- 	-- visitor_team_id,
-- 	team_id as dim_team_id,
-- 	player_id as dim_player_id,
-- 	player_name as dim_player_name,
-- 	start_position as dim_start_position,
-- 	team_id = home_team_id AS dim_is_playing_at_home,
-- 	coalesce(position('DNP' in comment), 0) > 0 as dim_did_not_play,
-- 	coalesce(position('DND' in comment), 0) > 0 as dim_did_not_dress,
-- 	coalesce(position('NWT' in comment), 0) > 0 as dim_not_with_team,
-- 	-- comment,
-- 	CAST(SPLIT_PART(min, ':', 1) as REAL) + CAST(SPLIT_PART(min, ':', 2) as REAL) / 60 as m_minutes,
-- 	fgm as m_fgm ,
-- 	fga as m_fga,
-- 	fg3m as m_fg3m,
-- 	ftm as m_ftm,
-- 	fta as m_fta ,
-- 	oreb as m_oreb,
-- 	dreb as m_dreb,
-- 	reb as m_reb,
-- 	ast as m_ast,
-- 	stl as m_stl,
-- 	blk as m_blk,
-- 	'to' as m_turnovers,
-- 	pf as m_pf,
-- 	pts as m_pts,
-- 	plus_minus as m_plus_minus
-- FROM dedupted 
-- WHERE row_num = 1 
-- ORDER BY row_num desc;
DROP TABLE fact_game_details;

CREATE TABLE fact_game_details (
	dim_game_date DATE, 
	dim_season integer,
	dim_team_id integer,
	dim_player_id integer,
	dim_player_name text,
	dim_start_position text,
	dim_is_playing_at_home boolean,
	dim_did_not_play boolean,
	dim_did_not_dress boolean,
	dim_not_with_team boolean,
	m_minutes real,
	m_fgm integer,
	m_fga integer,
	m_fg3m integer,
	m_fg3a integer,
	m_ftm integer,
	m_fta integer,
	m_oreb integer,
	m_dreb integer,
	m_reb integer, 
	m_ast integer, 
	m_stl integer,
	m_blk integer,
	-- m_turnovers integer,
	m_pf integer,
	m_pts integer,
	m_plus_minus integer,
	PRIMARY KEY (dim_game_date, dim_player_id, dim_team_id)
);

INSERT INTO fact_game_details
WITH dedupted AS 
(
SELECT 
	g.game_date_est,
	g.season,
	g.home_team_id,
	g.visitor_team_id,
	gd.*,
	row_number() over(partition BY gd.game_id, gd.team_id, gd.player_id ORDER BY g.game_date_est) as row_num
FROM game_details gd
JOIN games g on g.game_id = gd.game_id 
)

SELECT 
	game_date_est as dim_game_date,
	season as dim_season,
	-- home_team_id,
	-- visitor_team_id,
	team_id as dim_team_id,
	player_id as dim_player_id,
	player_name as dim_player_name,
	start_position as dim_start_position,
	team_id = home_team_id AS dim_is_playing_at_home,
	coalesce(position('DNP' in comment), 0) > 0 as dim_did_not_play,
	coalesce(position('DND' in comment), 0) > 0 as dim_did_not_dress,
	coalesce(position('NWT' in comment), 0) > 0 as dim_not_with_team,
	-- comment,
	CAST(SPLIT_PART(min, ':', 1) as REAL) + CAST(SPLIT_PART(min, ':', 2) as REAL) / 60 as m_minutes,
	fgm as m_fgm ,
	fga as m_fga,
	fg3m as m_fg3m,
	ftm as m_ftm,
	fta as m_fta ,
	oreb as m_oreb,
	dreb as m_dreb,
	reb as m_reb,
	ast as m_ast,
	stl as m_stl,
	blk as m_blk,
	-- dedupted.`TO` as m_turnovers,
	pf as m_pf,
	pts as m_pts,
	plus_minus as m_plus_minus
FROM dedupted 
WHERE row_num = 1 
ORDER BY row_num desc;

SELECT * 
FROM fact_game_details gd
JOIN teams t ON t.team_id = gd.dim_team_id;

SELECT 
	dim_player_name, 
	count(1) as number_games,
	count(CASE WHEN dim_not_with_team = true THEN 1 END) AS bailed_games,
	CAST(count(CASE WHEN dim_not_with_team = true THEN 1 END) as REAL) / count(1)  as bailed_percent
FROM fact_game_details gd
GROUP BY 1 
ORDER BY 3 desc, 4 desc;

SELECT 
	dim_player_name, 
	count(1) as number_games,
	count(CASE WHEN dim_not_with_team = true THEN 1 END) AS bailed_games,
	CAST(count(CASE WHEN dim_not_with_team = true THEN 1 END) as REAL) / count(1)  as bailed_percent
FROM fact_game_details gd
WHERE dim_is_playing_at_home = true
GROUP BY 1
ORDER BY 3 desc, 4 desc;
