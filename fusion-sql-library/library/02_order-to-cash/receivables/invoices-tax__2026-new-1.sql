-- ============================================================
-- REPORT  : Invoices Tax (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : FND_LOOKUPS, HZ_CUST_ACCOUNTS, HZ_PARTIES, OKC_K_HEADERS_ALL_B, PJB_INVOICE_HEADERS, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 1.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  pih.invoice_num AS "Number"
  , status_lk.meaning AS "Status"
  , hp.party_name AS "Bill-to Customer"
  , okc.contract_number AS "Contract Number"
  , pih.invoice_date AS "Date"
  , pih.bill_through_date AS "Bill-Through Date"
  , rctt.name AS "Invoice Type"
  , rct.trx_number AS "Receivables Number"
  , pih.tax_amount AS "Tax Amount"
  , pih.invoice_amount AS "Invoice Amount"
  , pih.invoice_currency_code AS "Currency"
FROM
  pjb_invoice_headers pih
  , okc_k_headers_all_b okc
  , hz_cust_accounts hca
  , hz_parties hp
  , fnd_lookups status_lk
  , ra_cust_trx_types_all rctt
  , ra_customer_trx_all rct
WHERE
  -- Inner Joins (mandatory relationships)
  pih.contract_id = okc.contract_id
AND pih.bill_to_cust_account_id = hca.cust_account_id
AND hca.party_id = hp.party_id
  -- Outer Joins (optional relationships)
AND pih.invoice_status_code = status_lk.lookup_code (+)
AND status_lk.lookup_type (+) = 'PJB_INVOICE_STATUS'
AND pih.invoice_type_id = rctt.cust_trx_type_id (+)
AND pih.ra_invoice_id = rct.customer_trx_id (+)
  -- Filtering conditions to find the specific invoice from the UI
AND pih.invoice_num = '1'
AND okc.contract_number = 'GM1-50001';