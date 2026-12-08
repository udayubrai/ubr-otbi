-- ============================================================
-- REPORT  : Tax Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 320.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : tax, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?format-currency:DOO_ITEM_COST;//WSHRDINV/G_DELIVERY_ID3/CURRENCY_CODE;'true'?> 
<?format-currency:DOO_EXTENDED_COST;//WSHRDINV/G_DELIVERY_ID3/CURRENCY_CODE;'true'?> 

<?for-each@section:G_MO_NUMBER?>

<?xdofx: nvl(ABC,'DEF')?>
<?xdofx: NVL(BILL_ADDR1, TO_ADDR1)?>
<?xdofx: NVL(BILL_CITY, TO_CITY)?>
<?xdofx: NVL(BILL_COUNTRY, TO_COUNTRY)?>



<?if: SOURCE_LINE_TYPE= 'TRANSFER_ORDER'?>TO#<?end if?>
<?if: SOURCE_LINE_TYPE= 'SALES_ORDER'?>SO#<?end if?>
<?if:BUSINESS_UNIT ='CA Parking Solutions'?>
Phone: 800.434.1502 
Fax: 604.687.4329 
GST #: 86910 7094 RT0001 
Tax ID #: 98-0603996
<?end if?>
<?if:BUSINESS_UNIT ='US Parking Solutions'?>
Phone: 1.800.434.1502 
Fax: 317.524.7422 
GST #:
Tax ID #: 75-2533462
<?end if?>


<?if: SOURCE_LINE_TYPE= 'TRANSFER_ORDER'?><?LE_ADDR1?><?end if?>
<?if: SOURCE_LINE_TYPE= 'SALES_ORDER'?><?BILL_ADDR1?><?end if?>


<?xdofx: nvl(C_BILL_ADDRESS_1, C_TO_ADDRESS_1)?>
<?xdofx: nvl(C_BILL_ADDRESS_2, C_TO_ADDRESS_2) ?>

<?xdofx: NVL(BILL_ADDR1, LE_ADDR1)?>



<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER'then C_FROM_ADDRESS_1  else C_TO_ADDRESS_1 ?> <?end if?>



<?if: SOURCE_LINE_TYPE= 'SALES_ORDER'?><?BILL_CITY?><?end if?>


<?xdofx: NVL(BILL_CITY, LE_CITY)?>
<?xdofx: NVL(BILL_COUNTRY, LE_COUNTRY)?>


<?xdofx: nvl(C_BILL_CITY,C_TO_CITY)?>
<?xdofx: nvl(C_BILL_REGION, C_TO_REGION)?>
<?xdofx: nvl(C_BILL_POSTAL_CODE, C_TO_POSTAL_CODE)?>
<?xdofx: nvl(C_BILL_COUNTRY, C_TO_COUNTRY)?>
<?C_TO_ADDRESS_1?>

C_FROM_ADDRESS_1
C_FROM_CITY
C_FROM_REGION
C_FROM_POSTAL_CODE
C_FROM_COUNTRY

<?if: SOURCE_LINE_TYPE= 'TRANSFER_ORDER'?>TO#<?end if?>
<?if: SOURCE_LINE_TYPE= 'SALES_ORDER'?>SO#<?end if?>



