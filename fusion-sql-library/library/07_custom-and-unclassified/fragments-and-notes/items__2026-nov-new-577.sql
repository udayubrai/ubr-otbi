-- ============================================================
-- REPORT  : Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 577.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xdoxslt:sum(.//G_LINE[not(XX_ITEM_NUMBER='TARIFF' or XX_ITEM_NUMBER='FREIGHT')]/EXTENDED_AMOUNT)?>


<?if:count(.//G_LINE[not(XX_ITEM_NUMBER='TARIFF' or XX_ITEM_NUMBER='FREIGHT')])>0?><?xdoxslt:sum(.//G_LINE[not(XX_ITEM_NUMBER='TARIFF' or XX_ITEM_NUMBER='FREIGHT')]/EXTENDED_AMOUNT)?><?end if?>0



<?sum(
   .//G_LINE[
      normalize-space(XX_ITEM_NUMBER)!='TARIFF'
      and normalize-space(XX_ITEM_NUMBER)!='FREIGHT'
   ]/number(EXTENDED_AMOUNT)
)?>