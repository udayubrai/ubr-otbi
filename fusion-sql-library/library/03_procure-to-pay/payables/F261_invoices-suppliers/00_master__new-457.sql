-- ============================================================
-- REPORT  : Invoices Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_INVOICES_INTERFACE, AP_SYSTEM_PARAMETERS_ALL, FND_CURRENCIES_VL, HR_ALL_ORGANIZATION_UNITS_F_VL, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 457.sql (last saved 2025-07-28)
-- FAMILY  : F261 (master)
-- TAGS    : invoices, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ii.org_id audit_org_id
, v.segment1
, v.vendor_name
, i.invoice_num
, TO_CHAR(i.invoice_date,'YYYY-MM-DD') invoice_date
, i.description                        INV_DESCRIPTION
, i.invoice_currency_code
, i.invoice_amount
, l.line_number
, l.amount
, TO_CHAR(l.accounting_date,'YYYY-MM-DD') accounting_date
, p.base_currency_code
, c.precision
, c.minimum_accountable_unit
, c.description
, (
    SELECT
      ORG.NAME
    FROM
      HR_ALL_ORGANIZATION_UNITS_F_VL ORG
    WHERE
      ORG.ORGANIZATION_ID = i.org_id
      AND TRUNC(SYSDATE) BETWEEN ORG.EFFECTIVE_START_DATE AND ORG.EFFECTIVE_END_DATE
  )
  CF_AUDIT_OU --Bug 28866214
from
  ap_invoice_lines_all l
, ap_invoices_all      i
, poz_suppliers_v      v
, -- fusion v1 IIMPT
  ap_invoices_interface    ii
, ap_system_parameters_all p
, fnd_currencies_vl        c
where
  ii.status     = 'PROCESSED'
  -- and ii.source = :P_SOURCE
  -- and
  -- (
    -- (
      -- :p_group_id is null
    -- )
    -- or
    -- (
      -- ii.group_id = :p_group_id
    -- )
  -- )
  -- and nvl(ii.request_id,-1) = :g_conc_request_id
  and nvl(trim(ii.invoice_num), DECODE(ii.invoice_date
                                       , null, to_char(sysdate,'DD/MM/RR')
                                       , to_char(ii.invoice_date, 'DD/MM/RR'))) = i.invoice_num
  and i.vendor_id                                                               = v.vendor_id
  and ii.vendor_id                                                              = i.vendor_id
  and i.invoice_id                                                              = l.invoice_id(+)
  and i.org_id                                                                  = decode(ii.source
                                                                                         ,'IMAGE', nvl(ii.ORG_ID,i.org_id)
                                                                                         , ii.ORG_ID)
  and i.org_id = p.org_id
  -- and
  -- (
    -- (
      -- :p_business_unit is null
    -- )
    -- or
    -- (
      -- i.org_id = :p_business_unit
    -- )
  -- )
  and p.base_currency_code = c.currency_code
order by
  ii.org_id
, v.segment1
, i.invoice_num
, l.line_number