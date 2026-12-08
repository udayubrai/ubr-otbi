-- ============================================================
-- REPORT  : Accounting Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_B_COSTED_ATTR_ONHAND_V, CST_B_COSTED_VU_COSTS_V, CST_COST_BOOKS_VL, CST_COST_ELEMENTS_B, CST_COST_INV_ORGS, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_B, CST_VAL_UNITS_VL, EGO_ITEM_EFF_B, EGP_CATEGORY_SET_VALID_CATS, EGP_ITEM_CATEGORIES, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_PHASES_VL, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, INV_ITEM_LOCATIONS, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL
-- PARAMS  : :P_AS_OF_DATE, :P_BU, :P_INV_ORG_ID, :P_ITEM, :P_VAL_UNIT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 522.sql (last saved 2025-07-28)
-- FAMILY  : F346 (variant)
-- TAGS    : accounting, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH invcstsetup AS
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
     /*
     -- old
     ,oh_asofdate AS
     (
     SELECT
     v.cost_org_id
     , v.cost_book_id
     , v.val_unit_id
     , v.inventory_item_id
     , inventory_org_id
     , v.subinventory_code subinventory_code
     , v.locator_id
     , SUM(v.quantity)          quantity
     FROM
     --cst_costed_attr_onhand_v v
     cst_B_costed_attr_onhand_v v
     ,cst_cost_org_books    ccob
     WHERE 1=1
     and v.cost_org_id = ccob.cost_org_id
     and v.cost_book_id = ccob.cost_book_id
     and ccob.primary_book_flag = 'Y'
     and sysdate between nvl(ccob.from_date,sysdate) and nvl(ccob.to_date,sysdate)
     -- and trunc(nvl(:p_as_of_date,SYSDATE)) BETWEEN v.snapshot_date AND (v.eff_to_date - 1)
     and nvl(:p_as_of_date,SYSDATE) BETWEEN v.snapshot_date AND (v.eff_to_date - 1)
     GROUP BY
     v.cost_org_id
     , v.cost_book_id
     , v.val_unit_id
     , v.inventory_item_id
     , v.inventory_org_id
     , v.subinventory_code
     , v.locator_id
     )
     */
     -- the one from Live On Hand Stock
   , oh_asofdate AS
     (
              SELECT
                       v.cost_org_id
                     , v.cost_book_id
                     , v.val_unit_id
                     , v.inventory_item_id
                     , inventory_org_id
                     , v.subinventory_code subinventory_code
                       --, SUM(ioqd.primary_transaction_quantity)          quantity --SR510944 Manish SR537299
                     , SUM(v.quantity) quantity --SR656285 Manish Match the CST report
                     , v.LOCATOR_ID            ---Added by pv
              FROM
                       --cst_costed_attr_onhand_v v
                       cst_B_costed_attr_onhand_v v
                       --INV_ONHAND_QUANTITIES_DETAIL ioqd --SR510944 Manish
                     , cst_cost_org_books ccob
              WHERE
                       1                  =1
                       AND v.cost_org_id  = ccob.cost_org_id
                       AND v.cost_book_id = ccob.cost_book_id
                       --and ioqd.inventory_item_id = v.inventory_item_id
                       --and ioqd.ORGANIZATION_ID = v.inventory_org_id
                       --AND (ioqd.LOCATOR_ID = V.LOCATOR_ID OR COALESCE(ioqd.LOCATOR_ID , V.LOCATOR_ID) IS NULL) --SR510944 Manish
                       --AND v.subinventory_code = ioqd.subinventory_code
                       AND ccob.primary_book_flag = 'Y'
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
            SELECT DISTINCT
                                                iop.organization_code
                 , TO_CHAR(iop.organization_id) inventory_org_id
                 , isi.secondary_inventory_name subinventory_code
                 , isi.asset_inventory
                   -- , CASE isi.SUBINVENTORY_TYPE
                   -- when '2'
                   -- then 'CST_RECEIVING_INSPECTION' -- Receiving type
                   -- when '1'
                   -- then -- Storage type
                   -- 'CST_INVENTORY_VALUATION'
                   -- END
                   -- END
                 , DECODE (isi.SUBINVENTORY_TYPE
                                ,'2','MET_RECEIVING_INSPECTION'
                                ,'1', 'MET_INVENTORY_VALUATION') mapping_set_code
                 , to_char(ItemCategoryPEO.CATEGORY_ID)          CATEGORY_ID
            FROM
                   inv_org_parameters        iop
                 , inv_secondary_inventories isi
                 , EGP_ITEM_CATEGORIES       ItemCategoryPEO
            WHERE
                   1                       =1
                   AND iop.organization_id = isi.organization_id
                   AND iop.ORGANIZATION_ID = ItemCategoryPEO.ORGANIZATION_ID
     )
   , cstmap
     /* Deterive code combinations defined at each xla mapping rule. Derive correct values for consistency as for each rule input is either ID (cohu custom ) or code (Oracle seeded). */
     AS
     (
            SELECT DISTINCT
                   xmsv.mapping_set_id   xmsv_set_id
                 , xmsv.mapping_set_code xmsv_set_code
                 , xmpsv.INPUT_VALUE_CONSTANT1
                 , xmpsv.INPUT_VALUE_CONSTANT2
                 , xmsv.NUM_INPUTS num_inputs
                 , CASE
                          WHEN (
                                        xmsv.mapping_set_code = 'MET_RECEIVING_INSPECTION'
                                 )
                                 OR (
                                        xmsv.mapping_set_code = 'MET_INVENTORY_VALUATION'
                                 )
                                 THEN
                                 (
                                        SELECT
                                               TO_CHAR(iop.organization_id)
                                        FROM
                                               inv_org_parameters iop
                                        WHERE
                                               iop.organization_code = xmpsv.INPUT_VALUE_CONSTANT1
                                 )
                                 ELSE
                                 CASE INPUT_VALUE_CONSTANT1
                                        WHEN NULL
                                               THEN NULL
                                               ELSE INPUT_VALUE_CONSTANT1
                                 END
                   END inventory_org_id
                 , (
                          SELECT
                                 iop.organization_code
                          FROM
                                 inv_org_parameters iop
                          WHERE
                                 TO_CHAR(iop.organization_id) = xmpsv.INPUT_VALUE_CONSTANT1
                   )
                   inventory_org_code
                   -- , xmpsv.INPUT_VALUE_CONSTANT2     subinventory_code
                 , xmpsv.INPUT_VALUE_CONSTANT2     CATEGORY_ID
                 , xmpsv.VALUE_CODE_COMBINATION_ID code_combination_id
            FROM
                   XLA_MAPPING_SET_VALUES xmpsv
                 , xla_mapping_sets_vl    xmsv
            WHERE
                   1=1
                   -- and xmsv.mapping_set_code IN  ('MET_RECEIVING_INSPECTION')
                   AND xmsv.mapping_set_code IN ('MET_INVENTORY_VALUATION'
                                               ,'MET_RECEIVING_INSPECTION')
                   AND xmsv.mapping_set_code = xmpsv.mapping_set_code
     )
   , mapper
     /* Derive mapper which can be directly used in main report.
     Mapping rule values may have wild card (*) or specific values or combination of them.  Different logic derived to segregate them
     (1)  Union1 derives all those where specific values are defined
     (2)  Union2 derives all those where  only wild card (*) defined
     (3)  Union3 derives all those where combinaiton of wild card(*) and specific values deifned
     (e.g. for Union3  Out of 9 subinventories, 3 have specific values but remaining 6 have to be derived based on wild card definition
     */
     AS
     (
            SELECT DISTINCT
                   invasstexp.inventory_org_id  inventory_org_id
                 , invasstexp.organization_code organization_code
                 , invasstexp.subinventory_code subinventory_code
                 , cstmap.inventory_org_id      m_inventory_org_id
                 , cstmap.inventory_org_code    m_organization_code
                   -- , cstmap.subinventory_code     m_subinventory_code
                 , invasstexp.mapping_set_code mapping_set_code
                 , cstmap.INPUT_VALUE_CONSTANT1
                 , cstmap.INPUT_VALUE_CONSTANT2
                 , cstmap.CATEGORY_ID
                 , cstmap.Code_combination_id
            FROM
                   invasstexp invasstexp
                 , cstmap     cstmap
            WHERE
                   1                               =1
                   AND invasstexp.inventory_org_id = cstmap.inventory_org_id
                   and invasstexp.CATEGORY_ID      = cstmap.CATEGORY_ID
                   AND invasstexp.mapping_set_code = cstmap.xmsv_set_code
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
--
-- Main Query starts MQ
--
/* select
         ledger
       , ENTITY
       , ACCOUNT
       , COST_CENTER
       , INTERCOMPANY
       , SUM(onhand_value) AS Functional_amount
       , cur               as Functional_currency
from
         (
            */     SELECT DISTINCT
                       iop.organization_code org_code
                     , i.item_number
                       --  , i.description item_desc
                     , REPLACE(REPLACE(i.description, CHR(13), ' '), CHR(10), ' ') AS item_desc
                     , oh.quantity                                                    onhand_qty
                     , oh.subinventory_code
                     , oh.locator_id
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
                     , ROUND(oh.quantity * gc.unit_cost,5) onhand_value
                     , gc.unit_cost                        uc
                     , gc.unit_cost_Labor                  ucl
                     , gc.unit_cost_Material               ucm
                     , gc.unit_cost_Markup                 uck
                     , gc.currency_code                    cur
                     , gc.uom_code
                       -- , mp.code_combination_id
                     , ccov.cost_org_name  corg
                     , ccbv.cost_book_code cbook
                     , cvuv.val_unit_code  valunit
                     , i.attribute1        revcogs
                     , i.GLOBAL_ATTRIBUTE1 imodel
                     , gcc.SEGMENT1        ENTITY
                     , gcc.SEGMENT2        ACCOUNT
                     , gcc.SEGMENT3        COST_CENTER
                     , gcc.SEGMENT4        PRODUCT_LINE
                     , gcc.SEGMENT5        INTERCOMPANY
                     , gcc.SEGMENT6        TAX
                     , gcc.SEGMENT7        FUTURE1
                     , gcc.SEGMENT1        ||
                       '.'                 ||
                              gcc.SEGMENT2 ||
                       '.'                 ||
                              gcc.SEGMENT3 ||
                       '.'                 ||
                              gcc.SEGMENT4 ||
                       '.'                 ||
                              gcc.SEGMENT5 ||
                       '.'                 ||
                              gcc.SEGMENT6 ||
                       '.'                 ||
                              gcc.SEGMENT7 gl_account
                     , eo.eowner
                     , istat.INVENTORY_ITEM_STATUS_NAME istatus
                     , iphase.Phase_name                iphase
                     , iclass.item_class_name
                     , TO_CHAR(NVL(:p_as_of_date,SYSDATE),'DD-MON-YYYY', 'NLS_DATE_LANGUAGE=AMERICAN') asofdate
                     , bu.bu_name
                     , DECODE(NVL(i.planning_make_buy_code, 0)
                                   , 0, 'NA'
                                   , 1, 'Make'
                                   , 2, 'Buy') AS make_buy
                       -- ,uom.description uom
                     , cvsb.VAL_STRUCTURE_TYPE_CODE Val_str_type
                     , pline.pl
                     -- , gl.name as ledger
                       -- , ItemCategoryPEO.CATEGORY_ID
                       /* product line */
                FROM
                       inv_org_parameters  iop
                     , egp_system_items_vl i
                     , oh_asofdate         oh
                       -- , getunitcost gc
                     , cscv            gc
                     , mapper          mp
                     , cst_cost_orgs_v ccov
                       --, cst_b_cost_orgs_v ccov
                     , cst_cost_books_vl        ccbv
                     , cst_val_units_vl         cvuv
                     , gl_code_combinations     gcc
                     , eowner                   eo
                     , EGP_ITEM_STATUS_VL       istat
                     , egp_phases_vl            iphase
                     , EGP_ITEM_CLASSES_vl      iclass
                     , FUN_ALL_BUSINESS_UNITS_V bu
                       -- ,inv_units_of_measure_vl uom
                     , cst_val_structures_b cvsb
                     , pline
                     , EGP_ITEM_CATEGORIES         ItemCategoryPEO
                     , EGP_CATEGORY_SET_VALID_CATS ValidCategoryPEO
                     -- , gl_ledgers                  gl
                WHERE
                       1 =1
                       AND i.item_number = NVL(:p_item,i.item_number)
                       AND
                       (
                       bu.bu_id IN (:p_bu)
                       OR COALESCE(:p_bu,NULL) IS NULL
                       )
                       AND
                       (
                       iop.organization_id IN (:p_inv_org_id)
                       OR COALESCE(:p_inv_org_id,NULL) IS NULL
                       )
                       AND
                       (
                       cvuv.val_unit_id IN (:p_val_unit)
                       OR COALESCE (:p_val_unit, NULL) IS NULL
                       )
                       AND iop.business_unit_id    = bu.bu_id
                       -- and bu.primary_ledger_id(+) = gl.ledger_id
                       -- and gl.name                 = (:p_ledger)
                       AND bu.status               = 'A'
                       AND oh.inventory_org_id     = iop.organization_id
                       AND oh.inventory_org_id     = i.organization_id
                       AND oh.inventory_item_id    = i.inventory_item_id
                       AND oh.cost_org_id          = gc.cost_org_id
                       -- and oh.inventory_org_id = gc.inventory_org_id
                       AND oh.inventory_item_id = gc.inventory_item_id
                       AND oh.val_unit_id       = gc.val_unit_id
                       -- and oh.subinventory_code = gc.subinventory_code
                       AND oh.inventory_org_id                  = mp.inventory_org_id(+)
                       AND to_char(ItemCategoryPEO.CATEGORY_ID) = mp.CATEGORY_ID(+)
                       AND oh.cost_org_id                       = ccov.cost_org_id
                       AND oh.cost_book_id                      = ccbv.cost_book_id
                       AND oh.val_unit_id                       = cvuv.val_unit_id
                       AND mp.code_combination_id               = gcc.code_combination_id(+)
                       AND oh.inventory_item_id                 = eo.inventory_item_id(+)
                       AND iclass.item_class_code               = eo.category_code(+)
                       AND oh.inventory_item_id                 = pline.inventory_item_id(+)
                       AND iclass.item_class_code               = pline.category_code(+)
                       AND i.inventory_item_status_code         = istat.inventory_item_status_code(+)
                       AND i.current_phase_code                 = iphase.phase_code(+)
                       AND i.item_catalog_group_id              = iclass.item_class_id
                       AND cvuv.val_structure_id                = cvsb.val_structure_id
                       and i.INVENTORY_ITEM_ID                  = ItemCategoryPEO.INVENTORY_ITEM_ID
                       AND i.ORGANIZATION_ID                    = ItemCategoryPEO.ORGANIZATION_ID
                       AND ItemCategoryPEO.CATEGORY_SET_ID      = ValidCategoryPEO.CATEGORY_SET_ID
                       AND ItemCategoryPEO.CATEGORY_ID          = ValidCategoryPEO.CATEGORY_ID
                       -- and i.primary_uom_code  = uom.UNIT_OF_MEASURE (+)
/*          )
where
         ENTITY is not null
GROUP BY
         ledger
       , ENTITY
       , ACCOUNT
       , COST_CENTER
       , INTERCOMPANY
       , cur */