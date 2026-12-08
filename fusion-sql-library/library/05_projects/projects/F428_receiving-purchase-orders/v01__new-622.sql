-- ============================================================
-- REPORT  : Receiving Purchase Orders (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : CMR_AP_INVOICE_INFO_V, CMR_PO_DISTRIBUTION_ID, CMR_PO_DISTRIBUTION_ID2, CMR_PURCHASE_ORDER_INFO_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENT_COSTS, CMR_RCV_EVENTS, CMR_RCV_TRANSACTION_ID, CMR_RCV_TRANSACTION_ID1, CMR_RCV_TRANSACTIONS, EGP_SYSTEM_ITEMS_B_V, EGP_SYSTEM_ITEMS_TL_V, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_ALL_BUSINESS_UNITS_V, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, GL_CODE_COMBINATIONS, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS_F, HR_ORGANIZATION_INFORMATION_F, HR_ORGANIZATION_INFORMATION_X, HR_ORGANIZATION_UNITS_F_TL, PER_PERSON_NAMES_F_V, PJC_EXPENDITURE_TYPE_ID, PJC_PROJECT_ID, PJC_TASK_ID, PJF_EXP_TYPES_VL, PJF_LATESTPROJECTMANAGER_V, PJF_PROJ_ELEMENTS_VL, PJF_PROJECTS_ALL_VL, PO_LINE_LOCATION_ID, PO_LINE_LOCATION_ID1, XLA_CMR_RCV_EVNT_DSTRBNS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 622.sql (last saved 2025-07-28)
-- FAMILY  : F428 (variant)
-- TAGS    : receiving, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T3443924.C521330286 as c3
    , T3443924.C532986276 as c4
    , T3443924.C51067786  as c5
    , T3443924.C415919735 as c6
    , T3443924.C180575348 as c7
    , T3443924.C410249940 as c8
    , T3443924.C37625050  as c9
    , T3443924.C289842974 as c10
    , T3443924.C153682325 as c11
    , T3443924.C388139806 as c12
    , T3443924.C190134897 as c13
    , T3443924.C334843921 as c14
    , T3443924.C515152898 as c15
    , T3443924.C504619736 as c16
    , T3443924.C4440645   as c17
    , T3443924.C165755945 as c18
    , T3443924.C354311541 as c19
    , T3443924.C141363204 as c20
    , T3443924.C167741440 as c21
    , T3443924.C461720    as c22
    , T3443924.C295109305 as c24
    , T3443924.C386406440 as c25
    , T3443924.C393481493 as c26
    , T3443924.C379200345 as c27
    , T3443924.C371687994 as c28
    , T3443924.C210356818 as c29
    , T3443924.C127698147 as c30
    , T3443924.C331047686 as c32
    from
      (
        SELECT
          V196696337.DESCRIPTION2511             AS C521330286
        , V196696337.ITEM_NUMBER                 AS C532986276
        , V220364535.NAME                        AS C51067786
        , V193542730.EXPENDITURE_TYPE_NAME       AS C415919735
        , V208318186.CONCAT_VALUES               AS C180575348
        , V281845356.INVOICE_NUMBER1             AS C410249940
        , V281845356.TOTAL_INVOICE_QTY           AS C37625050
        , V155465014.DESCRIPTION0                AS C289842974
        , V155465014.LIST_NAME                   AS C153682325
        , V155465014.NAME                        AS C388139806
        , V155465014.SEGMENT1                    AS C190134897
        , V281845356.CURRENCY_CODE1              AS C334843921
        , V281845356.QUANTITY_ORDERED            AS C515152898
        , V281845356.SOURCE_DOCUMENT_LINE_NUMBER AS C504619736
        , V281845356.PRICE                       AS C4440645
        , V281845356.SOURCE_DOCUMENT_NUMBER1     AS C165755945
        , V281845356.UOM_CODE                    AS C354311541
        , V281845356.RECEIPT_LINE_NUMBER         AS C141363204
        , V281845356.RECEIPT_NUMBER              AS C167741440
        , V281845356.SOURCE_DOC_QTY              AS C461720
        , V360147352.NAME                        AS C295109305
        , V360147352.ELEMENT_NUMBER              AS C386406440
        , V196696337.INVENTORY_ITEM_ID           AS C393481493
        , V220364535.ORGANIZATION_ID1            AS C379200345
        , V360147352.PROJ_ELEMENT_ID             AS C371687994
        , V208318186.s_g_0                       AS C210356818
        , V193542730.EXPENDITURE_TYPE_ID         AS C127698147
        , V281845356.TRANSACTION_DATE            AS C331047686
        , V281845356.TRANSACTION_TYPE            AS C360295349
        , V281845356.TRANSACTION_ID              AS PKA_TransactionId0
        , V281845356.SOURCE_TABLE                AS PKA_SourceTable0
        , V281845356.PO_LINE_LOCATION_ID1        AS PKA_PurchaseOrderInfoPEOPoLin0
        , V281845356.CMR_PO_DISTRIBUTION_ID2     AS PKA_CmrPoDistributionId20
        , V281845356.CMR_RCV_TRANSACTION_ID1     AS PKA_InvoiceInfoPEOCmrRcvTrans0
        , V196696337.ORGANIZATION_ID1596         AS PKA_OrganizationId0
        , V196696337.INVENTORY_ITEM_ID1          AS PKA_InventoryItemTranslationP0
        , V196696337.ORGANIZATION_ID12573        AS PKA_InventoryItemTranslationP1
        , V196696337.LANGUAGE2554                AS PKA_InventoryItemTranslationP2
        , V155465014.PROJECT_ID                  AS PKA_ProjectId0
        , V155465014.PERSON_NAME_ID              AS PKA_PersonNameDPEOPersonNameI0
        , V155465014.EFFECTIVE_START_DATE1       AS PKA_PersonNameDPEOEffectiveSt0
        , V155465014.EFFECTIVE_END_DATE1         AS PKA_PersonNameDPEOEffectiveEn0
        , V220364535.EFFECTIVE_START_DATE651     AS PKA_BusinessUnitDateFrom0
        , V220364535.EFFECTIVE_END_DATE8         AS PKA_BusinessUnitDateTo0
        , V220364535.ORGANIZATION_ID             AS PKA_OrganizationUnitTranslati0
        , V220364535.EFFECTIVE_START_DATE        AS PKA_OrganizationUnitTranslati1
        , V220364535.EFFECTIVE_END_DATE          AS PKA_OrganizationUnitTranslati2
        , V220364535.LANGUAGE                    AS PKA_OrganizationUnitTranslati3
        FROM
          (
            SELECT
              CmrAllTransactionsPEO.INVENTORY_ITEM_ID
            , CmrAllTransactionsPEO.PROFIT_CENTER_BUSINESS_UNIT_ID
            , CmrAllTransactionsPEO.RECEIPT_LINE_NUMBER
            , CmrAllTransactionsPEO.RECEIPT_NUMBER
            , CmrAllTransactionsPEO.SOURCE_DOC_QTY
            , CmrAllTransactionsPEO.SOURCE_TABLE
            , CmrAllTransactionsPEO.TRANSACTION_DATE
            , CmrAllTransactionsPEO.TRANSACTION_ID
            , CmrAllTransactionsPEO.TRANSACTION_TYPE
            , XlaCmrRcvEventDistributionsP1.CODE_COMBINATION_ID
            , PurchaseOrderInfoPEO.CURRENCY_CODE       AS CURRENCY_CODE1
            , PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID AS PO_LINE_LOCATION_ID1
            , PurchaseOrderInfoPEO.PRICE
            , PurchaseOrderInfoPEO.QUANTITY_ORDERED
            , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_LINE_NUMBER
            , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER AS SOURCE_DOCUMENT_NUMBER1
            , PurchaseOrderInfoPEO.UOM_CODE
            , InvoiceInfoPEO.CMR_PO_DISTRIBUTION_ID AS CMR_PO_DISTRIBUTION_ID2
            , InvoiceInfoPEO.CMR_RCV_TRANSACTION_ID AS CMR_RCV_TRANSACTION_ID1
            , InvoiceInfoPEO.INVOICE_NUMBER         AS INVOICE_NUMBER1
            , InvoiceInfoPEO.TOTAL_INVOICE_QTY
            , CmrAllTransactionsPEO.ITEM_ORGANIZATION_ID
            , GlLedgers.CHART_OF_ACCOUNTS_ID
            , CmrRcvTransactionsDffPEO.PJC_PROJECT_ID
            , CmrRcvTransactionsDffPEO.PJC_EXPENDITURE_TYPE_ID
            , CmrRcvTransactionsDffPEO.PJC_TASK_ID
            FROM
              CMR_ALL_TRANSACTIONS_V     CmrAllTransactionsPEO
            , CMR_RCV_EVENTS             ReceivingAccountingEventsPEO
            , CMR_RCV_EVENT_COSTS        CmrRcvEventCostsPEO
            , CMR_RCV_DISTRIBUTIONS      ReceivingDistributionsPEO
            , XLA_CMR_RCV_EVNT_DSTRBNS_V XlaCmrRcvEventDistributionsP1
            , CMR_PURCHASE_ORDER_INFO_V  PurchaseOrderInfoPEO
            , CMR_AP_INVOICE_INFO_V      InvoiceInfoPEO
            , FUN_ALL_BUSINESS_UNITS_V   BusinessUnitPEO
            , GL_LEDGERS                 GlLedgers
            , CMR_RCV_TRANSACTIONS       CmrRcvTransactionsDffPEO
            WHERE
              (
                ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID            = XlaCmrRcvEventDistributionsP1.ACCOUNTING_EVENT_ID(+)
                AND ReceivingDistributionsPEO.CMR_SUB_LEDGER_ID          = XlaCmrRcvEventDistributionsP1.CMR_SUB_LEDGER_ID(+)
                AND ReceivingAccountingEventsPEO.ACCOUNTING_EVENT_ID     = CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID(+)
                AND CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID              = ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID(+)
                AND CmrRcvEventCostsPEO.EVENT_COST_ID                    = ReceivingDistributionsPEO.EVENT_COST_ID(+)
                AND CmrAllTransactionsPEO.PO_LINE_LOCATION_ID            = PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID(+)
                AND CmrAllTransactionsPEO.CMR_PO_DISTRIBUTION_ID         = InvoiceInfoPEO.CMR_PO_DISTRIBUTION_ID(+)
                AND CmrAllTransactionsPEO.CMR_RCV_TRANSACTION_ID_DERIVED = InvoiceInfoPEO.CMR_RCV_TRANSACTION_ID_EA(+)
                AND CmrAllTransactionsPEO.SOURCE_TABLE                   = ReceivingAccountingEventsPEO.EVENT_TXN_TABLE_NAME(+)
                AND CmrAllTransactionsPEO.TRANSACTION_ID                 = ReceivingAccountingEventsPEO.EVENT_TRANSACTION_ID(+)
                AND CmrAllTransactionsPEO.PROFIT_CENTER_BUSINESS_UNIT_ID = BusinessUnitPEO.BU_ID
                AND ReceivingAccountingEventsPEO.LEDGER_ID               = GlLedgers.LEDGER_ID(+)
                AND CmrAllTransactionsPEO.CMR_RCV_TRANSACTION_ID         = CmrRcvTransactionsDffPEO.CMR_RCV_TRANSACTION_ID(+)
              )
              AND
              (
                (
                  EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE
                      exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                          and role_guid        = gnt.grantee_key
                        UNION ALL
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key
                      )
                      AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000011245
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000021706
                      AND gnt.grant_type    = 'ALLOW'
                      AND gnt.instance_type = 'SET'
                      AND gnt.start_date   <= SYSDATE
                      and
                      (
                        gnt.end_date is null
                        or gnt.end_date   >= sysdate
                      )
                      AND
                      (
                        (
                          gnt.CONTEXT_NAME is NULL
                        )
                        or
                        (
                          gnt.context_name is not null
                          and gnt.context_value   like fnd_global.get_conn_ds_attribute(gnt.context_name)
                        )
                      )
                      AND
                      (
                        gnt.instance_set_id = 300000000023234
                        AND BusinessUnitPEO.BU_ID IN
                        (
                          SELECT
                            HR.ORGANIZATION_ID BU_ID
                          FROM
                            HR_ORGANIZATION_INFORMATION_X HR
                          , GL_ACCESS_SET_LEDGERS         ASL
                          , FUN_USER_ROLE_DATA_ASGNMNTS   URDA
                          WHERE
                            HR.ORG_INFORMATION_CONTEXT = 'FUN_BUSINESS_UNIT'
                            AND HR.ORG_INFORMATION3    = TO_CHAR(ASL.LEDGER_ID)
                            AND ASL.ACCESS_SET_ID      = URDA.ACCESS_SET_ID
                            AND USER_GUID              = FND_GLOBAL.USER_GUID
                            AND ROLE_NAME              = GNT.ROLE_NAME
                            AND ACTIVE_FLAG           !='N'
                        )
                      )
                  )
                  OR EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE
                      exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                          and role_guid        = gnt.grantee_key
                        UNION ALL
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key
                      )
                      AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000011245
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000021706
                      AND gnt.grant_type    = 'ALLOW'
                      AND gnt.instance_type = 'SET'
                      AND gnt.start_date   <= SYSDATE
                      and
                      (
                        gnt.end_date is null
                        or gnt.end_date   >= sysdate
                      )
                      AND
                      (
                        (
                          gnt.CONTEXT_NAME is NULL
                        )
                        or
                        (
                          gnt.context_name is not null
                          and gnt.context_value   like fnd_global.get_conn_ds_attribute(gnt.context_name)
                        )
                      )
                      AND
                      (
                        gnt.instance_set_id = 300000000021708
                        AND BusinessUnitPEO.BU_ID IN
                        (
                          SELECT
                            ORG_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID       = FND_GLOBAL.USER_GUID
                            AND ROLE_NAME   = GNT.ROLE_NAME
                            AND ACTIVE_FLAG!='N'
                        )
                      )
                  )
                )
              )
          )
          V281845356
        , (
            SELECT
              ItemBasePEO.INVENTORY_ITEM_ID
            , ItemBasePEO.ITEM_NUMBER
            , ItemBasePEO.ORGANIZATION_ID          AS ORGANIZATION_ID1596
            , ItemTranslationPEO.DESCRIPTION       AS DESCRIPTION2511
            , ItemTranslationPEO.INVENTORY_ITEM_ID AS INVENTORY_ITEM_ID1
            , ItemTranslationPEO.LANGUAGE          AS LANGUAGE2554
            , ItemTranslationPEO.ORGANIZATION_ID   AS ORGANIZATION_ID12573
            FROM
              EGP_SYSTEM_ITEMS_B_V  ItemBasePEO
            , EGP_SYSTEM_ITEMS_TL_V ItemTranslationPEO
            WHERE
              (
                ItemBasePEO.INVENTORY_ITEM_ID   = ItemTranslationPEO.INVENTORY_ITEM_ID
                AND ItemBasePEO.ORGANIZATION_ID = ItemTranslationPEO.ORGANIZATION_ID
                AND
                (
                  USERENV('LANG')
                )
                = ItemTranslationPEO.LANGUAGE
              )
              AND
              (
                (
                  (
                    ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N'
                  )
                )
              )
          )
          V196696337
        , (
            SELECT
              ProjectPEO.DESCRIPTION AS DESCRIPTION0
            , ProjectPEO.NAME
            , ProjectPEO.PROJECT_ID
            , ProjectPEO.SEGMENT1
            , PersonNameDPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
            , PersonNameDPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
            , PersonNameDPEO.PERSON_NAME_ID
            , PersonNameDPEO.LIST_NAME
            FROM
              PJF_PROJECTS_ALL_VL        ProjectPEO
            , PJF_LATESTPROJECTMANAGER_V LatesProjectManagerPEO
            , PER_PERSON_NAMES_F_V       PersonNameDPEO
            WHERE
              ProjectPEO.PROJECT_ID                         = LatesProjectManagerPEO.PROJECT_ID(+)
              AND LatesProjectManagerPEO.RESOURCE_SOURCE_ID = PersonNameDPEO.PERSON_ID(+)
              AND
              (
                DATE'2022-09-09' BETWEEN PersonNameDPEO.EFFECTIVE_START_DATE(+) AND PersonNameDPEO.EFFECTIVE_END_DATE(+)
              )
          )
          V155465014
        , (
            SELECT
              ExpenditureType.EXPENDITURE_TYPE_ID
            , ExpenditureType.EXPENDITURE_TYPE_NAME
            FROM
              PJF_EXP_TYPES_VL ExpenditureType
          )
          V193542730
        , (
            SELECT
              OrganizationUnit.ORGANIZATION_ID      AS ORGANIZATION_ID1
            , OrganizationUnit.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE651
            , OrganizationUnit.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE8
            , OrganizationInformation.ORG_INFORMATION_ID
            , OrganizationUnitTranslation.NAME
            , OrganizationUnitTranslation.ORGANIZATION_ID
            , OrganizationUnitTranslation.EFFECTIVE_START_DATE
            , OrganizationUnitTranslation.EFFECTIVE_END_DATE
            , OrganizationUnitTranslation.LANGUAGE
            FROM
              HR_ALL_ORGANIZATION_UNITS_F   OrganizationUnit
            , HR_ORGANIZATION_INFORMATION_F OrganizationInformation
            , HR_ORGANIZATION_UNITS_F_TL    OrganizationUnitTranslation
            WHERE
              OrganizationUnit.ORGANIZATION_ID = OrganizationInformation.ORGANIZATION_ID
              AND
              (
                'FUN_BUSINESS_UNIT'
              )
                                                        = OrganizationInformation.ORG_INFORMATION_CONTEXT
              AND OrganizationUnit.ORGANIZATION_ID      = OrganizationUnitTranslation.ORGANIZATION_ID
              AND OrganizationUnit.EFFECTIVE_START_DATE = OrganizationUnitTranslation.EFFECTIVE_START_DATE
              AND OrganizationUnit.EFFECTIVE_END_DATE   = OrganizationUnitTranslation.EFFECTIVE_END_DATE
              AND
              (
                USERENV('LANG')
              )
              = OrganizationUnitTranslation.LANGUAGE
              AND
              (
                DATE'2022-09-09' BETWEEN OrganizationUnit.EFFECTIVE_START_DATE AND OrganizationUnit.EFFECTIVE_END_DATE
              )
              AND
              (
                DATE'2022-09-09' BETWEEN OrganizationInformation.EFFECTIVE_START_DATE AND OrganizationInformation.EFFECTIVE_END_DATE
              )
              AND
              (
                DATE'2022-09-09' BETWEEN OrganizationUnitTranslation.EFFECTIVE_START_DATE AND OrganizationUnitTranslation.EFFECTIVE_END_DATE
              )
          )
          V220364535
        , (
            SELECT
              TaskStructurePEO.PROJ_ELEMENT_ID
            , TaskStructurePEO.ELEMENT_NUMBER
            , TaskStructurePEO.NAME
            FROM
              PJF_PROJ_ELEMENTS_VL TaskStructurePEO
          )
          V360147352
        , (
            SELECT
              /*+ qb_name(AccountBIVO) */
              BIFlexfieldEO.CODE_COMBINATION_ID  AS s_g_0
            , BIFlexfieldEO.CHART_OF_ACCOUNTS_ID AS s_g_1
            , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 9002, BIFlexfieldEO.SEGMENT1||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT2                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT3                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT4                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT5                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT6                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT7                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT8, 8002, BIFlexfieldEO.SEGMENT1        ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT2                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT3                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT4                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT5, 2001, BIFlexfieldEO.SEGMENT1        ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT2                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT3                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT4                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT5                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT6                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT7
                      , null)) AS CONCAT_VALUES
            , BIFlexfieldEO.SEGMENT1
            , BIFlexfieldEO.SEGMENT2
            , BIFlexfieldEO.SEGMENT3
            , BIFlexfieldEO.SEGMENT4
            , BIFlexfieldEO.SEGMENT5
            , BIFlexfieldEO.SEGMENT6
            , BIFlexfieldEO.SEGMENT7
            , BIFlexfieldEO.SEGMENT8
            FROM
              GL_CODE_COMBINATIONS BIFlexfieldEO
          )
          V208318186
        WHERE
          (
            V281845356.INVENTORY_ITEM_ID                  = V196696337.INVENTORY_ITEM_ID(+)
            AND V281845356.ITEM_ORGANIZATION_ID           = V196696337.ORGANIZATION_ID1596(+)
            AND V281845356.PJC_PROJECT_ID                 = V155465014.PROJECT_ID(+)
            AND V281845356.PJC_EXPENDITURE_TYPE_ID        = V193542730.EXPENDITURE_TYPE_ID(+)
            AND V281845356.PROFIT_CENTER_BUSINESS_UNIT_ID = V220364535.ORGANIZATION_ID1(+)
            AND V281845356.PJC_TASK_ID                    = V360147352.PROJ_ELEMENT_ID(+)
            AND V281845356.CHART_OF_ACCOUNTS_ID           = V208318186.s_g_1(+)
            AND V281845356.CODE_COMBINATION_ID            = V208318186.s_g_0(+)
          )
          AND
          (
            (
              NOT
              (
                (
                  V281845356.TRANSACTION_TYPE = 'Invoice Price Adjustment'
                )
              )
            )
            AND
            (
              NOT
              (
                (
                  V281845356.TRANSACTION_DATE > TO_TIMESTAMP('3999-01-01', 'yyyy-mm-dd hh24:mi:ss.ff')
                )
              )
            )
          )
      )
      T3443924
  )
, SAWITH1 AS
  (
    select
      sum(D1.c22)             as c1
    , max(D1.c32)             as c2
    , D1.c3                   as c3
    , D1.c4                   as c4
    , D1.c5                   as c5
    , D1.c6                   as c6
    , D1.c7                   as c7
    , D1.c8                   as c8
    , D1.c9                   as c9
    , D1.c10                  as c10
    , D1.c11                  as c11
    , D1.c12                  as c12
    , D1.c13                  as c13
    , D1.c14                  as c14
    , D1.c15                  as c15
    , D1.c16                  as c16
    , D1.c17                  as c17
    , D1.c18                  as c18
    , D1.c19                  as c19
    , D1.c20                  as c20
    , D1.c21                  as c21
    , D1.c22                  as c22
    , D1.c22 - nvl(D1.c9 , 0) as c23
    , D1.c24                  as c24
    , D1.c25                  as c25
    , D1.c26                  as c26
    , D1.c27                  as c27
    , D1.c28                  as c28
    , D1.c29                  as c29
    , D1.c30                  as c30
    , nvl(D1.c9 , 0)          as c31
    from
      SAWITH0 D1
    group by
      D1.c3
    , D1.c4
    , D1.c5
    , D1.c6
    , D1.c7
    , D1.c8
    , D1.c9
    , D1.c10
    , D1.c11
    , D1.c12
    , D1.c13
    , D1.c14
    , D1.c15
    , D1.c16
    , D1.c17
    , D1.c18
    , D1.c19
    , D1.c20
    , D1.c21
    , D1.c22
    , D1.c24
    , D1.c25
    , D1.c26
    , D1.c27
    , D1.c28
    , D1.c29
    , D1.c30
  )
, SAWITH2 AS
  (
    select
      sum(D1.c1) over (partition by D1.c26, D1.c28, D1.c25, D1.c13, D1.c10, D1.c11, D1.c29, D1.c17, D1.c18, D1.c27, D1.c30, D1.c21, D1.c22, D1.c9, D1.c15, D1.c19, D1.c8, D1.c20, D1.c16, D1.c14)                                                            as c1
    , max(D1.c2) over (partition by D1.c26, D1.c3, D1.c5, D1.c28, D1.c25, D1.c24, D1.c12, D1.c13, D1.c10, D1.c11, D1.c4, D1.c29, D1.c7, D1.c17, D1.c18, D1.c27, D1.c30, D1.c6, D1.c21, D1.c22, D1.c9, D1.c15, D1.c19, D1.c8, D1.c20, D1.c16, D1.c14, D1.c23) as c2
    , D1.c3                                                                                                                                                                                                                                                  as c3
    , D1.c4                                                                                                                                                                                                                                                  as c4
    , D1.c5                                                                                                                                                                                                                                                  as c5
    , D1.c6                                                                                                                                                                                                                                                  as c6
    , D1.c7                                                                                                                                                                                                                                                  as c7
    , D1.c8                                                                                                                                                                                                                                                  as c8
    , D1.c9                                                                                                                                                                                                                                                  as c9
    , D1.c10                                                                                                                                                                                                                                                 as c10
    , D1.c11                                                                                                                                                                                                                                                 as c11
    , D1.c12                                                                                                                                                                                                                                                 as c12
    , D1.c13                                                                                                                                                                                                                                                 as c13
    , D1.c14                                                                                                                                                                                                                                                 as c14
    , D1.c15                                                                                                                                                                                                                                                 as c15
    , D1.c16                                                                                                                                                                                                                                                 as c16
    , D1.c17                                                                                                                                                                                                                                                 as c17
    , D1.c18                                                                                                                                                                                                                                                 as c18
    , D1.c19                                                                                                                                                                                                                                                 as c19
    , D1.c20                                                                                                                                                                                                                                                 as c20
    , D1.c21                                                                                                                                                                                                                                                 as c21
    , D1.c22                                                                                                                                                                                                                                                 as c22
    , D1.c23                                                                                                                                                                                                                                                 as c23
    , D1.c24                                                                                                                                                                                                                                                 as c24
    , D1.c25                                                                                                                                                                                                                                                 as c25
    , D1.c26                                                                                                                                                                                                                                                 as c26
    , D1.c27                                                                                                                                                                                                                                                 as c27
    , D1.c28                                                                                                                                                                                                                                                 as c28
    , D1.c29                                                                                                                                                                                                                                                 as c29
    , D1.c30                                                                                                                                                                                                                                                 as c30
    , D1.c31                                                                                                                                                                                                                                                 as c31
    from
      SAWITH1 D1
  )
, SAWITH3 AS
  (
    select distinct
      0                         as c1
    , D1.c3                     as c2
    , D1.c4                     as c3
    , D1.c5                     as c4
    , D1.c6                     as c5
    , D1.c7                     as c6
    , D1.c8                     as c7
    , D1.c9                     as c8
    , D1.c10                    as c9
    , D1.c11                    as c10
    , D1.c12                    as c11
    , D1.c13                    as c12
    , D1.c14                    as c13
    , D1.c15                    as c14
    , D1.c16                    as c15
    , D1.c17                    as c16
    , D1.c18                    as c17
    , D1.c19                    as c18
    , D1.c20                    as c19
    , D1.c21                    as c20
    , D1.c22                    as c21
    , D1.c23                    as c22
    , D1.c24                    as c23
    , D1.c25                    as c24
    , D1.c26                    as c25
    , D1.c27                    as c26
    , D1.c28                    as c27
    , D1.c17 * (D1.c1 - D1.c31) as c28
    , D1.c2                     as c29
    , D1.c29                    as c30
    , D1.c30                    as c31
    from
      SAWITH2 D1
    where
      (
        0 < D1.c17 * (D1.c1 - D1.c31)
      )
  )
select
  D1.c1  as c1
, D1.c2  as c2
, D1.c3  as c3
, D1.c4  as c4
, D1.c5  as c5
, D1.c6  as c6
, D1.c7  as c7
, D1.c8  as c8
, D1.c9  as c9
, D1.c10 as c10
, D1.c11 as c11
, D1.c12 as c12
, D1.c13 as c13
, D1.c14 as c14
, D1.c15 as c15
, D1.c16 as c16
, D1.c17 as c17
, D1.c18 as c18
, D1.c19 as c19
, D1.c20 as c20
, D1.c21 as c21
, D1.c22 as c22
, D1.c23 as c23
, D1.c24 as c24
, D1.c25 as c25
, D1.c26 as c26
, D1.c27 as c27
, D1.c28 as c28
, D1.c29 as c29
from
  (
    select
      D1.c1  as c1
    , D1.c2  as c2
    , D1.c3  as c3
    , D1.c4  as c4
    , D1.c5  as c5
    , D1.c6  as c6
    , D1.c7  as c7
    , D1.c8  as c8
    , D1.c9  as c9
    , D1.c10 as c10
    , D1.c11 as c11
    , D1.c12 as c12
    , D1.c13 as c13
    , D1.c14 as c14
    , D1.c15 as c15
    , D1.c16 as c16
    , D1.c17 as c17
    , D1.c18 as c18
    , D1.c19 as c19
    , D1.c20 as c20
    , D1.c21 as c21
    , D1.c22 as c22
    , D1.c23 as c23
    , D1.c24 as c24
    , D1.c25 as c25
    , D1.c26 as c26
    , D1.c27 as c27
    , D1.c28 as c28
    , D1.c29 as c29
    from
      SAWITH3 D1
    order by
      c4
    , c26
    , c9
    , c11
    , c12
    , c23
    , c27
    , c24
    , c5
    , c10
    , c17
    , c15
    , c20
    , c19
    , c7
    , c3
    , c25
    , c2
    , c14
    , c18
    , c13
    , c16
    , c21
    , c8
    , c22
    , c6
  )
  D1
where
  rownum <= 75001