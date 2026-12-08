-- ============================================================
-- REPORT  : Onhand Assets (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_COSTED_ATTR_ONHAND_V, CST_COSTED_VU_COSTS_V, CST_COSTED_VU_ONHAND_V, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_B, EGP_CATEGORIES_VL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, FND_CURRENCIES, FND_LOOKUPS, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS_X, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_AS_OF_DATE, :P_CATEGORY_FROM, :P_CATEGORY_TO, :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_INVENTORY_ORG_ID, :P_ITEM_FROM, :P_ITEM_TO, :P_NEG_VALUE, :P_SUBINVENTORY_CODE, :P_TXN_OP, :P_VAL_UNIT, :P_VALUATION_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 556.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH iod AS
     (
            SELECT
                   p.organization_id
                 , p.legal_entity_id legal_entity
                 , hou.NAME          organization_name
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
                     , sum(onhand_value) onhand_value
                     , DECODE(max(cost_method_code)
                                     , 'STANDARD', sum(unit_cost)
                                     , max(unit_cost)) unit_cost
                     , max(uom_code)                   uom_code
                     , max(currency_code)              currency_code
                     , max(cost_method_code)           cost_method_code
              FROM
                       cst_costed_vu_costs_v --changed for bug 21869978, earlier we used cst_costed_attr_costs_v
              WHERE
                       nvl(:p_as_of_date, SYSDATE) BETWEEN snapshot_date AND
                       (
                                eff_to_date-1
                       )
                       AND cost_org_id  = :p_cost_org_id
                       AND cost_book_id = :p_cost_book_id
              group by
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
                     , sum(quantity)    total_quantity
                     , max(vu_quantity) vu_quantity
              FROM
                       cst_costed_attr_onhand_v
              WHERE
                       nvl(:p_as_of_date, SYSDATE) BETWEEN snapshot_date AND
                       (
                                eff_to_date-1
                       )
                       AND cost_org_id  = :p_cost_org_id
                       AND cost_book_id = :p_cost_book_id
              group by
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
                   nvl(:p_as_of_date, SYSDATE) BETWEEN snapshot_date AND
                   (
                          eff_to_date-1
                   )
                   AND cost_org_id  = :p_cost_org_id
                   AND cost_book_id = :p_cost_book_id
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
SELECT
         A.cost_org_id
       , A.cost_book_id
       , A.val_unit_id
       , A.inventory_item_id
       , uom.unit_of_measure
       , DENSE_RANK() OVER (ORDER BY et.item_number,ec.category_name, val_unit_code) AS rank
       , b.total_quantity                                                               quantity
       ,
          --  nvl(decode (A.cost_method_code, 'ACTUAL', A.onhand_value / (decode(b.total_quantity, 0, 1, b.total_quantity)), A.unit_cost),0) unit_cost,
          --  nvl(decode (A.cost_method_code, 'ACTUAL', A.onhand_value / (decode(b.vu_quantity, 0, 1, b.vu_quantity)), A.unit_cost),0) unit_cost,
          --  a.unit_cost unit_cost, --changed for bug 21869978, actual method cost is also calculated in the view itself, so no special logic needed
         --  nvl(decode (A.cost_method_code, 'ACTUAL', A.onhand_value, A.unit_cost*b.total_quantity),0) value,
          --  nvl(decode (A.cost_method_code, 'ACTUAL', A.onhand_value / (decode(b.vu_quantity, 0, 1, b.vu_quantity)), A.unit_cost),0)*b.total_quantity value,
          --  (A.unit_cost*b.total_quantity) value, --changed for bug 21869978 actual method cost is also calculated in the view itself, so no special logic needed
         --added for bug 25175168: to get the correct VU_Quantity when VU is at inv org and txns are at subinv level
         nvl(decode (A.cost_method_code
                            , 'ACTUAL', A.onhand_value / (decode(c.vu_quantity
                                                                        , 0, decode(b.total_quantity
                                                                                           , 0, 1
                                                                                           , b.total_quantity)
                                                                        , c.vu_quantity))
                            , A.unit_cost),0) unit_cost
       , nvl(decode (A.cost_method_code
                            , 'ACTUAL', A.onhand_value / (decode(c.vu_quantity
                                                                        , 0, decode(b.total_quantity
                                                                                           , 0, 1
                                                                                           , b.total_quantity)
                                                                        , c.vu_quantity))
                            , A.unit_cost),0)*b.total_quantity value
       , A.cost_element_id
       , A.currency_code             AS functional_currency
       , nvl(:p_as_of_date, SYSDATE) AS as_of_date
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
       , ioqd.subinventory_code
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
         AND
         (
                  (
                           :p_val_unit IS NULL
                           OR
                           (
                                    A.val_unit_id=:p_val_unit
                           )
                  )
         )
         AND A.val_unit_id       = vu.val_unit_id
         AND vs.val_structure_id = vu.val_structure_id
         AND A.cost_book_id      = cb.cost_book_id
         AND A.cost_element_id   = ce.cost_element_id
         AND et.item_number BETWEEN nvl(:p_item_from, et.item_number) AND nvl(:p_item_to, et.item_number)
         AND
         (
                  (
                           :p_category_from IS NULL
                  )
                  OR ec.category_name BETWEEN nvl(:p_category_from, ec.category_name) AND nvl(:p_category_to, ec.category_name)
         )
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
         and fc.currency_code   =a.currency_code
         AND decode(:p_txn_op
                           , 'N', decode(sign(nvl(decode (A.cost_method_code
                                                                 , 'ACTUAL', round(round(A.onhand_value,nvl(fc.precision,2)) / (decode(b.total_quantity
                                                                                                                                              , 0, 1
                                                                                                                                              , b.total_quantity)),nvl(fc.extended_precision,5))
                                                                 , round(A.unit_cost,nvl(fc.extended_precision,5))),0))
                                                , 0, 0
                                                , 1)
                           , 1)        =1
         AND vs.val_structure_type_code= decode(:p_valuation_type
                                                       , 'EXPENSE', 'EXPENSE'
                                                       ,'ASSET','ASSET'
                                                       ,'CONSIGNED')
         AND
         (
                  (
                           nvl(:p_neg_value,'Y')='Y'
                  )
                  OR
                  (
                           :p_neg_value        ='N'
                           AND b.total_quantity>0
                  )
         )
         AND b.total_quantity<>0
         --
         AND et.inventory_item_id = ioqd.inventory_item_id
         AND et.organization_id   = ioqd.organization_id
         AND b.inventory_item_id  = itm_category.inventory_item_id(+)
         AND b.inventory_org_id   = itm_category.organization_id(+)
         --
         and ioqd.subinventory_code = nvl(:p_subinventory_code,ioqd.subinventory_code)
         and b.inventory_org_id     = nvl(:p_inventory_org_id,b.inventory_org_id)
ORDER BY
         rank
       , val_unit_id