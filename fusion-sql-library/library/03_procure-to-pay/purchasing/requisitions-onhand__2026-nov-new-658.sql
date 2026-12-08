-- ============================================================
-- REPORT  : Requisitions Onhand (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, FND_LOOKUP_VALUES_VL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_ORGANIZATION_DEFINITIONS_V, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL
-- PARAMS  : :P_ORGANIZATION_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 658.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : requisitions, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       esib.item_number
     , esit.description
     ,
       --flv.meaning      as  make_buy,
       iodv.organization_name
     , esib.min_minmax_quantity  AS minimum_qty
     , esib.max_minmax_quantity  AS maximum_qty
     , ioqd.transaction_quantity AS onhand_qty
     , (
              SELECT
                     meaning
              FROM   fnd_lookup_values_vl
              WHERE  lookup_type = 'INV_MATERIAL_PLANNING'
              AND    lookup_code = esib.inventory_planning_code
              AND    ROWNUM      = 1 ) inventory_planning_method
     , pha.segment1                    "PO Number"
     , pod.QUANTITY_ORDERED            distribution_qty
     , pla.quantity                    scheduled_po_quantity
     , (
              SELECT
                     prla.quantity               qty
              FROM   por_requisition_headers_all prha
                   , por_requisition_lines_all   prla
                   , por_req_distributions_all   prda
              WHERE  prha.requisition_header_id = prla.requisition_header_id
              AND    prla.requisition_line_id   = prda.requisition_line_id
              AND    prda.distribution_id       = pod.req_distribution_id
              AND    pod.po_header_id           = pha.po_header_id
              --and pha.segment1='USGS113'
       ) req_qty
     , pla.line_num
FROM   po_headers_all                 pha
     , po_lines_all                   pla
     , po_distributions_all           pod
     , po_line_locations_all          poll
     , egp_system_items_b             esib
     , egp_system_items_tl            esit
     , inv_org_parameters             iop
     , inv_organization_definitions_v iodv
     , (
                SELECT
                         SUM(ioqd.transaction_quantity) AS transaction_quantity
                       , ioqd.inventory_item_id
                       , ioqd.organization_id
                FROM     inv_onhand_quantities_detail ioqd
                GROUP BY ioqd.inventory_item_id
                       , ioqd.organization_id ) ioqd
WHERE  1 = 1
       --AND pha.segment1 IN ( 'USGS113', 'USGS7' )
AND    pha.po_header_id                = pla.po_header_id
AND    pla.po_line_id                  = pod.po_line_id
AND    pod.line_location_id            = poll.line_location_id
AND    pla.po_header_id                = poll.po_header_id
AND    pla.item_id                     = esib.inventory_item_id
AND    pod.destination_organization_id = esib.organization_id
AND    esib.inventory_item_id          = esit.inventory_item_id
AND    esib.organization_id            = esit.organization_id
AND    esib.organization_id            = iop.organization_id
AND    iop.organization_id             = iodv.organization_id
AND    esib.inventory_item_id          = ioqd.inventory_item_id (+)
AND    esib.organization_id            = ioqd.organization_id (  +)
AND    esit.language                   = 'US'
AND
       (
              SELECT
                     meaning
              FROM   fnd_lookup_values_vl
              WHERE  lookup_type = 'INV_MATERIAL_PLANNING'
              AND    lookup_code = esib.inventory_planning_code
              AND    ROWNUM      = 1 ) = 'Min-max planning'
AND    pha.document_status             = 'OPEN'
       -- AND pod.req_distribution_id IS NOT NULL
	   AND    (
                     (
                       iodv.organization_name ) IN (:P_organization_name)
                     OR COALESCE (:P_organization_name,NULL) IS NULL )