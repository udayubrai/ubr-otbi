-- ============================================================
-- REPORT  : Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 506.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?for-each:G_LINE[XX_ITEM_NUMBER!='TARIFF' and XX_ITEM_NUMBER!='FREIGHT' and  XX_ITEM_NUMBER!='DISCOUNT' ]?>
sort by LINE_NUMBER

<?for-each:G_LINE[XX_ITEM_NUMBER!='TARIFF' and XX_ITEM_NUMBER!='FREIGHT' and XX_ITEM_NUMBER!='DISCOUNT']?>
<?sort:LINE_NUMBER;'ascending';data-type='number'?>