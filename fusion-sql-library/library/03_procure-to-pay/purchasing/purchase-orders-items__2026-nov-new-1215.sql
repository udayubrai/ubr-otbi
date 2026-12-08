-- ============================================================
-- REPORT  : Purchase Orders Items (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : CST_TRANSACTIONS, EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, PO_HEADERS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1215.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         /*+ MATERIALIZE PARALLEL(ct 8) PARALLEL(i 8) */
         ct.transaction_id      AS transaction_id
       , MAX(i.item_number)     AS item_number
       , MAX(i.description)     AS item_description
       , MAX(pov.category_name) AS category_name
       , MAX(pov.po_number)     AS po_number
FROM     cst_transactions       ct
       , egp_system_items_vl    i
       , (
                SELECT
                       pha.segment1                   AS po_number
                     , pol.item_id                    AS inventory_item_id
                     , posp.inventory_organization_id AS organization_id
                     , mcv.category_name              AS category_name
                FROM   po_headers_all                 pha
                     , po_lines_all                   pol
                     , po_system_parameters_all       posp
                     , egp_categories_vl              mcv
                WHERE  pol.po_header_id   = pha.po_header_id
                AND    posp.prc_bu_id     = pha.prc_bu_id
                AND    mcv.category_id(+) = pol.category_id ) pov
WHERE    1=1
AND i.organization_id        = ct.inventory_org_id
AND      i.inventory_item_id      = ct.inventory_item_id
AND      pov.po_number(        +) = ct.TXN_SOURCE_REF_DOC_NUMBER
AND      pov.inventory_item_id(+) = ct.inventory_item_id
         -- AND    pov.organization_id(+)   = ct.inventory_org_id
AND      pov.po_number IN ( '329213')
AND i.item_number='403-4400'
GROUP BY ct.transaction_id
------------------
SELECT
       pha.segment1                   AS po_number
     , pol.item_id                    AS inventory_item_id
     , posp.inventory_organization_id AS organization_id
     , mcv.category_name              AS category_name
FROM   po_headers_all                 pha
     , po_lines_all                   pol
     , po_system_parameters_all       posp
     , egp_categories_vl              mcv
WHERE  pol.po_header_id   = pha.po_header_id
AND    posp.prc_bu_id     = pha.prc_bu_id
AND    mcv.category_id(+) = pol.category_id
AND    pha.segment1       ='329213'