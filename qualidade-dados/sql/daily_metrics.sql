-- Uma linha por dia, uma coluna por métrica de saúde.
DROP TABLE IF EXISTS daily_metrics;
CREATE TABLE daily_metrics AS
WITH per_day AS (
    SELECT CAST(pickup_at AS DATE)                       AS day,
           COUNT(*)                                      AS row_count,
           COUNT(*) - COUNT(DISTINCT trip_id)            AS duplicate_rows,
           100.0 * AVG(CASE WHEN pickup_zone_id IS NULL
                            THEN 1 ELSE 0 END)           AS pct_null_pickup_zone,
           100.0 * AVG(CASE WHEN dropoff_zone_id IS NULL
                            THEN 1 ELSE 0 END)           AS pct_null_dropoff_zone,
           100.0 * AVG(CASE WHEN total_amount < 0 OR total_amount > 1000
                            THEN 1 ELSE 0 END)           AS pct_invalid_amount,
           100.0 * AVG(CASE WHEN tip_amount > 0
                            THEN 1 ELSE 0 END)           AS pct_with_tip,
           AVG(total_amount)                             AS avg_amount,
           COUNT(DISTINCT EXTRACT(HOUR FROM pickup_at))  AS hours_covered
    FROM trips
    GROUP BY CAST(pickup_at AS DATE)
)
SELECT c.day,
       c.weekday,
       c.holiday,
       COALESCE(p.row_count, 0) AS row_count,
       p.duplicate_rows,
       p.pct_null_pickup_zone,
       p.pct_null_dropoff_zone,
       p.pct_invalid_amount,
       p.pct_with_tip,
       p.avg_amount,
       p.hours_covered
FROM calendar c
LEFT JOIN per_day p ON p.day = c.day
ORDER BY c.day;
