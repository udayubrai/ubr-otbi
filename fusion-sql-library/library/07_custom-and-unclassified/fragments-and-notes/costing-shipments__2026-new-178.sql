-- ============================================================
-- REPORT  : Costing Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 178.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : costing, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?format-currency:DOO_ITEM_COST;//WSHRDINV/G_DELIVERY_ID3/CURRENCY_CODE;'true'?> 

<?if:TO_ADDR2!=''?>
<?TO_ADDR2?>

<?TO_ADDR2?>  <!-- Object Name : F_cust_addr2 Object Type : field Format Trigger Name: f_cust_addr2formattrigger-->