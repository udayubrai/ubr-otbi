-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_ITEM_ATTRIBUTES_VL, EGP_SYSTEM_ITEMS_VL, HR_ORGANIZATION_UNITS_F_TL, HZ_PARTIES, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_ITEM_NUMBER, :P_YEAR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1081.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* ==========================================================================
Report        : RSPO ACOP Balances
Client        : Krusteaz
Delivery      : BI Publisher (Custom ESS Job)
Parameters    : :P_YEAR            (Calendar Year, optional)
:P_CERTIFICATION   (Certification / RSPO Type, optional)
:P_ITEM_NUMBER     (Item Number, optional)
==========================================================================
/*************************************************************************
Change History:
************************************************************************
** Ver   Date           Author        Description
** --   --------       -------        -------------------------------
** 1    09/21/26        Uday        Initial Version 1.0
**************************************************************************
========================================================================== */
SELECT
         TO_CHAR(rt.transaction_date, 'YYYY') AS year
       -- ,
         -- CASE
         -- WHEN
           -- eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Required)'
           -- AND UPPER(hou_tl.name) LIKE '%RSPO'
         -- THEN
           -- 'RSPO MB'
         -- WHEN
           -- eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Required)'
           -- AND UPPER(hou_tl.name) NOT LIKE '%RSPO'
         -- THEN
           -- 'Non-RSPO'
         -- WHEN
           -- eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Not Required)'
         -- THEN
           -- 'RSPO MB'
         -- WHEN
           -- eia_tl.attribute_value = 'Conventional Palm'
         -- THEN
           -- 'RSPO'
         -- WHEN
           -- eia_tl.attribute_value = 'RSPO Segregated'
         -- THEN
           -- 'RSPO Segregated'
         -- ELSE
           -- 'Non-RSPO'
         -- END AS rspo_type
       , esi_b.item_number AS item_name_sku
       , esi_b.description AS item_description
       -- , SUM(
           -- CASE
           -- WHEN
             -- rt.transaction_type = 'RECEIVE'
           -- THEN
             -- NVL(rt.primary_quantity, 0)
           -- WHEN
             -- rt.transaction_type = 'RETURN TO RECEIVING'
           -- THEN
             -- -1 * NVL(rt.primary_quantity, 0)
           -- ELSE
             -- 0
           -- END ) AS gross_mt_of_sku
       -- , SUM(
           -- CASE
           -- WHEN
             -- rt.transaction_type = 'RECEIVE'
           -- THEN
             -- NVL(rt.primary_quantity, 0)
           -- WHEN
             -- rt.transaction_type = 'RETURN TO RECEIVING'
           -- THEN
             -- -1 * NVL(rt.primary_quantity, 0)
           -- ELSE
             -- 0
           -- END ) * NVL(palm_pct.pct_of_palm, 0) AS sku_palm_mt
FROM     rcv_transactions rt
       , rcv_shipment_lines rsl
       , rcv_shipment_headers rsh
       , po_headers_all pha
       , po_lines_all pla
       , po_line_locations_all pll
       , po_distributions_all pda
       , hz_parties sup
       , hr_organization_units_f_tl hou_tl
       , egp_system_items_vl esi_b
       -- , egp_system_items_ esi_tl
       , egp_item_attributes_VL eia_b
       -- , egp_item_attributes_tl eia_tl
       -- , (
                -- SELECT
                       -- NULL AS assembly_item_id
                     -- , NULL AS organization_id
                     -- , NULL AS pct_of_palm
                -- FROM   dual
                -- WHERE  1 = 0 ) palm_pct
WHERE    rt.shipment_line_id = rsl.shipment_line_id (+)
AND      rsl.shipment_header_id = rsh.shipment_header_id (+)
AND      rsl.po_distribution_id = pda.po_distribution_id (+)
AND      pda.line_location_id = pll.line_location_id (+)
AND      pll.po_line_id = pla.po_line_id (+)
AND      pla.po_header_id = pha.po_header_id (+)
AND      pha.vendor_id = sup.party_id (+)
AND      pll.ship_to_organization_id = hou_tl.organization_id (+)
AND      hou_tl.language (+) = 'US'
AND      pla.item_id = esi_b.inventory_item_id (+)
-- AND      esi_b.organization_id = esi_tl.organization_id (+)
-- AND      esi_b.inventory_item_id = esi_tl.inventory_item_id (+)
-- AND      esi_tl.language (+) = 'US'
AND      esi_b.inventory_item_id = eia_b.inventory_item_id (+)
AND      eia_b.attribute_code (+) = 'SUSTAINABILITY'
-- AND      eia_b.item_attribute_id = eia_tl.item_attribute_id (+)
-- AND      eia_tl.language (+) = 'US'
-- AND      esi_b.inventory_item_id = palm_pct.assembly_item_id (+)
-- AND      esi_b.organization_id = palm_pct.organization_id (+)
-- AND      eia_tl.attribute_value IN ( 'RSPO MB (KCO Mass Balance Not Required)'
                                   -- , 'RSPO MB (KCO Mass Balance Required)'
                                   -- , 'RSPO Segregated'
                                   -- , 'Conventional Palm' )
AND      rt.transaction_type IN ('RECEIVE'
                               , 'RETURN TO RECEIVING')
AND      (
           :P_YEAR IS NULL
           OR TO_CHAR(rt.transaction_date, 'YYYY') = :P_YEAR )
-- AND      (
           -- :P_CERTIFICATION IS NULL
           -- OR :P_CERTIFICATION = 'All'
           -- OR
           -- CASE
           -- WHEN
             -- eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Required)'
             -- AND UPPER(hou_tl.name) LIKE '%RSPO'
           -- THEN
             -- 'RSPO MB'
           -- WHEN
             -- eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Required)'
             -- AND UPPER(hou_tl.name) NOT LIKE '%RSPO'
           -- THEN
             -- 'Non-RSPO'
           -- WHEN
             -- eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Not Required)'
           -- THEN
             -- 'RSPO MB'
           -- WHEN
             -- eia_tl.attribute_value = 'Conventional Palm'
           -- THEN
             -- 'RSPO'
           -- WHEN
             -- eia_tl.attribute_value = 'RSPO Segregated'
           -- THEN
             -- 'RSPO Segregated'
           -- ELSE
             -- 'Non-RSPO'
           -- END = :P_CERTIFICATION )
AND      (
           :P_ITEM_NUMBER IS NULL
           OR :P_ITEM_NUMBER = 'All'
           OR esi_b.item_number = :P_ITEM_NUMBER )
-- GROUP BY TO_CHAR(rt.transaction_date, 'YYYY')
       -- ,
         -- CASE
         -- WHEN
           -- eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Required)'
           -- AND UPPER(hou_tl.name) LIKE '%RSPO'
         -- THEN
           -- 'RSPO MB'
         -- WHEN
           -- eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Required)'
           -- AND UPPER(hou_tl.name) NOT LIKE '%RSPO'
         -- THEN
           -- 'Non-RSPO'
         -- WHEN
           -- eia_tl.attribute_value = 'RSPO MB (KCO Mass Balance Not Required)'
         -- THEN
           -- 'RSPO MB'
         -- WHEN
           -- eia_tl.attribute_value = 'Conventional Palm'
         -- THEN
           -- 'RSPO'
         -- WHEN
           -- eia_tl.attribute_value = 'RSPO Segregated'
         -- THEN
           -- 'RSPO Segregated'
         -- ELSE
           -- 'Non-RSPO'
         -- END
       -- , esi_b.item_number
       -- , esi_b.description
ORDER BY 1
       , 3
       , 2