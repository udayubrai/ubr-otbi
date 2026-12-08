-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 341.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?F_SHIP_TO_CUST_NAME?>

<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER'then TO_LE  else F_SHIP_TO_CUST_NAME ?> <?end if?>
<?F_SHIP_TO_CUST_NAME?>

<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER' then REGISTERED_NAME else C_CUST_NAME ?><?end if?>
<?xdofx: nvl(C_CUST_NAME, CF_SOLD_TO_CUST_NAME)?>

<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER'then TO_LE  else F_SHIP_TO_CUST_NAME ?> <?end if?>