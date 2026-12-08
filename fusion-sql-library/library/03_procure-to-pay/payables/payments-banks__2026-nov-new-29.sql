-- ============================================================
-- REPORT  : Payments Banks (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_1099_TAPE_DATA_ALL, AP_CHECKS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_REPORTING_ENTITIES_ALL, AP_REPORTING_ENTITY_LINES_ALL, AP_SYSTEM_PARAMETERS, CE_BANK_ACCOUNTS, CE_BANK_ACCT_USES_ALL, CE_PAYMENT_INSTRUMENTS, CE_PMT_INSTR_BU_ASSIGNMENTS, GL_CODE_COMBINATIONS, POZ_SUPPLIERS_V
-- PARAMS  : :C_CHART_ACCTS_ID, :INCOME_TAX_TYPE2, :P_BUSINESS_UNIT, :P_END_DATE, :P_INPUT_REGION_SHORT_NAME, :P_SET_OF_BOOKS_ID, :P_START_DATE, :P_TAX_ENTITY_ID, :VENDOR_NUMBER4
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 29.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         P.segment1                    vendor_num
       , P.vendor_name                 vendor_name
       , sum(nvl(ID.amount,0))         ss_distribution_total
       , ID.type_1099                  income_tax_type
FROM     AP_1099_TAPE_DATA_ALL         TD
       , ap_reporting_entities_all     RE
       , ap_reporting_entity_lines_all REL
       , gl_code_combinations          CC
       , ap_invoice_distributions_all  ID
       , ap_invoices_all               AI
       ,
         /* FUSION INITIATIVE CHANGES BEGIN po_vendors */
         POZ_SUPPLIERS_V
         /* FUSION INITIATIVE CHANGES END*/
         P
       ,
         /* FUSION INITIATIVE CHANGES BEGIN ap_bank_accounts */
         CE_BANK_ACCOUNTS
         /* FUSION INITIATIVE CHANGES END*/
                               ABA
       , CE_BANK_ACCT_USES_ALL BAU
       ,
         /*rchandan for bug#9709459*/
         ap_checks_all           C
       , ap_invoice_payments_all IP
       , (
                SELECT
                       NVL(cia.clearing_ccid,cpi.clearing_ccid) clearing_ccid
                     , cpi.payment_instrument_id
                     , cia.business_unit_id
                FROM   ce_payment_instruments      cpi
                     , ce_pmt_instr_bu_assignments cia
                WHERE  cpi.payment_instrument_id = cia.payment_instrument_id(+)) cpi
WHERE    P.vendor_id    = AI.vendor_id
AND      ID.POSTED_FLAG = 'Y'
         --      and        c.void_date is null  rchandan for bug#9709459
AND      (
           c.void_date is null
           OR c.void_date NOT BETWEEN :p_start_date AND :p_end_date) --rchandan for bug#9709459
AND      P.vendor_id   =TD.vendor_id
AND      TD.request_id = AP_APXTRRVT_XMLP_PKG.CP_CONC_REQUEST_ID()
AND      TD.org_id     = nvl(:P_BUSINESS_UNIT,TD.org_id )
AND      TD.org_id in
         (
                select
                       org_id
                from   ap_system_parameters
                where  set_of_books_id = :P_SET_OF_BOOKS_ID )
AND      C.ORG_ID = TD.org_id --BUG 26564189
AND      (
           :p_input_region_short_name is null
           OR ID.income_tax_region = :p_input_region_short_name)
AND      ID.type_1099  <> 'MISC4'
AND      AI.invoice_id = IP.invoice_id
AND      ID.invoice_id = AI.invoice_id
AND      C.check_id    = IP.check_id
         /* FUSION INITIATIVE CHANGES BEGIN temporarily commented, bank_account_id not present.
         	  AND      C.bank_account_id = ABA.bank_account_id
         	  FUSION INITIATIVE CHANGES END*/
AND      C.CE_BANK_ACCT_USE_ID = BAU.BANK_ACCT_USE_ID(+)
         /*rchandan for bug#9709459*/
AND      BAU.BANK_ACCOUNT_ID = ABA.BANK_ACCOUNT_ID(+)
         /*rchandan for bug#9709459*/
AND      (
           (
             ID.type_1099 LIKE 'MISC%'
             AND (
               C.PAYMENT_MODE_CODE IS NULL
               OR C.PAYMENT_MODE_CODE <> 'VIRTUAL_CARD'))
           OR (
             ID.type_1099 NOT LIKE 'MISC%'))
AND      c.payment_instrument_id = cpi.payment_instrument_id(+)
AND      c.org_id                = cpi.business_unit_id(     +)
AND      IP.invoice_payment_id in
         (
                SELECT
                       invoice_payment_id
                FROM   ap_invoice_payments_all IP1
                     , ap_checks_all           c1
                WHERE  IP1.invoice_id = AI.invoice_id
                AND    IP1.check_id   = c1.check_id
                AND    nvl(c1.void_date,:p_end_date+1) not between :P_START_DATE and :P_END_DATE
                AND    IP1.accounting_date BETWEEN :p_start_date AND :p_end_date
                AND    rownum = 1)
AND      IP.accounting_date BETWEEN :p_start_date AND :p_end_date
         /*  AND   ID.accounting_date BETWEEN :p_start_date   AND    :p_end_date ---bug 12393629 16294327*/
AND      RE.tax_entity_id = :p_tax_entity_id
AND      RE.tax_entity_id = REL.tax_entity_id
         --AND     decode(:P_query_driver, 'INV', ID.dist_code_combination_id,
         --ABA.asset_code_combination_id) = CC.code_combination_id
         &LP_QUERY_DRIVER ---	 bug 5851995 6725024
AND      CC.chart_of_accounts_id = :C_CHART_ACCTS_ID
         &C_DYNAMIC_SQL
and      P.segment1=:Vendor_Number4
and      ID.type_1099=:Income_Tax_Type2
GROUP BY P.vendor_name
       , P.segment1
       , ID.type_1099
order by P.vendor_name
       , P.segment1
       ,ID.type_1099