-- ============================================================
-- REPORT  : Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 170.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT argument_name, data_type, position
FROM all_arguments
WHERE package_name = 'WSH_PACKING_LIST_RPT' and ARGUMENT_NAME like '%CF%'


SELECT
    column_name
FROM
    all_tab_columns
WHERE
    owner = 'WSH'
    AND table_name = 'WSH_PACKING_LIST_RPT'