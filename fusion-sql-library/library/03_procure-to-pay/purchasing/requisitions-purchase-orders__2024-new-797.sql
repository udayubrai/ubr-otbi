-- ============================================================
-- REPORT  : Requisitions Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : FUN_FIN_BUSINESS_UNITS_V, HZ_PARTIES, PO_HEADERS_ALL, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 797.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : requisitions, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  pha.segment1
  , PR_bu.bu_name procurement_bu_name
  , RE_bu.bu_name Requisition_bu_name
  , poz.segment1 suppier_number
  , hp.party_name  suppier_name
from
  po_headers_all pha
  , fun_fin_business_units_v PR_bu
  , fun_fin_business_units_v RE_bu
  , poz_suppliers POZ
  , hz_parties hp
where
  1             =1
and PR_bu.bu_id = pha.PRC_BU_ID
and RE_bu.bu_id = pha.REQ_BU_ID
and pha.VENDOR_ID= poz.vendor_id
and poz.party_id= hp.party_id 
and pha.segment1='PO-IFI-100207'


