-- ============================================================
-- REPORT  : Employees Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, FUN_FIN_BUSINESS_UNITS_V, HZ_PARTIES, INV_UNITS_OF_MEASURE_VL, PER_PERSON_NAMES_F, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_TYPES_B, PO_LINES_ALL, POZ_SUPPLIERS, RCV_TRANSACTIONS
-- PARAMS  : :P_BUYER, :P_FROM_DATE, :P_ITEM_NUMBER, :P_RECEIVED_FROM, :P_RECEIVED_TO, :P_SUPPLIER, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 407.sql (last saved 2026-11-25)
-- FAMILY  : F320 (variant)
-- TAGS    : employees, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
Report Name: VM - Supplier Performance Report
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date            Programmer    Description
--* ----------     ------------  ----------------------------------------------------------------*
--* 22 Jan 2026  Uday Bhasker     Added BU Name as per IA-2324
--*----------------------------------------------------------------------------------------------*
*/
SELECT
         hp.party_name supplier
       , pha.segment1  "PO Number"
       , (
                SELECT
                       ppnf.display_name
                FROM   per_person_names_f ppnf
                WHERE  1              = 1
                AND    ppnf.name_type = 'GLOBAL'
                AND    ppnf.person_id = pha.agent_id ) buyer
       , pla.line_num
       , pla.item_description
       , ium.unit_of_measure
       , esib.item_number
       , pltb.line_type_code
       , SUM(poll.quantity) ordered_qty
       , SUM(rt.quantity)   received_quantity
         -- , to_char(poll.need_by_date, 'mm/dd/yy')  requested_date
       , poll.need_by_date requested_date
         -- , to_char(poll.promised_date, 'mm/dd/yy') promised_date
       , poll.promised_date   promised_date
       , poll.schedule_status status
       , pla.po_line_id
         -- , to_char(rt.transaction_date, 'mm/dd/yy') delivery_date
       , rt.transaction_date delivery_date
       , (
           CASE
           WHEN
             rt.transaction_date > nvl(poll.promised_date, poll.need_by_date)
           THEN
             'NO'
           ELSE
             'YES'
           END ) otd
       , (
           CASE
           WHEN
             SUM(rt.quantity)        >= SUM(poll.quantity)
             AND rt.transaction_date <= nvl(poll.promised_date, poll.need_by_date)
           THEN
             'YES'
           ELSE
             'NO'
           END ) otif
       , rt.transaction_type
       , bu_Prc.bu_name           Procurement_BU --Added on 22 Jan 2026
FROM     poz_suppliers            ps
       , hz_parties               hp
       , po_headers_all           pha
       , po_lines_all             pla
       , po_line_types_b          pltb
       , po_distributions_all     pod
       , po_line_locations_all    poll
       , egp_system_items_b       esib
       , inv_units_of_measure_vl  ium
       , rcv_transactions         rt
       , fun_fin_business_units_v bu_Prc
WHERE    1                               = 1
AND      ps.party_id                     = hp.party_id
AND      ps.vendor_id                    = pha.vendor_id
AND      pha.po_header_id                = pla.po_header_id
AND      pla.line_type_id                = pltb.line_type_id
AND      pla.po_line_id                  = pod.po_line_id
AND      pod.line_location_id            = poll.line_location_id
AND      pla.item_id                     = esib.inventory_item_id (+)
AND      pod.destination_organization_id = esib.organization_id (  +)
AND      pla.po_header_id                = poll.po_header_id
AND      poll.prc_bu_id                  = bu_Prc.bu_id--Added on 22 Jan 2026
AND      poll.shipping_uom_code          = ium.uom_code
AND      pha.po_header_id                = rt.po_header_id
AND      pla.po_line_id                  = rt.po_line_id
AND      poll.line_location_id           = rt.po_line_location_id
AND      rt.transaction_type             = 'RECEIVE'
         -- AND rt.destination_type_code IN( 'RECEIVING', 'EXPENSE' )
AND      (
           hp.party_name IN ( :p_supplier )
           OR least(:p_supplier) IS NULL )
AND      (
           esib.item_number IN ( :p_item_number )
           OR least(:p_item_number) IS NULL )
AND      (
           (
                  SELECT
                         ppnf.display_name
                  FROM   per_person_names_f ppnf
                  WHERE  1              = 1
                  AND    ppnf.name_type = 'GLOBAL'
                  AND    ppnf.person_id = pha.agent_id ) IN ( :p_buyer )
           OR least(:p_buyer) IS NULL )
AND      (
           (
             trunc(nvl(poll.promised_date, poll.need_by_date))     >= nvl(:p_from_date, trunc(nvl(poll.promised_date, poll.need_by_date)))
             AND trunc(nvl(poll.promised_date, poll.need_by_date)) <= nvl(:p_to_date, trunc(nvl(poll.promised_date, poll.need_by_date))) )
           OR :p_from_date IS NULL )
AND      (
           (
             trunc(rt.transaction_date)     >= nvl(:p_received_from, trunc(rt.transaction_date))
             AND trunc(rt.transaction_date) <= nvl(:p_received_to, trunc(rt.transaction_date)) )
           OR :p_received_from IS NULL )
         -- AND      (
         -- bu_Prc.bu_name IN (:P_Procurement_BU )
         -- OR COALESCE(:P_Procurement_BU, NULL) IS NULL ) --Added on 22 Jan 2026
GROUP BY hp.party_name
       , pha.segment1
       , pha.agent_id
       , pla.line_num
       , pla.item_description
       , ium.unit_of_measure
       , esib.item_number
       , pltb.line_type_code
       , poll.need_by_date
       , poll.promised_date
       , poll.schedule_status
       , pla.po_line_id
       , rt.transaction_date
       , rt.transaction_type
       , bu_Prc.bu_name--Added on 22 Jan 2026
ORDER BY pha.segment1 ASC
       , pla.line_num ASC