-- CREATE TABLE array_metrics (
-- 	user_id numeric,
-- 	month_start date,
-- 	metric_name text,
-- 	metric_array real[],
-- 	primary key (user_id, month_start, metric_name)
-- );
-- DELETE FROM array_metrics;

INSERT INTO array_metrics
WITH daily_aggregate AS 
(
SELECT 
	user_id,
	DATE(event_time) as date,
	count(1) as num_site_hits
FROM events
WHERE DATE(event_time) = DATE('2023-01-03') and user_id is not null
GROUP BY user_id, DATE(event_time)
)
,
yesterday_array AS 
(
SELECT *
FROM array_metrics 
WHERE month_start = DATE('2023-01-01')
)

SELECT 
	coalesce(da.user_id, ya.user_id) as user_id,
	coalesce(ya.month_start, DATE_TRUNC('month', da.date)) as month_start,
	'site_hits' as metric_name, 
	CASE 
		WHEN ya.metric_array is not null THEN ya.metric_array || ARRAY[coalesce(da.num_site_hits, 0)]
		-- WHEN ya.month_start is null THEN ARRAY[coalesce(da.num_site_hits, 0)]
		WHEN ya.metric_array  is null THEN 
		ARRAY_FILL(0, ARRAY[coalesce(date - DATE(DATE_TRUNC('month', date)), 0)])
		|| ARRAY[coalesce(da.num_site_hits, 0)]
		END as metric_array 
FROM daily_aggregate da
FULL OUTER JOIN yesterday_array ya ON da.user_id = ya.user_id
ON conflict (user_id, month_start, metric_name)
DO 
	UPDATE SET metric_array = excluded.metric_array;

-- SELECT * 
-- FROM array_metrics;

-- SELECT cardinality(metric_array) AS metric_len, count(1)
-- FROM array_metrics
-- GROUP BY cardinality(metric_array);

WITH agg AS 
(SELECT 
	metric_name,
	month_start,
	ARRAY[
	sum(metric_array[1]), sum(metric_array[2]), sum(metric_array[3]) ] as summed_array
FROM array_metrics
GROUP BY array_metrics.metric_name, month_start)

SELECT 
	metric_name,
	DATE(month_start) + (nr - 1) * INTERVAL '1 day' AS hits_day,
	elem as value_
FROM agg
CROSS JOIN unnest(agg.summed_array) WITH ordinality as a(elem, nr)

