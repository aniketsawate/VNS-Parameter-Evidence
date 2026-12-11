-- VNS Parameter-Evidence Project: SQL Analysis

SELECT modality,
       COUNT(*)                          AS rows_in_table,
       COUNT(DISTINCT first_author || year) AS distinct_studies,
       SUM(result_known)                 AS rows_with_a_result,
       SUM(n_participants)               AS participants_reported
FROM studies
GROUP BY modality
ORDER BY rows_in_table DESC;

SELECT frequency_band,
       COUNT(*)                                   AS rows,
       SUM(result_known)                          AS rows_with_result,
       SUM(is_positive)                           AS positive_results,
       ROUND(100.0 * SUM(is_positive) / NULLIF(SUM(result_known),0), 0) AS pct_positive
FROM studies
WHERE modality = 'taVNS'
GROUP BY frequency_band
ORDER BY rows DESC;

SELECT pulse_width_band,
       COUNT(*)                                   AS rows,
       SUM(result_known)                          AS rows_with_result,
       SUM(is_positive)                           AS positive_results,
       ROUND(100.0 * SUM(is_positive) / NULLIF(SUM(result_known),0), 0) AS pct_positive
FROM studies
WHERE modality = 'taVNS'
GROUP BY pulse_width_band
ORDER BY rows DESC;

SELECT condition_group,
       COUNT(*)                                   AS rows,
       SUM(result_known)                          AS rows_with_result,
       SUM(is_positive)                           AS positive_results,
       ROUND(100.0 * SUM(is_positive) / NULLIF(SUM(result_known),0), 0) AS pct_positive,
       SUM(CASE WHEN design LIKE 'RCT%' THEN 1 ELSE 0 END)             AS rct_rows,
       SUM(n_participants)                        AS participants
FROM studies
WHERE modality = 'taVNS'
GROUP BY condition_group
HAVING SUM(result_known) > 0
ORDER BY positive_results DESC, participants DESC;

SELECT condition_group,
       COUNT(*)                     AS positive_rows,
       MIN(frequency_hz)            AS freq_min_hz,
       MAX(frequency_hz)            AS freq_max_hz,
       MIN(pulse_width_us)          AS pw_min_us,
       MAX(pulse_width_us)          AS pw_max_us,
       MIN(session_minutes)         AS session_min_minutes,
       MAX(session_minutes)         AS session_max_minutes,
       GROUP_CONCAT(DISTINCT site_group) AS sites_used
FROM studies
WHERE modality = 'taVNS' AND is_positive = 1
GROUP BY condition_group
ORDER BY positive_rows DESC;

SELECT category,
       SUM(n_events)                              AS events,
       ROUND(100.0 * SUM(n_events) / (SELECT SUM(n_events) FROM adverse_events), 0) AS pct_of_all_events,
       ROUND(MAX(incidence_per_100k_person_min_days), 2)   AS highest_incidence_in_group
FROM adverse_events
GROUP BY category
ORDER BY events DESC;

SELECT adverse_event, n_events, incidence_per_100k_person_min_days AS incidence, category
FROM adverse_events
ORDER BY n_events DESC
LIMIT 10;

SELECT parameter, beta, p_value, significant_at_0_05
FROM safety_predictors
ORDER BY p_value;

SELECT modality,
       COUNT(*)                                   AS rows,
       SUM(result_known)                          AS rows_with_result,
       SUM(is_positive)                           AS positive_results,
       ROUND(100.0 * SUM(is_positive) / NULLIF(SUM(result_known),0), 0) AS pct_positive,
       ROUND(AVG(frequency_hz),1)                 AS avg_freq_hz,
       ROUND(AVG(pulse_width_us),0)               AS avg_pw_us,
       ROUND(AVG(intensity_ma),2)                 AS avg_intensity_ma
FROM studies
GROUP BY modality
ORDER BY rows DESC;

SELECT site_group,
       COUNT(*)                                   AS rows,
       SUM(is_positive)                           AS positive_results,
       SUM(result_known)                          AS rows_with_result,
       ROUND(100.0 * SUM(is_positive) / NULLIF(SUM(result_known),0), 0) AS pct_positive
FROM studies
WHERE modality = 'taVNS'
GROUP BY site_group
ORDER BY rows DESC;

WITH bands AS (
    SELECT DISTINCT frequency_band FROM studies WHERE frequency_band NOT LIKE 'Not%'
), pws AS (
    SELECT DISTINCT pulse_width_band FROM studies WHERE pulse_width_band NOT LIKE 'Not%'
), grid AS (
    SELECT b.frequency_band, p.pulse_width_band FROM bands b CROSS JOIN pws p
)
SELECT g.frequency_band,
       g.pulse_width_band,
       COUNT(s.study_id)              AS studies_in_cell,
       COALESCE(SUM(s.is_positive),0) AS positive_results
FROM grid g
LEFT JOIN studies s
       ON s.frequency_band = g.frequency_band
      AND s.pulse_width_band = g.pulse_width_band
      AND s.modality = 'taVNS'
GROUP BY g.frequency_band, g.pulse_width_band
ORDER BY studies_in_cell ASC, g.frequency_band;

SELECT condition_group, first_author, year, n_participants, effect_direction,
       RANK() OVER (PARTITION BY condition_group ORDER BY n_participants DESC) AS size_rank
FROM studies
WHERE modality = 'taVNS' AND n_participants IS NOT NULL AND result_known = 1
ORDER BY condition_group, size_rank
LIMIT 40;

SELECT d.device, d.site, d.frequency_hz AS device_freq, d.pulse_width_us AS device_pw,
       (SELECT ROUND(AVG(frequency_hz),1) FROM studies WHERE modality='taVNS' AND is_positive=1) AS evidence_avg_freq,
       (SELECT ROUND(AVG(pulse_width_us),0) FROM studies WHERE modality='taVNS' AND is_positive=1) AS evidence_avg_pw,
       d.regulatory_status
FROM devices d
ORDER BY d.n_studies_in_kim_2022 DESC;

SELECT CASE
         WHEN session_minutes IS NULL THEN 'Not reported'
         WHEN session_minutes < 30 THEN 'Short (<30 min)'
         WHEN session_minutes <= 60 THEN 'Medium (30-60 min)'
         ELSE 'Long (>60 min)'
       END AS session_length_class,
       COUNT(*)                     AS rows,
       SUM(is_positive)             AS positive_results,
       ROUND(AVG(n_sessions),0)     AS avg_sessions
FROM studies
WHERE modality = 'taVNS'
GROUP BY session_length_class
ORDER BY rows DESC;

SELECT first_author, year, condition, frequency_text, pulse_width_text, intensity_text, effect_direction, result_note
FROM studies
WHERE frequency_text LIKE '%tested%' OR pulse_width_text LIKE '%tested%' OR intensity_text LIKE '%tested%'
ORDER BY year;

SELECT COUNT(*) AS rows,
       ROUND(100.0 * SUM(CASE WHEN frequency_hz   IS NOT NULL THEN 1 ELSE 0 END)/COUNT(*),0) AS pct_frequency_filled,
       ROUND(100.0 * SUM(CASE WHEN pulse_width_us IS NOT NULL THEN 1 ELSE 0 END)/COUNT(*),0) AS pct_pulse_width_filled,
       ROUND(100.0 * SUM(CASE WHEN intensity_ma   IS NOT NULL THEN 1 ELSE 0 END)/COUNT(*),0) AS pct_intensity_filled,
       ROUND(100.0 * SUM(CASE WHEN n_participants IS NOT NULL THEN 1 ELSE 0 END)/COUNT(*),0) AS pct_n_filled,
       ROUND(100.0 * SUM(result_known)/COUNT(*),0) AS pct_result_known
FROM studies;
