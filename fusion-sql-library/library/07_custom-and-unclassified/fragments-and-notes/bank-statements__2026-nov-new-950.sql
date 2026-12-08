-- ============================================================
-- REPORT  : Bank Statements (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 950.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
	/shared/Custom/Financials/Receivables/Receivables Balances/Generate Statement Report
	
	
	<?if:(ancestor-or-self::*/STATEMENT_TYPE != 'STMTS_ONACC_UNAPP'  ) and (ancestor-or-self::*/STATEMENT_TYPE != 'ONACC_UNAPP'  )?><?format-currency:AMOUNT_DUE;ancestor-or-self::*/CURRENCY_CODE?><?end if?><?if:(ancestor-or-self::*/GENERAL_SEQUENCE = ancestor-or-self::*/C_GEN_SEQUENCE) and (ancestor-or-self::*/STATEMENT_TYPE != 'STMTS_ONACC_UNAPP'  ) and (ancestor-or-self::*/STATEMENT_TYPE != 'ONACC_UNAPP'  )?><?value-of:CD_AMOUNT_DUE?><?end if?><?if:(ancestor-or-self::*/STATEMENT_TYPE = 'STMTS_ONACC_UNAPP' ) ?><?format-currency:CD_TRX_AMOUNT;ancestor-or-self::*/CURRENCY_CODE?><?end if?><?if:(ancestor-or-self::*/STATEMENT_TYPE = 'ONACC_UNAPP' ) ?><?format-currency:CD_TRX_AMOUNT;ancestor-or-self::*/CURRENCY_CODE?><?end if?>
	
	
	
<?variable@begin:runningTotal;runningTotal + AMOUNT?>

<?if:(ancestor-or-self::*/STATEMENT_TYPE != 'STMTS_ONACC_UNAPP'  ) and (ancestor-or-self::*/STATEMENT_TYPE != 'ONACC_UNAPP'  )?><?format-currency:AMOUNT_DUE;ancestor-or-self::*/CURRENCY_CODE?><?end if?><?if:(ancestor-or-self::*/GENERAL_SEQUENCE = ancestor-or-self::*/C_GEN_SEQUENCE) and (ancestor-or-self::*/STATEMENT_TYPE != 'STMTS_ONACC_UNAPP'  ) and (ancestor-or-self::*/STATEMENT_TYPE != 'ONACC_UNAPP'  )?><?value-of:CD_AMOUNT_DUE?><?end if?><?if:(ancestor-or-self::*/STATEMENT_TYPE = 'STMTS_ONACC_UNAPP' ) ?><?format-currency:CD_TRX_AMOUNT;ancestor-or-self::*/CURRENCY_CODE?><?end if?><?if:(ancestor-or-self::*/STATEMENT_TYPE = 'ONACC_UNAPP' ) ?><?format-currency:CD_TRX_AMOUNT;ancestor-or-self::*/CURRENCY_CODE?><?end if?>


<?variable@begin:runningTotal;runningTotal + xdoxslt:ifelse(ancestor-or-self::*/STATEMENT_TYPE = 'STMTS_ONACC_UNAPP' or ancestor-or-self::*/STATEMENT_TYPE = 'ONACC_UNAPP', CD_TRX_AMOUNT, AMOUNT_DUE)?><?format-currency:runningTotal;ancestor-or-self::*/CURRENCY_CODE?>

<?xdoxslt:set_variable($_XDOCTX,'runningTotal',
  xdoxslt:get_variable($_XDOCTX,'runningTotal') +AMOUNT_DUE)?>
<?xdoxslt:get_variable($_XDOCTX,'runningTotal')?>


<?xdoxslt:set_variable($_XDOCTX,'runningTotal',
  xdoxslt:get_variable($_XDOCTX,'runningTotal') +
  (<?if:(ancestor-or-self::*/STATEMENT_TYPE = 'STMTS_ONACC_UNAPP') or (ancestor-or-self::*/STATEMENT_TYPE = 'ONACC_UNAPP')?>CD_TRX_AMOUNT<?else?>AMOUNT_DUE<?end if?>)
)?>
<?xdoxslt:get_variable($_XDOCTX,'runningTotal',0)?>

<?xdoxslt:set_variable($_XDOCTX,'BAL',xdoxslt:get_variable($_XDOCTX,'BAL')+ AMOUNT_DUE)?>


<?xdoxslt:set_variable($_XDOCTX, 'BAL', xdoxslt:get_variable($_XDOCTX, 'BAL') +(CREDIT-DEBIT)?>  <?xdoxslt:get_variable($_XDOCTX, 'BAL')
<?xdoxslt:set_variable($_XDOCTX,'runningTotal',0)?>
<?xdoxslt:set_variable($_XDOCTX,'runningTotal',xdoxslt:get_variable($_XDOCTX,'runningTotal')+(format-currency:AMOUNT_DUE;ancestor-or-self::*/CURRENCY_CODE))?>
<?xdoxslt:get_variable($_XDOCTX,'runningTotal')?>

<?xdoxslt:set_variable($_XDOCTX,'runningTotal',0)?>
<?xdoxslt:set_variable($_XDOCTX,'runningTotal',xdoxslt:get_variable($_XDOCTX,'runningTotal')+100)?>
<?xdoxslt:get_variable($_XDOCTX,'runningTotal')?>