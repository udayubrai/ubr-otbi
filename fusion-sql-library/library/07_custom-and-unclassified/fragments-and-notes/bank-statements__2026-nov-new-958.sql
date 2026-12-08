-- ============================================================
-- REPORT  : Bank Statements (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 958.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?if:(ancestor-or-self::*/STATEMENT_TYPE != 'STMTS_ONACC_UNAPP'  ) and (ancestor-or-self::*/STATEMENT_TYPE != 'ONACC_UNAPP'  )?><?format-currency:AMOUNT_DUE;ancestor-or-self::*/CURRENCY_CODE?><?end if?><?if:(ancestor-or-self::*/GENERAL_SEQUENCE = ancestor-or-self::*/C_GEN_SEQUENCE) and (ancestor-or-self::*/STATEMENT_TYPE != 'STMTS_ONACC_UNAPP'  ) and (ancestor-or-self::*/STATEMENT_TYPE != 'ONACC_UNAPP'  )?><?value-of:CD_AMOUNT_DUE?><?end if?><?if:(ancestor-or-self::*/STATEMENT_TYPE = 'STMTS_ONACC_UNAPP' ) ?><?format-currency:CD_TRX_AMOUNT;ancestor-or-self::*/CURRENCY_CODE?><?end if?><?if:(ancestor-or-self::*/STATEMENT_TYPE = 'ONACC_UNAPP' ) ?><?format-currency:CD_TRX_AMOUNT;ancestor-or-self::*/CURRENCY_CODE?><?end if?>


<?if:(ancestor-or-self::*/STATEMENT_TYPE != 'STMTS_ONACC_UNAPP'  ) and (ancestor-or-self::*/STATEMENT_TYPE != 'ONACC_UNAPP'  )?><?format-currency:TRX_AMOUNT;ancestor-or-self::*/CURRENCY_CODE?><?end if?><?if:(ancestor-or-self::*/GENERAL_SEQUENCE = ancestor-or-self::*/C_GEN_SEQUENCE) and (ancestor-or-self::*/STATEMENT_TYPE != 'STMTS_ONACC_UNAPP'  ) and (ancestor-or-self::*/STATEMENT_TYPE != 'ONACC_UNAPP'  )?><?value-of:CD_AMOUNT_DUE?><?end if?><?if:(ancestor-or-self::*/STATEMENT_TYPE = 'STMTS_ONACC_UNAPP' ) ?><?format-currency:CD_TRX_AMOUNT;ancestor-or-self::*/CURRENCY_CODE?><?end if?><?if:(ancestor-or-self::*/STATEMENT_TYPE = 'ONACC_UNAPP' ) ?><?format-currency:CD_TRX_AMOUNT;ancestor-or-self::*/CURRENCY_CODE?><?end if?>