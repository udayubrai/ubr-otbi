-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :P_TABLE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 923.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         table_name
       , column_name
       , data_type
FROM     all_tab_columns
         /* WHERE  table_name IN (
         'HRQ_QSTNR_RESPONSES',
         'HRQ_QSTN_RESPONSE_DETAILS',
         'HRQ_QUESTIONNAIRES_TL',
         'HRQ_QUESTIONS_TL',
         'HRQ_QSTN_ANSWERS_TL',
         'HRQ_QSTNR_QSTN_DIMS',
         'IRC_SUBMISSIONS'
         ) */
WHERE    1=1
AND      (
           :P_Table IS NULL
           OR (
             UPPER( table_name) LIKE UPPER('%'
             ||:P_Table
             ||'%') ) )
ORDER BY table_name
       , column_id