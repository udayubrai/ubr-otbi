-- ============================================================
-- REPORT  : Customers (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 335.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?if:HdrDestinationTypeCode='DROP SHIP'?><?HdrShiptoCustomerName?><?end if?>
<?if:HdrDestinationTypeCode!='DROP SHIP'?><?SOLDTOLENAME1?><?end if?>