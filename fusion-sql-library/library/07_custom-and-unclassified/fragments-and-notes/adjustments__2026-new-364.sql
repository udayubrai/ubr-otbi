-- ============================================================
-- REPORT  : Adjustments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 364.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?for-each:GLINE[INTERFACE_LINE_ATTRIBUTE5 = INTERFACE_LINE_ATTRIBUTE6]?>
				 
				 <?for-each:G_LINE[not(contains(LINE_DESCRIPTION,'Adjustment')) 
                 and not(contains(LINE_DESCRIPTION,'Discount'))]?>