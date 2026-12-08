-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 120.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?sort:current-group()/UNIT_PRICE;'descending';data-type='number'?><?sort:sum(current-group()//LINE_QTY);'ascending';data-type='number'?>
<?sort:current-group()//UNIT_PRICE;'descending';data-type='number'?><?sort:sum(current-group()//LINE_QTY);'descending';data-type='number'?>



<?sort:current-group()/UNIT_PRICE;'descending';data-type='number'?><?sort:sum(current-group()//LINE_QTY);'ascending';data-type='number'?>
<?sort:sum(current-group()//BILL_RATE);'descending';data-type='number'?>
<?sort:sum(current-group()//BILL_RATE);'descending';data-type='number'?>


<?sort:current-group()//BILL_RATE;'descending';data-type='number'?>

<?sort:sum(current-group()//INV_BILLED_QUANTITY);'descending';data-type='number'?>

