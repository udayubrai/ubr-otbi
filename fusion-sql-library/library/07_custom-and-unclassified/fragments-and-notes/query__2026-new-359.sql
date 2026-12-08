-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 359.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?format-currency:EXTENDED_AMOUNT;xdoxslt:get_variable($_XDOCTX, 'CurCode')?>
<?format-currency:DIST_PRICE;xdoxslt:get_variable($_XDOCTX,'CurCode');'true'?>
<?format-currency:sum(current-group()//EXTENDED_PRICE);xdoxslt:get_variable($_XDOCTX, 'CurCode');'true'?>
<?format-currency:DIST_PRICE;CURRENCY;'true'?>
<?xdoxslt:set_variable($_XDOCTX, 'CurCode', CURRENCY)?>