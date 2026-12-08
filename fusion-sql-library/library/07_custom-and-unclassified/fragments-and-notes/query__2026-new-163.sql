-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 163.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
INSERT INTO xxoic_interfaces(INTERFACE_ID,INTERFACE_NAME,INTERFACE_CODE,DESCRIPTION,SOURCE_SYSTEM,TARGET_JOB,ENABLED_FLAG)
VALUES(411,'GSI Work Order Print Shipping Label','GSI_WORK_ORDER_PRINT_SHIPP_LABEL','GSI Work Order Print Shipping Label','Oracle Cloud ERP','Oracle Cloud ERP','Y')