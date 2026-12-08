-- ============================================================
-- REPORT  : Requisitions Employees (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_B, EGP_CATEGORIES_TL, HR_ALL_ORGANIZATION_UNITS, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F, PER_EMAIL_ADDRESSES, PER_PERSON_NAMES_F, PER_PERSONS, PER_USERS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_TYPES_B, PO_LINE_TYPES_TL, PO_LINES_ALL, PO_VERSIONS, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL
-- PARAMS  : :DOCUMENT, :DOCUMENT_TYPE, :P_BU_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 396.sql (last saved 2026-11-13)
-- FAMILY  : F280 (variant)
-- TAGS    : requisitions, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       CASE
         poh.type_lookup_code
       when
         'STANDARD'
       THEN
         'PO'
       WHEN
         'BLANKET'
       THEN
         'BPA'
       WHEN
         'CONTRACT'
       THEN
         'CPA'
       END "Document Type"
     ,
       CASE
       WHEN
         pov.co_num is not null
       Then
         poh.segment1
         ||' ('
         ||pov.co_num
         ||')'
       ELSE
         poh.segment1
       END          as "Document Number"
     , hou.name     "Requisitioning BU"
     , poh.comments "Description"
     , null         "Entered By"
     , (
              SELECT
                     sum(NVL(prl2.quantity*prl2.unit_price,prl2.amount))
              FROM   por_requisition_headers_all porh2
                   , por_requisition_lines_all   prl2
                   , por_req_distributions_all   prd3
              WHERE  porh2.requisition_header_id = prl2.requisition_header_id
              AND    prl2.requisition_line_id    = prd3.requisition_line_id
              AND    prd3.distribution_id        = pda.req_distribution_id ) "Requisition Amount"
     , (
              SELECT
                     sum(NVL(pol1.quantity*pol1.unit_price,pol1.amount))
              FROM   po_lines_all pol1
              WHERE  pol1.po_header_id = poh.po_header_id) "Ordered Amount"
     , pltt.line_type                                      "Line Type"
     , pol.line_num                                        "Line Number"
     , mct.category_name                                   "Category Name"
     , pol.quantity                                        "Quantity"
     , pol.unit_price                                      "Price"
     , NVL(pol.quantity*pol.unit_price,pol.amount)         "Amount"
     , per_name2.display_name                              "Requester"
     , wf.assigneesdisplayname                             "Assignee"
       , pe.email_address                                    "Assignee Email"
       -- , pn.Display_Name                                     "Assignee Manager"
     , TO_CHAR(wf.assigneddate + (-
       (
              SELECT
                     EXTRACT( TIMEZONE_HOUR FROM systimestamp)
              FROM   dual)/24),'MM-DD-YYYY') as "Assignment Date"
     , round(sysdate - wf.assigneddate,3)    as "Days Elapsed"
     ,
       CASE
       WHEN
         extract(hour FROM NUMTODSINTERVAL(sysdate - wf.assigneddate, 'DAY')) = 0
       then
         extract(day FROM NUMTODSINTERVAL(sysdate - wf.assigneddate, 'DAY'))
         ||' days'
       ELSE
         extract(day FROM NUMTODSINTERVAL(sysdate - wf.assigneddate, 'DAY'))
         ||' days '
         ||extract(hour FROM NUMTODSINTERVAL(sysdate - wf.assigneddate, 'DAY'))
         ||'  hours'
       END                       as "Time Elapsed"
	   , LOWER(pu.username)
	   , LOWER(regexp_replace(wf.assignees, ',user', '')) WF_Ass
	   , pu.person_id
FROM   fusion.po_versions        pov
     , fusion.po_headers_all     poh
     , fusion.po_lines_all       pol
     , po_distributions_all      pda
     , fa_fusion_soainfra.wftask wf
       , fusion.per_users                    pu
       , fusion.per_email_addresses          pe
       , fusion.per_assignment_supervisors_f pa
       -- , fusion.per_person_names_f           pn
     , hr_all_organization_units hou
     , per_all_people_f          ppf2
     , per_persons               per2
     , per_person_names_f        per_name2
     , egp_categories_b          mcb
     , egp_categories_tl         mct
     , po_line_types_b           pltb
     , po_line_types_tl          pltt
WHERE  pov.po_header_id = poh.po_header_id
       AND    LOWER(regexp_replace(wf.assignees, ',user', '')) = LOWER(pu.username)
       AND    pu.person_id                                     = pe.person_id(   +)
       AND    'W1'                                             = pe.email_type(  +)
       AND    pu.person_id                                     = pa.person_id(   +)
       AND    'LINE_MANAGER'                                   = pa.Manager_Type(+)
       AND    pa.manager_id                                    = pn.person_id(   +)
	   AND    TRUNC(sysdate) between nvl(pa.effective_start_date, sysdate - 1)AND nvl(pa.effective_end_date, sysdate + 1)
       AND    sysdate between pn.effective_start_date AND pn.effective_end_date
       AND    'GLOBAL'                 = pn.name_type(+)
AND    poh.po_header_id         = pol.po_header_id
AND    pol.po_line_id           = pda.po_line_id
AND    poh.req_bu_id            = hou.organization_id
AND    pol.category_id          = mcb.category_id
AND    mcb.category_id          = mct.category_id
AND    mct.LANGUAGE             = userenv('LANG')
AND    pol.line_type_id         = pltb.line_type_id
AND    pltb.line_type_id        = pltt.line_type_id
AND    pltt.LANGUAGE            = userenv('LANG')
AND    pda.deliver_to_person_id = ppf2.person_id
AND    TRUNC(sysdate) between nvl(ppf2.effective_start_date, sysdate - 1)AND nvl(ppf2.effective_end_date, sysdate + 1)
AND    ppf2.person_id          = per2.person_id
AND    per2.person_id          = per_name2.person_id
AND    per_name2.name_type     = 'GLOBAL'
AND    pov.change_order_status = 'PENDING APPROVAL'
AND    pov.approval_instance_id=wf.compositeinstanceid
AND    wf.state                ='ASSIGNED'
AND    wf.assignees is not null
AND    wf.workflowpattern not in ('AGGREGATION'
                                , 'FYI')
       -- AND    (
       -- LOWER(assigneesdisplayname) LIKE '%'
       -- ||LOWER(:Assignee)
       -- ||'%'
       -- OR :Assignee is null)
AND    (
         CASE
         WHEN
           pov.co_num is not null
         Then
           LOWER(poh.segment1
           ||' ('
           ||pov.co_num
           ||')')
         ELSE
           LOWER(poh.segment1)
         END LIKE '%'
         ||LOWER(:Document)
         ||'%'
         OR :Document is null)
AND    (
         poh.type_lookup_code = :Document_Type
         OR :Document_Type is null)
AND    (
         hou.name IN (:P_Bu_Name)
         OR Coalesce(:P_Bu_Name, NULL) IS NULL )
AND    poh.segment1='USPS501-86'