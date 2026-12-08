-- ============================================================
-- REPORT  : Shipments Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_B_COSTED_ATTR_ONHAND_V, CST_B_COSTED_VU_COSTS_V, CST_COST_BOOKS_VL, CST_COST_ELEMENTS_B, CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_B, CST_VAL_UNITS_VL, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_VL, INV_ITEM_LOCATIONS, INV_ITEM_SUB_INVENTORIES, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS, INV_SECONDARY_INVENTORIES, MSC_INSTANCE_ORGS, MSC_SAFETY_STOCK_TXNS, MSC_SYSTEM_ITEMS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_AS_OF_DATE, :P_ITEM_NUMBER, :P_ORG_CODE, :P_SUBINV_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 56.sql (last saved 2025-07-28)
-- FAMILY  : F372 (variant)
-- TAGS    : shipments, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date        Programmer   Change Req#  Description
--* ----------  ------------ ----------   -------------------------------------------------------*
--* 27 Feb 2023 Uday Bhaskar        
--*----------------------------------------------------------------------------------------------*
WITH invcstsetup
     /* the relation between inventory orgs and cost orgs  -- Cohu specific logic */
     AS
     (
            SELECT
                   invsetup.organization_code
                 , invsetup.subinventory_code
                 , cstsetup.inv_org_id inventory_org_id
                 , cstsetup.val_unit_id
                 , cstsetup.cst_val_unit_code
                 , cstsetup.cost_org_id
                 , cstsetup.cost_book_id
                 , invsetup.profile_type
                 , cstsetup.val_structure_id
                 , cstsetup.master_org_id
            FROM
                   (
                          SELECT
                                 iop.organization_code
                               , iop.organization_id          inventory_org_id
                               , isi.secondary_inventory_name subinventory_code
                               , iop.master_organization_id   master_org_id
                                 -- ,isi.asset_inventory
                                 /*  COHU specific cost validation
                                 All EXPESNE subinventoires are validated at subinventory level
                                 All ASSET subinventoires are validated at inventory org level except 61 series which is at subinventory level
                                 */
                               , CASE isi.asset_inventory
                                        WHEN 2
                                               THEN isi.secondary_inventory_name
                                        WHEN 1
                                               THEN
                                               CASE instr(iop.organization_code,'61')
                                                      WHEN 0
                                                             THEN iop.organization_code
                                                             ELSE isi.secondary_inventory_name
                                               END
                                 END inv_val_unit_code
                               , CASE isi.asset_inventory
                                        WHEN 2
                                               THEN 'EXPENSE'
                                        WHEN 1
                                               THEN 'ASSET'
                                               ELSE NULL
                                 END profile_type
                          FROM
                                 inv_org_parameters        iop
                               , inv_secondary_inventories isi
                          WHERE
                                 1                       =1
                                 AND iop.organization_id = isi.organization_id
                                 AND
                                 (
                                        isi.disable_date IS NULL
                                        OR isi.disable_date    > NVL(:p_as_of_date,SYSDATE)
                                 )
                   )
                   invsetup
                 , (
                          SELECT
                                 ccio.inv_org_id
                               , cvub.cost_org_id
                               , cvub.cost_book_id
                               , cvub.val_unit_id
                               , CASE
                                        WHEN cvub.VAL_STRUCTURE_MODE_CODE = 'MANUAL'
                                               THEN cvub.val_unit_code
                                        WHEN cvub.VAL_STRUCTURE_MODE_CODE = 'AUTO'
                                               THEN
                                               CASE
                                                      WHEN (
                                                                    cvsb.val_structure_type_code    ='ASSET'
                                                                    OR cvsb.val_structure_type_code = 'EXPENSE'
                                                             )
                                                             THEN SUBSTR(cvub.val_unit_code,instr(cvub.val_unit_code,'-',1,2)+1, LENGTH(cvub.val_unit_code)-instr(cvub.val_unit_code,'-',1,2)+1)
                                                             ELSE NULL
                                               END
                                               ELSE NULL
                                 END cst_val_unit_code
                                 -- ,cvub.val_unit_code  old_val_unit_code
                               , cvub.val_structure_id
                               , ccio.master_organization_id master_org_id
                          FROM
                                 cst_cost_org_books   ccob
                               , cst_cost_inv_orgs    ccio
                               , cst_val_units_b      cvub
                               , cst_val_structures_b cvsb
                          WHERE
                                 1=1
                                 AND SYSDATE BETWEEN NVL(ccio.from_date,SYSDATE) AND NVL(ccio.to_date,SYSDATE)
                                 AND ccio.cost_org_id       = ccob.cost_org_id
                                 AND ccob.primary_book_flag = 'Y'
                                 AND SYSDATE BETWEEN NVL(ccob.from_date,SYSDATE) AND NVL(ccob.to_date,SYSDATE)
                                 AND ccio.cost_org_id      = cvub.cost_org_id
                                 AND ccob.cost_book_id     = cvub.cost_book_id
                                 AND cvub.val_structure_id = cvsb.val_structure_id
                   )
                   cstsetup
            WHERE
                   1                              =1
                   AND invsetup.inventory_org_id  = cstsetup.inv_org_id
                   AND invsetup.inv_val_unit_code = cstsetup.cst_val_unit_code
     )
   , cscv AS
     (
              SELECT
                       cost_org_id
                     , cost_book_id
                     , inventory_item_id
                     , val_unit_id
                     , SUM(onhand_value) onhand_value
                     , SUM(unit_cost)    unit_cost
                     , SUM
                                (
                                         CASE
                                                  WHEN cceb.COST_ELEMENT_TYPE = 'MATERIAL'
                                                           THEN unit_cost
                                                           ELSE 0
                                         END
                                )
                       unit_cost_material
                     , SUM
                                (
                                         CASE
                                                  WHEN cceb.COST_ELEMENT_TYPE = 'RESOURCE'
                                                           THEN unit_cost
                                                           ELSE 0
                                         END
                                )
                       unit_cost_Labor
                     , SUM
                                (
                                         CASE
                                                  WHEN cceb.COST_ELEMENT_TYPE = 'PROFIT_IN_INVENTORY'
                                                           THEN unit_cost
                                                           ELSE 0
                                         END
                                )
                       unit_cost_Markup
                     , currency_code
                     , uom_code
                     , cost_method_code
              FROM
                       --cst_costed_vu_costs_v cscvr
                       cst_b_costed_vu_costs_v cscvr
                     , cst_cost_elements_b     cceb
              WHERE
                       1                         =1
                       AND cscvr.cost_element_id = cceb.cost_element_id
                       -- and trunc(nvl(:p_as_of_date,sysdate)) between snapshot_date and eff_to_date
                       AND NVL(:p_as_of_date,SYSDATE) BETWEEN snapshot_date AND eff_to_date -1
              GROUP BY
                       cost_org_id
                     , cost_book_id
                     , inventory_item_id
                     , val_unit_id
                     , currency_code
                     , uom_code
                     , cost_method_code
     )
   , getunitcost AS
     (
              SELECT
                       cscv.inventory_item_id
                     , ics.inventory_org_id
                     , ics.subinventory_code
                       /* uncomment when cost required at any non-costing transactions which involves subinventory.  e.g. material txns*/
                     , cscv.cost_org_id
                       /* uncomment cost_org_id, cost_book_id, val_unit_id, val_unit_code when deriving cost based on cost related transactions */
                       -- ,cscv.cost_book_id
                       -- ,cscv.val_unit_id
                     , ics.val_unit_id
                     , ics.cst_val_unit_code
                       /* uncomment for information purpose */
                       -- , cscv.cost_element_id   /* uncomment when cost requuired at cost element level */
                     , AVG(cscv.unit_cost) unit_cost
                       /* use avg for across subinventories for same item and org */
                     , AVG(cscv.unit_cost_Material) unit_cost_Material
                       /* use avg for across subinventories for same item and org */
                     , AVG(cscv.unit_cost_labor) unit_cost_labor
                       /* use avg for across subinventories for same item and org */
                     , AVG(cscv.unit_cost_Markup) unit_cost_Markup
                       /* use avg for across subinventories for same item and org */
                     , cscv.currency_code
                     , cscv.uom_code
                       -- , cscv.snapshot_date eff_from_date  /* filter for correct date range record, e.g. sysdate for today's cost or transaction date for cost as of transcation date */
                       -- , cscv.eff_to_date   eff_to_date
              FROM
                       dual
                     , invcstsetup ics
                       -- , cprofiles  cp
                       -- , cst_costed_vu_costs_v cscv
                     , cscv cscv
              WHERE
                       1                     =1
                       AND cscv.cost_org_id  = ics.cost_org_id
                       AND cscv.cost_book_id = ics.cost_book_id
                       AND cscv.val_unit_id  = ics.val_unit_id
                       -- and ics.cost_org_id = cp.cost_org_id
                       -- and ics.cost_book_id = cp.cost_book_id
                       -- and ics.val_structure_id = cp.val_structure_id
                       -- and ics.profile_type = cp.profile_type
                       -- and ics.master_org_id  = cp.inventory_org_id
                       -- and cscv.inventory_item_id = cp.inventory_item_id
                       -- and ics.inventory_org_id = 300000033943010  -- Sample inventory org
                       -- and cscv.inventory_item_id = 100000015307655 -- Sample item
                       --  cscv.cost_org_id  = 300000033956125 -- Sample cost org id for M01
              GROUP BY
                       cscv.inventory_item_id
                     , ics.inventory_org_id
                     , ics.subinventory_code
                       /* uncomment when cost required at any non-costing transactions which involves subinventory.  e.g. material txns*/
                     , cscv.cost_org_id
                       -- , cscv.cost_book_id
                     , ics.val_unit_id
                     , ics.cst_val_unit_code
                       /* uncomment for information purpose */
                       -- , cscv.cost_element_id  /* uncomment when cost requuired at cost element level */
                     , cscv.currency_code
                     , cscv.uom_code
                       -- , cscv.snapshot_date
                       -- , cscv.eff_to_date 	
     )
   , oh_asofdate AS
     /* rollup onhand to subinventory level */
     (
              SELECT
                       v.cost_org_id
                     , v.cost_book_id
                     , v.val_unit_id
                     , v.inventory_item_id
                     , inventory_org_id
                     , v.subinventory_code                    subinventory_code
                     , SUM(ioqd.primary_transaction_quantity) quantity --SR510944 Manish SR537299
                     , v.LOCATOR_ID                                   ---Added by pv
              FROM
                       --cst_costed_attr_onhand_v v
                       cst_B_costed_attr_onhand_v   v
                     , INV_ONHAND_QUANTITIES_DETAIL ioqd --SR510944 Manish
                     , cst_cost_org_books           ccob
              WHERE
                       1                          =1
                       AND v.cost_org_id          = ccob.cost_org_id
                       AND v.cost_book_id         = ccob.cost_book_id
                       AND ioqd.inventory_item_id = v.inventory_item_id
                       AND ioqd.ORGANIZATION_ID   = v.inventory_org_id
                       AND
                       (
                                ioqd.LOCATOR_ID                                   = V.LOCATOR_ID
                                OR COALESCE(ioqd.LOCATOR_ID , V.LOCATOR_ID) IS NULL
                       ) --SR510944 Manish
                       AND v.subinventory_code    = ioqd.subinventory_code
                       AND ccob.primary_book_flag = 'Y'
                       AND
                       (
                                COALESCE(:p_subinv_code, NULL) IS NULL
                                OR v.subinventory_code IN (:p_subinv_code)
                       )
                       AND SYSDATE BETWEEN NVL(ccob.from_date,SYSDATE) AND NVL(ccob.to_date,SYSDATE)
                       -- and trunc(nvl(:p_as_of_date,SYSDATE)) BETWEEN v.snapshot_date AND (v.eff_to_date - 1)
                       AND NVL(:p_as_of_date,SYSDATE) BETWEEN v.snapshot_date AND
                       (
                                v.eff_to_date - 1
                       )
              GROUP BY
                       v.cost_org_id
                     , v.cost_book_id
                     , v.val_unit_id
                     , v.inventory_item_id
                     , v.inventory_org_id
                     , v.subinventory_code
                     , v.LOCATOR_ID ---Added by pv
     )
     /* xla mapping set for  costing  -- Cohu specific */
   , invasstexp
     /* determine xla mapping set based certain values like subinventory type and asset or expense subinventory */
     AS
     (
            SELECT
                   iop.organization_code
                 , TO_CHAR(iop.organization_id) inventory_org_id
                 , isi.secondary_inventory_name subinventory_code
                 , isi.asset_inventory
                   /*  COHU specific cost validation
                   All EXPESNE subinventoires are validated at subinventory level
                   All ASSET subinventoires are validated at inventory org level except 61 series which is at subinventory level
                   */
                 , CASE isi.SUBINVENTORY_TYPE
                          WHEN '2'
                                 THEN 'CST_RECEIVING_INSPECTION' -- Receiving type
                          WHEN '1'
                                 THEN -- Storage type
                                 CASE isi.asset_inventory
                                        WHEN 2
                                               THEN 'COHUEXPSUB'
                                        WHEN 1
                                               THEN 'CST_INVENTORY_VALUATION'
                                 END
                   END mapping_set_code
            FROM
                   inv_org_parameters        iop
                 , inv_secondary_inventories isi
            WHERE
                   1                       =1
                   AND iop.organization_id = isi.organization_id
     )
   , eowner AS
     (
            SELECT
                   eieb.inventory_item_id
                 , eieb.organization_id
                 , eieb.attribute_char2 eowner
                 , eieb.category_code
            FROM
                   ego_item_eff_b     eieb
                 , inv_org_parameters iop
            WHERE
                   UPPER(eieb.context_code) IN('COHU_DOC_DETAILS'
                                             ,'COHU_COMPONENT_COMMON'
                                             ,'COHU_PRODUCT_COMMON'
                                             ,'COHU_CPCOMMON')
                   AND eieb.implementation_date IS NOT NULL
                   AND eieb.acd_type                      = 'PROD'
                   AND SYSDATE BETWEEN eieb.version_start_date AND NVL(eieb.version_end_date, SYSDATE + 1)
                   AND eieb.organization_id = iop.organization_id
                   AND iop.organization_id  = iop.master_organization_id
     )
   , pline AS
     (
            SELECT
                   eieb.inventory_item_id
                 , eieb.organization_id
                 , DECODE(eieb.context_code
                               ,'Cohu_CPCommon', eieb.attribute_char5
                               , eieb.attribute_char3) pl
                 , eieb.category_code
            FROM
                   ego_item_eff_b     eieb
                 , inv_org_parameters iop
            WHERE
                   1=1
                   AND eieb.context_code IN ('Cohu_Component_Common'
                                           ,'Cohu_Doc_Details'
                                           ,'Cohu_ConcDetails'
                                           ,'Cohu_Product_Common'
                                           ,'Cohu_CPCommon')
                   AND eieb.implementation_date IS NOT NULL
                   AND eieb.acd_type                      = 'PROD'
                   AND SYSDATE BETWEEN eieb.version_start_date AND NVL(eieb.version_end_date, SYSDATE + 1)
                   AND eieb.organization_id = iop.organization_id
                   AND iop.organization_id  = iop.master_organization_id
     )
     /*Addingh below subquery to find the Available to Transact and Available to Reserve Onhand Quantity values as per SR437933*/
   , total_avail AS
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
/*End Addingh below subquery to find the Available to Transact and Available to Reserve Onhand Quantity values as per SR437933*/
--
-- Main Query starts MQ
--
SELECT
         "ID"
       , "ORGANIZATION_CODE"
       ,
          --  "BUSINESS_UNIT",
         "ITEM_NUMBER"
       , "ITEM_DESCRIPTION"
       , "BULK_PICKED_FLAG"
       , "ITEM_CLASS_CODE"
       , "ITEM_CLASS_DESCRIPTION"
       , "LIFECYCLE_PHASE"
       ,
          --  "FIXED_LOT_MULTIPLIER",
          --    "IP_OWNER",
         "ENGINEERING_OWNER"
       , "PRODUCT_LINE"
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
       , greatest("MAX_QTY", "SAFE_STOCK") AS "MAX_QTY"
       , "SAFE_STOCK"
       , "MAX_QTY"                                                      AS original_max_qty
       , ( NVL(lsmaster.sd_demand, 0) + NVL(lsmaster."SAFE_STOCK", 0) ) AS "DEMAND_QTY"
       ,
         /*Adding below column as part of SR437933*/
         TOTAL_PTR_QTY
       , AVAIL_TO_TXT
       , AVAIL_TO_RESERVE
         /*End Adding below column as part of SR437933*/
FROM
         (
                SELECT
                       iop.organization_code "ORGANIZATION_CODE" --org_code
                     , iop.organization_code ||
                       '-'                   ||
                       i."ITEM_NUMBER"       ||
                              oh.subinventory_code AS "ID"
                     , i.item_number               AS "ITEM_NUMBER"
                     , i.description "ITEM_DESCRIPTION"
                     , DECODE(NVL(i."WIP_SUPPLY_TYPE", 0)
                                   , 4, 'Y'
                                   , 'N') AS "BULK_PICKED_FLAG"
                     , oh.quantity "ONHAND_QUANTITY"
                     , oh.subinventory_code                AS "WAREHOUSE"
                     , ROUND(oh.quantity * gc.unit_cost,5) AS "INVENTORY_VALUE"
                     , gc.unit_cost                        item_unit_cost
                     , gc.uom_code                         AS "ITEM_UOM_CODE"
                     , ccov.cost_org_name                  corg
                     , ccbv.cost_book_code                 cbook
                     , cvuv.val_unit_code                  valunit
                     , i.attribute1                        revcogs
                     , i.GLOBAL_ATTRIBUTE1                 imodel
                     , eo.eowner                           AS "ENGINEERING_OWNER"
                     , iclass.item_class_name
                     ,iclass."ITEM_CLASS_CODE"      AS "ITEM_CLASS_CODE"
                     ,iclass."DESCRIPTION"          AS "ITEM_CLASS_DESCRIPTION"
                     , i."CURRENT_PHASE_CODE"       AS "LIFECYCLE_PHASE"
                     , cvsb.VAL_STRUCTURE_TYPE_CODE Val_str_type
                     , pline.pl "PRODUCT_LINE"
                       /* product line */
                     , (
                              SELECT
                                     NVL(iil.segment1, iil.description)
                              FROM
                                     inv_item_locations iil
                              WHERE
                                     iil.inventory_location_id (+) = oh.locator_id
                                     AND iil.organization_id (+)   = oh.inventory_org_id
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
                                                               AND imt.inventory_item_id = oh.inventory_item_id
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
                                                               --,inv_org_parameters org
                                                  WHERE
                                                               1                         = 1
                                                               AND imt.organization_id   = iop.organization_id
                                                               AND imt.inventory_item_id = oh.inventory_item_id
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
                                     ) --SR495735  Including (InTransit Shipment - 21)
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
                                                               --,inv_org_parameters org
                                                  WHERE
                                                               1                         = 1
                                                               AND imt.organization_id   = iop.organization_id
                                                               AND imt.inventory_item_id = oh.inventory_item_id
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
                                                                                             , 21) --SR495735  Including (InTransit Shipment - 21)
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
                                                                    --,inv_org_parameters org
                                                       WHERE
                                                                    1                         = 1
                                                                    AND imt.organization_id   = iop.organization_id
                                                                    AND imt.inventory_item_id = oh.inventory_item_id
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
                                                                                                  , 21) --SR495735  Including (InTransit Shipment - 21)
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
                                                                   AND imt.inventory_item_id =oh.inventory_item_id
                                                                   AND imt.transaction_type_id IN (18
                                                                                                 , 12
                                                                                                 , 15
                                                                                                 , 44
                                                                                                 , 61) --SR495735  Manish Including (InTransit Shipment - 21)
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
                                                               AND imt.inventory_item_id   =oh.inventory_item_id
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
                                          --and oh.organization_id = iop.organization_id
                                          AND item.organization_id   = iop.organization_id
                                          AND item.inventory_item_id = oh.inventory_item_id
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
                       --, NULL  "DEMAND_QTY"
                     , NVL(
                            (
                                   SELECT
                                          NVL(iisi."MAX_MINMAX_QUANTITY", 0)
                                   FROM
                                          inv_item_sub_inventories iisi
                                   WHERE
                                          iisi.inventory_item_id       = oh.inventory_item_id
                                          AND iisi.organization_id     = iop.organization_id
                                          AND iisi.SECONDARY_INVENTORY =oh.subinventory_code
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
                                     AND wdd.inventory_item_id = oh.inventory_item_id
                                     AND wdd.subinventory      = oh.subinventory_code
                       )
                       AS sd_demand
                       /*Adding below column as part of SR437933*/
                     , total_avail.PTR_QTY                                                                AS TOTAL_PTR_QTY
                     , NVL(total_avail.PTR_QTY,0) -NVL(res_avail.TR_QTY_B,0)                              AS AVAIL_TO_TXT
                     , NVL(total_avail.PTR_QTY,0) - (NVL(res_avail.TR_QTY_B,0)+NVL(sub_avail.TR_QTY_C,0)) AS AVAIL_TO_RESERVE
                       /*End Adding below column as part of SR437933*/
                FROM
                       inv_org_parameters   iop
                     , egp_system_items_vl  i
                     , oh_asofdate          oh
                     , cscv                 gc
                     , cst_cost_orgs_v      ccov
                     , cst_cost_books_vl    ccbv
                     , cst_val_units_vl     cvuv
                     , eowner               eo
                     , EGP_ITEM_CLASSES_vl  iclass
                     , cst_val_structures_b cvsb
                     , pline
                       /*Adding below subquery alias as part of SR437933*/
                     , total_avail
                     , res_avail
                     , sub_avail
                       /*End Adding below subquery alias as part of SR437933*/
                WHERE
                       1                 =1
                       AND i.item_number = NVL(:p_item_number,i.item_number)
                       AND iop.organization_code IN (:p_org_code)
                       AND oh.inventory_org_id     = iop.organization_id
                       AND oh.inventory_org_id     = i.organization_id
                       AND oh.inventory_item_id    = i.inventory_item_id
                       AND oh.cost_org_id          = gc.cost_org_id
                       AND oh.inventory_item_id    = gc.inventory_item_id
                       AND oh.val_unit_id          = gc.val_unit_id
                       AND oh.cost_org_id          = ccov.cost_org_id
                       AND oh.cost_book_id         = ccbv.cost_book_id
                       AND oh.val_unit_id          = cvuv.val_unit_id
                       AND oh.inventory_item_id    = eo.inventory_item_id(+)
                       AND iclass.item_class_code  = eo.category_code(+)
                       AND oh.inventory_item_id    = pline.inventory_item_id(+)
                       AND iclass.item_class_code  = pline.category_code(+)
                       AND i.item_catalog_group_id = iclass.item_class_id
                       AND cvuv.val_structure_id   = cvsb.val_structure_id
                       /*Adding below joins as part of SR437933*/
                       AND oh.inventory_org_id  = total_avail.organization_id
                       AND oh.inventory_item_id = total_avail.inventory_item_id
                       AND oh.inventory_org_id  = res_avail.organization_id(+)
                       AND oh.inventory_item_id = res_avail.inventory_item_id(+)
                       AND oh.inventory_org_id  = sub_avail.organization_id(+)
                       AND oh.inventory_item_id = sub_avail.inventory_item_id(+)
                       /*End Adding below joins as part of SR437933*/
         )
         lsmaster
ORDER BY
         "ITEM_NUMBER"
       ,"ORGANIZATION_CODE"
       ,"WAREHOUSE"