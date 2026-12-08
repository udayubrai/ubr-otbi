-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : INV_ORG_PARAMETERS, PO_LINE_LOCATIONS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 876.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct
  sorg.organization_code
, sorg.organization_id
from
  po_line_locations_all pll
, inv_org_parameters    sorg
where
  pll.ship_to_organization_id = sorg.organization_id(+)
order by
  sorg.organization_code
  
  
  