-- ============================================================
-- REPORT  : Approvals Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_VERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 263.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : approvals, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  wf.ASSIGNEDDATE
  , wf.APPROVERS
  , pov.po_header_id
  , pov.version_id
from
  FUSION.po_versions               pov
, FUSION.po_headers_all            poh
, FA_FUSION_SOAINFRA.WFTASKHISTORY wf
where 1=1
  and pov.po_header_id          = poh.po_header_id
  and pov.approval_instance_id	= wf.compositeinstanceid
  and poh.segment1            	= 'PO11010000018'
  and outcome                 	= 'APPROVE'
  and componentname = 'DocumentApproval'