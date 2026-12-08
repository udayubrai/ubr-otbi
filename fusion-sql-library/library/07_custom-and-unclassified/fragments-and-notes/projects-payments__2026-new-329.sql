-- ============================================================
-- REPORT  : Projects Payments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 329.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : projects, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?import:xdoxsl:///Custom/Financials/Payments/Templates/BMO_CA_CHECK_TEMP.xsb?loc=en-US?>

<?call-template:CheckSub?> 

<?template:CheckSub?>

<?import:xdoxsl:///Custom/Financials/Payments/Templates/BMO_CA_REMIT_TEMP.xsb?loc=en-US?>

<?call-template:RemitOverflowSub?>



<?import:xdoxsl:///Custom/Financials/Receivables/AR Invoice Templates/AR Invoice GSI.xsb?loc=en-US?>
<?call-template:ARInvoiceGSI?> 

<?import:file:C:///Users/UdayBhaskarRaoDunna/OneDrive - Automus Consulting/Automus/Projects/Verra/2. Development/Layout/CustomInvoiceTemplate GSI.rtf?>
C:\Users\UdayBhaskarRaoDunna\OneDrive - Automus Consulting\Automus\Projects\Verra\2. Development\Layout Updated

22000-AU Government Solutions
36002-US Parking Solutions

<?import:file:C:///Users/UdayBhaskarRaoDunna/OneDrive - Automus Consulting/Automus/Projects/Verra/2. Development/Layout Updated/CustomInvoiceTemplate T2.rtf?>
<?call-template:GSI_TEMPLATE?>



<?call-template:ARInvoiceT2?>
<?call-template:Headers?>

<?for-each@section:OutboundPaymentInstruction?>


