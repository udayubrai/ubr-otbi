-- ============================================================
-- REPORT  : Bank Statements Customers (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1015.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : bank-statements, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?for-each@section:G_STATEMENT[STATEMENT_TYPE!='ONACC_UNAPP']?>
<?for-each:G_STATEMENT[STATEMENT_TYPE!='SUMMARY' and STATEMENT_TYPE!='ONACC_UNAPP']?><?sort:CUSTOMER_ID;'ascending';data-type='text'?><?sort:CURRENCY_CODE;'ascending';data-type='text'?><?sort:ORDER_SEQ;'ascending';data-type='text'?><?sort:BILL_TO_LOCATION;'ascending';data-type='text'?>

<?for-each@section:G_STATEMENT[STATEMENT_TYPE!='SUMMARY']?><?sort:CUSTOMER_ID;'ascending';data-type='text'?><?sort:CURRENCY_CODE;'ascending';data-type='text'?><?sort:ORDER_SEQ;'ascending';data-type='text'?><?sort:BILL_TO_LOCATION;'ascending';data-type='text'?>


<?for-each@section:G_STATEMENT[STATEMENT_TYPE!='SUMMARY']?><?sort:CUSTOMER_ID;'ascending';data-type='text'?><?sort:CURRENCY_CODE;'ascending';data-type='text'?><?sort:ORDER_SEQ;'ascending';data-type='text'?><?sort:BILL_TO_LOCATION;'ascending';data-type='text'?>



<?for-each@section:G_STATEMENT[STATEMENT_TYPE!='SUMMARY' and STATEMENT_TYPE!='ONACC_UNAPP']?><?sort:CUSTOMER_ID;'ascending';data-type='text'?><?sort:CURRENCY_CODE;'ascending';data-type='text'?><?sort:ORDER_SEQ;'ascending';data-type='text'?><?sort:BILL_TO_LOCATION;'ascending';data-type='text'?>

<?for-each:G_STATEMENT[STATEMENT_TYPE='ONACC_UNAPP']?>




<?for-each@section:G_STATEMENT?><?sort:CUSTOMER_ID;'ascending';data-type='text'?><?sort:CURRENCY_CODE;'ascending';data-type='text'?><?sort:ORDER_SEQ;'ascending';data-type='text'?><?sort:BILL_TO_LOCATION;'ascending';data-type='text'?><?if:STATEMENT_TYPE!='SUMMARY' and STATEMENT_TYPE!='ONACC_UNAPP'?>