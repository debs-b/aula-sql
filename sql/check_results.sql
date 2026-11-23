-- Julga cada métrica de daily_metrics: uma linha por dia e checagem.
DROP TABLE IF EXISTS check_results;
CREATE TABLE check_results AS
WITH comparable AS (            -- métricas julgadas contra o passado recente
    SELECT day, 'row_count' AS check_name,
           CAST(row_count AS DOUBLE PRECISION) AS value
    FROM daily_metrics
    UNION ALL
    SELECT day, 'pct_with_tip', CAST(pct_with_tip AS DOUBLE PRECISION)
    FROM daily_metrics
    UNION ALL
    SELECT day, 'avg_amount', CAST(avg_amount AS DOUBLE PRECISION)
    FROM daily_metrics
),
baseline AS (                   -- a régua: mediana dos 7 dias anteriores
    SELECT m.day, m.check_name, m.value,
           percentile_cont(0.5) WITHIN GROUP (ORDER BY h.value) AS reference,
           COUNT(h.day) AS history_days
    FROM comparable m
    LEFT JOIN comparable h
           ON h.check_name = m.check_name
          AND h.day BETWEEN m.day - 7 AND m.day - 1
    GROUP BY m.day, m.check_name, m.value
),
comparative AS (
    SELECT day, check_name, value, reference,
           CASE
               WHEN check_name = 'row_count' AND value = 0 THEN 'fail'
               WHEN value IS NULL                          THEN 'no_data'
               WHEN history_days < 7                       THEN 'no_history'
               WHEN value < 0.5 * reference
                 OR value > 1.5 * reference                THEN 'fail'
               WHEN value < 0.7 * reference
                 OR value > 1.3 * reference                THEN 'warn'
               ELSE 'ok'
           END AS status
    FROM baseline
),
rules AS (                      -- regras fixas: valor, limite e status
    SELECT day, 'duplicate_rows' AS check_name,
           CAST(duplicate_rows AS DOUBLE PRECISION) AS value,
           CAST(0 AS DOUBLE PRECISION) AS reference,
           CASE WHEN row_count = 0      THEN 'no_data'
                WHEN duplicate_rows > 0 THEN 'fail'
                ELSE 'ok' END AS status
    FROM daily_metrics
    UNION ALL
    SELECT day, 'pct_null_pickup_zone',
           CAST(pct_null_pickup_zone AS DOUBLE PRECISION), 1,
           CASE WHEN row_count = 0            THEN 'no_data'
                WHEN pct_null_pickup_zone > 1 THEN 'fail'
                ELSE 'ok' END
    FROM daily_metrics
    UNION ALL
    SELECT day, 'pct_null_dropoff_zone',
           CAST(pct_null_dropoff_zone AS DOUBLE PRECISION), 1,
           CASE WHEN row_count = 0             THEN 'no_data'
                WHEN pct_null_dropoff_zone > 1 THEN 'fail'
                ELSE 'ok' END
    FROM daily_metrics
    UNION ALL
    SELECT day, 'pct_invalid_amount',
           CAST(pct_invalid_amount AS DOUBLE PRECISION), 0.1,
           CASE WHEN row_count = 0            THEN 'no_data'
                WHEN pct_invalid_amount > 0.1 THEN 'fail'
                ELSE 'ok' END
    FROM daily_metrics
    UNION ALL
    SELECT day, 'hours_covered',
           CAST(hours_covered AS DOUBLE PRECISION), 24,
           CASE WHEN row_count = 0      THEN 'no_data'
                WHEN hours_covered < 24 THEN 'fail'
                ELSE 'ok' END
    FROM daily_metrics
)
SELECT day, check_name, value, reference, status FROM comparative
UNION ALL
SELECT day, check_name, value, reference, status FROM rules;
