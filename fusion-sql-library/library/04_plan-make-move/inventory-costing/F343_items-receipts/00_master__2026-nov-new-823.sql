-- ============================================================
-- REPORT  : Items Receipts (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_STD_COST_DETAILS, CST_STD_COSTS, EGP_SYSTEM_ITEMS_VL, HR_ORG_UNIT_CLASSIFICATIONS_X, INV_ORGANIZATION_DEFINITIONS_V
-- PARAMS  : :P_FROM_DATE, :P_ITEM, :P_LOT, :P_ORGCODE, :P_REASON, :P_REASON_DESC, :P_SUBINV, :P_TO_DATE, :P_TRXTYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 823.sql (last saved 2026-11-25)
-- FAMILY  : F343 (master)
-- TAGS    : items, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===============================================================================================================================*
|                   			Inventory Adjustment Detail report                  	 |
|-------------------------------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 							|
|-------------------------------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 							|
|--------------------- |------------------ |------------------------------------------------------------------------------------|
| 06 Oct 2025    		| Prinal R     | Creation of the report as per the   spec document	         							|
| 26 Nov 2025           |Chinmayee K   | Modified the transaction date column ,and added outer join for caov 				 	|
| 06 Jun 2026           |Uday		   | Added Reason description															 	|
|                                                                                          										|
*===============================================================================================================================*
*/
SELECT
       *
FROM   ( WITH invadjust AS
       (
                SELECT
                         --  esib.organization_id,
                         --esib.inventory_item_id,
                         iodv.organization_code
                       , iodv.organization_name
                       , iodv.organization_code
                         ||' - '
                         ||iodv.organization_name Org_Code_Name
                       , esib.item_number
                       , esib.description                                                                                           item_description
                       , to_char(from_tz(CAST(imt.transaction_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST', 'YYYY/MM/DD HH:MM:SS') transaction_date
                         --added by chinmayee k
                         --to_char(imt.transaction_date, 'YYYY/MM/DD HH:MM:SS') transaction_date,
                       , igd.DESCRIPTION       reason_Desc ----Added on 05-Jun-2026
                       , igd.SEGMENT1          reason_code
                       , iln.lot_number        lot
                       , imt.subinventory_code subinventory
                       , ittt.transaction_type_name
                       , uomc.unit_of_measure                              transaction_uom
                       , nvl(imt.transaction_quantity, 0)                  trx_quantity
                       , nvl(SUM(caov.unit_cost),esib.LIST_PRICE_PER_UNIT) unit_cost
                       , imt.transaction_date                              txn_date
                       , imt.transaction_id
                FROM     inv_organization_definitions_v iodv
                       , hr_org_unit_classifications_x  hou
                       , egp_system_items_vl            esib
                       , (
                                  SELECT
                                           round(unit_cost, 4) unit_cost
                                         , inventory_item_id
                                         , organization_id
                                  FROM     cst_std_costs        ctc
                                         , cst_std_cost_details cscd
                                  WHERE    1               = 1
                                  AND      ctc.std_cost_id = cscd.std_cost_id
                                  GROUP BY unit_cost
                                         , inventory_item_id
                                         , organization_id ) caov
                       , inv_material_txns                   imt
                       , inv_transaction_types_tl            ittt
                       , inv_generic_dispositions            igd
                       , inv_transaction_lot_numbers         iln
                       , inv_units_of_measure_vl             uomc
                WHERE    1                         = 1
                AND      iodv.organization_id      = hou.organization_id
                AND      hou.classification_code   = 'INV'
                AND      hou.status                = 'A'
                AND      iodv.organization_id      = esib.organization_id
                AND      esib.inventory_item_id    = caov.inventory_item_id(+)----(Outer join beacuse some of the records doesn't have cost)
                AND      esib.organization_id      = caov.organization_id(  +)
                AND      esib.inventory_item_id    = imt.inventory_item_id
                AND      esib.organization_id      = imt.organization_id
                AND      imt.transaction_type_id   = ittt.transaction_type_id
                AND      ittt.language             ='US'
                AND      imt.transaction_source_id = igd.disposition_id
                AND      imt.organization_id       = igd.organization_id
                AND      esib.organization_id      = iln.organization_id
                AND      esib.inventory_item_id    = iln.inventory_item_id
                AND      imt.transaction_id        = iln.transaction_id
                AND      ittt.transaction_type_name IN ( 'Account Alias Issue'
                                                       , 'Account Alias Receipt' )
                AND      imt.transaction_uom = uomc.uom_code(+)
                         --AND iodv.organization_code = 'KS125'
                         --AND esib.item_number = '754-0012'
                         -- AND iln.lot_number = 'KR100120925-120901'
                GROUP BY
                         -- esib.organization_id,
                         -- esib.inventory_item_id,
                         iodv.organization_code
                       , iodv.organization_name
                       , esib.item_number
                       , esib.description
                       , imt.transaction_date
                       , igd.DESCRIPTION
                       , igd.SEGMENT1
                       , iln.lot_number
                       , imt.subinventory_code
                       , ittt.transaction_type_name
                       , uomc.unit_of_measure
                       , imt.transaction_quantity
                       , imt.transaction_id
                       , esib.LIST_PRICE_PER_UNIT )
SELECT
       invadjust.*
     , round((invadjust.trx_quantity * invadjust.unit_cost), 4) total_cost
FROM   invadjust
WHERE  1 = 1
AND    (
         invadjust.Org_Code_Name IN ( :p_orgcode )
         OR least(:p_orgcode) IS NULL ) --Inventory Organization
AND    (
         invadjust.subinventory IN ( :p_subinv )
         OR least(:p_subinv) IS NULL ) --Subinventory
AND    (
         invadjust.item_number IN ( :p_item )
         OR least(:p_item) IS NULL ) --Item Number
AND    (
         invadjust.reason_code IN ( :p_reason )
         OR least(:p_reason) IS NULL ) --Reason Code
AND    (
         invadjust.reason_Desc IN ( :p_reason_Desc )
         OR least(:p_reason_Desc) IS NULL ) --Reason Desc Added on 05-Jun-2026
AND    (
         invadjust.transaction_type_name IN ( :p_trxtype )
         OR least(:p_trxtype) IS NULL ) --Transaction Type
AND    (
         invadjust.lot IN ( :p_lot )
         OR least(:p_lot) IS NULL ) --Lot	
AND    (
         (
           trunc(from_tz(CAST(invadjust.transaction_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST')     >= nvl(:p_from_date, trunc(from_tz(CAST(invadjust.transaction_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
           AND trunc(from_tz(CAST(invadjust.transaction_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_to_date, trunc(from_tz(CAST(invadjust.transaction_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST')) )
         OR :p_from_date IS NULL )
   )