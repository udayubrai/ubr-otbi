-- ============================================================
-- REPORT  : Projects Invoices (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 109.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : projects, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Preview Invoice Report.
Preview Expense Report



<?sort:current-group()/UNIT_PRICE;'descending';data-type='number'?><?sort:current-group()/PERSON;'ascending';data-type='text'?>
<?sort:current-group()//ROLE_ORDER;'ascending';data-type='number'?><?sort:current-group()//INVOICE_LINE_DESC;'ascending';data-type='text'?>



<?sort:current-group()//BILL_RATE;'descending';data-type='number'?>

<?sort:current-group()//ROLE_ORDER;'ascending';data-type='text'?><?sort:current-group()/CONSULTANT;'ascending';data-type='text'?>


<?sort:current-group()/SERVICE_PERIOD;'ascending';data-type='number'?>
<?sort:current-group()//BILL_RATE;'descending';data-type='number'?><?sort:current-group()/CONSULTANT;'ascending';data-type='text'?>


<?sort:sum(current-group()//LINE_QTY);'descending';data-type='number'?>

<?sort:current-group()//UNIT_PRICE;'descending';data-type='number'?><?sort:sum(current-group()//INV_BILLED_QUANTITY);'ascending';data-type='number'?>

<?sort:sum(BILL_RATE) div count(TRANSACTION_PROJECT_ID_1)?>

<?sort:sum(current-group()//BILL_RATE) div count(current-group()//TRANSACTION_PROJECT_ID_1));'descending';data-type='number'?><?sort:sum(current-group()//INV_BILLED_QUANTITY);'descending';data-type='number'?>
381350


<?for-each-group:INVLINE;./LINE_SERVICE_PERIOD?><?sort:current-group()/UNIT_PRICE;'descending';data-type='number'?><?sort:current-group()/CONSULTANT;'ascending';data-type='text'?>