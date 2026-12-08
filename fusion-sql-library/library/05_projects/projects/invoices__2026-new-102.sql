-- ============================================================
-- REPORT  : Invoices (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : OKC_K_HEADERS_ALL_B, PJB_INVOICE_HEADERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 102.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT distinct 
  invoiceheadereo.invoice_id
  , invoiceheadereo.invoice_num
  , contractheaderpeo.contract_number
FROM pjb_invoice_headers invoiceheadereo
  , okc_k_headers_all_b  contractheaderpeo
WHERE invoiceheadereo.contract_id = contractheaderpeo.id
AND invoiceheadereo.invoice_num='2'
-- AND contractheaderpeo.contract_number='EIT SOW2 AMS Sup' --100000010347101
AND contractheaderpeo.contract_number='Verra P2 Imp' --100000015116178

-- 100000012850834