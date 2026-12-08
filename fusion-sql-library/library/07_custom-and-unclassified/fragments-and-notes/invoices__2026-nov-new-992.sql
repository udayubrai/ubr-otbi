-- ============================================================
-- REPORT  : Invoices (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 992.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?if:xdoxslt:get_variable($_XDOCTX,'prevInv') != INVOICENUMBER?>

<?for-each:G_LINE_CLUSTER?>

<?for-each:G_LINE_CLUSTER?>
  <?if:xdoxslt:get_variable($_XDOCTX,'prevInv') != INVOICE_NUMBER?>
    <?xdoxslt:set_variable($_XDOCTX,'prevInv',INVOICE_NUMBER)?>
    <?xdoxslt:set_variable($_XDOCTX,'runningTotal',0)?>
  <?end if?>
   <?xdoxslt:set_variable($_XDOCTX,'runningTotal',
    xdoxslt:get_variable($_XDOCTX,'runningTotal') + number(TRXAMOUNT))?>
<?end for-each?>




<?xdoxslt:set_variable($_XDOCTX,'runningTotal',xdoxslt:get_variable($_XDOCTX,'runningTotal') + TRX_AMOUNT)?>
<?xdoxslt:set_variable($_XDOCTX,'runningTotal',xdoxslt:get_variable($_XDOCTX,'runningTotal') + TRX_AMOUNT)?>

<?xdoxslt:set_variable($_XDOCTX,'prevInv','')?>

<?for-each:G_LINE_CLUSTER?>
  <?if:xdoxslt:get_variable($_XDOCTX,'prevInv') != INVOICE_NUMBER?>
    <?xdoxslt:set_variable($_XDOCTX,'prevInv',INVOICE_NUMBER)?>
    <?xdoxslt:set_variable($_XDOCTX,'runningTotal',0)?>
  <?end if?>

  <?xdoxslt:set_variable($_XDOCTX,'runningTotal',
    xdoxslt:get_variable($_XDOCTX,'runningTotal') + number(TRX_AMOUNT)
  )?>
<?end for-each?>