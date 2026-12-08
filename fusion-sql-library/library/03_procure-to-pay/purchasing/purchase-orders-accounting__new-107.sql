-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_VERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 107.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
 poh.segment1

, wf.ASSIGNEESDISPLAYNAME
, wf.ASSIGNEDDATE
, pov.change_order_status

from
 po_versions                pov
, po_headers_all            poh
, fa_fusion_soainfra.wftask wf
where
 pov.po_header_id            = poh.po_header_id
 -- and pov.change_order_status = 'PENDING APPROVAL'
 and pov.approval_instance_id=wf.compositeinstanceid 
 -- <!-- and poh.segment1= < PO number> --- skip this if you need all pending PO's -->
 and state                   ='ASSIGNED'
 and assignees     is not null
 and workflowpattern not in ('AGGREGATION'
                            , 'FYI')
 and componentname='DocumentApproval'
 and  poh.segment1='PO110001443'