-- Data quality checks and descriptive statistics for the three analysis variables
-- Table: analytics.raw_social_media_screen_time

-- Step 1 — Completeness and range: row count, non-null counts, min and max
SELECT
    COUNT(*) AS total_rows,
    COUNT(minutes_to_first_check_after_waking) AS minutes_not_null,
    COUNT(daily_screen_hours) AS hours_not_null,
    COUNT(social_comparison_1to10) AS comparison_not_null,
    MIN(minutes_to_first_check_after_waking) AS min_minutes,
    MAX(minutes_to_first_check_after_waking) AS max_minutes,
    MIN(daily_screen_hours) AS min_hours,
    MAX(daily_screen_hours) AS max_hours,
    MIN(social_comparison_1to10) AS min_comparison,
    MAX(social_comparison_1to10) AS max_comparison
FROM analytics.raw_social_media_screen_time;

-- Step 2 — Validity: count values outside their possible range (all should be 0)
SELECT
    COUNT(*) FILTER (WHERE minutes_to_first_check_after_waking < 0) AS invalid_minutes,
    COUNT(*) FILTER (WHERE daily_screen_hours < 0 OR daily_screen_hours > 24) AS invalid_hours,
    COUNT(*) FILTER (WHERE social_comparison_1to10 NOT BETWEEN 1 AND 10) AS invalid_comparison
FROM analytics.raw_social_media_screen_time;

-- Step 3 — Outliers (IQR rule): values below Q1 − 1.5×IQR or above Q3 + 1.5×IQR
-- (social comparison is a bounded 1–10 scale, so it isn't checked here)
WITH bounds AS (
    SELECT
        percentile_cont(0.25) WITHIN GROUP (ORDER BY minutes_to_first_check_after_waking) AS q1_min,
        percentile_cont(0.75) WITHIN GROUP (ORDER BY minutes_to_first_check_after_waking) AS q3_min,
        percentile_cont(0.25) WITHIN GROUP (ORDER BY daily_screen_hours) AS q1_hrs,
        percentile_cont(0.75) WITHIN GROUP (ORDER BY daily_screen_hours) AS q3_hrs
    FROM analytics.raw_social_media_screen_time
)
SELECT
    COUNT(*) FILTER (
        WHERE t.minutes_to_first_check_after_waking < b.q1_min - 1.5 * (b.q3_min - b.q1_min)
           OR t.minutes_to_first_check_after_waking > b.q3_min + 1.5 * (b.q3_min - b.q1_min)
    ) AS minutes_outliers,
    COUNT(*) FILTER (
        WHERE t.daily_screen_hours < b.q1_hrs - 1.5 * (b.q3_hrs - b.q1_hrs)
           OR t.daily_screen_hours > b.q3_hrs + 1.5 * (b.q3_hrs - b.q1_hrs)
    ) AS hours_outliers
FROM analytics.raw_social_media_screen_time t
CROSS JOIN bounds b;

-- Step 4 — Descriptive statistics: mean and standard deviation
SELECT
    ROUND(AVG(minutes_to_first_check_after_waking)::numeric, 2) AS mean_minutes,
    ROUND(STDDEV(minutes_to_first_check_after_waking)::numeric, 2) AS sd_minutes,
    ROUND(AVG(daily_screen_hours)::numeric, 2) AS mean_hours,
    ROUND(STDDEV(daily_screen_hours)::numeric, 2) AS sd_hours,
    ROUND(AVG(social_comparison_1to10)::numeric, 2) AS mean_comparison,
    ROUND(STDDEV(social_comparison_1to10)::numeric, 2) AS sd_comparison
FROM analytics.raw_social_media_screen_time;

-- Step 5 — Pearson correlations (Postgres has a built-in corr() function)
SELECT
    ROUND(corr(minutes_to_first_check_after_waking, daily_screen_hours)::numeric, 3) AS r_rq1,
    ROUND(corr(daily_screen_hours, social_comparison_1to10)::numeric, 3) AS r_rq2
FROM analytics.raw_social_media_screen_time;
