-- ============================================================
-- REPORT  : Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 412.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xdoxslt:sum(.//G_LINE[ITEM_NUMBER='TARIFF']/EXTENDED_AMOUNT)?>
<?xdoxslt:sum(.//G_LINE[ITEM_NUMBER='TARIFF']/EXTENDED_AMOUNT[.!=''])?>
<?xdofx:nvl(xdoxslt:sum(.//G_LINE[ITEM_NUMBER='TARIFF']/EXTENDED_AMOUNT),0)?