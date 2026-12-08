-- ============================================================
-- REPORT  : Invoices Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INTERFACE_REJECTIONS, AP_INVOICE_LINES_INTERFACE, AP_INVOICES_INTERFACE, AP_LOOKUP_CODES, FND_MESSAGES, HR_ALL_ORGANIZATION_UNITS_F_VL, PO_HEADERS_ALL, PO_NUMBER, POZ_SUPPLIERS_V
-- PARAMS  : :G_CONC_REQUEST_ID, :P_BUSINESS_UNIT, :P_GROUP_ID, :P_SOURCE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 453.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH
        po_number AS
        (
                SELECT
                        ph.segment1 PO_NUM ,
                        avl.RECEIPT_NUMBER RECEIPT_NUM ,
                        avl.invoice_id
                FROM
                        po_headers_all             ph,
                        ap_invoices_interface      i ,
                        ap_invoice_lines_interface avl
                WHERE
                        ph.po_header_id=avl.po_header_id
                AND     avl.invoice_id =i.invoice_id
                        -- AND INVOICE_NUM='ERS-63-152-1625'
        )
SELECT
  i.org_id reject_org_id
, i.vendor_id
, v.segment1 vendor_num
, v.vendor_name
, i.vendor_site_id
, i.vendor_site_code
, i.invoice_num
, i.invoice_id
, i.invoice_currency_code
, TO_CHAR(i.invoice_date,'YYYY-MM-DD') invoice_date
, i.invoice_amount
, c.description
, c.displayed_field
, (
    SELECT
      ORG.NAME
    FROM
      HR_ALL_ORGANIZATION_UNITS_F_VL ORG
    WHERE
      ORG.ORGANIZATION_ID = i.org_id
      AND TRUNC(SYSDATE) BETWEEN ORG.EFFECTIVE_START_DATE AND ORG.EFFECTIVE_END_DATE
  )
  business_unit_rejection
, --Bug 28866214
  ' ' C_line_level
, 0   sort_by
--------------------------------------------------Custom Code-------------------
, PN.PO_NUM
, PN.RECEIPT_NUM
FROM
  ap_interface_rejections r
, poz_suppliers_v         v
, ap_invoices_interface   i
, ap_lookup_codes         c
, po_number PN
WHERE
  i.status   = 'REJECTED'
  AND source = :P_SOURCE
  AND NOT
  (
    i.source                      ='B2B XML INVOICE'
    AND nvl(i.reference_key3,'N') = 'D'
  )
  AND
  (
    (
      :p_group_id is NULL
    )
    or
    (
      group_id = :p_group_id
    )
  )
  AND
  (
    (
      :p_business_unit is null
    )
    or
    (
      i.org_id is null
    )
    or
    (
      :p_business_unit = i.org_id
    )
  )
  AND nvl(i.request_id,-1) = :g_conc_request_id
  AND r.parent_id          = i.invoice_id
  AND r.load_request_id    = i.load_request_id
  AND v.vendor_id(+)       = i.vendor_id
  AND parent_table         = 'AP_INVOICES_INTERFACE'
  /*AND     ((i.org_id is not null
  and mo_global.check_access(i.org_id) = 'Y')
  OR i.org_id is null)*/
  AND c.lookup_type        = 'REJECT CODE'
  AND r.reject_lookup_code = c.lookup_code
  AND PN.invoice_id = i.invoice_id
Group By
  i.org_id
, i.vendor_id
, v.segment1
, v.vendor_name
, i.vendor_site_id
, i.vendor_site_code
, i.invoice_num
, i.invoice_id
, i.invoice_currency_code
, i.invoice_date
, i.invoice_amount
, c.description
, c.displayed_field
, PN.PO_NUM
, PN.RECEIPT_NUM
Union All
SELECT
  i.org_id reject_org_id
, i.vendor_id
, v.segment1 vendor_num
, v.vendor_name
, i.vendor_site_id
, i.vendor_site_code
, i.invoice_num
, i.invoice_id
, i.invoice_currency_code
, TO_CHAR(i.invoice_date,'YYYY-MM-DD') invoice_date
, i.invoice_amount
, c.message_cause
, c.message_text
, (
    SELECT
      ORG.NAME
    FROM
      HR_ALL_ORGANIZATION_UNITS_F_VL ORG
    WHERE
      ORG.ORGANIZATION_ID = i.org_id
      AND TRUNC(SYSDATE) BETWEEN ORG.EFFECTIVE_START_DATE AND ORG.EFFECTIVE_END_DATE
  )
  business_unit_rejection
, --Bug 28866214
  ' ' C_line_level
, 0   sort_by
--------------------------------------------------Custom Code-------------------
, PN.PO_NUM
, PN.RECEIPT_NUM
FROM
  ap_interface_rejections r
, poz_suppliers_v         v
, ap_invoices_interface   i
, fnd_messages            c
, PO_NUMBER PN
WHERE
  i.status   = 'REJECTED'
  AND source = :P_SOURCE
  AND NOT
  (
    i.source                      ='B2B XML INVOICE'
    AND nvl(i.reference_key3,'N') = 'D'
  )
  AND
  (
    (
      :p_group_id is NULL
    )
    or
    (
      group_id = :p_group_id
    )
  )
  AND
  (
    (
      :p_business_unit is null
    )
    or
    (
      i.org_id is null
    )
    or
    (
      :p_business_unit = i.org_id
    )
  )
  AND nvl(i.request_id,-1) = :g_conc_request_id
  AND r.parent_id          = i.invoice_id
  AND r.load_request_id    = i.load_request_id
  AND v.vendor_id(+)       = i.vendor_id
  AND parent_table         = 'AP_INVOICES_INTERFACE'
  /*AND     ((i.org_id is not null
  and mo_global.check_access(i.org_id) = 'Y')
  OR i.org_id is null)*/
  --AND     c.lookup_type = 'REJECT CODE'
  AND c.application_id     = 235
  AND r.reject_lookup_code = c.message_name
  AND PN.invoice_id =  i.invoice_id
Group By
  i.org_id
, i.vendor_id
, v.segment1
, v.vendor_name
, i.vendor_site_id
, i.vendor_site_code
, i.invoice_num
, i.invoice_id
, i.invoice_currency_code
, i.invoice_date
, i.invoice_amount
, c.message_cause
, c.message_text
, PN.PO_NUM
, PN.RECEIPT_NUM
Union All
SELECT
  i.org_id reject_org_id
, i.vendor_id
, v.segment1 vendor_num
, v.vendor_name
, i.vendor_site_id
, i.vendor_site_code
, i.invoice_num
, i.invoice_id
, i.invoice_currency_code
, TO_CHAR(i.invoice_date,'YYYY-MM-DD') invoice_date
, i.invoice_amount
, c.description
, c.displayed_field
, (
    SELECT
      ORG.NAME
    FROM
      HR_ALL_ORGANIZATION_UNITS_F_VL ORG
    WHERE
      ORG.ORGANIZATION_ID = i.org_id
      AND TRUNC(SYSDATE) BETWEEN ORG.EFFECTIVE_START_DATE AND ORG.EFFECTIVE_END_DATE
  )
  business_unit_rejection
, --Bug 28866214
  decode(l.line_number
         , NULL,'Line'
         , l.line_number) C_line_level
, l.line_number           sort_by
--------------------------------------------------Custom Code-------------------
, PN.PO_NUM
, PN.RECEIPT_NUM
FROM
  ap_lookup_codes            c
, poz_suppliers_v            v
, ap_invoice_lines_interface l
, ap_interface_rejections    r
, ap_invoices_interface      i
, PO_NUMBER PN
WHERE
  i.status   = 'REJECTED'
  AND source = :P_SOURCE
  AND NOT
  (
    i.source                      ='B2B XML INVOICE'
    AND nvl(i.reference_key3,'N') = 'D'
  )
  AND
  (
    (
      :p_group_id is NULL
    )
    or
    (
      group_id = :p_group_id
    )
  )
  AND
  (
    (
      :p_business_unit is null
    )
    or
    (
      i.org_id is null
    )
    or
    (
      :p_business_unit = i.org_id
    )
  )
  AND nvl(i.request_id,-1) = :g_conc_request_id
  AND i.invoice_id         = l.invoice_id
  AND i.load_request_id    = l.load_request_id
  AND l.load_request_id    = r.load_request_id
  AND v.vendor_id(+)       = i.vendor_id
  AND r.parent_id          = l.invoice_line_id
  AND parent_table         = 'AP_INVOICE_LINES_INTERFACE'
  -- AND mo_global.check_access(i.org_id) = 'Y'
  AND c.lookup_type        = 'REJECT CODE'
  AND r.reject_lookup_code = c.lookup_code
    AND PN.invoice_id =  i.invoice_id
Group By
  i.org_id
, i.vendor_id
, v.segment1
, v.vendor_name
, i.vendor_site_id
, i.vendor_site_code
, i.invoice_num
, i.invoice_id
, i.invoice_currency_code
, i.invoice_date
, i.invoice_amount
, c.description
, c.displayed_field
, decode(l.line_number
         , NULL,'Line'
         , l.line_number)
, l.line_number
, PN.PO_NUM
, PN.RECEIPT_NUM
Union All
SELECT
  i.org_id reject_org_id
, i.vendor_id
, v.segment1 vendor_num
, v.vendor_name
, i.vendor_site_id
, i.vendor_site_code
, i.invoice_num
, i.invoice_id
, i.invoice_currency_code
, TO_CHAR(i.invoice_date,'YYYY-MM-DD') invoice_date
, i.invoice_amount
, c.message_cause
, c.message_text
, (
    SELECT
      ORG.NAME
    FROM
      HR_ALL_ORGANIZATION_UNITS_F_VL ORG
    WHERE
      ORG.ORGANIZATION_ID = i.org_id
      AND TRUNC(SYSDATE) BETWEEN ORG.EFFECTIVE_START_DATE AND ORG.EFFECTIVE_END_DATE
  )
  business_unit_rejection
, --Bug 28866214
  decode(l.line_number
         , NULL,'Line'
         , l.line_number) C_line_level
, l.line_number           sort_by
--------------------------------------------------Custom Code-------------------
, PN.PO_NUM
, PN.RECEIPT_NUM
FROM
  fnd_messages               c
, poz_suppliers_v            v
, ap_invoice_lines_interface l
, ap_interface_rejections    r
, ap_invoices_interface      i
, PO_NUMBER PN
WHERE
  i.status   = 'REJECTED'
  AND source = :P_SOURCE
  AND NOT
  (
    i.source                      ='B2B XML INVOICE'
    AND nvl(i.reference_key3,'N') = 'D'
  )
  AND
  (
    (
      :p_group_id is NULL
    )
    or
    (
      group_id = :p_group_id
    )
  )
  AND
  (
    (
      :p_business_unit is null
    )
    or
    (
      i.org_id is null
    )
    or
    (
      :p_business_unit = i.org_id
    )
  )
  AND nvl(i.request_id,-1) = :g_conc_request_id
  AND i.invoice_id         = l.invoice_id
  AND i.load_request_id    = l.load_request_id
  AND l.load_request_id    = r.load_request_id
  AND v.vendor_id(+)       = i.vendor_id
  AND r.parent_id          = l.invoice_line_id
  AND parent_table         = 'AP_INVOICE_LINES_INTERFACE'
  --  AND mo_global.check_access(i.org_id) = 'Y'
  --  AND c.lookup_type = 'REJECT CODE'
  AND c.application_id     = 235
  AND r.reject_lookup_code = c.message_name
    AND PN.invoice_id = i.invoice_id
Group By
  i.org_id
, i.vendor_id
, v.segment1
, v.vendor_name
, i.vendor_site_id
, i.vendor_site_code
, i.invoice_num
, i.invoice_id
, i.invoice_currency_code
, i.invoice_date
, i.invoice_amount
, c.message_cause
, c.message_text
, decode(l.line_number
         , NULL,'Line'
         , l.line_number)
, l.line_number
, PN.PO_NUM
, PN.RECEIPT_NUM
ORDER BY
  1
, 6 ASC
, 7 ASC
, 2 ASC
, 3 ASC
, 4 ASC
, 5 ASC
, 10 ASC
, 8 ASC
, 16 ASC