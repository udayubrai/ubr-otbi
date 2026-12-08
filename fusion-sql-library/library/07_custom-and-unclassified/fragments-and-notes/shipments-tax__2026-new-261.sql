-- ============================================================
-- REPORT  : Shipments Tax (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 261.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?US_TAX_ID_?>


<?if:BUSINESS_UNIT ='CA Parking Solutions'?>
Phone: 800.434.1502 
Fax: 604.687.4329 
GST #: 86910 7094 RT0001 
US Tax ID #: 98-0603996
<?end if?>

Report Date:<?format-date:xdoxslt:sysdate_as_xsdformat(); 'MM/dd/YYYY'?>

<?format-currency:SUMDOOEXTENDEDCOST;//WSHRDINV/G_DELIVERY_ID3/CURRENCY_CODE;'true'?> 
<?format-currency:DOO_ITEM_COST;//WSHRDINV/G_DELIVERY_ID3/CURRENCY_CODE;'true'?> 

<?if:BUSINESS_UNIT ='CA Parking Solutions'?>Remitter Address<?end if?><?if:BUSINESS_UNIT ='US Parking Solutions'?>Remitter Address (Address listed is for USPS Mail Only)<?end if?>