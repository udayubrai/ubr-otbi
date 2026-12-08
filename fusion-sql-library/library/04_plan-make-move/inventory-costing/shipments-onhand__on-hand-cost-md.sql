-- ============================================================
-- REPORT  : Shipments Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ATTR_ONHAND_VALUATIONS, CST_COST_BOOKS_VL, CST_COST_ORGS_V, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_VL, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, INV_ITEM_LOCATIONS, INV_ITEM_SUB_INVENTORIES, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS, INV_SECONDARY_INVENTORIES, INV_UNITS_OF_MEASURE_ALL_VL, MSC_INSTANCE_ORGS, MSC_SAFETY_STOCK_TXNS, MSC_SYSTEM_ITEMS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_AS_OF_DATE, :P_ITEM_NUMBER, :P_ORG_CODE, :P_SUBINV_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : on_hand_cost_MD.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date             Programmer      Change Req#  Description
--* ----------      ------------     ----------   -------------------------------------------------------*
--* 25 April 2023    Uday Bhaskar        
--*----------------------------------------------------------------------------------------------*
 WITH 
     total_avail AS
     (
              SELECT
                       inventory_item_id
                     , organization_id
                     , SUM(transaction_quantity)         AS TR_QTY
                     , SUM(primary_transaction_quantity) AS PTR_QTY
              FROM
                       INV_ONHAND_QUANTITIES_DETAIL
              GROUP BY
                       inventory_item_id
                     , organization_id
     )
   , res_avail AS
     (
              SELECT
                       inventory_item_id
                     , organization_id
                     , SUM(RESERVATION_QUANTITY) AS TR_QTY_B
              FROM
                       INV_RESERVATIONS
              GROUP BY
                       inventory_item_id
                     , organization_id
     )
   , sub_avail AS
     (
              SELECT
                       inventory_item_id
                     , organization_id
                     , SUM(transaction_quantity) AS TR_QTY_C
              FROM
                       INV_ONHAND_QUANTITIES_DETAIL
              WHERE
                       subinventory_code IN
                       (
                              SELECT
                                     SECONDARY_INVENTORY_NAME
                              FROM
                                     INV_SECONDARY_INVENTORIES
                              WHERE
                                     reservable_type = '2'
                       )
              GROUP BY
                       inventory_item_id
                     , organization_id  
     )
	, itemcost AS
    (
      SELECT
                caov.inventory_item_id
              , caov.inventory_org_id
	          , subinventory_code 
	          , locator_id 
	          , val_unit_id
	          , cost_book_id
	          , COST_ORG_ID
	          , trunc(sysdate) as_of_date 
              , sum(caov.quantity_onhand) quantity
              , round(avg(caov.vu_unit_cost),2) unit_cost
	          , UOM_CODE
			  , CURRENCY_CODE
       FROM
        cst_attr_onhand_valuations caov
	   
      WHERE
          1=1
	        AND
                       (
                                COALESCE(:p_subinv_code, NULL) IS NULL
                                OR caov.subinventory_code IN (:p_subinv_code)
						)
        AND TRUNC(
		       NVL(:p_as_of_date,SYSDATE)) BETWEEN caov.start_date AND caov.end_date 
                  
 
GROUP BY
       caov.inventory_org_id
     , caov.inventory_item_id	 
	 , subinventory_code   
	 , locator_id	  
	 , val_unit_id
	 , cost_book_id
	 , COST_ORG_ID
	 , UOM_CODE
	 , CURRENCY_CODE
)
-- Main Query starts MQ--------
SELECT
         "ID"
       , "ORGANIZATION_CODE"
       , "ITEM_NUMBER"
       , "ITEM_DESCRIPTION"
       , "BULK_PICKED_FLAG"
       , "ITEM_CLASS_CODE"
       , "ITEM_CLASS_DESCRIPTION"
       , "LIFECYCLE_PHASE"
       , "ONHAND_QUANTITY"
       , item_uom_code
       , "INVENTORY_VALUE"
       , item_unit_cost
       , "WAREHOUSE"
       , "BIN"
       , "LAST_PURCHASE"
       , "LAST_MOVE"
       , "LAST_MOVE_QTY"
       , "AGING"
       , "LAST_ADD"
       , GREATEST("MAX_QTY", "SAFE_STOCK") AS "MAX_QTY"
       , "SAFE_STOCK"
       , "MAX_QTY"                                                      AS original_max_qty
       , ( NVL(lsmaster.sd_demand, 0) + NVL(lsmaster."SAFE_STOCK", 0) ) AS "DEMAND_QTY"
       , TOTAL_PTR_QTY
       , AVAIL_TO_TXT
       , AVAIL_TO_RESERVE
	   , "ITEM_STATUS"
	   , NVL(:p_as_of_date,SYSDATE) as_of_date
	   , CURRENCY_CODE
        
FROM
         (
                SELECT
                       iop.organization_code "ORGANIZATION_CODE" --org_code
                     , iop.organization_code ||
                       '-'                   ||
                       i."ITEM_NUMBER"       ||
                              itmc.subinventory_code AS "ID"
                     , i.item_number               AS "ITEM_NUMBER"
                     , i.description "ITEM_DESCRIPTION"
                     , DECODE(NVL(i."WIP_SUPPLY_TYPE", 0)
                                   , 4, 'Y'
                                   , 'N') AS "BULK_PICKED_FLAG"
                     , itmc.quantity "ONHAND_QUANTITY"
                     , itmc.subinventory_code                AS "WAREHOUSE"
                     , ROUND(itmc.quantity * itmc.unit_cost,5) AS "INVENTORY_VALUE"
                     , itmc.unit_cost                        item_unit_cost
                     , itmc.CURRENCY_CODE                        CURRENCY_CODE
					 , inv_uom.UNIT_OF_MEASURE             AS "ITEM_UOM_CODE"
					 , egp_status.INVENTORY_ITEM_STATUS_NAME AS "ITEM_STATUS"
                     , ccov.cost_org_name                  corg
                     , ccbv.cost_book_code                 cbook
                     , cvuv.val_unit_code                  valunit
                     , i.attribute1                        revcogs
                     , i.GLOBAL_ATTRIBUTE1                 imodel  
                     , iclass.item_class_name
                     , iclass."ITEM_CLASS_CODE"      AS "ITEM_CLASS_CODE"
                     , iclass."DESCRIPTION"          AS "ITEM_CLASS_DESCRIPTION"
                     , i."CURRENT_PHASE_CODE"       AS "LIFECYCLE_PHASE"
                     , cvsb.VAL_STRUCTURE_TYPE_CODE Val_str_type    
                     , (
                              SELECT
                                     NVL(iil.segment1, iil.description)
                              FROM
                                     inv_item_locations iil
                              WHERE
                                     iil.inventory_location_id (+) = itmc.locator_id
                                     AND iil.organization_id (+)   = itmc.inventory_org_id
                       )
                       AS "BIN"
                     , (
                              SELECT
                                     transaction_date
                              FROM
                                     (
                                                  SELECT
                                                               imt.organization_id
                                                             , imt.inventory_item_id
                                                             , imt.transaction_date
                                                             , ROW_NUMBER() OVER(PARTITION BY imt.organization_id, imt.inventory_item_id ORDER BY
                                                                                 imt.organization_id, imt.inventory_item_id, imt.transaction_id DESC ) AS rownumber
                                                  FROM
                                                               inv_material_txns imt
                                                  WHERE
                                                               1                         = 1
                                                               AND imt.organization_id   = iop.organization_id
                                                               AND imt.inventory_item_id = itmc.inventory_item_id
                                                               AND imt.transaction_type_id IN (18
                                                                                             , 12
                                                                                             , 15
                                                                                             , 44
                                                                                             , 61)
                                     )
                              WHERE
                                     1             = 1
                                     AND rownumber = 1
                       )
                       AS "LAST_PURCHASE"
                     , (
                              SELECT 
                                     transaction_date
                              FROM
                                     (
                                                  SELECT
                                                               imt.organization_id
                                                             , imt.inventory_item_id
                                                             , imt.transaction_date
                                                             , imt.transaction_quantity
                                                             , ROW_NUMBER() OVER(PARTITION BY imt.organization_id, imt.inventory_item_id ORDER BY
                                                                                 imt.organization_id, imt.inventory_item_id, imt.transaction_id DESC ) AS rownumber
                                                  FROM
                                                               inv_material_txns imt
                                                  WHERE
                                                               1                         = 1
                                                               AND imt.organization_id   = iop.organization_id
                                                               AND imt.inventory_item_id = itmc.inventory_item_id
                                                               AND imt.transaction_type_id IN (3
                                                                                             , 7
                                                                                             , 31
                                                                                             , 33
                                                                                             , 34
                                                                                             , 35
                                                                                             , 51
                                                                                             , 52
                                                                                             , 53
                                                                                             , 54
                                                                                             , 63
                                                                                             , 21)
                                     )
                              WHERE
                                     1             = 1
                                     AND rownumber = 1
                       )
                       AS "LAST_MOVE"
                     , (
                              SELECT
                                     transaction_quantity
                              FROM
                                     (
                                                  SELECT
                                                               imt.organization_id
                                                             , imt.inventory_item_id
                                                             , imt.transaction_date
                                                             , imt.transaction_quantity
                                                             , ROW_NUMBER() OVER(PARTITION BY imt.organization_id, imt.inventory_item_id ORDER BY
                                                                                 imt.organization_id, imt.inventory_item_id, imt.transaction_id DESC ) AS rownumber
                                                  FROM
                                                               inv_material_txns imt
                                                               
                                                  WHERE
                                                               1                         = 1
                                                               AND imt.organization_id   = iop.organization_id
                                                               AND imt.inventory_item_id = itmc.inventory_item_id
                                                               AND imt.transaction_type_id IN (3
                                                                                             , 7
                                                                                             , 31
                                                                                             , 33
                                                                                             , 34
                                                                                             , 35
                                                                                             , 51
                                                                                             , 52
                                                                                             , 53
                                                                                             , 54
                                                                                             , 63
                                                                                             , 21) 
                                     )
                              WHERE
                                     1             = 1
                                     AND rownumber = 1
                       )
                       AS "LAST_MOVE_QTY"
                     , NVL(
                            (
                                   SELECT
                                          ( TRUNC(SYSDATE) - TRUNC(transaction_date) )
                                   FROM
                                          (
                                                       SELECT
                                                                    imt.organization_id
                                                                  , imt.inventory_item_id
                                                                  , imt.transaction_date
                                                                  , imt.transaction_quantity
                                                                  , ROW_NUMBER() OVER(PARTITION BY imt.organization_id, imt.inventory_item_id ORDER BY
                                                                                      imt.organization_id, imt.inventory_item_id, imt.transaction_id DESC ) AS rownumber
                                                       FROM
                                                                    inv_material_txns imt
                                                                 
                                                       WHERE
                                                                    1                         = 1
                                                                    AND imt.organization_id   = iop.organization_id
                                                                    AND imt.inventory_item_id = itmc.inventory_item_id
                                                                    AND imt.transaction_type_id IN (3
                                                                                                  , 7
                                                                                                  , 31
                                                                                                  , 33
                                                                                                  , 34
                                                                                                  , 35
                                                                                                  , 51
                                                                                                  , 52
                                                                                                  , 53
                                                                                                  , 54
                                                                                                  , 63
                                                                                                  , 21) 
                                          )
                                   WHERE
                                          1             = 1
                                          AND rownumber = 1
                           )
                           , (
                                  SELECT
                                         ( TRUNC(SYSDATE) - TRUNC(transaction_date) )
                                  FROM
                                         (
                                                      SELECT
                                                                   imt.organization_id
                                                                 , imt.inventory_item_id
                                                                 , imt.transaction_date
                                                                 , ROW_NUMBER() OVER(PARTITION BY imt.organization_id, imt.inventory_item_id ORDER BY
                                                                                     imt.organization_id, imt.inventory_item_id, imt.transaction_id DESC ) AS rownumber
                                                      FROM
                                                                   inv_material_txns imt
                                                      WHERE
                                                                   1                         = 1
                                                                   AND imt.organization_id   = iop.organization_id
                                                                   AND imt.inventory_item_id =itmc.inventory_item_id
                                                                   AND imt.transaction_type_id IN (18
                                                                                                 , 12
                                                                                                 , 15
                                                                                                 , 44
                                                                                                 , 61) 
                                         )
                                  WHERE
                                         1             = 1
                                         AND rownumber = 1
                           )
                           ) AS "AGING"
                     , (
                              SELECT
                                     transaction_date
                              FROM
                                     (
                                                  SELECT
                                                               imt.organization_id
                                                             , imt.inventory_item_id
                                                             , imt.transaction_date
                                                             , ROW_NUMBER() OVER(PARTITION BY imt.organization_id, imt.inventory_item_id ORDER BY
                                                                                 imt.organization_id, imt.inventory_item_id, imt.transaction_id DESC ) AS rownumber
                                                  FROM
                                                               inv_material_txns imt
                                                  WHERE
                                                               1                           = 1
                                                               AND imt.organization_id     = iop.organization_id
                                                               AND imt.inventory_item_id   = itmc.inventory_item_id
                                                               AND imt.transaction_type_id = 41
                                     )
                              WHERE
                                     1             = 1
                                     AND rownumber = 1
                       )
                       AS "LAST_ADD"
                     , NVL(
                            (
                                   SELECT
                                          SUM(NVL(mss.safety_stock_quantity, 0)) AS safe_stock_quantity
                                   FROM
                                          egp_system_items_vl   item
                                        , msc_system_items      mi
                                        , msc_safety_stock_txns mss
                                   WHERE
                                          1 = 1
                                          AND item.organization_id   = iop.organization_id
                                          AND item.inventory_item_id = itmc.inventory_item_id
                                          AND mi.ITEM_NAME           = item.item_number
                                          AND mi.plan_id             = - 1
                                          AND mi.organization_id     =
                                          (
                                                 SELECT
                                                        mio.organization_id
                                                 FROM
                                                        msc_instance_orgs mio
                                                 WHERE
                                                        mio.organization_code(+) =iop.organization_code
                                          )
                                          AND mss.plan_id           = mi.plan_id
                                          AND mss.organization_id   = mi.organization_id
                                          AND mss.inventory_item_id = mi.inventory_item_id
                           )
                           ,0) AS "SAFE_STOCK"
                     
                     , NVL(
                            (
                                   SELECT
                                          NVL(iisi."MAX_MINMAX_QUANTITY", 0)
                                   FROM
                                          inv_item_sub_inventories iisi
                                   WHERE
                                          iisi.inventory_item_id       = itmc.inventory_item_id
                                          AND iisi.organization_id     = iop.organization_id
                                          AND iisi.SECONDARY_INVENTORY =itmc.subinventory_code
                                          AND rownum                   =1
                           )
                           ,0)AS "MAX_QTY"
                     , (
                              SELECT
                                     SUM(NVL(wdd.requested_quantity, 0))
                              FROM
                                     wsh_delivery_details     wdd
                                   , wsh_delivery_assignments wda
                                   , wsh_new_deliveries       wnd
                              WHERE
                                     1                          = 1
                                     AND wdd.delivery_detail_id = wda.delivery_detail_id
                                     AND wda.delivery_id        = wnd.delivery_id
                                     AND wdd.released_status IN ( 'R'
                                                               , 'Y'
                                                               , 'S'
                                                               , 'N' )
                                     AND wdd.organization_id   = iop.organization_id
                                     AND wdd.inventory_item_id = itmc.inventory_item_id
                                     AND wdd.subinventory      = itmc.subinventory_code
                       ) AS sd_demand
                      
                     , total_avail.PTR_QTY                                                                AS TOTAL_PTR_QTY
                     , NVL(total_avail.PTR_QTY,0) -NVL(res_avail.TR_QTY_B,0)                              AS AVAIL_TO_TXT
                     , NVL(total_avail.PTR_QTY,0) - (NVL(res_avail.TR_QTY_B,0)+NVL(sub_avail.TR_QTY_C,0)) AS AVAIL_TO_RESERVE
                       
                FROM
                       inv_org_parameters   iop
                     , egp_system_items_vl  i
                     , cst_cost_orgs_v      ccov
                     , cst_cost_books_vl    ccbv
                     , cst_val_units_vl     cvuv  
                     , EGP_ITEM_CLASSES_vl  iclass
                     , cst_val_structures_b cvsb
                     , total_avail
                     , res_avail
                     , sub_avail  
					 , INV_UNITS_OF_MEASURE_ALL_VL inv_uom
					 , egp_item_status_vl egp_status
					 , itemcost itmc
                WHERE
                       1                 =1
                       AND i.item_number = NVL(:p_item_number,i.item_number)
                       AND iop.organization_code IN (:p_org_code)
                       AND itmc.inventory_org_id     = iop.organization_id
                       AND itmc.inventory_org_id     = i.organization_id
                       AND itmc.inventory_item_id    = i.inventory_item_id
                       AND itmc.cost_org_id          = ccov.cost_org_id
                       AND itmc.cost_book_id         = ccbv.cost_book_id
                       AND itmc.val_unit_id          = cvuv.val_unit_id 
                       AND i.item_catalog_group_id   = iclass.item_class_id
                       AND cvuv.val_structure_id     = cvsb.val_structure_id 
                       AND itmc.inventory_org_id     = total_avail.organization_id
                       AND itmc.inventory_item_id    = total_avail.inventory_item_id
                       AND itmc.inventory_org_id     = res_avail.organization_id(+)
                       AND itmc.inventory_item_id    = res_avail.inventory_item_id(+)
                       AND itmc.inventory_org_id     = sub_avail.organization_id(+)
                       AND itmc.inventory_item_id    = sub_avail.inventory_item_id(+)
					   AND inv_uom.UOM_CODE(+)       = itmc.UOM_CODE
					   AND egp_status.INVENTORY_ITEM_STATUS_CODE(+) = i.INVENTORY_ITEM_STATUS_CODE  
                       
         )
         lsmaster
ORDER BY
         "ITEM_NUMBER"
       ,"ORGANIZATION_CODE"
       ,"WAREHOUSE"