-- ============================================================
-- REPORT  : Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 334.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?DeliverToLocAddressLine2?>-DD_ADDRESS_LINE_2

<?HdrShipToAddress1?>

DLL_TOWN_OR_CITY ShipToLocTownOrCity

USPS501-81-300000050126573
USPS501-18-300000048462405

<?ShiptoCustAddress1?>

ShiptoCustAddress1 1234 Main Street
ShiptoCustCity Brighton
ShiptoCustState  CO
ShiptoCustPostalCode 80601
ShiptoCustCountry  US


DeliverToLocAddressLine1 


<?if:HdrDestinationTypeCode='DROP SHIP'?><?ShiptoCustPostalCode?><?end if?>
<?if:HdrDestinationTypeCode!='DROP SHIP'?><?DeliverToLocPostalCode?><?end if?>

<?if:HdrDestinationTypeCode='DROP SHIP'?><?ShiptoCustState?><?end if?>
<?if:HdrDestinationTypeCode!='DROP SHIP'?><?DeliverToLocStateProvince?><?end if?>


<?ShiptoCustCountry?>

