-- ============================================================
-- REPORT  : Aging (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :P_STARTING_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/24_Month_FCPPV_Dynamic_Header_SQL.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : aging
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================
24 Month FCPPV for Procurement - Dynamic Column Header Query
Purpose : Generates 24 sequential fiscal period headers (Cn -> MON-YYYY)
starting from the Bind Parameter :P_STARTING_FISCAL_MONTH
Usage   : Add this as a SEPARATE data set (e.g. "G_HEADER") in the
BI Publisher Data Model. The RTF/Excel template loops over
this recordset to print the 24 dynamic column headers, and
uses PERIOD_SEQ (1-24) to align each header to the correct
data column (C1..C24) coming from the main G_DATA query.
Bind    : :P_STARTING_FISCAL_MONTH  -> Date, e.g. TO_DATE('01-JAN-2026')
(Represents the "Starting Fiscal Month" prompt in the spec -
Table 9, Sl.No 2 - Mandatory, Default = Current Fiscal Month)
===================================================================== */
WITH params AS
     (
       /* Normalize the bind parameter to the 1st day of the starting fiscal month */
       SELECT
              TRUNC(:P_STARTING_FISCAL_MONTH, 'MM') AS start_period_date
       FROM   dual )
   , periods AS
     (
       /* Build 24 sequential months starting from the parameter */
       SELECT
              LEVEL AS period_seq
            , -- 1..24, used to map to C1..C24
              ADD_MONTHS(p.start_period_date, LEVEL - 1) AS period_date
            , -- actual month/year for this column
              TO_CHAR(ADD_MONTHS(p.start_period_date, LEVEL - 1), 'MON-YYYY') AS period_label
            , -- e.g. JAN-2026
              TO_CHAR(ADD_MONTHS(p.start_period_date, LEVEL - 1), 'MON')  AS period_mon
            , TO_CHAR(ADD_MONTHS(p.start_period_date, LEVEL - 1), 'YYYY') AS period_year
       FROM   params p CONNECT BY LEVEL <= 24 )
   , fiscal_tagging AS
     (
       /* Tag each of the 24 periods with its relative Fiscal Year bucket:
       FY1 = current fiscal year (from start month through its FY end)
       FY2 = next fiscal year (full 12 months)
       FY3 = remaining months needed to complete 24 (3rd fiscal year, if any)
       NOTE: Replace the "12 - fy1 month count" logic below with your
       actual Oracle Fusion fiscal calendar lookup (GL_PERIODS /
       FUN_FISCAL_YEAR / your custom fiscal calendar table) if your
       fiscal year does not equal the calendar year. */
       SELECT
                  per.period_seq
                , per.period_date
                , per.period_label
                , per.period_mon
                , per.period_year
                ,
                  /* Fiscal year bucket number: 1, 2, or 3 - derived purely from
                  sequence position given a rolling 12-month fiscal year.
                  If FY1 has fewer than 12 remaining months (mid-year start),
                  FY1 covers (13 - start_month_number) months, FY2 the next 12,
                  and FY3 the remaining months to reach 24 total. */
                  CASE
                  WHEN
                    per.period_seq <= (13 - TO_NUMBER(TO_CHAR(pr.start_period_date,'MM')))
                  THEN
                    1
                  WHEN
                    per.period_seq <= (13 - TO_NUMBER(TO_CHAR(pr.start_period_date,'MM'))) + 12
                  THEN
                    2
                  ELSE
                    3
                  END     AS fiscal_year_bucket
       FROM       periods per
       CROSS JOIN params pr )
SELECT
         ft.period_seq
       , -- 1 to 24 -> aligns to C1..C24 in template
         ft.period_date
       , -- actual date for sorting / calculations
         ft.period_label
       , -- "JAN-2026" style label to print as header
         ft.period_mon
       , ft.period_year
       , ft.fiscal_year_bucket
       , -- 1, 2, or 3 (drives FY'xx grouping in template)
         'FY'
         ||TO_CHAR(ft.period_date, 'RR') AS fiscal_year_tag
       , -- e.g. FY26 (dynamic FY column label)
         'C'
         ||ft.period_seq AS column_tag -- C1..C24 - the placeholder column name
FROM     fiscal_tagging  ft
ORDER BY ft.period_seq;
/* =====================================================================
OPTIONAL: Single-row PIVOT-STYLE version
If your template needs the 24 headers as ONE ROW with 24 columns
(C1_LABEL ... C24_LABEL) instead of 24 rows, use this variant instead.
===================================================================== */
/* =====================================================================
24 Month FCPPV for Procurement - Dynamic Column Header Query
Purpose : Generates 24 sequential fiscal period headers (Cn -> MON-YYYY)
starting from the Bind Parameter :P_STARTING_FISCAL_MONTH
Usage   : Add this as a SEPARATE data set (e.g. "G_HEADER") in the
BI Publisher Data Model. The RTF/Excel template loops over
this recordset to print the 24 dynamic column headers, and
uses PERIOD_SEQ (1-24) to align each header to the correct
data column (C1..C24) coming from the main G_DATA query.
Bind    : :P_STARTING_FISCAL_MONTH  -> Date, e.g. TO_DATE('01-JAN-2026')
(Represents the "Starting Fiscal Month" prompt in the spec -
Table 9, Sl.No 2 - Mandatory, Default = Current Fiscal Month)
===================================================================== */
WITH params AS
     (
       /* Normalize the bind parameter to the 1st day of the starting fiscal month */
       SELECT
              TRUNC(:P_STARTING_FISCAL_MONTH, 'MM') AS start_period_date
       FROM   dual )
   , periods AS
     (
       /* Build 24 sequential months starting from the parameter */
       SELECT
              LEVEL AS period_seq
            , -- 1..24, used to map to C1..C24
              ADD_MONTHS(p.start_period_date, LEVEL - 1) AS period_date
            , -- actual month/year for this column
              TO_CHAR(ADD_MONTHS(p.start_period_date, LEVEL - 1), 'MON-YYYY') AS period_label
            , -- e.g. JAN-2026
              TO_CHAR(ADD_MONTHS(p.start_period_date, LEVEL - 1), 'MON')  AS period_mon
            , TO_CHAR(ADD_MONTHS(p.start_period_date, LEVEL - 1), 'YYYY') AS period_year
       FROM   params p CONNECT BY LEVEL <= 24 )
   , fiscal_tagging AS
     (
       /* Tag each of the 24 periods with its relative Fiscal Year bucket:
       FY1 = current fiscal year (from start month through its FY end)
       FY2 = next fiscal year (full 12 months)
       FY3 = remaining months needed to complete 24 (3rd fiscal year, if any)
       NOTE: Replace the "12 - fy1 month count" logic below with your
       actual Oracle Fusion fiscal calendar lookup (GL_PERIODS /
       FUN_FISCAL_YEAR / your custom fiscal calendar table) if your
       fiscal year does not equal the calendar year. */
       SELECT
                  per.period_seq
                , per.period_date
                , per.period_label
                , per.period_mon
                , per.period_year
                ,
                  /* Fiscal year bucket number: 1, 2, or 3 - derived purely from
                  sequence position given a rolling 12-month fiscal year.
                  If FY1 has fewer than 12 remaining months (mid-year start),
                  FY1 covers (13 - start_month_number) months, FY2 the next 12,
                  and FY3 the remaining months to reach 24 total. */
                  CASE
                  WHEN
                    per.period_seq <= (13 - TO_NUMBER(TO_CHAR(pr.start_period_date,'MM')))
                  THEN
                    1
                  WHEN
                    per.period_seq <= (13 - TO_NUMBER(TO_CHAR(pr.start_period_date,'MM'))) + 12
                  THEN
                    2
                  ELSE
                    3
                  END     AS fiscal_year_bucket
       FROM       periods per
       CROSS JOIN params pr )
SELECT
         ft.period_seq
       , -- 1 to 24 -> aligns to C1..C24 in template
         ft.period_date
       , -- actual date for sorting / calculations
         ft.period_label
       , -- "JAN-2026" style label to print as header
         ft.period_mon
       , ft.period_year
       , ft.fiscal_year_bucket
       , -- 1, 2, or 3 (drives FY'xx grouping in template)
         'FY'
         ||TO_CHAR(ft.period_date, 'RR') AS fiscal_year_tag
       , -- e.g. FY26 (dynamic FY column label)
         'C'
         ||ft.period_seq AS column_tag -- C1..C24 - the placeholder column name
FROM     fiscal_tagging  ft
ORDER BY ft.period_seq;
/* =====================================================================
OPTIONAL: Single-row PIVOT-STYLE version
If your template needs the 24 headers as ONE ROW with 24 columns
(C1_LABEL ... C24_LABEL) instead of 24 rows, use this variant instead.
===================================================================== */
WITH params AS
     (
           SELECT TO_DATE('01-' || :P_STARTING_FISCAL_MONTH, 'DD-Mon-RR') AS start_period_date FROM dual )
    , periods AS
     (
            SELECT
                   LEVEL                                                           AS period_seq
                 , TO_CHAR(ADD_MONTHS(p.start_period_date, LEVEL - 1), 'Mon-RR') AS period_label
				 -- , TO_CHAR(ADD_MONTHS(:p_start_fiscal_month, LEVEL - 1), 'Mon-RR') period_label
            FROM   params p  CONNECT BY LEVEL <= 24 )
SELECT
       MAX(
         CASE
         WHEN
           period_seq = 1
         THEN
           period_label
         END) AS c1_label
     , MAX(
         CASE
         WHEN
           period_seq = 2
         THEN
           period_label
         END) AS c2_label
     , MAX(
         CASE
         WHEN
           period_seq = 3
         THEN
           period_label
         END) AS c3_label
     , MAX(
         CASE
         WHEN
           period_seq = 4
         THEN
           period_label
         END) AS c4_label
     , MAX(
         CASE
         WHEN
           period_seq = 5
         THEN
           period_label
         END) AS c5_label
     , MAX(
         CASE
         WHEN
           period_seq = 6
         THEN
           period_label
         END) AS c6_label
     , MAX(
         CASE
         WHEN
           period_seq = 7
         THEN
           period_label
         END) AS c7_label
     , MAX(
         CASE
         WHEN
           period_seq = 8
         THEN
           period_label
         END) AS c8_label
     , MAX(
         CASE
         WHEN
           period_seq = 9
         THEN
           period_label
         END) AS c9_label
     , MAX(
         CASE
         WHEN
           period_seq = 10
         THEN
           period_label
         END) AS c10_label
     , MAX(
         CASE
         WHEN
           period_seq = 11
         THEN
           period_label
         END) AS c11_label
     , MAX(
         CASE
         WHEN
           period_seq = 12
         THEN
           period_label
         END) AS c12_label
     , MAX(
         CASE
         WHEN
           period_seq = 13
         THEN
           period_label
         END) AS c13_label
     , MAX(
         CASE
         WHEN
           period_seq = 14
         THEN
           period_label
         END) AS c14_label
     , MAX(
         CASE
         WHEN
           period_seq = 15
         THEN
           period_label
         END) AS c15_label
     , MAX(
         CASE
         WHEN
           period_seq = 16
         THEN
           period_label
         END) AS c16_label
     , MAX(
         CASE
         WHEN
           period_seq = 17
         THEN
           period_label
         END) AS c17_label
     , MAX(
         CASE
         WHEN
           period_seq = 18
         THEN
           period_label
         END) AS c18_label
     , MAX(
         CASE
         WHEN
           period_seq = 19
         THEN
           period_label
         END) AS c19_label
     , MAX(
         CASE
         WHEN
           period_seq = 20
         THEN
           period_label
         END) AS c20_label
     , MAX(
         CASE
         WHEN
           period_seq = 21
         THEN
           period_label
         END) AS c21_label
     , MAX(
         CASE
         WHEN
           period_seq = 22
         THEN
           period_label
         END) AS c22_label
     , MAX(
         CASE
         WHEN
           period_seq = 23
         THEN
           period_label
         END) AS c23_label
     , MAX(
         CASE
         WHEN
           period_seq = 24
         THEN
           period_label
         END) AS c24_label
FROM periods