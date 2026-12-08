-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 195.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?sort:sum(current-group()//EXTENDED_PRICE)?>

<?sum(EXTENDED_PRICE)?>

<?xdoxslt:set_variable($_XDOCTX,'CurCode', CURRENCY)?>


<?UNIT_PRICE?>

<?format-currency:UNIT_PRICE;xdoxslt:get_variable($_XDOCTX, 'CurCode')?>
<?format-currency:sum(current-group()//EXTENDED_PRICE);xdoxslt:get_variable($_XDOCTX, 'CurCode')?>


<?sum(current-group()//EXTENDED_PRICE)?>