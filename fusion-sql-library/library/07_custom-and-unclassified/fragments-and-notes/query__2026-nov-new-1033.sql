-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :P_START_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1033.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH params AS (
    SELECT TO_DATE('01-' || :p_start_fiscal_month, 'DD-Mon-RR',
                    'NLS_DATE_LANGUAGE=AMERICAN') AS start_period_date FROM dual
),
periods AS (
    SELECT
        LEVEL AS period_seq,
        ADD_MONTHS(p.start_period_date, LEVEL - 1) AS period_date
    FROM params p
    CONNECT BY LEVEL <= 24
),
periods_labeled AS (
    /* Manual month-name lookup - avoids NLS/locale dependency entirely */
    SELECT
        period_seq,
        period_date,
        CASE TO_NUMBER(TO_CHAR(period_date, 'MM'))
            WHEN 1  THEN 'Jan' WHEN 2  THEN 'Feb' WHEN 3  THEN 'Mar'
            WHEN 4  THEN 'Apr' WHEN 5  THEN 'May' WHEN 6  THEN 'Jun'
            WHEN 7  THEN 'Jul' WHEN 8  THEN 'Aug' WHEN 9  THEN 'Sep'
            WHEN 10 THEN 'Oct' WHEN 11 THEN 'Nov' WHEN 12 THEN 'Dec'
        END || '-' || TO_CHAR(period_date, 'YY') AS period_label
    FROM periods
),
year_labels AS (
    /* Current/Next/Third year labels derived from the actual calendar year
       of each period, driven off :p_start_fiscal_month rather than hardcoded.
       Year 1 = calendar year of period_seq 1 (the fiscal start month)
       Year 2 = Year 1 + 1
       Year 3 = Year 1 + 2 */
    SELECT
        TO_CHAR(MIN(period_date), 'YYYY')                       AS current_year_label,
        TO_CHAR(ADD_MONTHS(MIN(period_date), 12), 'YYYY')       AS next_year_label,
        TO_CHAR(ADD_MONTHS(MIN(period_date), 24), 'YYYY')       AS third_year_label
    FROM periods
)
SELECT
    MAX(CASE WHEN period_seq = 1  THEN period_label END) AS c1_label,
    MAX(CASE WHEN period_seq = 2  THEN period_label END) AS c2_label,
    MAX(CASE WHEN period_seq = 3  THEN period_label END) AS c3_label,
    MAX(CASE WHEN period_seq = 4  THEN period_label END) AS c4_label,
    MAX(CASE WHEN period_seq = 5  THEN period_label END) AS c5_label,
    MAX(CASE WHEN period_seq = 6  THEN period_label END) AS c6_label,
    MAX(CASE WHEN period_seq = 7  THEN period_label END) AS c7_label,
    MAX(CASE WHEN period_seq = 8  THEN period_label END) AS c8_label,
    MAX(CASE WHEN period_seq = 9  THEN period_label END) AS c9_label,
    MAX(CASE WHEN period_seq = 10 THEN period_label END) AS c10_label,
    MAX(CASE WHEN period_seq = 11 THEN period_label END) AS c11_label,
    MAX(CASE WHEN period_seq = 12 THEN period_label END) AS c12_label,
    MAX(CASE WHEN period_seq = 13 THEN period_label END) AS c13_label,
    MAX(CASE WHEN period_seq = 14 THEN period_label END) AS c14_label,
    MAX(CASE WHEN period_seq = 15 THEN period_label END) AS c15_label,
    MAX(CASE WHEN period_seq = 16 THEN period_label END) AS c16_label,
    MAX(CASE WHEN period_seq = 17 THEN period_label END) AS c17_label,
    MAX(CASE WHEN period_seq = 18 THEN period_label END) AS c18_label,
    MAX(CASE WHEN period_seq = 19 THEN period_label END) AS c19_label,
    MAX(CASE WHEN period_seq = 20 THEN period_label END) AS c20_label,
    MAX(CASE WHEN period_seq = 21 THEN period_label END) AS c21_label,
    MAX(CASE WHEN period_seq = 22 THEN period_label END) AS c22_label,
    MAX(CASE WHEN period_seq = 23 THEN period_label END) AS c23_label,
    MAX(CASE WHEN period_seq = 24 THEN period_label END) AS c24_label,
    MAX((SELECT current_year_label||' vs current month published Standard' FROM year_labels)) AS current_year_label,
    MAX((SELECT current_year_label||' Vol Forecast' FROM year_labels)) AS Vol_current_year_label,
    MAX((SELECT current_year_label||' Costing AVG' FROM year_labels)) AS Cost_current_year_label,
    MAX((SELECT current_year_label||' new Costing AVG' FROM year_labels)) AS New_Cost_current_year_label,
    MAX((SELECT current_year_label||' Costing Delta' FROM year_labels)) AS Cost_Delta_current_year_label,
    MAX((SELECT current_year_label||' Delta' FROM year_labels)) AS Delta_current_year_label,
    MAX((SELECT next_year_label||' vs current month published Standard'    FROM year_labels)) AS next_year_label,
    MAX((SELECT next_year_label||' Forecast Delta'    FROM year_labels)) AS Forcast_Delta_next_year_label,
    MAX((SELECT next_year_label||' new Costing AVG'    FROM year_labels)) AS new_Costing_next_year_label,
    MAX((SELECT next_year_label||' Costing Delta'    FROM year_labels)) AS Costing_Delta_next_year_label,
    MAX((SELECT third_year_label||' new Costing AVG'   FROM year_labels)) AS new_Costing_AVG_third_year_label,
    MAX((SELECT third_year_label||' Costing Delta'   FROM year_labels)) AS Costing_Delta_third_year_label,
    MAX((SELECT third_year_label||' Forecast Delta'   FROM year_labels)) AS Forecast_Delta_third_year_label,
    MAX((SELECT third_year_label||' vs current month published Standard'   FROM year_labels)) AS third_year_label
FROM periods_labeled