-- ============================================================
-- REPORT  : Projects Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_B, CST_COST_ELEMENTS_B, CST_COST_ORG_BOOKS, CST_COST_ORG_PARAMETERS, CST_COST_ORGS_V, CST_DEL_ONHAND_DETAILS, CST_DEL_ONHAND_VALUATIONS, CST_TRANSACTIONS, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_B, EGP_CATEGORIES_VL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_BV, FND_LOOKUPS, GL_LEDGERS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, PJF_PROJ_ELEMENTS_B, PJF_PROJECTS_ALL_B
-- PARAMS  : :P_CATEGORY_FROM, :P_CATEGORY_TO, :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_COST_SUMMARIZATION, :P_ITEM_FROM, :P_ITEM_TO, :P_ITEM_TYPE, :P_NEG_VALUE, :P_ORGANIZATION_ID, :P_PERIOD_NAME, :P_PROJECT_ID, :P_SUBINVENTORY_CODE, :P_TERRITORY_CODE, :P_TXN_OP, :P_VAL_UNIT, :P_VALUATION_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 561.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : projects, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  *
FROM
  (
    WITH iod AS
      (
        SELECT
          p.organization_id
          , p.legal_entity_id legal_entity
          , hou.name organization_name
        FROM
          HR_ORGANIZATION_UNITS_F_TL hou
          , inv_org_parameters p
        WHERE
          p.organization_id = hou.organization_id
        AND TRUNC(sysdate) BETWEEN hou.EFFECTIVE_START_DATE AND hou.EFFECTIVE_END_DATE
        AND hou.LANGUAGE = USERENV('LANG') )
      ,a AS
      (
        SELECT
          caod.cost_org_id
                  , caod.cost_book_id
                  , caod.val_unit_id
                  , caod.rec_trxn_id
                  , caod.inventory_item_id
                  , DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y',-1
              ,'N',caod.cost_element_id) cost_element_id
          , DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y','ALL'
              ,'N',cost_element_code) cost_element_code
          , DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y','ALL'
              ,'N',cost_element_type) cost_element_type
          , MAX(DECODE(cost_method_code
                                  ,'STANDARD',standard_cost
              ,'PERPETUAL_AVERAGE',perp_average_cost
                ,'ACTUAL'         ,unit_cost) ) unit_cost
          , uom_code
          , currency_code
          , cost_method_code
          , period_name
        FROM
          cst_del_onhand_details caod
          , cst_cost_elements_b ce
        WHERE
          caod.cost_element_id = ce.cost_element_id
        AND caod.cost_org_id =:p_cost_org_id
        AND caod.cost_book_id =:p_cost_book_id
        AND caod.period_name =:p_period_name
        AND (
            :p_val_unit IS NULL
          OR (
              caod.val_unit_id =:p_val_unit ) )
        GROUP BY
          caod.cost_org_id
                  , caod.cost_book_id
                  , caod.val_unit_id
                  , caod.rec_trxn_id
                  , caod.inventory_item_id
                  , DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y',-1
              ,'N',caod.cost_element_id)
          , DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y','ALL'
              ,'N',ce.cost_element_code)
          , DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y','ALL'
              ,'N',ce.cost_element_type)
          , caod.uom_code
          , caod.currency_code
          , caod.cost_method_code
          , caod.period_name )
          ,b AS
      (
        SELECT
          cdov.cost_org_id
                                  , cdov.cost_book_id
                                  , cdov.period_name
                                  , cdov.val_unit_id
                                  , cdov.rec_trxn_id
                                  , cdov.inventory_item_id
                                  , cdov.inventory_org_id
                                  , cdov.subinventory_code
                                  , cdov.country_of_origin_code
                                  , cdov.locator_id
                                  , cdov.project_id
                                  , cdov.task_id
                                  , SUM(cdov.quantity_onhand) total_quantity
                                  , DECODE(cdov.cost_method_code
                                  ,'STANDARD',standard_cost
              ,'PERPETUAL_AVERAGE',perp_average_cost
                ,'ACTUAL'         ,unit_cost) total_unit_cost
        FROM
          cst_del_onhand_valuations cdov
        WHERE
          cdov.cost_org_id =:p_cost_org_id
        AND cdov.cost_book_id =:p_cost_book_id
        AND cdov.period_name =:p_period_name
        AND (
            :p_organization_id IS NULL
          OR inventory_org_id =:p_organization_id )
        AND (
            :p_subinventory_code IS NULL
          OR subinventory_code =:p_subinventory_code )
        AND (
            :p_project_id IS NULL
          OR project_id =:p_project_id )
        AND (
            :p_territory_code IS NULL
          OR country_of_origin_code =:p_territory_code )
        AND (
            :p_val_unit IS NULL
          OR (
              val_unit_id =:p_val_unit ) )
        GROUP BY
          cdov.cost_org_id
                                  , cdov.cost_book_id
                                  , cdov.period_name
                                  , cdov.val_unit_id
                                  , cdov.rec_trxn_id
                                  , cdov.inventory_item_id
                                  , cdov.inventory_org_id
                                  , cdov.subinventory_code
                                  , cdov.country_of_origin_code
                                  , cdov.locator_id
                                  , cdov.project_id
                                  , cdov.task_id
                                  , DECODE(cdov.cost_method_code
                                  ,'STANDARD',standard_cost
              ,'PERPETUAL_AVERAGE',perp_average_cost
                ,'ACTUAL'         ,unit_cost)
        HAVING
          (
            SUM(cdov.quantity_onhand) <> 0
          AND (
              (
                (
                  nvl(:p_neg_value,'Y') = 'Y' )
              OR (
                  :p_neg_value                = 'N'
                AND SUM(cdov.quantity_onhand) > 0 )
              OR (
                  :p_neg_value                = 'NEGATIVE_ONLY'
                AND SUM(cdov.quantity_onhand) < 0 ) ) ) ) )
      ,ec AS
      (
        SELECT
          eic.inventory_item_id
          , eic.category_id
          , eic.organization_id
          , ecv.category_name
          , ecv.category_code
        FROM
          egp_item_categories eic
          , egp_default_category_sets edc
          , egp_categories_vl ecv
        WHERE
          eic.category_set_id      = edc.category_set_id
        AND edc.functional_area_id = 5
        AND eic.category_id        = ecv.category_id )
      , et as
      (
        select
          esi.organization_id
          ,esi.inventory_item_id
          , esi.item_number AS item_code
          ,
          CASE
          WHEN
            esi.item_type IS NOT NULL
          THEN
            (
              SELECT
                meaning
              FROM
                fnd_lookups
              WHERE
                lookup_type   = 'EGP_ITEM_TYPE'
              AND lookup_code = esi.item_type )
          ELSE
            NULL
          END AS item_type
        from
          egp_system_items_bv esi
          ,cst_cost_org_parameters ccop
        where
          (
            :p_item_type IS NULL
          OR esi.item_type =:p_item_type )
        AND (
            (
              :p_item_from IS NULL )
          OR esi.item_number BETWEEN nvl(:p_item_from,esi.item_number)
          AND nvl(:p_item_to,esi.item_number) )
        AND (
            ccop.cost_org_id                  = :p_cost_org_id
          and ccop.validation_organization_id = esi.organization_id ) )
      ,c AS
      (
        SELECT
          b.cost_org_id
                  , b.cost_book_id
                  , b.inventory_item_id
                  , b.val_unit_id
                  , b.rec_trxn_id
                  , a.uom_code
                  , a.cost_method_code
                  , b.total_quantity sum_quantity
                  , b.total_quantity quantity
                  , DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y',b.total_unit_cost
              ,'N',a.unit_cost) unit_cost
          , nvl( (DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y',b.total_unit_cost
              ,'N',a.unit_cost) ) * b.total_quantity,0) value
          , DECODE(nvl(:p_cost_summarization,'Y')
            ,'Y',-1
              ,a.cost_element_id) cost_element_id
          , a.currency_code AS functional_currency
          , a.cost_element_code
          , a.cost_element_type
          , b.inventory_org_id
          , b.subinventory_code
          , b.country_of_origin_code
          , b.locator_id
          , b.project_id
          , b.task_id
        FROM
          a
          , b
        WHERE
          b.cost_org_id         = a.cost_org_id
        AND b.cost_book_id      = a.cost_book_id
        AND b.val_unit_id       = a.val_unit_id
        AND b.inventory_item_id = a.inventory_item_id
        AND a.period_name       = b.period_name
        AND (
            (
              nvl(:p_txn_op,'Y') = 'Y' )
          OR (
              :p_txn_op = 'N'
            AND DECODE(nvl(:p_cost_summarization,'Y')
                      ,'Y',b.total_unit_cost
                  ,'N',a.unit_cost) > 0 ) )
        AND (
            b.rec_trxn_id = a.rec_trxn_id )
        
        UNION
        
        SELECT
          b.cost_org_id
                  , b.cost_book_id
                  , b.inventory_item_id
                  , b.val_unit_id
                  , b.rec_trxn_id
                  , a.uom_code
                  , a.cost_method_code
                  , b.total_quantity sum_quantity
                  , b.total_quantity quantity
                  , DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y',b.total_unit_cost
              ,'N',a.unit_cost) unit_cost
          , nvl( (DECODE(nvl(:p_cost_summarization,'Y')
                  ,'Y',b.total_unit_cost
              ,'N',a.unit_cost) ) * b.total_quantity,0) value
          , DECODE(nvl(:p_cost_summarization,'Y')
            ,'Y',-1
              ,a.cost_element_id) cost_element_id
          , a.currency_code AS functional_currency
          , a.cost_element_code
          , a.cost_element_type
          , b.inventory_org_id
          , b.subinventory_code
          , b.country_of_origin_code
          , b.locator_id
          , b.project_id
          , b.task_id
        FROM
          a
          , b
        WHERE
          b.cost_org_id         = a.cost_org_id
        AND b.cost_book_id      = a.cost_book_id
        AND b.val_unit_id       = a.val_unit_id
        AND b.inventory_item_id = a.inventory_item_id
        AND a.period_name       = b.period_name
        AND (
            (
              nvl(:p_txn_op,'Y') = 'Y' )
          OR (
              :p_txn_op = 'N'
            AND DECODE(nvl(:p_cost_summarization,'Y')
                      ,'Y',b.total_unit_cost
                  ,'N',a.unit_cost) > 0 ) )
        AND (
            a.rec_trxn_id =-1 ) )
    SELECT
      uom.unit_of_measure uom_code
      , c.rec_trxn_id
      , c.sum_quantity
      , c.quantity
      , c.unit_cost
      , c.value
      , c.cost_element_id
      , c.functional_currency
      , nvl(ct.txn_source_doc_type,ct.txn_source_ref_doc_type)     AS txn_source_doc_type
      , nvl(ct.txn_source_doc_number,ct.txn_source_ref_doc_number) AS txn_source_doc_number
      , ( txn_source_doc_type || '~' || txn_source_doc_number )    AS source_ref
      , co.cost_org_name
      , cb.cost_book_code
      , vu.val_unit_code
      , et.item_code
      , et.item_type
      , ec.category_code
      , ec.category_name
      , c.cost_element_code cost_element_code
      , c.cost_element_type cost_element_type
      , iod.organization_name AS inv_org_name
      , c.subinventory_code
      , gl.name AS ledger_name
      , iod.legal_entity
      , fl.meaning
      , ppav.segment1 project_number
      , ptv.element_number task_number
      , c.country_of_origin_code
    FROM
      c
      , cst_val_units_b vu
      , cst_val_structures_b vs
      , cst_cost_books_b cb
      , cst_cost_orgs_v co
      , et
      , ec
      , cst_cost_org_books ccob
      , gl_ledgers gl
      , iod
      , cst_transactions ct
      , inv_units_of_measure_vl uom
      , fnd_lookups fl
      , PJF_PROJ_ELEMENTS_B ptv
      , pjf_projects_all_b ppav
      , cst_cost_org_parameters ccop
    WHERE
      c.cost_method_code    = fl.lookup_code
    AND fl.lookup_type      = 'CST_COST_METHODS'
    AND c.val_unit_id       = vu.val_unit_id
    AND vs.val_structure_id = vu.val_structure_id
    AND c.cost_book_id      = cb.cost_book_id
    AND (
        (
          :p_category_from IS NULL )
      OR ec.category_name BETWEEN nvl(:p_category_from,ec.category_name)
      AND nvl(:p_category_to,ec.category_name) )
    AND c.cost_org_id                   = co.cost_org_id
    AND c.cost_org_id                   = ccob.cost_org_id
    AND c.cost_book_id                  = ccob.cost_book_id
    AND ccob.ledger_id                  = gl.ledger_id (+)
    AND c.cost_org_id                   = ccop.cost_org_id
    AND c.inventory_item_id             = et.inventory_item_id
    AND ccop.validation_organization_id = et.organization_id
    AND c.inventory_item_id             = ec.inventory_item_id (+)
    AND c.inventory_org_id              = ec.organization_id (  +)
    AND c.inventory_org_id              = iod.organization_id
    AND ptv.PROJ_ELEMENT_ID (                           +)         = c.task_id
    AND ppav.project_id (                               +)         = c.project_id
    AND c.uom_code                      = uom.uom_code (+)
    AND c.rec_trxn_id                   = ct.transaction_id
    AND c.cost_org_id                   = ct.cost_org_id
    AND c.cost_book_id                  = ct.cost_book_id
    AND c.val_unit_id                   = ct.val_unit_id
    AND c.inventory_item_id             = ct.inventory_item_id
    AND vs.val_structure_type_code      = DECODE(:p_valuation_type
                  ,'EXPENSE','EXPENSE'
          ,'ASSET','ASSET'
            ,'CONSIGNED') ) fq
ORDER BY
  item_code
  , category_name
  , val_unit_code
  , rec_trxn_id