-- ============================================================
-- REPORT  : Costing Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGO_CHANGE_EFF_B, EGO_CHANGE_LINES_B, EGO_ENGINEERING_CHANGES_B, EGP_CATEGORIES_B, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_B, EGP_COMPONENTS_B, EGP_ITEM_CAT_ASSIGNMENTS, EGP_ITEM_CLASSES_TL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : :P_COST_REQUEST
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 922.sql (last saved 2026-11-25)
-- FAMILY  : F396 (variant)
-- TAGS    : costing, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With STD_COST AS
     (
            SELECT
                   csc.std_cost_id
                 , esi.item_number
                 , cvuc.cost_org_code
                 , cvuc.inv_org_code
                 , ROUND(csc.total_cost, 5) as total_cost
            FROM   cst_cost_books_b ccbb
                 , cst_val_unit_combinations cvuc
                 , CST_VAL_UNITS_B cvub
                 , cst_std_costs csc
                 , egp_system_items_b esi
                 , cst_scenarios cs
            WHERE  cvub.cost_book_id = ccbb.cost_book_id
            AND    csc.VAL_UNIT_ID = cvub.VAL_UNIT_ID
            AND    csc.COST_BOOK_ID = ccbb.cost_book_id
            AND    esi.inventory_item_id = csc.inventory_item_id
            AND    esi.organization_id = csc.INVENTORY_ORG_ID
            AND    csc.scenario_id = cs.scenario_id
            AND    cs.state_code = 'PUBLISH'
            AND    ccbb.cost_book_code = 'KCO Primary Cost Book'
            AND    (
                     cvub.VAL_UNIT_CODE = 'KCO_CST_ORG_'
                     ||cvuc.INV_ORG_CODE
                     ||'_INV'
                     or cvub.VAL_UNIT_CODE = 'KCO_CST_ORG_'
                     ||cvuc.INV_ORG_CODE
                     ||'_EXP')
            AND    (
                     CSC.STATUS_CODE = 'PUBLISHED'
                     AND CSC.EFFECTIVE_START_DATE <= SYSDATE
                     AND NVL(CSC.EFFECTIVE_END_DATE, SYSDATE + 1) > SYSDATE)
            AND    cvuc.inv_org_code =
                   (
                          SELECT
                                 ECEB.ATTRIBUTE_CHAR1 AS inv_org_code
                          FROM   EGO_ENGINEERING_CHANGES_B EECB
                               , EGO_CHANGE_EFF_B ECEB
                          WHERE  EECB.CHANGE_ID = ECEB.CHANGE_ID (+)
                          AND    ECEB.CONTEXT_CODE (+) = 'CostRequestAdditionalDetails'
                          AND    EECB.CHANGE_NOTICE in (:p_cost_request) ) )
   , AVG_COST AS
     (
              SELECT
                       cvuc.cost_org_code
                     , cvuc.inv_org_code
                     , esi.item_number
                     , ROUND(AVG(csc.total_cost), 5) AS avg_total_cost
              FROM     cst_cost_books_b ccbb
                     , cst_val_unit_combinations cvuc
                     , CST_VAL_UNITS_B cvub
                     , cst_std_costs csc
                     , egp_system_items_b esi
                     , cst_scenarios cs
              WHERE    cvub.cost_book_id = ccbb.cost_book_id
              AND      csc.VAL_UNIT_ID = cvub.VAL_UNIT_ID
              AND      csc.COST_BOOK_ID = ccbb.cost_book_id
              AND      esi.inventory_item_id = csc.inventory_item_id
              AND      esi.organization_id = csc.INVENTORY_ORG_ID
              AND      csc.scenario_id = cs.scenario_id
              AND      COST_BOOK_CODE = 'KCO Reporting Cost Book'
              AND      cvub.VAL_UNIT_CODE = 'KCO CO'
                       ||'-'
                       ||cvuc.INV_ORG_CODE
              AND      cvuc.enabled_flag = 'Y'
              AND      cvuc.inv_org_code =
                       (
                              SELECT
                                     ECEB.ATTRIBUTE_CHAR1
                              FROM   EGO_ENGINEERING_CHANGES_B EECB
                                   , EGO_CHANGE_EFF_B ECEB
                              WHERE  EECB.CHANGE_ID = ECEB.CHANGE_ID (+)
                              AND    ECEB.CONTEXT_CODE (+) = 'CostRequestAdditionalDetails'
                              AND    EECB.CHANGE_NOTICE in (:p_cost_request) )
              AND      cs.effective_start_date >=
                       (
                              SELECT
                                     TRUNC(ECEB.ATTRIBUTE_DATE2, 'MM')
                              FROM   EGO_ENGINEERING_CHANGES_B EECB
                                   , EGO_CHANGE_EFF_B ECEB
                              WHERE  EECB.CHANGE_ID = ECEB.CHANGE_ID (+)
                              AND    ECEB.CONTEXT_CODE (+) = 'CostRequestAdditionalDetails'
                              AND    EECB.CHANGE_NOTICE in (:p_cost_request) )
              AND      cs.effective_start_date <=
                       (
                              SELECT
                                     TRUNC(ECEB.ATTRIBUTE_DATE3, 'MM')
                              FROM   EGO_ENGINEERING_CHANGES_B EECB
                                   , EGO_CHANGE_EFF_B ECEB
                              WHERE  EECB.CHANGE_ID = ECEB.CHANGE_ID (+)
                              AND    ECEB.CONTEXT_CODE (+) = 'CostRequestAdditionalDetails'
                              AND    EECB.CHANGE_NOTICE in (:p_cost_request) )
              GROUP BY cvuc.cost_org_code
                     , cvuc.inv_org_code
                     , esi.item_number )
   , BOM_STRUCT AS
     (
                       SELECT
                                         LEVEL AS bom_level
                                       , bom.organization_code
                                       , bom.component_num AS sub_item_number
                                       , bom.component_descr AS sub_item_description
                                       , bom.item_type
                                       , bom.item_class_name AS sub_item_class
                                       , bom.qty AS component_quantity
                                       , bom.uom
                                       , bom.inventory_item_status_code
                                       , bom.assembly_num AS parent_item
                                       , bom.inventory_item_id
                                       , CONNECT_BY_ROOT bom.assembly_num AS root_assembly
                                       , bom.sequence
                       FROM              (
                                                         SELECT distinct
                                                                         org_params.organization_code
                                                                       , parent.item_number AS assembly_num
                                                                       , comp.item_number AS component_num
                                                                       , comp.description AS component_descr
                                                                       , comp.item_type
                                                                       , item_class.item_class_name
                                                                       , comp_data.component_quantity AS qty
                                                                       , comp.primary_uom_code AS uom
                                                                       , comp.inventory_item_status_code
                                                                       , comp.inventory_item_id
                                                                       , comp_data.item_num AS sequence
                                                         FROM            egp_structures_b struct
                                                                       , egp_system_items_b parent
                                                                       , egp_components_b comp_data
                                                                       , egp_system_items_vl comp
                                                                       , inv_org_parameters org_params
                                                                       , egp_item_classes_tl item_class
                                                         WHERE           TO_NUMBER(struct.pk1_value) = parent.inventory_item_id
                                                         AND             TO_NUMBER(struct.pk2_value) = parent.organization_id
                                                         AND             comp_data.bill_sequence_id = struct.common_bill_sequence_id
                                                         AND             TO_NUMBER(comp_data.pk1_value) = comp.inventory_item_id
                                                         AND             TO_NUMBER(comp_data.pk2_value) = comp.organization_id
                                                         AND             parent.organization_id = org_params.organization_id
                                                         AND             comp.item_catalog_group_id = item_class.item_class_id
                                                         AND             item_class.language = USERENV('LANG')
                                                         AND             (
                                                                           (
                                                                             struct.alternate_bom_designator, org_params.organization_code) in
                                                                           (
                                                                                  SELECT
                                                                                         NVL(ECEB.ATTRIBUTE_CHAR7, 'Primary') As alternate_bom_designator
                                                                                       , ECEB.ATTRIBUTE_CHAR1 AS organization_code
                                                                                  FROM   EGO_ENGINEERING_CHANGES_B EECB
                                                                                       , EGO_CHANGE_EFF_B ECEB
                                                                                       , EGO_CHANGE_LINES_B ECLB
                                                                                       , EGP_SYSTEM_ITEMS_B ESIB
                                                                                  WHERE  EECB.CHANGE_ID = ECEB.CHANGE_ID (+)
                                                                                  AND    ECEB.CONTEXT_CODE (+) = 'CostRequestAdditionalDetails'
                                                                                  AND    EECB.CHANGE_ID = ECLB.CHANGE_ID
                                                                                  AND    ESIB.ORGANIZATION_ID = ECLB.ORGANIZATION_ID
                                                                                  AND    ESIB.INVENTORY_ITEM_ID = ECLB.PK1_VALUE
                                                                                  AND    EECB.CHANGE_NOTICE in (:p_cost_request) ))
                                                         AND             comp.item_type IS NOT NULL
                                                         AND             struct.effectivity_control = 1
                                                         AND             comp_data.effectivity_date <= SYSDATE
                                                         AND             NVL(comp_data.disable_date, SYSDATE + 1) > SYSDATE ) bom START WITH bom.assembly_num =
                                         (
                                                SELECT
                                                       ESIB.ITEM_NUMBER AS assembly_num
                                                FROM   EGO_ENGINEERING_CHANGES_B EECB
                                                     , EGO_CHANGE_EFF_B ECEB
                                                     , EGO_CHANGE_LINES_B ECLB
                                                     , EGP_SYSTEM_ITEMS_B ESIB
                                                WHERE  EECB.CHANGE_ID = ECEB.CHANGE_ID (+)
                                                AND    ECEB.CONTEXT_CODE (+) = 'CostRequestAdditionalDetails'
                                                AND    EECB.CHANGE_ID = ECLB.CHANGE_ID
                                                AND    ESIB.ORGANIZATION_ID = ECLB.ORGANIZATION_ID
                                                AND    ESIB.INVENTORY_ITEM_ID = ECLB.PK1_VALUE
                                                AND    EECB.CHANGE_NOTICE in (:p_cost_request) ) CONNECT BY NOCYCLE PRIOR bom.component_num = bom.assembly_num
                       ORDER SIBLINGS BY bom.component_num
                                       , bom.assembly_num
                                       , bom.sequence )
SELECT
         :p_cost_request As cost_request_number
       , bom_struct.organization_code
       , bom_struct.sub_item_number item_number
       , bom_struct.sub_item_description As item_description
       , bom_struct.sub_item_class AS item_class
       , (
                select
                       ect.category_name
                from   egp_item_cat_assignments eica
                     , egp_system_items_b esib
                     , egp_category_sets_b ecsb
                     , EGP_CATEGORIES_B ecb
                     , inv_org_parameters org_params
                     , EGP_CATEGORIES_TL ect
                where  eica.INVENTORY_ITEM_ID = esib.INVENTORY_ITEM_ID
                and    ecsb.CATEGORY_SET_ID = eica.CATEGORY_SET_ID
                and    ecb.CATEGORY_ID = eica.CATEGORY_ID
                and    org_params.ORGANIZATION_ID = esib.ORGANIZATION_ID
                and    ect.CATEGORY_ID = ecb.CATEGORY_ID
                and    ecsb.CATALOG_CODE = 'Enterprise_Product_Catalog'
                and    org_params.organization_code = 'IMO'
                And    esib.item_number = bom_struct.sub_item_number ) as item_category
       , bom_struct.inventory_item_status_code AS item_status
       , bom_struct.component_quantity AS quantity
       , bom_struct.UOM
       , std_cst.total_cost As standard_cost
       , avg_cst.avg_total_cost AS month_24_forecast_cost
FROM     BOM_STRUCT bom_struct
       , STD_COST std_cst
       , AVG_COST avg_cst
WHERE    bom_struct.sub_item_number = std_cst.item_number (+)
AND      bom_struct.organization_code = std_cst.inv_org_code (+)
AND      bom_struct.sub_item_number = avg_cst.item_number (+)
AND      bom_struct.organization_code = avg_cst.inv_org_code (+)
ORDER BY bom_level