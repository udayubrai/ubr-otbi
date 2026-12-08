-- ============================================================
-- REPORT  : Costing Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGO_CHANGE_EFF_B, EGO_CHANGE_LINES_B, EGO_ENGINEERING_CHANGES_B, EGP_CATEGORIES_B, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_B, EGP_COMPONENTS_B, EGP_ITEM_CAT_ASSIGNMENTS, EGP_ITEM_CLASSES_TL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : :P_COST_REQUEST
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 921.sql (last saved 2026-11-25)
-- FAMILY  : F396 (variant)
-- TAGS    : costing, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With STD_COST AS
     (
                SELECT
                           csc.std_cost_id
                         ,
                           -- cvud.val_unit_id,
                           -- cvud.cost_book_id,
                           -- cvud.val_structure_id,
                           -- csc.inventory_item_id,
                           --  cvuc.val_unit_combination_id,
                           -- esi.organization_id AS esi_organization_id,
                           --  esi.inventory_item_id AS esi_inventory_item_id,
                           --ccbb.cost_book_code,
                           esi.item_number
                         , cvuc.cost_org_code
                         , cvuc.inv_org_code
                         ,
                           -- cceb.cost_element_code,
                           -- cs.scenario_number,
                           -- ROUND(cscd.unit_cost, 5) as unit_cost,
                           ROUND(csc.total_cost, 5) as total_cost
                FROM       cst_cost_books_b         ccbb
                CROSS JOIN cst_val_unit_combinations cvuc
                JOIN       CST_VAL_UNITS_B cvub
                on         ccbb.cost_book_id = cvub.cost_book_id
                JOIN       cst_std_costs csc
                ON         csc.VAL_UNIT_ID  = cvub.VAL_UNIT_ID
                AND        csc.COST_BOOK_ID = ccbb.cost_book_id
                JOIN       egp_system_items_b esi
                ON         esi.inventory_item_id = csc.inventory_item_id
                and        esi.organization_id   = csc.INVENTORY_ORG_ID
                JOIN       cst_scenarios cs
                ON         csc.scenario_id = cs.scenario_id
                           --JOIN cst_std_cost_details cscd ON csc.std_cost_id = cscd.std_cost_id
                           --JOIN cst_cost_elements_b cceb ON cscd.cost_element_id = cceb.cost_element_id
                WHERE      cs.state_code = 'PUBLISH'
                           --AND esi.item_number in ('404-0020','401-4500')
                AND        ccbb.cost_book_code = 'KCO Primary Cost Book'
                AND        (
                             cvub.VAL_UNIT_CODE = 'KCO_CST_ORG_'
                             ||cvuc.INV_ORG_CODE
                             ||'_INV'
                             or cvub.VAL_UNIT_CODE = 'KCO_CST_ORG_'
                             ||cvuc.INV_ORG_CODE
                             ||'_EXP')
                AND        (
                             CSC.STATUS_CODE                              = 'PUBLISHED'
                             AND CSC.EFFECTIVE_START_DATE                 <= SYSDATE
                             AND NVL(CSC.EFFECTIVE_END_DATE, SYSDATE + 1) > SYSDATE)
                AND        cvuc.inv_org_code =
                           (
                                     SELECT
                                               ECEB.ATTRIBUTE_CHAR1      AS inv_org_code
                                     FROM      EGO_ENGINEERING_CHANGES_B EECB
                                     LEFT JOIN EGO_CHANGE_EFF_B ECEB
                                     ON        EECB.CHANGE_ID    = ECEB.CHANGE_ID
                                     AND       ECEB.CONTEXT_CODE = 'CostRequestAdditionalDetails'
                                     WHERE     1                 =1
                                     AND       EECB.CHANGE_NOTICE in (:p_cost_request) ) )
   , AVG_COST AS
     (
                SELECT
                           cvuc.cost_org_code
                         , cvuc.inv_org_code
                         , esi.item_number
                         ,
                           --cs.scenario_number,
                           ROUND(AVG(csc.total_cost), 5) AS avg_total_cost
                from       cst_cost_books_b              ccbb
                CROSS JOIN cst_val_unit_combinations cvuc
                JOIN       CST_VAL_UNITS_B cvub
                on         ccbb.cost_book_id = cvub.cost_book_id
                JOIN       cst_std_costs csc
                ON         csc.VAL_UNIT_ID  = cvub.VAL_UNIT_ID
                AND        csc.COST_BOOK_ID = ccbb.cost_book_id
                JOIN       egp_system_items_b esi
                ON         esi.inventory_item_id = csc.inventory_item_id
                and        esi.organization_id   = csc.INVENTORY_ORG_ID
                JOIN       cst_scenarios cs
                ON         csc.scenario_id = cs.scenario_id
                Where      1               = 1
                           --AND cvuc.INV_ORG_CODE = 'WA105'
                AND        COST_BOOK_CODE = 'KCO Reporting Cost Book'
                           --AND esi.item_number in ('404-0020','401-4500')
                AND        cvub.VAL_UNIT_CODE = 'KCO CO'
                           ||'-'
                           ||cvuc.INV_ORG_CODE
                           --AND (CSC.STATUS_CODE = 'PUBLISHED' AND CSC.EFFECTIVE_START_DATE <= SYSDATE AND NVL(CSC.EFFECTIVE_END_DATE, SYSDATE + 1) > SYSDATE)
                AND        cvuc.enabled_flag = 'Y'
                AND        cvuc.inv_org_code =
                           (
                                     SELECT
                                               ECEB.ATTRIBUTE_CHAR1
                                     FROM      EGO_ENGINEERING_CHANGES_B EECB
                                     LEFT JOIN EGO_CHANGE_EFF_B ECEB
                                     ON        EECB.CHANGE_ID    = ECEB.CHANGE_ID
                                     AND       ECEB.CONTEXT_CODE = 'CostRequestAdditionalDetails'
                                     WHERE     1                 =1
                                     AND       EECB.CHANGE_NOTICE in (:p_cost_request) )
                AND        cs.effective_start_date >=
                           (
                                     SELECT
                                               TRUNC(ECEB.ATTRIBUTE_DATE2, 'MM')
                                     FROM      EGO_ENGINEERING_CHANGES_B EECB
                                     LEFT JOIN EGO_CHANGE_EFF_B ECEB
                                     ON        EECB.CHANGE_ID    = ECEB.CHANGE_ID
                                     AND       ECEB.CONTEXT_CODE = 'CostRequestAdditionalDetails'
                                     WHERE     1                 =1
                                     AND       EECB.CHANGE_NOTICE in (:p_cost_request) )
                AND        cs.effective_start_date <=
                           (
                                     SELECT
                                               TRUNC(ECEB.ATTRIBUTE_DATE3, 'MM')
                                     FROM      EGO_ENGINEERING_CHANGES_B EECB
                                     LEFT JOIN EGO_CHANGE_EFF_B ECEB
                                     ON        EECB.CHANGE_ID    = ECEB.CHANGE_ID
                                     AND       ECEB.CONTEXT_CODE = 'CostRequestAdditionalDetails'
                                     WHERE     1                 =1
                                     AND       EECB.CHANGE_NOTICE in (:p_cost_request) )
                           -- AND cs.effective_start_date >= TRUNC(crd.VALID_PERIOD_FROM, 'MM')
                           -- AND cs.effective_start_date <= TRUNC(crd.VALID_PERIOD_TO, 'MM')
                GROUP BY   cvuc.cost_org_code
                         , cvuc.inv_org_code
                         , esi.item_number )
   , BOM_STRUCT AS
     (
                       SELECT
                                         LEVEL AS bom_level
                                       , bom.organization_code
                                       , bom.component_num   AS sub_item_number
                                       , bom.component_descr AS sub_item_description
                                       , bom.item_type
                                       , bom.item_class_name AS sub_item_class
                                       , bom.qty             AS component_quantity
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
                                                                       , comp.item_number   AS component_num
                                                                       , comp.description   AS component_descr
                                                                       , comp.item_type
                                                                       , item_class.item_class_name
                                                                       , comp_data.component_quantity AS qty
                                                                       , comp.primary_uom_code        AS uom
                                                                       , comp.inventory_item_status_code
                                                                       , comp.inventory_item_id
                                                                       , comp_data.item_num AS sequence
                                                         FROM            egp_structures_b   struct
                                                         JOIN            egp_system_items_b parent
                                                         ON              TO_NUMBER(struct.pk1_value) = parent.inventory_item_id
                                                         AND             TO_NUMBER(struct.pk2_value) = parent.organization_id
                                                         JOIN            egp_components_b comp_data
                                                         ON              comp_data.bill_sequence_id = struct.common_bill_sequence_id
                                                         JOIN            egp_system_items_vl comp
                                                         ON              TO_NUMBER(comp_data.pk1_value) = comp.inventory_item_id
                                                         AND             TO_NUMBER(comp_data.pk2_value) = comp.organization_id
                                                         JOIN            inv_org_parameters org_params
                                                         ON              parent.organization_id = org_params.organization_id
                                                         JOIN            egp_item_classes_tl item_class
                                                         ON              comp.item_catalog_group_id = item_class.item_class_id
                                                         AND             item_class.language        = USERENV('LANG')
                                                         WHERE           1                          =1
                                                         AND             (
                                                                           (
                                                                             struct.alternate_bom_designator, org_params.organization_code) in
                                                                           (
                                                                                     SELECT
                                                                                               NVL(ECEB.ATTRIBUTE_CHAR7, 'Primary') As alternate_bom_designator
                                                                                             , ECEB.ATTRIBUTE_CHAR1                 AS organization_code
                                                                                     FROM      EGO_ENGINEERING_CHANGES_B            EECB
                                                                                     LEFT JOIN EGO_CHANGE_EFF_B ECEB
                                                                                     ON        EECB.CHANGE_ID    = ECEB.CHANGE_ID
                                                                                     AND       ECEB.CONTEXT_CODE = 'CostRequestAdditionalDetails'
                                                                                     JOIN      EGO_CHANGE_LINES_B ECLB
                                                                                     ON        EECB.CHANGE_ID = ECLB.CHANGE_ID
                                                                                     JOIN      EGP_SYSTEM_ITEMS_B ESIB
                                                                                     ON        ESIB.ORGANIZATION_ID   = ECLB.ORGANIZATION_ID
                                                                                     AND       ESIB.INVENTORY_ITEM_ID = ECLB.PK1_VALUE
                                                                                     WHERE     1                      =1
                                                                                     AND       EECB.CHANGE_NOTICE in (:p_cost_request) ))
                                                         AND             comp.item_type IS NOT NULL
                                                         AND             struct.effectivity_control               = 1
                                                         AND             comp_data.effectivity_date               <= SYSDATE
                                                         AND             NVL(comp_data.disable_date, SYSDATE + 1) > SYSDATE ) bom START WITH bom.assembly_num =
                                         (
                                                   SELECT
                                                             ESIB.ITEM_NUMBER          AS assembly_num
                                                   FROM      EGO_ENGINEERING_CHANGES_B EECB
                                                   LEFT JOIN EGO_CHANGE_EFF_B ECEB
                                                   ON        EECB.CHANGE_ID    = ECEB.CHANGE_ID
                                                   AND       ECEB.CONTEXT_CODE = 'CostRequestAdditionalDetails'
                                                   JOIN      EGO_CHANGE_LINES_B ECLB
                                                   ON        EECB.CHANGE_ID = ECLB.CHANGE_ID
                                                   JOIN      EGP_SYSTEM_ITEMS_B ESIB
                                                   ON        ESIB.ORGANIZATION_ID   = ECLB.ORGANIZATION_ID
                                                   AND       ESIB.INVENTORY_ITEM_ID = ECLB.PK1_VALUE
                                                   WHERE     1                      =1
                                                   AND       EECB.CHANGE_NOTICE in (:p_cost_request) ) CONNECT BY NOCYCLE PRIOR bom.component_num = bom.assembly_num
                       ORDER SIBLINGS BY bom.component_num
                                       , bom.assembly_num
                                       , bom.sequence )
SELECT
          :p_cost_request As cost_request_number
        , bom_struct.organization_code
        ,
          --bom_struct.inventory_item_id,
          bom_struct.sub_item_number      item_number
        , bom_struct.sub_item_description As item_description
        , bom_struct.sub_item_class       AS item_class
        , (
                 select
                        ect.category_name
                 from   egp_item_cat_assignments eica
                 JOIN   egp_system_items_b esib
                 on     eica.INVENTORY_ITEM_ID = esib.INVENTORY_ITEM_ID
                 JOIN   egp_category_sets_b ecsb
                 on     ecsb.CATEGORY_SET_ID = eica.CATEGORY_SET_ID
                 JOIN   EGP_CATEGORIES_B ecb
                 on     ecb.CATEGORY_ID = eica.CATEGORY_ID
                 JOIN   inv_org_parameters org_params
                 on     org_params.ORGANIZATION_ID = esib.ORGANIZATION_ID
                 JOIN   EGP_CATEGORIES_TL ect
                 on     ect.CATEGORY_ID              = ecb.CATEGORY_ID
                 where  ecsb.CATALOG_CODE            = 'Enterprise_Product_Catalog'
                 and    org_params.organization_code = 'IMO'
                 And    esib.item_number             = bom_struct.sub_item_number ) as item_category
        , bom_struct.inventory_item_status_code                                     AS item_status
        , bom_struct.component_quantity                                             AS quantity
        , bom_struct.UOM
        , std_cst.total_cost     As standard_cost
        , avg_cst.avg_total_cost AS month_24_forecast_cost
FROM      BOM_STRUCT             bom_struct
LEFT JOIN STD_COST std_cst
ON        bom_struct.sub_item_number   = std_cst.item_number
AND       bom_struct.organization_code = std_cst.inv_org_code
LEFT JOIN AVG_COST avg_cst
ON        bom_struct.sub_item_number   = avg_cst.item_number
AND       bom_struct.organization_code = avg_cst.inv_org_code
ORDER BY bom_level