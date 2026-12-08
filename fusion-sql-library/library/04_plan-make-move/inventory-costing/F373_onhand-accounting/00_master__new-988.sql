-- ============================================================
-- REPORT  : Onhand Accounting (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_COSTED_ATTR_ONHAND_V, CST_COSTED_VU_COSTS_V, CST_COSTED_VU_ONHAND_V, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_B, EGP_CATEGORIES_VL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, FND_CURRENCIES, FND_LOOKUPS, GL_CODE_COMBINATIONS, GL_LEDGERS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 988.sql (last saved 2025-07-28)
-- FAMILY  : F373 (master)
-- TAGS    : onhand, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         ENTITY
       , ACCOUNT
       , COST_CENTER
       , INTER_COMPANY
       , SUM(value) AS FUNCTIONAL_AMOUNT
       , functional_currency
FROM
         (
              WITH iod AS
                   (
                          SELECT
                                 p.organization_id
                               , p.legal_entity_id   legal_entity
                               , hou.NAME            organization_name
                               , P.ORGANIZATION_CODE organization_Code
                          FROM
                                 hr_all_organization_units_x hou
                               , inv_org_parameters          p
                          WHERE
                                 p.organization_id = hou.organization_id
                   )
                 , A AS
                   (
                            SELECT
                                     cost_org_id
                                   , cost_book_id
                                   , val_unit_id
                                   ,
                                      --  inventory_org_id, changed for bug 21869978 , now Inv Org is derived from b
                                     inventory_item_id
                                   , cost_element_id
                                   , SUM(onhand_value) onhand_value
                                   , DECODE(MAX(cost_method_code)
                                                   , 'STANDARD', SUM(unit_cost)
                                                   , MAX(unit_cost)) unit_cost
                                   , MAX(uom_code)                   uom_code
                                   , MAX(currency_code)              currency_code
                                   , MAX(cost_method_code)           cost_method_code
                            FROM
                                     cst_costed_vu_costs_v --changed for bug 21869978, earlier we used cst_costed_attr_costs_v
                            WHERE
                                     NVL(:p_as_of_date, SYSDATE) BETWEEN snapshot_date AND
                                     (
                                              eff_to_date-1
                                     )
                                     -- AND cost_org_id  = :p_cost_org_id
                                     -- AND cost_book_id = :p_cost_book_id
                            GROUP BY
                                     cost_org_id
                                   , cost_book_id
                                   , val_unit_id
                                   , inventory_item_id
                                   , cost_element_id
                   )
                 , b AS
                   (
                            SELECT
                                     cost_org_id
                                   , cost_book_id
                                   , val_unit_id
                                   , inventory_item_id
                                   , inventory_org_id
                                   , SUM(quantity)    total_quantity
                                   , MAX(vu_quantity) vu_quantity
                            FROM
                                     cst_costed_attr_onhand_v
                            WHERE
                                     NVL(:p_as_of_date, SYSDATE) BETWEEN snapshot_date AND
                                     (
                                              eff_to_date-1
                                     )
                                     -- AND cost_org_id  = :p_cost_org_id
                                     -- AND cost_book_id = :p_cost_book_id
                            GROUP BY
                                     cost_org_id
                                   , cost_book_id
                                   , val_unit_id
                                   , inventory_item_id
                                   , inventory_org_id
                   )
                 ,
                    --added for bug 25175168
                   c AS
                   (
                          SELECT
                                 cost_org_id
                               , cost_book_id
                               , val_unit_id
                               , inventory_item_id
                               , quantity vu_quantity
                          FROM
                                 fusion.cst_costed_vu_onhand_v
                          WHERE
                                 NVL(:p_as_of_date, SYSDATE) BETWEEN snapshot_date AND
                                 (
                                        eff_to_date-1
                                 )
                                 -- AND cost_org_id  = :p_cost_org_id
                                 -- AND cost_book_id = :p_cost_book_id
                   )
                 , ec AS
                   (
                          SELECT
                                 eic.inventory_item_id
                               , eic.category_id
                               , eic.organization_id
                               , ecv.category_name
                               , ecv.category_code
                          FROM
                                 egp_item_categories       eic
                               , egp_default_category_sets edc
                               , egp_categories_vl         ecv
                          WHERE
                                 eic.category_set_id        = edc.category_set_id
                                 AND edc.functional_area_id = 5
                                 AND eic.category_id        = ecv.category_id
                   )
                 , itm_category AS
                   (
                          SELECT
                                 eic.inventory_item_id
                               , eic.category_id
                               , eic.organization_id
                               , ecv.category_name
                               , ecv.category_code
                          FROM
                                 egp_item_categories       eic
                               , egp_default_category_sets edc
                               , egp_categories_vl         ecv
                          WHERE
                                 eic.category_set_id        = edc.category_set_id
                                 AND edc.functional_area_id = 1
                                 AND eic.category_id        = ecv.category_id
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
                                 AND xmsv.mapping_set_code IN ('MET_INVENTORY_VALUATION'
                                                             ,'MET_RECEIVING_INSPECTION')
                                 AND xmsv.mapping_set_code = xmpsv.mapping_set_code
                   )
              SELECT
                       A.cost_org_id
                     , A.cost_book_id
                     , A.val_unit_id
                     , A.inventory_item_id
                     , uom.unit_of_measure
                     , DENSE_RANK() OVER (ORDER BY et.item_number,ec.category_name, val_unit_code) AS rank
                     , b.total_quantity                                                               quantity
                     , NVL(DECODE (A.cost_method_code
                                          , 'ACTUAL', A.onhand_value / (DECODE(c.vu_quantity
                                                                                      , 0, DECODE(b.total_quantity
                                                                                                         , 0, 1
                                                                                                         , b.total_quantity)
                                                                                      , c.vu_quantity))
                                          , A.unit_cost),0) unit_cost
                     , NVL(DECODE (A.cost_method_code
                                          , 'ACTUAL', A.onhand_value / (DECODE(c.vu_quantity
                                                                                      , 0, DECODE(b.total_quantity
                                                                                                         , 0, 1
                                                                                                         , b.total_quantity)
                                                                                      , c.vu_quantity))
                                          , A.unit_cost),0)*b.total_quantity value
                     , A.cost_element_id
                     , A.currency_code             AS functional_currency
                     , NVL(:p_as_of_date, SYSDATE) AS as_of_date
                     , b.inventory_org_id
                     , co.cost_org_name
                     , cb.cost_book_code
                     , vs.val_structure_code
                     , vu.val_unit_code
                     , et.item_number AS item_code
                     , et.description AS item_description
                     , ec.category_id
                     , ec.category_code
                     , ec.category_name
                     , itm_category.category_id   itm_category_id
                     , itm_category.category_code itm_category_code
                     , itm_category.category_name itm_category_name
                     , ce.cost_element_code
                     , ce.cost_element_type
                     , iod.organization_name AS inv_org_name
                     , ccob.ledger_id
                     , gl.NAME AS ledger_name
                     , iod.legal_entity
                     , fl.meaning
                     , IOD.organization_Code
                     , gcc.segment1 AS ENTITY
                     , gcc.segment2 AS ACCOUNT
                     , gcc.segment3 AS COST_CENTER
                     , gcc.segment5 AS INTER_COMPANY
                       -- , ioqd.subinventory_code
              FROM
                       fusion.cst_val_units_b      vu
                     , fusion.cst_val_structures_b vs
                     , fusion.cst_cost_books_vl    cb
                     , fusion.cst_cost_elements_vl ce
                     , fusion.cst_cost_orgs_v      co
                     , egp_system_items_vl         et
                     , ec
                     , fusion.cst_cost_org_books ccob
                     , gl_ledgers                gl
                     , iod
                     , A
                     , b
                     , c
                     , inv_units_of_measure_vl uom
                     , fnd_lookups             fl
                     , fnd_currencies          fc
                       --
                     , inv_onhand_quantities_detail ioqd
                     , itm_category
                     , cstmap
                     , gl_code_combinations gcc
              WHERE
                       A.cost_org_id           = b.cost_org_id
                       AND A.cost_method_code  = fl.lookup_code
                       AND fl.lookup_type      ='CST_COST_METHODS'
                       AND A.cost_book_id      = b.cost_book_id
                       AND A.val_unit_id       = b.val_unit_id
                       AND A.inventory_item_id = b.inventory_item_id
                       AND b.cost_org_id       = c.cost_org_id
                       AND b.cost_book_id      = c.cost_book_id
                       AND b.val_unit_id       = c.val_unit_id
                       AND b.inventory_item_id = c.inventory_item_id
                       --AND ( A.inventory_org_id = b.inventory_org_id or A.inventory_org_id = -1) --changed for bug 21869978, Inv Org derived from b so no need of join
                       -- AND
                       -- (
                       -- (
                       -- :p_val_unit IS NULL
                       -- OR
                       -- (
                       -- A.val_unit_id=:p_val_unit
                       -- )
                       -- )
                       -- )
                       AND A.val_unit_id       = vu.val_unit_id
                       AND vs.val_structure_id = vu.val_structure_id
                       AND A.cost_book_id      = cb.cost_book_id
                       AND A.cost_element_id   = ce.cost_element_id
                       -- AND et.item_number BETWEEN nvl(:p_item_from, et.item_number) AND nvl(:p_item_to, et.item_number)
                       --AND
                       -- (
                       -- (
                       -- :p_category_from IS NULL
                       -- )
                       -- OR ec.category_name BETWEEN nvl(:p_category_from, ec.category_name) AND nvl(:p_category_to, ec.category_name)
                       -- )
                       AND A.cost_org_id      = co.cost_org_id
                       AND A.cost_org_id      = ccob.cost_org_id
                       AND A.cost_book_id     = ccob.cost_book_id
                       AND ccob.ledger_id     = gl.ledger_id(+)
                       AND b.inventory_item_id= et.inventory_item_id
                       AND b.inventory_org_id = et.organization_id
                       AND b.inventory_item_id= ec.inventory_item_id(+)
                       AND b.inventory_org_id = ec.organization_id(+)
                       AND b.inventory_org_id = iod.organization_id
                       AND A.uom_code         = uom.uom_code(+)
                       AND fc.currency_code   =a.currency_code
                       --AND gl.name            = NVL(:p_ledger_name,gl.name)
                       -- AND decode(:p_txn_op
                       -- , 'N', decode(sign(nvl(decode (A.cost_method_code
                       -- , 'ACTUAL', round(round(A.onhand_value,nvl(fc.precision,2)) / (decode(b.total_quantity
                       -- , 0, 1
                       -- , b.total_quantity)),nvl(fc.extended_precision,5))
                       -- , round(A.unit_cost,nvl(fc.extended_precision,5))),0))
                       -- , 0, 0
                       -- , 1)
                       -- , 1)             =1
                       AND vs.val_structure_type_code= 'ASSET'
                       --decode(:p_valuation_type
                       -- , 'EXPENSE', 'EXPENSE'
                       -- ,'ASSET','ASSET'
                       -- ,'CONSIGNED')
                       -- AND
                       -- (
                       -- (
                       -- nvl(:p_neg_value,'Y')='Y'
                       -- )
                       -- OR
                       -- (
                       -- :p_neg_value        ='N'
                       -- AND b.total_quantity>0
                       -- )
                       -- )
                       AND b.total_quantity<>0
                       --
                       AND et.inventory_item_id           = ioqd.inventory_item_id
                       AND et.organization_id             = ioqd.organization_id
                       AND b.inventory_item_id            = itm_category.inventory_item_id(+)
                       AND b.inventory_org_id             = itm_category.organization_id(+)
                       AND cstmap.INPUT_VALUE_CONSTANT1(+)=IOD.organization_Code
                       -- AND cstmap.INPUT_VALUE_CONSTANT2(+)=TO_CHAR(itm_category.category_id)hz_relationships 
                       AND cstmap.code_combination_id     =gcc.code_combination_id(+)
                       AND A.currency_code                = 'MXN'
					   and  gcc.segment2='122515'
					   
                       -- AND et.ITEM_NUMBER       = '0100ST'
                       -- AND gl.NAME        = 'MT MEX PL MXN'
                       --
                       -- and ioqd.subinventory_code = nvl(:p_subinventory_code,ioqd.subinventory_code)
                       -- and b.inventory_org_id     = nvl(:p_inventory_org_id,b.inventory_org_id)
         )
		 -- WHERE ACCOUNT
GROUP BY
         ENTITY
       , ACCOUNT
       , COST_CENTER
       , INTER_COMPANY
       , functional_currency