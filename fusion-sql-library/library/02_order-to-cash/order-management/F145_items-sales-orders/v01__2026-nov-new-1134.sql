-- ============================================================
-- REPORT  : Items Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_PARTIES, INV_ORG_PARAMETERS, MSC_ITEMS, MSC_SYSTEM_ITEMS, WSH_SHIPPING_ACTIONS
-- PARAMS  : :P_CALENDAR_YEAR, :P_CUSTOMER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1134.sql (last saved 2026-11-25)
-- FAMILY  : F145 (variant)
-- TAGS    : items, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH MSC_ITEMS AS
     (
                     SELECT DISTINCT
                                     EGO_ITEM_EFF_B.INVENTORY_ITEM_ID AS INVENTORY_ITEM_ID
                     FROM            EGO_ITEM_EFF_B
                     WHERE           EGO_ITEM_EFF_B.CONTEXT_CODE    = 'RegulatoryClaims'
                     AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1 = 'Sustainability'
                     AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 = 'RSPO MB (KCO Mass Balance Required)' )
   , VCS_VMI_REPLENISHMENT_ITEMS AS
     (
                     SELECT DISTINCT
                                     EGO_ITEM_EFF_B_2.INVENTORY_ITEM_ID
                     FROM            EGO_ITEM_EFF_B EGO_ITEM_EFF_B_2
                     WHERE           EGO_ITEM_EFF_B_2.CONTEXT_CODE    = 'RegulatoryClaims'
                     AND             EGO_ITEM_EFF_B_2.ATTRIBUTE_CHAR1 = 'Sustainability'
                     AND             EGO_ITEM_EFF_B_2.ATTRIBUTE_CHAR3 IN ( 'RSPO MB (KCO Mass Balance Not Required)'
                                                                         , 'RSPO MB (KCO Mass Balance Required)'
                                                                         , 'RSPO Segregated'
                                                                         , 'Conventional Palm' ) )
   , MSC_SYSTEM_ITEMS AS
     (
                     SELECT DISTINCT
                                     TO_NUMBER(EGP_COMPONENTS_B_RAW.PK1_VALUE) AS INVENTORY_ITEM_ID
                     FROM            EGP_COMPONENTS_B                          EGP_COMPONENTS_B_RAW
                     WHERE           EGP_COMPONENTS_B_RAW.ORIGINAL_SYSTEM_REFERENCE IN ('SB000665'
                                                                                      , 'SB010097')
                     AND             EGP_COMPONENTS_B_RAW.PK1_VALUE IS NOT NULL )
   , WSH_SHIPPING_ACTIONS AS
     (
                     SELECT DISTINCT
                                     DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID AS ORGANIZATION_ID
                     FROM            DOO_FULFILL_LINES_ALL
                     WHERE           DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE IS NOT NULL
                     AND             NVL(DOO_FULFILL_LINES_ALL.SHIPPED_QTY, 0) <> 0
                     AND             EXISTS
                                     (
                                            SELECT
                                                   1
                                            FROM   DOO_HEADERS_all DHA
                                            WHERE  DOO_FULFILL_LINES_ALL.HEADER_ID          = dha.HEADER_ID
                                            AND    SUBMITTED_FLAG                           ='Y'
                                            AND    nvl(dha.SOURCE_DOCUMENT_TYPE_CODE ,'SO') = 'SO' )
                     AND             DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID IN
                                     (
                                            SELECT
                                                   MSC_ITEMS.INVENTORY_ITEM_ID
                                            FROM   MSC_ITEMS ) )
   , BOM_COMPONENTS AS
     (
               SELECT
                         TO_NUMBER(EGP_STRUCTURES_B.PK1_VALUE)   AS parent_item_id
                       , TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE)   AS parent_org_id
                       , TO_NUMBER(EGP_COMPONENTS_B_2.PK1_VALUE) AS child_item_id
                       , EGP_COMPONENTS_B_2.COMPONENT_QUANTITY
                       , NVL(EGP_COMPONENTS_B_2.COMPONENT_YIELD_FACTOR, 1)                                                    AS component_yield_factor
                       , EGP_COMPONENTS_B_2.COMPONENT_QUANTITY / NULLIF(NVL(EGP_COMPONENTS_B_2.COMPONENT_YIELD_FACTOR, 1), 0) AS effective_factor
                       , EGP_COMPONENTS_B_2.ITEM_NUM
                       , EGP_COMPONENTS_B_2.ORIGINAL_SYSTEM_REFERENCE
                       , EGP_STRUCTURES_B.BILL_SEQUENCE_ID
               FROM      EGP_STRUCTURES_B
               LEFT JOIN EGP_COMPONENTS_B EGP_COMPONENTS_B_2
               ON        EGP_COMPONENTS_B_2.BILL_SEQUENCE_ID = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
               WHERE     EGP_STRUCTURES_B.OBJ_NAME           = 'EGO_ITEM'
               AND       EGP_STRUCTURES_B.ALTERNATE_BOM_DESIGNATOR IS NULL
               AND       TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) IN
                         (
                                SELECT
                                       WSH_SHIPPING_ACTIONS.ORGANIZATION_ID
                                FROM   WSH_SHIPPING_ACTIONS )
               AND       EGP_COMPONENTS_B_2.IMPLEMENTATION_DATE IS NOT NULL
               AND       EGP_COMPONENTS_B_2.DISABLE_DATE IS NULL
               AND       EGP_COMPONENTS_B_2.PK1_VALUE IS NOT NULL )
   , fg_consumer_unit AS
     (
              SELECT
                       BOM_COMPONENTS.parent_item_id                                                                         AS fg_item_id
                     , MIN(BOM_COMPONENTS.COMPONENT_QUANTITY) KEEP ( DENSE_RANK FIRST ORDER BY BOM_COMPONENTS.ITEM_NUM ASC ) AS consumer_units_per_primary_uom
              FROM     BOM_COMPONENTS
              WHERE    BOM_COMPONENTS.parent_item_id IN
                       (
                              SELECT
                                     MSC_ITEMS.INVENTORY_ITEM_ID
                              FROM   MSC_ITEMS )
              GROUP BY BOM_COMPONENTS.parent_item_id )
   , CSE_GENEALOGY_COMPOSITION
     (
       root_fg_item_id
     , child_item_id
     , bom_level
     , cumulative_factor
     , bom_path ) AS
     (
            SELECT
                   BOM_COMPONENTS.parent_item_id AS root_fg_item_id
                 , BOM_COMPONENTS.child_item_id
                 , 1                               AS bom_level
                 , BOM_COMPONENTS.effective_factor AS cumulative_factor
                 , '/'
                   ||TO_CHAR(BOM_COMPONENTS.parent_item_id)
                   ||'/'
                   ||TO_CHAR(BOM_COMPONENTS.child_item_id)
                   ||'/' AS bom_path
            FROM   BOM_COMPONENTS
            WHERE  BOM_COMPONENTS.parent_item_id IN
                   (
                          SELECT
                                 MSC_ITEMS.INVENTORY_ITEM_ID
                          FROM   MSC_ITEMS )
            AND    BOM_COMPONENTS.child_item_id IS NOT NULL
            
            UNION ALL
            
            SELECT
                       CSE_GENEALOGY_COMPOSITION.root_fg_item_id
                     , BOM_COMPONENTS.child_item_id
                     , CSE_GENEALOGY_COMPOSITION.bom_level         + 1
                     , CSE_GENEALOGY_COMPOSITION.cumulative_factor * BOM_COMPONENTS.effective_factor
                     , CSE_GENEALOGY_COMPOSITION.bom_path
                       ||TO_CHAR(BOM_COMPONENTS.child_item_id)
                       ||'/'
            FROM       CSE_GENEALOGY_COMPOSITION
            INNER JOIN BOM_COMPONENTS
            ON         BOM_COMPONENTS.parent_item_id       = CSE_GENEALOGY_COMPOSITION.child_item_id
            WHERE      CSE_GENEALOGY_COMPOSITION.bom_level < 25
            AND        BOM_COMPONENTS.child_item_id IS NOT NULL
            AND        INSTR( CSE_GENEALOGY_COMPOSITION.bom_path, '/'
                       ||TO_CHAR(BOM_COMPONENTS.child_item_id)
                       ||'/' ) = 0 )
   , fg_ingredient_usage AS
     (
                SELECT
                           CSE_GENEALOGY_COMPOSITION.root_fg_item_id
                         , CSE_GENEALOGY_COMPOSITION.child_item_id          AS ingredient_item_id
                         , SUM(CSE_GENEALOGY_COMPOSITION.cumulative_factor) AS ingredient_qty_per_fg
                FROM       CSE_GENEALOGY_COMPOSITION
                INNER JOIN VCS_VMI_REPLENISHMENT_ITEMS
                ON         VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID = CSE_GENEALOGY_COMPOSITION.child_item_id
                GROUP BY   CSE_GENEALOGY_COMPOSITION.root_fg_item_id
                         , CSE_GENEALOGY_COMPOSITION.child_item_id )
   , CSE_GENEALOGY_COMPOSITION_2
     (
       root_ingredient_item_id
     , child_item_id
     , bom_level
     , cumulative_factor
     , bom_path ) AS
     (
            SELECT
                   BOM_COMPONENTS.parent_item_id AS root_ingredient_item_id
                 , BOM_COMPONENTS.child_item_id
                 , 1                               AS bom_level
                 , BOM_COMPONENTS.effective_factor AS cumulative_factor
                 , '/'
                   ||TO_CHAR(BOM_COMPONENTS.parent_item_id)
                   ||'/'
                   ||TO_CHAR(BOM_COMPONENTS.child_item_id)
                   ||'/' AS bom_path
            FROM   BOM_COMPONENTS
            WHERE  BOM_COMPONENTS.parent_item_id IN
                   (
                          SELECT
                                 fg_ingredient_usage.ingredient_item_id
                          FROM   fg_ingredient_usage )
            AND    BOM_COMPONENTS.child_item_id IS NOT NULL
            
            UNION ALL
            
            SELECT
                       CSE_GENEALOGY_COMPOSITION_2.root_ingredient_item_id
                     , BOM_COMPONENTS.child_item_id
                     , CSE_GENEALOGY_COMPOSITION_2.bom_level         + 1
                     , CSE_GENEALOGY_COMPOSITION_2.cumulative_factor * BOM_COMPONENTS.effective_factor
                     , CSE_GENEALOGY_COMPOSITION_2.bom_path
                       ||TO_CHAR(BOM_COMPONENTS.child_item_id)
                       ||'/'
            FROM       CSE_GENEALOGY_COMPOSITION_2
            INNER JOIN BOM_COMPONENTS
            ON         BOM_COMPONENTS.parent_item_id         = CSE_GENEALOGY_COMPOSITION_2.child_item_id
            WHERE      CSE_GENEALOGY_COMPOSITION_2.bom_level < 25
            AND        BOM_COMPONENTS.child_item_id IS NOT NULL
            AND        INSTR( CSE_GENEALOGY_COMPOSITION_2.bom_path, '/'
                       ||TO_CHAR(BOM_COMPONENTS.child_item_id)
                       ||'/' ) = 0 )
   , ingredient_palm_factor AS
     (
                SELECT
                           CSE_GENEALOGY_COMPOSITION_2.root_ingredient_item_id AS ingredient_item_id
                         , SUM(CSE_GENEALOGY_COMPOSITION_2.cumulative_factor)  AS palm_factor
                FROM       CSE_GENEALOGY_COMPOSITION_2
                INNER JOIN MSC_SYSTEM_ITEMS
                ON         MSC_SYSTEM_ITEMS.INVENTORY_ITEM_ID = CSE_GENEALOGY_COMPOSITION_2.child_item_id
                GROUP BY   CSE_GENEALOGY_COMPOSITION_2.root_ingredient_item_id )
   , fg_rspo_factor AS
     (
               SELECT
                         fg_ingredient_usage.root_fg_item_id
                       , SUM( fg_ingredient_usage.ingredient_qty_per_fg * NVL(ingredient_palm_factor.palm_factor, 0) ) AS fg_rspo_factor
               FROM      fg_ingredient_usage
               LEFT JOIN ingredient_palm_factor
               ON        ingredient_palm_factor.ingredient_item_id = fg_ingredient_usage.ingredient_item_id
               GROUP BY  fg_ingredient_usage.root_fg_item_id )
   , SHIPPED_SUMMARY AS
     (
               SELECT
                         DOO_FULFILL_LINES_ALL_2.INVENTORY_ITEM_ID AS fg_item_id
                       , DOO_FULFILL_LINES_ALL_2.FULFILL_ORG_ID    AS shipping_org_id
                       , DOO_HEADERS_ALL.SOLD_TO_PARTY_ID
                       , TO_CHAR(DOO_FULFILL_LINES_ALL_2.ACTUAL_SHIP_DATE, 'YYYY')                                                 AS ship_year
                       , SUM(NVL(DOO_FULFILL_LINES_ALL_2.SHIPPED_QTY, 0))                                                          AS gross_shipped_qty
                       , SUM(NVL(DOO_FULFILL_LINES_ALL_2.RMA_DELIVERED_QTY, 0))                                                    AS returned_qty
                       , SUM(NVL(DOO_FULFILL_LINES_ALL_2.SHIPPED_QTY, 0)) - SUM(NVL(DOO_FULFILL_LINES_ALL_2.RMA_DELIVERED_QTY, 0)) AS net_shipped_qty
               FROM      DOO_FULFILL_LINES_ALL                                                                                     DOO_FULFILL_LINES_ALL_2
               LEFT JOIN DOO_HEADERS_ALL
               ON        DOO_HEADERS_ALL.HEADER_ID = DOO_FULFILL_LINES_ALL_2.HEADER_ID
               WHERE     DOO_FULFILL_LINES_ALL_2.ACTUAL_SHIP_DATE IS NOT NULL
               AND       NVL(DOO_FULFILL_LINES_ALL_2.SHIPPED_QTY, 0) <> 0
               AND       EXISTS
                         (
                                SELECT
                                       1
                                FROM   DOO_HEADERS_all DHA
                                WHERE  DOO_FULFILL_LINES_ALL_2.HEADER_ID          = dha.HEADER_ID
                                AND    SUBMITTED_FLAG                           ='Y'
                                AND    nvl(dha.SOURCE_DOCUMENT_TYPE_CODE ,'SO') = 'SO' )
               AND       DOO_FULFILL_LINES_ALL_2.INVENTORY_ITEM_ID IN
                         (
                                SELECT
                                       MSC_ITEMS.INVENTORY_ITEM_ID
                                FROM   MSC_ITEMS )
               AND       (
                           NVL(:P_CALENDAR_YEAR, 'ALL')                                 = 'ALL'
                           OR TO_CHAR(DOO_FULFILL_LINES_ALL_2.ACTUAL_SHIP_DATE, 'YYYY') = :P_CALENDAR_YEAR )
               GROUP BY  DOO_FULFILL_LINES_ALL_2.INVENTORY_ITEM_ID
                       , DOO_FULFILL_LINES_ALL_2.FULFILL_ORG_ID
                       , DOO_HEADERS_ALL.SOLD_TO_PARTY_ID
                       , TO_CHAR(DOO_FULFILL_LINES_ALL_2.ACTUAL_SHIP_DATE, 'YYYY') )
					   
SELECT
          SHIPPED_SUMMARY.ship_year                                                                      AS YEAR
        , EGP_SYSTEM_ITEMS_B.ITEM_NUMBER                                                                 AS CM_ITEM_NAME
        , EGP_SYSTEM_ITEMS_TL.DESCRIPTION                                                                AS ITEM_DESCRIPTION
        , INV_ORG_PARAMETERS.ORGANIZATION_CODE                                                           AS SHIPPING_ORGANIZATION_CODE
        , HZ_PARTIES.PARTY_NAME                                                                          AS CUSTOMER
        , SUM(SHIPPED_SUMMARY.net_shipped_qty)                                                           AS QUANTITY_SHIPPED
        , EGP_SYSTEM_ITEMS_B.PRIMARY_UOM_CODE                                                            AS UOM
        , fg_consumer_unit.consumer_units_per_primary_uom                                                AS CONSUMER_UNITS
        , SUM(SHIPPED_SUMMARY.net_shipped_qty) * NVL(fg_consumer_unit.consumer_units_per_primary_uom, 0) AS CONSUMER_UNITS_SHIPPED
        , SUM(SHIPPED_SUMMARY.net_shipped_qty) * NVL(
            CASE
              EGP_SYSTEM_ITEMS_B.WEIGHT_UOM_CODE
            WHEN
              'LB'
            THEN
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT
            WHEN
              'OZ'
            THEN
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT / 16
            WHEN
              'KG'
            THEN
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT * 2.20462
            WHEN
              'G'
            THEN
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT * 0.00220462
            ELSE
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT
            END, 0 ) AS SUM_NET_WEIGHT_POUNDS
        , SUM(SHIPPED_SUMMARY.net_shipped_qty) * NVL(
            CASE
              EGP_SYSTEM_ITEMS_B.WEIGHT_UOM_CODE
            WHEN
              'LB'
            THEN
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT
            WHEN
              'OZ'
            THEN
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT / 16
            WHEN
              'KG'
            THEN
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT * 2.20462
            WHEN
              'G'
            THEN
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT * 0.00220462
            ELSE
              EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT
            END, 0 )                           * 0.000453592                                         AS SUM_NET_WEIGHT_METRIC_TONNES
        , SUM(SHIPPED_SUMMARY.net_shipped_qty) * NVL(fg_rspo_factor.fg_rspo_factor, 0)               AS RSPO_QTY_SHIPPED_POUNDS
        , SUM(SHIPPED_SUMMARY.net_shipped_qty) * NVL(fg_rspo_factor.fg_rspo_factor, 0) * 0.000453592 AS RSPO_QTY_SHIPPED_METRIC_TONNES
        , EGP_SYSTEM_ITEMS_B.WEIGHT_UOM_CODE                                                         AS WEIGHT_UOM_CODE
FROM      SHIPPED_SUMMARY
LEFT JOIN HZ_PARTIES
ON        HZ_PARTIES.PARTY_ID = SHIPPED_SUMMARY.SOLD_TO_PARTY_ID
LEFT JOIN INV_ORG_PARAMETERS
ON        INV_ORG_PARAMETERS.ORGANIZATION_ID = SHIPPED_SUMMARY.shipping_org_id
LEFT JOIN EGP_SYSTEM_ITEMS_B
ON        EGP_SYSTEM_ITEMS_B.INVENTORY_ITEM_ID = SHIPPED_SUMMARY.fg_item_id
AND       EGP_SYSTEM_ITEMS_B.ORGANIZATION_ID   = COALESCE( SHIPPED_SUMMARY.shipping_org_id, INV_ORG_PARAMETERS.MASTER_ORGANIZATION_ID )
LEFT JOIN EGP_SYSTEM_ITEMS_TL
ON        EGP_SYSTEM_ITEMS_TL.INVENTORY_ITEM_ID = SHIPPED_SUMMARY.fg_item_id
AND       EGP_SYSTEM_ITEMS_TL.ORGANIZATION_ID   = COALESCE( SHIPPED_SUMMARY.shipping_org_id, INV_ORG_PARAMETERS.MASTER_ORGANIZATION_ID )
AND       EGP_SYSTEM_ITEMS_TL.LANGUAGE          = USERENV('LANG')
LEFT JOIN fg_consumer_unit
ON        fg_consumer_unit.fg_item_id = SHIPPED_SUMMARY.fg_item_id
LEFT JOIN fg_rspo_factor
ON        fg_rspo_factor.root_fg_item_id = SHIPPED_SUMMARY.fg_item_id
WHERE     (
            NVL(:P_CUSTOMER_NAME, 'ALL')    = 'ALL'
            OR UPPER(HZ_PARTIES.PARTY_NAME) LIKE '%'
            ||UPPER(:P_CUSTOMER_NAME)
            ||'%' )
GROUP BY  SHIPPED_SUMMARY.ship_year
        , EGP_SYSTEM_ITEMS_B.ITEM_NUMBER
        , EGP_SYSTEM_ITEMS_TL.DESCRIPTION
        , EGP_SYSTEM_ITEMS_B.PRIMARY_UOM_CODE
        , EGP_SYSTEM_ITEMS_B.UNIT_WEIGHT
        , EGP_SYSTEM_ITEMS_B.WEIGHT_UOM_CODE
        , INV_ORG_PARAMETERS.ORGANIZATION_CODE
        , HZ_PARTIES.PARTY_NAME
        , fg_consumer_unit.consumer_units_per_primary_uom
        , fg_rspo_factor.fg_rspo_factor
ORDER BY  HZ_PARTIES.PARTY_NAME
        , SHIPPED_SUMMARY.ship_year
        , EGP_SYSTEM_ITEMS_B.ITEM_NUMBER
FETCH FIRST 100 ROWS ONLY