-- ============================================================
-- REPORT  : Invoices Holds (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : OKC_K_HEADERS_ALL_B, PJB_INVOICE_HEADERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 5.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices, holds
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  invoiceheadereo.invoice_id
  , invoiceheadereo.invoice_comment
  , invoiceheadereo.ra_invoice_number
  , invoiceheadereo.invoice_currency_code
  , invoiceheadereo.acctd_currency_code
  , invoiceheadereo.contract_currency_code
  , invoiceheadereo.bill_to_date
  , invoiceheadereo.bill_from_date
  , invoiceheadereo.invoice_num
  , invoiceheadereo.invoice_date
  , contractheaderpeo.contract_number
  , invoiceheadereo.INVOICE_INSTRUCTIONS AS Payment_Instructions
FROM
  pjb_invoice_headers   invoiceheadereo
  , okc_k_headers_all_b contractheaderpeo
WHERE
  1                             =1
AND invoiceheadereo.contract_id = contractheaderpeo.id
  -- AND contractheaderpeo.contract_number= 'GM1-50001'
AND invoiceheadereo.invoice_num='1'
AND (
    (
      ContractHeaderPEO.version_type IN ( 'A'
                                          , 'C')
      AND ContractHeaderPEO.sts_code IN ( 'ACTIVE'
                                          , 'EXPIRED'
                                          , 'HOLD'
                                          , 'CLOSED') )
    OR (
      ContractHeaderPEO.version_type ='C'
      AND ContractHeaderPEO.sts_code = 'UNDER_AMENDMENT'
      AND NOT EXISTS
      (
        SELECT
          1
        FROM
          okc_k_headers_all_b a
        WHERE
          a.id             =ContractHeaderPEO.ID
        AND a.version_type = 'A' ) ) )
		 AND rownum < 2
		 
		 100000008945591