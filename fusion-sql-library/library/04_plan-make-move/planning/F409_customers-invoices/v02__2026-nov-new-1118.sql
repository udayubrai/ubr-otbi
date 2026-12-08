-- ============================================================
-- REPORT  : Customers Invoices (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : DOO_FULFILL_LINES_ALL, EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, MSC_ITEMORGDEP_GT, MSC_SNAPSHOT_ITEMS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_CALENDAR_YEAR, :P_CUSTOMER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1118.sql (last saved 2026-11-25)
-- FAMILY  : F409 (variant)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH CTO_ITEM_ORG_GT AS
     (
            SELECT
                   INV_ORG_PARAMETERS.ORGANIZATION_ID   AS ORGANIZATION_ID
                 , INV_ORG_PARAMETERS.ORGANIZATION_CODE AS ORGANIZATION_CODE
            FROM   INV_ORG_PARAMETERS
            WHERE  INV_ORG_PARAMETERS.ORGANIZATION_CODE = 'IMO' )
   , MSC_SNAPSHOT_ITEMS AS
     (
                     SELECT DISTINCT
                                     EGO_ITEM_EFF_B.INVENTORY_ITEM_ID
                     FROM            EGO_ITEM_EFF_B
                     WHERE           EGO_ITEM_EFF_B.CONTEXT_CODE    = 'RegulatoryClaims'
                     AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1 = 'Sustainability'
                     AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 = 'RSPO MB (KCO Mass Balance Required)' )
   , VCS_VMI_REPLENISHMENT_ITEMS AS
     (
                     SELECT DISTINCT
                                     EGO_ITEM_EFF_B.INVENTORY_ITEM_ID
                                   , EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 AS SUSTAINABILITY_CLAIM
                     FROM            EGO_ITEM_EFF_B
                     WHERE           EGO_ITEM_EFF_B.CONTEXT_CODE    = 'RegulatoryClaims'
                     AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1 = 'Sustainability'
                     AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 IN ( 'RSPO MB (KCO Mass Balance Not Required)'
                                                                       , 'RSPO MB (KCO Mass Balance Required)'
                                                                       , 'RSPO Segregated'
                                                                       , 'Conventional Palm' ) )
   , MSC_ITEMORGDEP_GT AS
     (
               SELECT
                         TO_NUMBER(EGP_STRUCTURES_B.PK1_VALUE) AS PARENT_ITEM_ID
                       , TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) AS PARENT_ORG_ID
                       , TO_NUMBER(EGP_COMPONENTS_B.PK1_VALUE) AS CHILD_ITEM_ID
                       , TO_NUMBER(EGP_COMPONENTS_B.PK2_VALUE) AS CHILD_ORG_ID
                       , EGP_COMPONENTS_B.COMPONENT_QUANTITY
                       , NVL(EGP_COMPONENTS_B.COMPONENT_YIELD_FACTOR, 1)                                                  AS COMPONENT_YIELD_FACTOR
                       , EGP_COMPONENTS_B.COMPONENT_QUANTITY / NULLIF(NVL(EGP_COMPONENTS_B.COMPONENT_YIELD_FACTOR, 1), 0) AS EFFECTIVE_COMPONENT_FACTOR
               FROM      EGP_STRUCTURES_B
               LEFT JOIN EGP_COMPONENTS_B
               ON        EGP_COMPONENTS_B.BILL_SEQUENCE_ID = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
               WHERE     EGP_STRUCTURES_B.OBJ_NAME         = 'EGO_ITEM'
               AND       EGP_COMPONENTS_B.IMPLEMENTATION_DATE IS NOT NULL
               AND       NVL(EGP_COMPONENTS_B.DISABLE_DATE, SYSDATE + 1) > SYSDATE
               AND       TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) IN
                         (
                                SELECT
                                       CTO_ITEM_ORG_GT.ORGANIZATION_ID
                                FROM   CTO_ITEM_ORG_GT ) )
   , FG_CONSUMER_UNITS AS
     (
               SELECT
                         MSC_ITEMORGDEP_GT.PARENT_ITEM_ID     AS FG_ITEM_ID
                       , MSC_ITEMORGDEP_GT.PARENT_ORG_ID      AS FG_ORG_ID
                       , MSC_ITEMORGDEP_GT.COMPONENT_QUANTITY AS CONSUMER_UNITS_PER_PRIMARY_UOM
               FROM      MSC_ITEMORGDEP_GT
               LEFT JOIN EGP_SYSTEM_ITEMS_B CU_ITEM_B
               ON        CU_ITEM_B.INVENTORY_ITEM_ID = MSC_ITEMORGDEP_GT.CHILD_ITEM_ID
               AND       CU_ITEM_B.ORGANIZATION_ID   = MSC_ITEMORGDEP_GT.CHILD_ORG_ID
               WHERE     CU_ITEM_B.ITEM_TYPE         = 'CU' )
   , FG_BOM_ROOTS AS
     (
                     SELECT DISTINCT
                                     MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID AS ROOT_FG_ITEM_ID
                                   , CTO_ITEM_ORG_GT.ORGANIZATION_ID      AS ROOT_FG_ORG_ID
                     FROM            MSC_SNAPSHOT_ITEMS
                     CROSS JOIN      CTO_ITEM_ORG_GT
                     WHERE EXISTS
                                     (
                                            SELECT
                                                   1
                                            FROM   MSC_ITEMORGDEP_GT BF2
                                            WHERE  BF2.PARENT_ITEM_ID = MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID
                                            AND    BF2.PARENT_ORG_ID  = CTO_ITEM_ORG_GT.ORGANIZATION_ID ) )
   , BOM_FLAT_FG
     (
       ROOT_FG_ITEM_ID
     , ROOT_FG_ORG_ID
     , PARENT_ITEM_ID
     , PARENT_ORG_ID
     , CHILD_ITEM_ID
     , CHILD_ORG_ID
     , BOM_LEVEL
     , CUMULATIVE_FACTOR
     , BOM_PATH ) AS
     (
            SELECT
                   FG_BOM_ROOTS.ROOT_FG_ITEM_ID
                 , FG_BOM_ROOTS.ROOT_FG_ORG_ID
                 , MSC_ITEMORGDEP_GT.PARENT_ITEM_ID
                 , MSC_ITEMORGDEP_GT.PARENT_ORG_ID
                 , MSC_ITEMORGDEP_GT.CHILD_ITEM_ID
                 , MSC_ITEMORGDEP_GT.CHILD_ORG_ID
                 , 1                                            AS BOM_LEVEL
                 , MSC_ITEMORGDEP_GT.EFFECTIVE_COMPONENT_FACTOR AS CUMULATIVE_FACTOR
                 , '/'
                   ||TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ITEM_ID)
                   ||':'
                   ||TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ORG_ID)
                   ||'/'
                   ||TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ITEM_ID)
                   ||':'
                   ||TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ORG_ID)
                   ||'/' AS BOM_PATH
            FROM   FG_BOM_ROOTS
            JOIN   MSC_ITEMORGDEP_GT
            ON     MSC_ITEMORGDEP_GT.PARENT_ITEM_ID = FG_BOM_ROOTS.ROOT_FG_ITEM_ID
            AND    MSC_ITEMORGDEP_GT.PARENT_ORG_ID  = FG_BOM_ROOTS.ROOT_FG_ORG_ID
            
            UNION ALL
            
            SELECT
                   BOM_FLAT_FG.ROOT_FG_ITEM_ID
                 , BOM_FLAT_FG.ROOT_FG_ORG_ID
                 , BOM_FLAT_R.PARENT_ITEM_ID
                 , BOM_FLAT_R.PARENT_ORG_ID
                 , BOM_FLAT_R.CHILD_ITEM_ID
                 , BOM_FLAT_R.CHILD_ORG_ID
                 , BOM_FLAT_FG.BOM_LEVEL         + 1
                 , BOM_FLAT_FG.CUMULATIVE_FACTOR * BOM_FLAT_R.EFFECTIVE_COMPONENT_FACTOR
                 , BOM_FLAT_FG.BOM_PATH
                   ||TO_CHAR(BOM_FLAT_R.CHILD_ITEM_ID)
                   ||':'
                   ||TO_CHAR(BOM_FLAT_R.CHILD_ORG_ID)
                   ||'/'
            FROM   BOM_FLAT_FG
            JOIN   MSC_ITEMORGDEP_GT BOM_FLAT_R
            ON     BOM_FLAT_R.PARENT_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
            AND    BOM_FLAT_R.PARENT_ORG_ID  = BOM_FLAT_FG.CHILD_ORG_ID
            WHERE  BOM_FLAT_FG.BOM_LEVEL     < 25
            AND    INSTR( BOM_FLAT_FG.BOM_PATH, '/'
                   ||TO_CHAR(BOM_FLAT_R.CHILD_ITEM_ID)
                   ||':'
                   ||TO_CHAR(BOM_FLAT_R.CHILD_ORG_ID)
                   ||'/' ) = 0 )
   , FG_INGREDIENT_USAGE AS
     (
              SELECT
                       BOM_FLAT_FG.ROOT_FG_ITEM_ID
                     , BOM_FLAT_FG.ROOT_FG_ORG_ID
                     , BOM_FLAT_FG.CHILD_ITEM_ID          AS INGREDIENT_ITEM_ID
                     , SUM(BOM_FLAT_FG.CUMULATIVE_FACTOR) AS INGREDIENT_QTY_PER_ONE_FG
              FROM     BOM_FLAT_FG
              JOIN     VCS_VMI_REPLENISHMENT_ITEMS
              ON       VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
              GROUP BY BOM_FLAT_FG.ROOT_FG_ITEM_ID
                     , BOM_FLAT_FG.ROOT_FG_ORG_ID
                     , BOM_FLAT_FG.CHILD_ITEM_ID )
   , INGREDIENT_BOM_ROOTS AS
     (
                     SELECT DISTINCT
                                     VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID AS ROOT_INGREDIENT_ITEM_ID
                                   , CTO_ITEM_ORG_GT.ORGANIZATION_ID               AS ROOT_BOM_ORG_ID
                                   , VCS_VMI_REPLENISHMENT_ITEMS.SUSTAINABILITY_CLAIM
                     FROM            VCS_VMI_REPLENISHMENT_ITEMS
                     CROSS JOIN      CTO_ITEM_ORG_GT
                     WHERE EXISTS
                                     (
                                            SELECT
                                                   1
                                            FROM   MSC_ITEMORGDEP_GT BF3
                                            WHERE  BF3.PARENT_ITEM_ID = VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID
                                            AND    BF3.PARENT_ORG_ID  = CTO_ITEM_ORG_GT.ORGANIZATION_ID ) )
   , BOM_FLAT_ING
     (
       ROOT_INGREDIENT_ITEM_ID
     , ROOT_BOM_ORG_ID
     , SUSTAINABILITY_CLAIM
     , PARENT_ITEM_ID
     , PARENT_ORG_ID
     , CHILD_ITEM_ID
     , CHILD_ORG_ID
     , BOM_LEVEL
     , CUMULATIVE_FACTOR
     , BOM_PATH ) AS
     (
            SELECT
                   INGREDIENT_BOM_ROOTS.ROOT_INGREDIENT_ITEM_ID
                 , INGREDIENT_BOM_ROOTS.ROOT_BOM_ORG_ID
                 , INGREDIENT_BOM_ROOTS.SUSTAINABILITY_CLAIM
                 , MSC_ITEMORGDEP_GT.PARENT_ITEM_ID
                 , MSC_ITEMORGDEP_GT.PARENT_ORG_ID
                 , MSC_ITEMORGDEP_GT.CHILD_ITEM_ID
                 , MSC_ITEMORGDEP_GT.CHILD_ORG_ID
                 , 1                                            AS BOM_LEVEL
                 , MSC_ITEMORGDEP_GT.EFFECTIVE_COMPONENT_FACTOR AS CUMULATIVE_FACTOR
                 , '/'
                   ||TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ITEM_ID)
                   ||':'
                   ||TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ORG_ID)
                   ||'/'
                   ||TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ITEM_ID)
                   ||':'
                   ||TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ORG_ID)
                   ||'/' AS BOM_PATH
            FROM   INGREDIENT_BOM_ROOTS
            JOIN   MSC_ITEMORGDEP_GT
            ON     MSC_ITEMORGDEP_GT.PARENT_ITEM_ID = INGREDIENT_BOM_ROOTS.ROOT_INGREDIENT_ITEM_ID
            AND    MSC_ITEMORGDEP_GT.PARENT_ORG_ID  = INGREDIENT_BOM_ROOTS.ROOT_BOM_ORG_ID
            
            UNION ALL
            
            SELECT
                   BOM_FLAT_ING.ROOT_INGREDIENT_ITEM_ID
                 , BOM_FLAT_ING.ROOT_BOM_ORG_ID
                 , BOM_FLAT_ING.SUSTAINABILITY_CLAIM
                 , BOM_FLAT_I.PARENT_ITEM_ID
                 , BOM_FLAT_I.PARENT_ORG_ID
                 , BOM_FLAT_I.CHILD_ITEM_ID
                 , BOM_FLAT_I.CHILD_ORG_ID
                 , BOM_FLAT_ING.BOM_LEVEL         + 1
                 , BOM_FLAT_ING.CUMULATIVE_FACTOR * BOM_FLAT_I.EFFECTIVE_COMPONENT_FACTOR
                 , BOM_FLAT_ING.BOM_PATH
                   ||TO_CHAR(BOM_FLAT_I.CHILD_ITEM_ID)
                   ||':'
                   ||TO_CHAR(BOM_FLAT_I.CHILD_ORG_ID)
                   ||'/'
            FROM   BOM_FLAT_ING
            JOIN   MSC_ITEMORGDEP_GT BOM_FLAT_I
            ON     BOM_FLAT_I.PARENT_ITEM_ID = BOM_FLAT_ING.CHILD_ITEM_ID
            AND    BOM_FLAT_I.PARENT_ORG_ID  = BOM_FLAT_ING.CHILD_ORG_ID
            WHERE  BOM_FLAT_ING.BOM_LEVEL    < 25
            AND    INSTR( BOM_FLAT_ING.BOM_PATH, '/'
                   ||TO_CHAR(BOM_FLAT_I.CHILD_ITEM_ID)
                   ||':'
                   ||TO_CHAR(BOM_FLAT_I.CHILD_ORG_ID)
                   ||'/' ) = 0 )
   , INGREDIENT_PALM_FACTOR AS
     (
              SELECT
                       BOM_FLAT_ING.ROOT_INGREDIENT_ITEM_ID AS INGREDIENT_ITEM_ID
                     , SUM(BOM_FLAT_ING.CUMULATIVE_FACTOR)  AS PALM_FACTOR
              FROM     BOM_FLAT_ING
              JOIN     EGP_SYSTEM_ITEMS_B PALM_B
              ON       PALM_B.INVENTORY_ITEM_ID = BOM_FLAT_ING.CHILD_ITEM_ID
              AND      PALM_B.ORGANIZATION_ID   = BOM_FLAT_ING.CHILD_ORG_ID
              -- WHERE    PALM_B.ITEM_NUMBER IN ('SB000665'
                                            -- , 'SB010097')
              GROUP BY BOM_FLAT_ING.ROOT_INGREDIENT_ITEM_ID )
   , FG_PALM_USAGE AS
     (
               SELECT
                         FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID
                       , SUM( FG_INGREDIENT_USAGE.INGREDIENT_QTY_PER_ONE_FG * NVL(INGREDIENT_PALM_FACTOR.PALM_FACTOR, 0) ) AS PALM_QTY_PER_ONE_FG
               FROM      FG_INGREDIENT_USAGE
               LEFT JOIN INGREDIENT_PALM_FACTOR
               ON        INGREDIENT_PALM_FACTOR.INGREDIENT_ITEM_ID = FG_INGREDIENT_USAGE.INGREDIENT_ITEM_ID
               GROUP BY  FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID )
   , RA_CUSTOMER_TRX_ALL AS
     (
              SELECT
                       TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY')                                            AS SHIPMENT_YEAR
                     , DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID                                                            AS FG_ITEM_ID
                     , DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID                                                               AS SHIPPING_ORG_ID
                     , DOO_FULFILL_LINES_ALL.SHIP_TO_CUSTOMER_ID                                                          AS SHIP_TO_CUSTOMER_ID
                     , SUM( NVL(DOO_FULFILL_LINES_ALL.SHIPPED_QTY, 0) - NVL(DOO_FULFILL_LINES_ALL.RMA_DELIVERED_QTY, 0) ) AS NET_SHIPPED_QTY
              FROM     DOO_FULFILL_LINES_ALL
              JOIN     MSC_SNAPSHOT_ITEMS
              ON       MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID = DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID
              WHERE    DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE IS NOT NULL
              AND      (
                         :P_CALENDAR_YEAR IS NULL
                         OR TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') = :P_CALENDAR_YEAR )
              GROUP BY TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY')
                     , DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID
                     , DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID
                     , DOO_FULFILL_LINES_ALL.SHIP_TO_CUSTOMER_ID )
SELECT
          RA_CUSTOMER_TRX_ALL.SHIPMENT_YEAR                                                                                                    AS Year
        , FG_B.ITEM_NUMBER                                                                                                                     AS CM_Item_Name
        , FG_TL.DESCRIPTION                                                                                                                    AS Item_Description
        , SHIP_ORG.ORGANIZATION_CODE                                                                                                           AS Shipping_Organization_Code
        , CUST_PARTY.PARTY_NAME                                                                                                                AS Customer
        , RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY                                                                                                  AS Quantity_Shipped
        , FG_B.PRIMARY_UOM_CODE                                                                                                                AS UOM
        , NVL(FG_CONSUMER_UNITS.CONSUMER_UNITS_PER_PRIMARY_UOM, 0)                                                                             AS Consumer_Units
        , RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY * NVL(FG_CONSUMER_UNITS.CONSUMER_UNITS_PER_PRIMARY_UOM, 0)                                       AS Consumer_Units_Shipped
        , ROUND( RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY       * NVL(FG_B.UNIT_WEIGHT, 0), 6 )                                                     AS Sum_of_Net_Weight_in_Pounds
        , ROUND( RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY       * NVL(FG_B.UNIT_WEIGHT, 0) * 0.000453592, 6 )                                       AS Sum_of_Net_Weight_in_Metric_Tonnes
        , ROUND( NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0) * RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY * NVL(FG_B.UNIT_WEIGHT, 0), 6 )               AS RSPO_Qty_Shipped_in_Pounds
        , ROUND( NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0) * RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY * NVL(FG_B.UNIT_WEIGHT, 0) * 0.000453592, 6 ) AS RSPO_Qty_Shipped_in_Metric_Tonnes
FROM      RA_CUSTOMER_TRX_ALL
LEFT JOIN EGP_SYSTEM_ITEMS_B FG_B
ON        FG_B.INVENTORY_ITEM_ID = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
AND       FG_B.ORGANIZATION_ID   = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
LEFT JOIN EGP_SYSTEM_ITEMS_TL FG_TL
ON        FG_TL.INVENTORY_ITEM_ID = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
AND       FG_TL.ORGANIZATION_ID   = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
AND       FG_TL.LANGUAGE          = USERENV('LANG')
LEFT JOIN INV_ORG_PARAMETERS SHIP_ORG
ON        SHIP_ORG.ORGANIZATION_ID = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
LEFT JOIN HZ_CUST_ACCOUNTS CUST_ACCT
ON        CUST_ACCT.CUST_ACCOUNT_ID = RA_CUSTOMER_TRX_ALL.SHIP_TO_CUSTOMER_ID
LEFT JOIN HZ_PARTIES CUST_PARTY
ON        CUST_PARTY.PARTY_ID = CUST_ACCT.PARTY_ID
LEFT JOIN FG_CONSUMER_UNITS
ON        FG_CONSUMER_UNITS.FG_ITEM_ID = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
AND       FG_CONSUMER_UNITS.FG_ORG_ID  = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
LEFT JOIN FG_PALM_USAGE
ON        FG_PALM_USAGE.ROOT_FG_ITEM_ID = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
WHERE     (
            :P_CUSTOMER_NAME IS NULL
            OR CUST_PARTY.PARTY_NAME = :P_CUSTOMER_NAME )
ORDER BY  RA_CUSTOMER_TRX_ALL.SHIPMENT_YEAR
        , CUST_PARTY.PARTY_NAME
        , FG_B.ITEM_NUMBER
        ,
    SHIP_ORG.ORGANIZATION_CODE