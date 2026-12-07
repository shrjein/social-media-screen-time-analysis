--Step 1 — Check the data quality (nulls, impossible values, outliers):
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

--Step 2 — Get the descriptive statistics (mean and standard deviation of each variable):
SELECT
    ROUND(AVG(minutes_to_first_check_after_waking)::numeric, 2) AS mean_minutes,
    ROUND(STDDEV(minutes_to_first_check_after_waking)::numeric, 2) AS sd_minutes,
    ROUND(AVG(daily_screen_hours)::numeric, 2) AS mean_hours,
    ROUND(STDDEV(daily_screen_hours)::numeric, 2) AS sd_hours,
    ROUND(AVG(social_comparison_1to10)::numeric, 2) AS mean_comparison,
    ROUND(STDDEV(social_comparison_1to10)::numeric, 2) AS sd_comparison
FROM analytics.raw_social_media_screen_time;


--Step 3 — Pearson correlations (Postgres has a built-in corr() function):
SELECT
    ROUND(corr(minutes_to_first_check_after_waking, daily_screen_hours)::numeric, 3) AS r_rq1,
    ROUND(corr(daily_screen_hours, social_comparison_1to10)::numeric, 3) AS r_rq2
FROM analytics.raw_social_media_screen_time;
