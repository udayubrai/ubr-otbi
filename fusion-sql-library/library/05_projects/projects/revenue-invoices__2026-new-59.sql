-- ============================================================
-- REPORT  : Revenue Invoices (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PJB_BILLING_EVENTS, PJB_INV_LINE_DISTS, PJF_EVENT_TYPES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 59.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : revenue, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  PJE.EVENT_DESC
  , TRIM(regexp_substr(PJE.EVENT_DESC, '[^|]+', 1, 7)) AS Prod
FROM PJB_INV_LINE_DISTS InvoiceDistributionEO
  , PJF_EVENT_TYPES_TL  EventTypePEO
  , PJB_BILLING_EVENTS  PJE
WHERE 1                                       =1
AND PJE.EVENT_NUM='19'
AND InvoiceDistributionEO.transaction_id      = PJE.event_id
AND InvoiceDistributionEO.TRANSACTION_TYPE_ID = EventTypePEO.EVENT_TYPE_ID
AND EventTypePEO.LANGUAGE                     = USERENV('LANG')
AND UPPER(EventTypePEO.EVENT_TYPE_NAME) IN ('CONVERSION-REVENUE'
                                            , 'CONVERSION-LABOR')