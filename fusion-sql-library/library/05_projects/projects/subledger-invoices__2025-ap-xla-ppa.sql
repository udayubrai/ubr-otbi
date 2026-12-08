-- ============================================================
-- REPORT  : Subledger Invoices (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, HR_ALL_ORGANIZATION_UNITS_F_VL, PJF_EXP_TYPES_VL, PJF_PROJECTS_ALL_VL, PJF_TASKS_V, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : :P_LEDGER_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/AP_XLA_PPA.sql (last saved 2025-12-08)
-- FAMILY  : none (single query)
-- TAGS    : subledger, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  ael.application_id
  , xah.ledger_id
  , xdl.event_id
  , ppa.segment1 project_number
  , ppa.name     project_name
  , ptv.task_number
  , ptv.task_name
  , substr(apil.pjc_expenditure_item_date,1,10) pjc_expenditure_item_date
  , petv.expenditure_type_name
  , houv.name                      organization_name
FROM PJF_PROJECTS_ALL_VL           ppa
  , pjf_tasks_v                    ptv
  , PJF_EXP_TYPES_VL               petv
  , HR_ALL_ORGANIZATION_UNITS_F_VL houv
  , xla_ae_lines                   ael
  , xla_ae_headers                 xah
  , xla_distribution_links         xdl
  , ap_invoices_all                api
  , ap_invoice_lines_all           apil
  , ap_invoice_distributions_all   apd
WHERE 1                               = 1
AND ael.SUBLEDGER_XCC_COMPLETE_STATUS = 'Y'
AND apil.LINE_TYPE_LOOKUP_CODE        = 'ITEM'
AND ptv.project_id                    = ppa.project_id
AND ppa.project_id                    = apil.pjc_project_id
AND ptv.task_id                       = apil.pjc_task_id
AND petv.expenditure_type_id          = apil.pjc_expenditure_type_id
AND houv.organization_id              = apil.pjc_organization_id
AND api.invoice_id                    = apil.invoice_id
AND apil.invoice_id                   = apd.invoice_id
AND apil.line_number                  = apd.invoice_line_number
AND ael.ae_header_id                  = xah.ae_header_id
AND xdl.ae_header_id                  = xah.ae_header_id
AND xdl.event_id                      = apd.accounting_event_id
AND xdl.source_distribution_id_num_1  = apd.invoice_distribution_id
AND xdl.source_distribution_type      = 'AP_INV_DIST'
AND ael.gl_sl_link_table              = 'XLAJEL'
AND xah.event_type_code               <> 'MANUAL'
AND (
    xah.ledger_id IN ( :p_ledger_id )
    OR coalesce(:p_ledger_id, NULL) IS NULL )