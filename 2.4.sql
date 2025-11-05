-- SELECT 
-- 	MAX(event_time),
-- 	MIN(event_time)
-- FROM events;

-- SELECT 
-- 	*
-- FROM events;

-- drop table users_cumulated;
-- create table users_cumulated (
-- 	-- user_id bigint,
-- 	user_id text,
-- 	-- the list of dates in the past where the user was active
-- 	dates_active DATE[],
-- 	-- current date
-- 	date date,
-- 	primary key (user_id, date)
-- );

-- INSERT INTO users_cumulated
-- WITH yesterday as 
-- (
-- SELECT 
-- 	*
-- FROM users_cumulated
-- WHERE date = DATE('2023-01-30')
-- )
-- ,
-- today as 
-- (
-- SELECT 
-- 	CAST(user_id as text) as user_id,
-- 	DATE(CAST(event_time as TIMESTAMP)) date_active
-- FROM events
-- WHERE DATE(CAST(event_time as TIMESTAMP)) = DATE('2023-01-31') 
-- AND user_id is not null 
-- GROUP BY user_id, DATE(CAST(event_time as TIMESTAMP))
-- )

-- SELECT 
-- 	coalesce(t.user_id, y.user_id)  as user_id, 
-- 	CASE 
-- 		WHEN y.dates_active is null THEN ARRAY[t.date_active] 
-- 		WHEN t.date_active is null THEN y.dates_active
-- 		ELSE ARRAY[t.date_active] || y.dates_active END
-- 	as dates_active, 
-- 	coalesce(t.date_active, y.date + INTERVAL '1 day') as date
-- FROM today t 
-- FULL OUTER JOIN yesterday y ON t.user_id = y.user_id;

WITH users AS 
(
SELECT * 
FROM users_cumulated
WHERE date = DATE('2023-01-31')
)
,
-- series as 
-- (
-- SELECT * 
-- FROM generate_series(DATE('2023-01-01'), DATE('2023-01-31'), INTERVAL '1 day') as series_date 
-- )
-- ,
-- place_holder_ints AS 
-- (SELECT
--   (CASE
--      WHEN u.dates_active @> ARRAY[DATE(s.series_date)]
--      THEN (power(2, GREATEST(0, LEAST(31, 32 - (u."date" - DATE(s.series_date)))))::bigint)::bit(32)
--      ELSE B'0'::bit(32)
--    END) AS placeholder_int_value,
--   u.*,
--   s.*
-- FROM users   u
-- CROSS JOIN series  s
-- WHERE user_id = '444502572952128450')
series as 
(
SELECT * 
FROM generate_series(DATE('2023-01-01'), DATE('2023-01-31'), INTERVAL '1 day') as series_date 
)
,
place_holder_ints AS 
(SELECT
  (CASE
     WHEN u.dates_active @> ARRAY[DATE(s.series_date)]
     THEN power(2, GREATEST(0, LEAST(31, 32 - (u."date" - DATE(s.series_date)))))::bigint
     ELSE null 
   END) AS placeholder_int_value,
  u.*,
  s.*
FROM users   u
CROSS JOIN series  s
-- WHERE user_id = '444502572952128450'
)

SELECT 
	user_id, 
	CAST(sum(placeholder_int_value) as bigint)::bit(32) as bitsum, 
	CASE 
		WHEN BIT_COUNT(CAST(sum(placeholder_int_value) as bigint)::bit(32)) > 0 
		THEN 'yes' 
		ELSE 'no' END AS active_in_january,
	BIT_COUNT(CAST(sum(placeholder_int_value) as bigint)::bit(32)) as how_many_days_active_in_january,
	CASE 
		WHEN BIT_COUNT(CAST('11111110000000000000000000000000' as bit(32)) 
	& CAST(CAST(sum(placeholder_int_value) as bigint) as bit(32))) > 0 THEN 'yes' ELSE 'no' 
	END as active_last_week,
	BIT_COUNT(CAST('11111110000000000000000000000000' as bit(32)) 
	& CAST(CAST(sum(placeholder_int_value) as bigint) as bit(32))) as how_many_days_active_in_last_week
FROM place_holder_ints
GROUP BY user_id
ORDER BY 3 desc, 5 desc  


