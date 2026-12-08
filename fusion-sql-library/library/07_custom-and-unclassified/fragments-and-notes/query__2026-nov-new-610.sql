-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 610.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER' then TOS_ADDR1  else BILL_ADDR1 ?> <?end if?>
<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER' then TOS_COUNTRY  else TO_COUNTRY ?> <?end if?>
<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER' then TOS_ADDR1  else BILL_ADDR1 ?> <?end if?>
<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER' then TOS_ADDR1  else TO_ADDR1?> <?end if?>

<TOS_ADDR1>8900 Keystone Crossing, Suite 700</TOS_ADDR1>
<TOS_ADDR2/>
<TOS_ADDR3/>
<TOS_ADDR4/>
<TOS_COUNTRY>US</TOS_COUNTRY>
<TOS_POSTAL_CODE>46240</TOS_POSTAL_CODE>
<TOS_STATE>IN</TOS_STATE>
<TOS_CITY>Indianapolis</TOS_CITY>

<?C_TO_ADDRESS_1?>
<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER' then TO_ADDR1 else C_TO_ADDRESS_1 ?><?end if?>
<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER' then TO_CITY  else C_TO_CITY ?> <?end if?>
<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER'then TO_REGION  else C_TO_REGION ?> <?end if?>
<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER' then TO_POSTAL_CODE  else C_TO_POSTAL_CODE ?> <?end if?>
<?xdofx: if SOURCE_LINE_TYPE= 'TRANSFER_ORDER'then TO_COUNTRY  else C_TO_COUNTRY ?> <?end if?>