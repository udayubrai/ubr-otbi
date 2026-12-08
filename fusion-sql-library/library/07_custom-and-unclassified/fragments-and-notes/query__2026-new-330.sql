-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 330.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?if:BU_NAME='AU Government Solutions'?>
GSITemplate
<?end if?>
<?if:BU_NAME='US Parking Solutions'?>
T2 template
<?end if?>
<?format-currency:OUTSTANDING_BALANCE;xdoxslt:get_variable($_XDOCTX, 'CurCode')?>
AMOUNT_ADJUSTED
