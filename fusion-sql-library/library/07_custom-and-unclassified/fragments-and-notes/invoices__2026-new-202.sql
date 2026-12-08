-- ============================================================
-- REPORT  : Invoices (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 202.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?format-currency:UNIT_PRICE;xdoxslt:get_variable($_XDOCTX, 'CurCode')?>
<?format-currency:EXTENDED_AMOUNT;xdoxslt:get_variable($_XDOCTX, 'CurCode');'true'?>
<?xdoxslt:set_variable($_XDOCTX,'CurCode', INVOICE_CURRENCY_CODE)?>
<?EXTENDED_AMOUNT?>
<?UNIT_PRICE?>