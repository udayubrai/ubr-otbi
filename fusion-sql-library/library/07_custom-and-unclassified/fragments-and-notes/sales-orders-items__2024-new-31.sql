-- ============================================================
-- REPORT  : Sales Orders Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 31.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?for-each-group:G_4;./ORDER_NUMBER;./ITEM_NUMBER?>
<?sort:current-group()/ORDER_NUMBER;'ascending';data-type='text'?>
<?sort:current-group()/ITEM_NUMBER;'ascending';data-type='text'?>