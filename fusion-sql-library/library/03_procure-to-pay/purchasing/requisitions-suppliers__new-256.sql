-- ============================================================
-- REPORT  : Requisitions Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINES_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL, POZ_SUPPLIERS
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 256.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : requisitions, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--
--  Indirect procurement  stats for given date range
--
--
-- Main query
--
select
  TO_CHAR(report_date,'DD-MON-YYYY','nls_date_language=english')   dt
, cal_week_code wk
, (
    select
      count(distinct prla.REQUISITION_HEADER_ID)
    from
      POR_REQUISITION_HEADERS_ALL prha
    , POR_REQUISITION_LINES_ALL   prla
    , poz_suppliers               sup
    where
      1                               =1
      and prha.REQUISITION_HEADER_ID  = prla.REQUISITION_HEADER_ID
      and prla.vendor_id              = sup.vendor_id
      and sup.vendor_type_lookup_code = 'INDIRECT'
      and trunc(prha.creation_date)   = trunc(cal.report_date)
  )
  rng_indirreq_cr
, (
    select
      count(distinct prla.REQUISITION_LINE_ID)
    from
      POR_REQUISITION_HEADERS_ALL prha
    , POR_REQUISITION_LINES_ALL   prla
    , poz_suppliers               sup
    where
      1                               =1
      and prha.REQUISITION_HEADER_ID  = prla.REQUISITION_HEADER_ID
      and prla.vendor_id              = sup.vendor_id
      and sup.vendor_type_lookup_code = 'INDIRECT'
      and trunc(prla.creation_date)   = trunc(cal.report_date)
  )
  rng_indirreqlines_cr
, (
    select
      count(distinct prla.REQUISITION_HEADER_ID)
    from
      POR_REQUISITION_HEADERS_ALL prha
    , POR_REQUISITION_LINES_ALL   prla
    , poz_suppliers               sup
    where
      1                                =1
      and prha.REQUISITION_HEADER_ID   = prla.REQUISITION_HEADER_ID
      and prla.vendor_id               = sup.vendor_id
      and sup.vendor_type_lookup_code  = 'INDIRECT'
      and trunc(prha.last_update_date) = trunc(cal.report_date)
  )
  rng_indirreq_upd
, (
    select
      count(distinct prla.REQUISITION_LINE_ID)
    from
      POR_REQUISITION_HEADERS_ALL prha
    , POR_REQUISITION_LINES_ALL   prla
    , poz_suppliers               sup
    where
      1                                =1
      and prha.REQUISITION_HEADER_ID   = prla.REQUISITION_HEADER_ID
      and prla.vendor_id               = sup.vendor_id
      and sup.vendor_type_lookup_code  = 'INDIRECT'
      and trunc(prla.last_update_date) = trunc(cal.report_date)
  )
  rng_indirreqlines_upd
, (
    select
      count(*)
    from
      po_headers_all pha
    , poz_suppliers  sup
    where
      1                               =1
      and pha.type_lookup_code        = 'STANDARD'
      and pha.vendor_id               = sup.vendor_id
      and sup.VENDOR_TYPE_LOOKUP_CODE = 'INDIRECT'
      and trunc(pha.creation_date)    = trunc(cal.report_date)
  )
  rng_indirpo_cr
, (
    select
      count(*)
    from
      po_headers_all pha
    , po_lines_all   pla
    , poz_suppliers  sup
    where
      1                               =1
      and pha.type_lookup_code        = 'STANDARD'
      and pha.po_header_id            = pla.po_header_id
      and pha.vendor_id               = sup.vendor_id
      and sup.VENDOR_TYPE_LOOKUP_CODE = 'INDIRECT'
      and trunc(pla.creation_date)    = trunc(cal.report_date)
  )
  rng_indirpolines_cr
, (
    select
      count(*)
    from
      po_headers_all pha
    , poz_suppliers  sup
    where
      1                               =1
      and pha.type_lookup_code        = 'STANDARD'
      and pha.vendor_id               = sup.vendor_id
      and sup.VENDOR_TYPE_LOOKUP_CODE = 'INDIRECT'
      and trunc(pha.last_update_date) = trunc(cal.report_date)
  )
  rng_indirpo_upd
, (
    select
      count(*)
    from
      po_headers_all pha
    , po_lines_all   pla
    , poz_suppliers  sup
    where
      1                               =1
      and pha.type_lookup_code        = 'STANDARD'
      and pha.po_header_id            = pla.po_header_id
      and pha.vendor_id               = sup.vendor_id
      and sup.VENDOR_TYPE_LOOKUP_CODE = 'INDIRECT'
      and trunc(pla.last_update_date) = trunc(cal.report_date)
  )
  rng_indirpolines_upd
, (
    select
      count(*)
    from
      po_headers_all pha
    , poz_suppliers  sup
    where
      1                               =1
      and pha.type_lookup_code        = 'STANDARD'
      and pha.vendor_id               = sup.vendor_id
      and sup.VENDOR_TYPE_LOOKUP_CODE = 'INDIRECT'
      and pha.approved_date is not null
      and trunc(pha.approved_date)    = trunc(cal.report_date)
  )
  rng_indirpo_appr
from
  ZCA_BI_CRM_CALENDAR cal
where
  1=1
  and cal.report_date between nvl(:p_from_date,sysdate-15) and
  (
    nvl(:p_to_date,sysdate-1)
  )