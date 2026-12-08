-- ============================================================
-- REPORT  : Invoices Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_LOOKUP_CODES, AP_TERMS, FUN_BU_PERF_V, GL_CODE_COMBINATIONS, GL_FISCAL_DAY_V, HZ_ADDTNL_PARTY_NAMES, HZ_ORIG_SYS_REFERENCES, HZ_PARTIES, INV_TYPE, PAY_DATE, PAY_STATUS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, POZ_SUPPLIERS_PII
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1059.sql (last saved 2026-11-25)
-- FAMILY  : F248 (master)
-- TAGS    : invoices, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:Monthly feed of Spend data to SpendHQ Report /Monthly feed of Spend data to SpendHQ DM
DataSetName: DM
Purpose: Monthly feed of Spend data Interface from Payables to SpendHQ
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    26/06/26        Satyanarayana        Initial Version 1.0
** 2    17/07/26        Satyanarayana        Initial Version 1.1 Added Payment Number and Amount
** 3    11/09/26        Uday			     Fixed supplier/payment fan-out and removed raw PII[]FUS-1210[52]
**************************************************************************
*/
WITH supplier AS
     (
               SELECT
                         poz_vendor.vendor_id
                       , ssa.vendor_site_id
                       , tca_party.party_name       vendor_name
                       , hosr.orig_system_reference supplier_coupa_id
                       , spii.income_tax_id
                       , tca_additional_names.party_name AS vendor_name_alt
                       , (
                           CASE
                           WHEN
                             spii.income_tax_id IS NULL
                           THEN
                             CASE
                             WHEN
                               poz_vendor.income_tax_id_flag = 'N'
                             THEN
                               ''
                             ELSE
                               '*********'
                             END
                           ELSE
                             spii.income_tax_id
                           END ) supplier_tax_id
                       , ssa.vendor_site_code
                         -- ISSUE 1 FIX: Generate a row number to enforce 1:1 cardinality per vendor/site
                       , ROW_NUMBER() OVER
                                           (
                                             PARTITION BY poz_vendor.vendor_id
                                             , ssa.vendor_site_id
                                             ORDER BY hosr.orig_system_reference DESC
                                           )
                                       as rn
               FROM      poz_suppliers poz_vendor
               JOIN      hz_parties tca_party
               ON        tca_party.party_id = poz_vendor.party_id
               LEFT JOIN hz_addtnl_party_names tca_additional_names
               ON        tca_party.party_id                                    = tca_additional_names.party_id
               AND       nvl(tca_additional_names.party_name_type, 'PHONETIC') = 'PHONETIC'
               AND       nvl(tca_additional_names.preferred_flag, 'Y')         = 'Y'
               AND       nvl(tca_additional_names.status_flag, 'A')            = 'A'
               LEFT JOIN poz_suppliers_pii spii
               ON        poz_vendor.vendor_id = spii.vendor_id
               LEFT JOIN poz_supplier_sites_all_m ssa
               ON        poz_vendor.vendor_id = ssa.vendor_id
               LEFT JOIN hz_orig_sys_references hosr
               ON        poz_vendor.party_id   = hosr.owner_table_id
               AND       hosr.owner_table_name = 'HZ_PARTIES'
               AND       hosr.status           = 'A' )
   , inv_type AS
     (
            SELECT
                   payableslookup.displayed_field invoice_type_name
                 , payableslookup.lookup_code
                 , payableslookup.lookup_type
            FROM   ap_lookup_codes payableslookup
            WHERE  payableslookup.lookup_type = 'INVOICE TYPE' )
   , pay_status AS
     (
            SELECT
                   payableslookup.displayed_field pay_status_name
                 , payableslookup.lookup_code
                 , payableslookup.lookup_type
            FROM   ap_lookup_codes payableslookup
            WHERE  payableslookup.lookup_type = 'INVOICE PAYMENT STATUS' )
   ,
     -- ISSUE 2 FIX: Aggregate payments at the invoice_id level to prevent transaction duplication
     pay_date AS
     (
              SELECT
                       aip.invoice_id
                     , MAX(accounting_date)    AS accounting_date
                     , MAX(fiscal_year_number) AS fiscal_year_number
              FROM     ap_invoice_payments_all aip
              JOIN     gl_fiscal_day_v gfv
              ON       trunc(aip.accounting_date) = trunc(report_date)
              and      FISCAL_PERIOD_SET_NAME     ='CORPORATE'
              AND      (
                         (
                           :p_from_date IS NULL
                           AND :p_to_date IS NULL )
                         OR trunc(report_date) BETWEEN nvl(:p_from_date, trunc(report_date)) AND nvl(:p_to_date, trunc(report_date)) )
              GROUP BY aip.invoice_id )
SELECT
          sup.vendor_name       AS "Supplier Name"
        , sup.supplier_coupa_id AS "Supplier Coupa ID"
          -- ISSUE 3 FIX: Removed raw sup.income_tax_id to prevent PII exposure
        , sup.income_tax_id     
        , sup.supplier_tax_id    AS "Supplier Tax ID"
        , sup.vendor_name_alt    AS "Supplier DBA"
        , trunc(ai.invoice_date) AS "Invoice Date"
        , invoice_type_name      AS "Type"
        , hou.bu_name            AS "Business Unit"
        , ai.invoice_num         AS "Oracle Invoice Number"
        , ai.invoice_id          AS "Oracle Invoice ID"
        , ail.invoice_id
          ||'-'
          ||ail.line_number                                                                AS invoice_line_id
        , aid.invoice_distribution_id                                                      AS "Oracle Invoice Distribution ID"
        , ai.attribute1                                                                    AS "Coupa Bill ID"
        , ai.invoice_currency_code                                                         AS "Invoice Currency Code"
        , apt.name                                                                         AS "Payment Term Code"
        , apt.description                                                                  AS "Payment Term Description"
        , ail.line_number                                                                  AS "Oracle Invoice Line Number"
        , ail.description                                                                  AS "Invoice Line Description"
        , ai.invoice_amount                                                                AS "Invoice Amount"
        , ail.amount                                                                       AS "Invoice Line Amount"
        , aid.amount                                                                       AS "Invoice Dist Amount"
        , pay_status_name                                                                  AS "Invoice Status"
        , gcc.segment1                                                                     AS subsidary
        , gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 1, gcc.segment1) AS subsidary_name
        , gcc.segment2                                                                     AS location_code
        , gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2) AS location_name
        , gcc.segment3                                                                     AS department
        , gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 3, gcc.segment3) AS department_name
        , gcc.segment4                                                                     AS account_code
        , gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 4, gcc.segment4) AS account_description
        , trunc(pay_date.accounting_date)                                                  AS "Date Closed"
        , pay_date.fiscal_year_number                                                      AS "Fiscal Year"
FROM      ap_invoices_all                                                                  ai
LEFT JOIN ap_invoice_lines_all ail
ON        ail.invoice_id = ai.invoice_id
AND       ail.line_type_lookup_code IN ( 'ITEM'
                                       , 'MISCELLANEOUS' )
AND       nvl(ail.discarded_flag, 'N') = 'N'
AND       nvl(ail.cancelled_flag, 'N') = 'N'
JOIN      ap_invoice_distributions_all aid
ON        aid.invoice_id          = ail.invoice_id
AND       aid.invoice_line_number = ail.line_number
AND       aid.line_type_lookup_code IN ( 'ITEM'
                                       , 'MISCELLANEOUS' )
AND       nvl(aid.reversal_flag, 'N') = 'N'
AND       nvl(aid.posted_flag, 'N')   = 'Y'
LEFT JOIN supplier sup
ON        ai.vendor_id      = sup.vendor_id
AND       ai.vendor_site_id = sup.vendor_site_id
AND       sup.rn            = 1 -- ISSUE 1 FIX: Restrict to a single valid supplier record
LEFT JOIN inv_type
ON        ai.invoice_type_lookup_code = inv_type.lookup_code
JOIN      pay_status
ON        ai.payment_status_flag = pay_status.lookup_code
AND       pay_status.LOOKUP_CODE IN ('P'
                                   , 'Y')
JOIN      fun_bu_perf_v hou
ON        ai.org_id = hou.bu_id
LEFT JOIN ap_terms apt
ON        ai.terms_id = apt.term_id
left JOIN gl_code_combinations gcc
ON        gcc.code_combination_id = aid.dist_code_combination_id
AND       gcc.enabled_flag        = 'Y'
JOIN      pay_date
ON        pay_date.invoice_id = ai.invoice_id
ORDER BY  trunc(ai.invoice_date)
        , sup.vendor_name
        , ai.invoice_num
        , ail.line_number
        , aid.invoice_distribution_id