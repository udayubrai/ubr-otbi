-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 322.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
bpa.QUANTITY_COMMITTED - ( SUM(Pll.quantity) OVER( PARTITION BY bpa.BPA_NUMBER ORDER BY bpa.BPA_NUMBER, ph.creation_date ROWS BETWEEN UNBOUNDED PRECEDING
AND
CURRENT ROW ) ) BPA_AVAILABILITY