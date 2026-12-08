-- ============================================================
-- REPORT  : Projects Shipments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CMR_PO_LINE_LOCATION_ID, CMR_PURCHASE_ORDER_DTLS, CST_ACCTG_ONLY_TXNS, CST_ALL_TXN_TYPES_V, CST_COGS_TRANSACTIONS, CST_COST_BOOKS_B, CST_COST_ORG_BOOKS, CST_INV_TRANSACTIONS, CST_INVOICE_TO_EXP_TXNS, CST_OPERATION_TRANSACTIONS, CST_RESOURCE_TRANSACTIONS, CST_REVENUE_LINES, CST_TRANSACTION_COSTS, CST_TRANSACTIONS, CST_TXN_SOURCE_ACTIONS, CST_WO_UPDATE_EVENT_TXNS, CST_WORK_ORDERS, EGP_CATEGORIES_VL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_TERRITORIES_VL, HR_ALL_ORGANIZATION_UNITS_TL, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, PJF_PROJ_ELEMENTS_B, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_VL, PJF_TASKS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 746.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : projects, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
  (
    SELECT
      ct.distribution_id
    , ct.cost_org_id
    , haout.NAME cost_org_name
    , ct.cost_book_id
    , ccb.cost_book_code
    , ccob.primary_book_flag
    , ct.base_txn_type_id
    , ct.base_txn_source_type_id
    , ct.base_txn_action_id
    , catt.base_txn_type_name  transaction_type_name
    , catt.base_txn_type_name  cost_transaction_type
    , ct.cost_transaction_type cost_transaction_type_code
    , ec.category_id
    , ec.category_name
    , ct.inventory_item_id
    , ct.organization_id
    , esi.item_number
    , nvl(ct.po_item_description,esi.description) item_description
    , cvu.val_structure_id
    , cvs.val_structure_code
    , cvs.val_structure_type_code
    , ct.val_unit_id
    , cvu.val_unit_code
    , ct.cost_profile_id
    , ccp.cost_profile_code
    , ct.transaction_id
    , ct.transaction_number
    , ct.transaction_date
    , ct.eff_date
    , ct.join_date join_date
    , ct.transaction_qty
    , ct.transaction_uom
    , ct.reference_doc_type
    , ct.reference_doc_number
    , ct.cost_date
    , ct.costing_status
    , ct.accounting_status
    , pca.meaning PROPAGATE_COST_ADJ_FLAG
    , rwc.meaning RECEIPT_WITHOUT_COST
    , rrc.meaning REFERENCED_RMA_COST
    , ct.resource_id
    , ct. wip_resource_id
    , wis.resource_name
    , ct.CST_WORK_ORDER_ID           work_order_id
    , ct.CST_WORK_ORDER_OPERATION_ID wo_operation_id
    , ct.work_order_number
    , ct.product_output_type
    , ct.cost_allocation_basis
    , iop.organization_code
    , iop.organization_id                               AS organization_id1
    , haout1.name                                          inventory_organization
    , TO_CHAR(ct.eff_date, 'RRRR-MM-DD HH24:MI:SS.FF6') AS eff_date_char
    , TRUNC(ct.transaction_date)                           transaction_date_trunc
    , TRUNC(ct.cost_date)                                  cost_date_trunc
    , ct.MANUAL_RECEIPT_REQD_FLAG
    , ct.LE_TIMEZONE_CODE
    , ct.LE_ENABLED_FLAG
    , fdh.document_number fiscal_doc_number
    , ct.fiscal_doc_access_knum
    , fdl.line_number fiscal_doc_line_number
    , esi.outside_process_service_flag
    , ct.project_reference_type
    , ct.project_reference_id
    , ct.project_id
    , ct.project_name
    , ct.project_number
    , ct.task_name
    , ct.task_number
    , ct.country_of_origin
    , ct.pjc_project_id
    , decode(ct.po_item_description
             , null, esi.item_number
             , null)               display_item_number
    , ct.transaction_currency_code transaction_currency_code
    , ct.pjc_project_number
    , ct.pjc_task_number
    FROM
      (
        SELECT
          NULL distribution_id
        , ct.transaction_id
        , ct.cost_org_id
        , ct.cost_book_id
        , ct.transaction_date eff_date
        , ct.transaction_date join_date
        , ct.cost_transaction_type
        , ct.base_txn_type_id
        , ct.base_txn_source_type_id
        , ct.base_txn_action_id
        , NVL(flv.meaning, ct.txn_source_doc_type) ||
            DECODE(ct.txn_source_doc_type
                   , NULL, ''
                   , DECODE(ct.txn_source_doc_number
                            , NULL , ''
                            , '-') ) ||
            ct.txn_source_doc_number transaction_number
        , ct.transaction_date
        , ct.inventory_item_id
        , ct.inventory_org_id organization_id
        , case
            when ct.base_txn_source_type_id = 0
              and ct.base_txn_action_id     = 40
              then null
              else ct.transaction_qty
          end                 transaction_qty
        , uom.unit_of_measure transaction_uom
        , ct.po_item_description
        , ct.transaction_currency_code
        , ct.txn_source_ref_doc_type   reference_doc_type
        , ct.txn_source_ref_doc_number reference_doc_number
        , ct.val_unit_id
        , ct.cost_profile_id
        , ct.cost_date cost_date
        , ct.transaction_id            ||
          '.'                          ||
            ct.base_txn_action_id      ||
          '.'                          ||
            ct.base_txn_source_type_id ||
          '.'                  resource_id
        , ct.cost_status       costing_status
        , ct.accounting_status accounting_status
        , ct.PROPAGATE_COST_ADJ_FLAG
        , ct.RECEIPT_WITHOUT_COST_CODE
        , ct.REFERENCED_RMA_COST_CODE
        , ct.CST_WORK_ORDER_ID
        , ct.CST_WORK_ORDER_OPERATION_ID
        , cwo.WORK_ORDER_NUMBER
        , nvl(flv2.meaning, cit.WO_OUTPUT_TYPE)           product_output_type
        , nvl(flv3.meaning, cit.WO_COST_ALLOCATION_BASIS) cost_allocation_basis
        , ct.MANUAL_RECEIPT_REQD_FLAG
        , NULL wip_resource_id
        , ct.LE_TIMEZONE_CODE
        , ctsa.LE_ENABLED_FLAG
        , cit.fiscal_doc_header_id
        , cit.fiscal_doc_access_knum
        , cit.fiscal_doc_line_id
        , CAST('CST_INV_TRANSACTIONS' AS     VARCHAR2(30)) project_reference_type
        , CAST(cit.cst_inv_transaction_id AS NUMBER(18))   project_reference_id
        , CAST(cit.pjc_project_id AS         NUMBER(18))   project_id
        , ppav.name                                        project_name
        , ppav.segment1                                    project_number
        , ptv.task_name
        , ptv.task_number
        , ftv.territory_short_name country_of_origin
        , cit.pjc_project_id
        , ppab.segment1       pjc_project_number
        , ppeb.element_number pjc_task_number
        FROM
          fusion.cst_transactions        ct
        , fusion.inv_units_of_measure_vl uom
        , fusion.fnd_lookup_values_vl    flv
        , fusion.fnd_lookup_values_vl    flv2
        , fusion.fnd_lookup_values_vl    flv3
        , fusion.cst_work_orders         cwo
        , fusion.CST_TXN_SOURCE_ACTIONS  ctsa
        , fusion.cst_inv_transactions    cit
        , fusion.pjf_tasks_v             ptv
        , fusion.pjf_projects_all_vl     ppav
        , fusion.FND_TERRITORIES_VL      ftv
        , fusion.PJF_PROJ_ELEMENTS_B     ppeb
        , fusion.pjf_projects_all_b      ppab
        WHERE
          NVL(ct.cost_status, '~')     <> 'X'
          AND ct.cost_transaction_type != 'ADJUST'
          and ct.cst_inv_transaction_id = cit.cst_inv_transaction_id(+)
          AND
          (
            ct.base_txn_type_id, ct.base_txn_source_type_id,ct.base_txn_action_id
          )
          NOT IN ((6, 0, 6)
                , (5,0,5))
          AND ct.transaction_uom_code = uom.uom_code(+)
          AND flv.lookup_type (+)     = 'ORA_CST_DOC_FLOW_TYPES'
          AND flv.lookup_code (+)     = ct.txn_source_doc_type
          AND flv2.lookup_type (+)    = 'ORA_WIS_WD_OUTPUT_MATERIAL'
          AND flv2.lookup_code (+)    = DECODE(CIT.PRIMARY_PRODUCT_FLAG
                                               , 'Y','PRIMARY_PRODUCT'
                                               , CIT.WO_OUTPUT_TYPE)
          AND flv3.lookup_type (+)       = 'ORA_WIS_COST_ALLOC_BASIS'
          AND flv3.lookup_code (+)       = CIT.WO_COST_ALLOCATION_BASIS
          AND ct.cst_work_order_id       = cwo.cst_work_order_id (+)
          AND ct.base_txn_source_type_id = ctsa.base_txn_source_type_id
          AND ct.BASE_TXN_ACTION_ID      = ctsa.BASE_TXN_ACTION_ID
          AND ppav.PROJECT_ID(+)         = cit.PROJECT_ID
          AND ptv.task_id(+)             = cit.TASK_ID
          AND ftv.territory_code(+)      = cit.COUNTRY_OF_ORIGIN_CODE
          AND ppab.PROJECT_ID(+)         = cit.PJC_PROJECT_ID
          AND ppeb.PROJ_ELEMENT_ID(+)    = cit.PJC_TASK_ID
        UNION ALL
        SELECT DISTINCT
          NULL distribution_id
        , ctc.transaction_id
        , ct.cost_org_id
        , ct.cost_book_id
        , ctc.eff_date
        , ctc.eff_date join_date
        , ct.cost_transaction_type
        , ctc.base_txn_type_id
        , ctc.base_txn_source_type_id
        , ctc.base_txn_action_id
        , NVL(flv.meaning, ct.txn_source_doc_type) ||
            DECODE(ct.txn_source_doc_type
                   , NULL, ''
                   , DECODE(ct.txn_source_doc_number
                            , NULL , ''
                            , '-') ) ||
            ct.txn_source_doc_number                                                                                                                                                            transaction_number
        , NVL(MAX(ctc.adjustment_date) over (partition BY ct.cost_org_id, ct.cost_book_id, ct.inventory_item_id, ctc.transaction_id, ctc.eff_date,ct.txn_source_ref_doc_number ), ctc.eff_date) transaction_date
        , ct.inventory_item_id
        , ct.inventory_org_id organization_id
        , CASE
            WHEN (
                ctc.base_txn_type_id,ctc.base_txn_source_type_id,ctc.base_txn_action_id
              )
              =
              (
                SELECT
                  4, 0, 4
                FROM
                  dual
              )
              THEN DECODE(ct.transaction_qty
                          , 0, to_number(NULL)
                          , ct.transaction_qty)
            WHEN (
                ctc.base_txn_type_id,ctc.base_txn_source_type_id,ctc.base_txn_action_id
              )
              =
              (
                SELECT
                  14, 0, 14
                FROM
                  dual
              )
              THEN DECODE(ct.transaction_qty
                          , 0, to_number(NULL)
                          , ct.transaction_qty)
              ELSE ct.transaction_qty
          END                 transaction_qty
        , uom.unit_of_measure transaction_uom
        , ct.po_item_description
        , ct.transaction_currency_code
        , ct.txn_source_ref_doc_type   reference_doc_type
        , ct.txn_source_ref_doc_number reference_doc_number
        , ct.val_unit_id
        , ct.cost_profile_id
        , ctc.cost_date
        , ctc.transaction_id            ||
          '.'                           ||
            ctc.base_txn_action_id      ||
          '.'                           ||
            ctc.base_txn_source_type_id ||
          '.'                           ||
            TO_CHAR(ctc.eff_date, 'dd-mm-yyyy hh24:mi:ss FF')                                                                                                                  resource_id
        , ctc.costing_status                                                                                                                                                   costing_status
        , MIN(ctc.accounting_status) over (partition BY ct.cost_org_id, ct.cost_book_id, ct.inventory_item_id, ctc.transaction_id, ctc.eff_date,ct.txn_source_ref_doc_number ) accounting_status
        , ct.PROPAGATE_COST_ADJ_FLAG
        , ct.RECEIPT_WITHOUT_COST_CODE
        , ct.REFERENCED_RMA_COST_CODE
        , ct.CST_WORK_ORDER_ID
        , ct.CST_WORK_ORDER_OPERATION_ID
        , cwo.WORK_ORDER_NUMBER
        , nvl(flv2.meaning, cit.WO_OUTPUT_TYPE)           product_output_type
        , nvl(flv3.meaning, cit.WO_COST_ALLOCATION_BASIS) cost_allocation_basis
        , ct.MANUAL_RECEIPT_REQD_FLAG
        , NULL wip_resource_id
        , ct.LE_TIMEZONE_CODE
        , ctsa.LE_ENABLED_FLAG
        , cit.fiscal_doc_header_id
        , cit.fiscal_doc_access_knum
        , cit.fiscal_doc_line_id
        , CAST('CST_INV_TRANSACTIONS' AS     VARCHAR2(30)) project_reference_type
        , CAST(cit.cst_inv_transaction_id AS NUMBER(18))   project_reference_id
        , CAST(cit.pjc_project_id AS         NUMBER(18))   project_id
        , ppav.name                                        project_name
        , ppav.segment1                                    project_number
        , ptv.task_name
        , ptv.task_number
        , ftv.territory_short_name country_of_origin
        , cit.pjc_project_id
        , ppab.segment1       pjc_project_number
        , ppeb.element_number pjc_task_number
        FROM
          fusion.cst_transactions        ct
        , fusion.cst_transaction_costs   ctc
        , fusion.inv_units_of_measure_vl uom
        , fusion.fnd_lookup_values_vl    flv
        , fusion.fnd_lookup_values_vl    flv2
        , fusion.fnd_lookup_values_vl    flv3
        , fusion.cst_work_orders         cwo
        , fusion.CST_TXN_SOURCE_ACTIONS  ctsa
        , fusion.cst_inv_transactions    cit
        , fusion.pjf_tasks_v             ptv
        , fusion.pjf_projects_all_vl     ppav
        , fusion.FND_TERRITORIES_VL      ftv
        , fusion.PJF_PROJ_ELEMENTS_B     ppeb
        , fusion.pjf_projects_all_b      ppab
        WHERE
          ct.transaction_id              = ctc.transaction_id
          and ctc.cst_inv_transaction_id = cit.cst_inv_transaction_id (+)
          AND
          (
            ctc.base_txn_type_id, ctc.base_txn_source_type_id,ctc.base_txn_action_id
          )
          IN ((2, 0, 2)
            , (3,0,3)
            , (4,0,4)
            , (11,0,11)
            , (13,0,13)
            , (14,0,14)
            , (35,0,35)
            , (32,0,32))
          AND ct.intransit_flag = DECODE(ctc.adjustment_transaction_id
                                         , 0, 'N'
                                         , ct.intransit_flag)
          AND NVL(ctc.costing_status, '~') <> 'X'
          AND ct.transaction_uom_code       = uom.uom_code (+)
          AND flv.lookup_type (+)           = 'ORA_CST_DOC_FLOW_TYPES'
          AND flv.lookup_code (+)           = ct.txn_source_doc_type
          AND flv2.lookup_type (+)          = 'ORA_WIS_WD_OUTPUT_MATERIAL'
          AND flv2.lookup_code (+)          = DECODE(CIT.PRIMARY_PRODUCT_FLAG
                                                     , 'Y','PRIMARY_PRODUCT'
                                                     , CIT.WO_OUTPUT_TYPE)
          AND flv3.lookup_type (+)        = 'ORA_WIS_COST_ALLOC_BASIS'
          AND flv3.lookup_code (+)        = CIT.WO_COST_ALLOCATION_BASIS
          AND ct.cst_work_order_id        = cwo.cst_work_order_id (+)
          AND ctc.base_txn_source_type_id = ctsa.base_txn_source_type_id
          AND ctc.BASE_TXN_ACTION_ID      = ctsa.BASE_TXN_ACTION_ID
          AND ppav.PROJECT_ID(+)          = cit.PROJECT_ID
          AND ptv.task_id(+)              = cit.TASK_ID
          AND ftv.territory_code(+)       = cit.COUNTRY_OF_ORIGIN_CODE
          AND ppab.PROJECT_ID(+)          = cit.PJC_PROJECT_ID
          AND ppeb.PROJ_ELEMENT_ID(+)     = cit.PJC_TASK_ID
        UNION ALL
        SELECT
          NULL distribution_id
        , cct.transaction_id
        , cct.cost_org_id
        , cct.cost_book_id
        , cct.transaction_date eff_date
        , cct.transaction_date join_date
        , ct.cost_transaction_type
        , cct.transaction_type_id base_txn_type_id
        , 0                       base_txn_source_type_id
        , cct.transaction_type_id base_txn_action_id
        , crl.invoice_number ||
            DECODE(crl.invoice_number
                   , NULL, ''
                   , ' - ')                  ||
            ( crl.revenue_percentage * 100 ) ||
            DECODE(crl.revenue_percentage
                   , NULL, '100%'
                   , '%')      transaction_number
        , cct.transaction_date transaction_date
        , cct.inventory_item_id
        , cct.inventory_org_id organization_id
        , ct.transaction_qty   transaction_qty
        , uom.unit_of_measure  transaction_uom
        , NULL                 po_item_description
        , NULL                 transaction_currency_code
          -- , flv.meaning                           reference_doc_type
        , ct.txn_source_ref_doc_type   reference_doc_type
        , ct.txn_source_ref_doc_number reference_doc_number
        , ct.val_unit_id
        , ct.cost_profile_id
        , cct.transaction_date cost_date
        , cct.transaction_id ||
          ''                    resource_id
        , cct.cost_status       costing_status
        , cct.accounting_status accounting_status
        , ct.PROPAGATE_COST_ADJ_FLAG
        , ct.RECEIPT_WITHOUT_COST_CODE
        , ct.REFERENCED_RMA_COST_CODE
        , ct.CST_WORK_ORDER_ID
        , ct.CST_WORK_ORDER_OPERATION_ID
        , NULL WORK_ORDER_NUMBER
        , NULL product_output_type
        , NULL cost_allocation_basis
        , ct.MANUAL_RECEIPT_REQD_FLAG
        , NULL wip_resource_id
        , ct.LE_TIMEZONE_CODE
        , ctsa.LE_ENABLED_FLAG
        , null                        fiscal_doc_header_id
        , null                        fiscal_doc_access_knum
        , null                        fiscal_doc_line_id
        , CAST(NULL AS VARCHAR2(30))  project_reference_type
        , CAST(NULL AS NUMBER(18))    project_reference_id
        , CAST(NULL AS NUMBER(18))    project_id
        , CAST(NULL AS VARCHAR2(240)) project_name
        , CAST(NULL AS VARCHAR2(25))  project_number
        , CAST(NULL AS VARCHAR2(255)) task_name
        , CAST(NULL AS VARCHAR2(100)) task_number
        , CAST(NULL AS VARCHAR2(30))  COUNTRY_OF_ORIGIN
        , CAST(NULL AS NUMBER(18))    pjc_project_id
        , CAST(NULL AS VARCHAR2(25))  pjc_project_number
        , CAST(NULL AS VARCHAR2(100)) pjc_task_number
        FROM
          fusion.cst_cogs_transactions   cct
        , fusion.cst_revenue_lines       crl
        , fusion.cst_transactions        ct
        , fusion.inv_units_of_measure_vl uom
        ,
           --   , fusion.fnd_lookup_values_vl flv
          fusion.CST_TXN_SOURCE_ACTIONS ctsa
        WHERE
          crl.revenue_line_id(+)      = cct.revenue_line_id
          AND ct.cost_org_id          = cct.cost_org_id
          AND ct.cost_book_id         = cct.cost_book_id
          AND ct.transaction_id       = cct.cst_transaction_id
          AND ct.doo_fullfill_line_id = cct.shipment_fullfill_line_id
          AND
          (
            (
              ct.rcv_transaction_id   IS NULL
              AND ct.wsh_delivery_detail_id = cct.delivery_id
            )
            OR
            (
              ct.wsh_delivery_detail_id IS NULL
              AND cct.rma_transaction_id      = ct.rcv_transaction_id
            )
            OR
            (
              cct.delivery_id                     = '-1'
              AND ct.wsh_delivery_detail_id IS NULL
              AND SIGN(ct.transaction_qty)        =-1
            )
          )
          --   AND flv.lookup_type = 'CST_COST_SOURCES'
          --   AND flv.lookup_code = 'SO'
          AND ct.logical_flag NOT IN ( 'Y' )
          AND NVL(cct.cost_status, '~')     <> 'X'
          AND ct.transaction_uom_code        = uom.uom_code (+)
          AND cct.transaction_source_type_id = ctsa.base_txn_source_type_id
          AND cct.transaction_ACTION_ID      = ctsa.BASE_TXN_ACTION_ID
        UNION ALL
        SELECT
          NULL                       distribution_id
        , ct.resource_transaction_id transaction_id
        , ct.cost_org_id
        , ct.cost_book_id
        , ct.cost_date eff_date
        , ct.cost_date join_date
        , ct.cost_transaction_type
        , ct.base_txn_type_id
        , ct.base_txn_source_type_id
        , ct.base_txn_action_id
        , ct.txn_source_doc_number transaction_number
        , ct.transaction_date
        , ct.inventory_item_id
        , ct.inventory_organization_id organization_id
        , ct.TRANSACTION_QUANTITY      transaction_qty
        , uom.unit_of_measure          transaction_uom
        , NULL                         po_item_description
        , NULL                         transaction_currency_code
        , ct.txn_source_ref_doc_type   reference_doc_type
        , ct.txn_source_ref_doc_number reference_doc_number
        , NULL                         val_unit_id
        , ct.cost_profile_id
        , ct.cost_date         cost_date
        , null                 resource_id
        , ct.costing_status    costing_status
        , ct.accounting_status accounting_status
        , NULL                 PROPAGATE_COST_ADJ_FLAG
        , NULL                 RECEIPT_WITHOUT_COST_CODE
        , NULL                 REFERENCED_RMA_COST_CODE
        , ct.CST_WORK_ORDER_ID
        , ct.CST_WORK_ORDER_OPERATION_ID
        , cwo.WORK_ORDER_NUMBER
        , NULL           product_output_type
        , NULL           cost_allocation_basis
        , NULL           MANUAL_RECEIPT_REQD_FLAG
        , ct.resource_id wip_resource_id
        , ct.LE_TIMEZONE_CODE
        , ctsa.LE_ENABLED_FLAG
        , null                                              fiscal_doc_header_id
        , null                                              fiscal_doc_access_knum
        , null                                              fiscal_doc_line_id
        , CAST('CST_RES_TRANSACTIONS' AS     VARCHAR2(30))  project_reference_type
        , CAST(ct.resource_transaction_id AS NUMBER(18))    project_reference_id
        , CAST(NULL AS                       NUMBER(18))    project_id
        , CAST(NULL AS                       VARCHAR2(240)) project_name
        , CAST(NULL AS                       VARCHAR2(25))  project_number
        , CAST(NULL AS                       VARCHAR2(255)) task_name
        , CAST(NULL AS                       VARCHAR2(100)) task_number
        , CAST(NULL AS                       VARCHAR2(30))  COUNTRY_OF_ORIGIN
        , ct.pjc_project_id
        , ppab.segment1       pjc_project_number
        , ppeb.element_number pjc_task_number
        FROM
          fusion.cst_resource_transactions ct
        , fusion.inv_units_of_measure_vl   uom
        , fusion.cst_work_orders           cwo
        , fusion.cst_txn_source_actions    ctsa
        , fusion.PJF_PROJ_ELEMENTS_B       ppeb
        , fusion.pjf_projects_all_b        ppab
        WHERE
          NVL(ct.costing_status, '~')   <> 'X'
          AND ct.transaction_uom_code    = uom.uom_code(+)
          AND ct.cst_work_order_id       = cwo.cst_work_order_id
          AND ct.base_txn_source_type_id = ctsa.base_txn_source_type_id
          AND ct.BASE_TXN_ACTION_ID      = ctsa.BASE_TXN_ACTION_ID
          AND ppab.PROJECT_ID(+)         = ct.PJC_PROJECT_ID
          AND ppeb.PROJ_ELEMENT_ID(+)    = ct.PJC_TASK_ID
        UNION ALL
        SELECT
          NULL                        distribution_id
        , ct.operation_transaction_id transaction_id
        , ct.cost_org_id
        , ct.cost_book_id
        , ct.cost_date eff_date
        , ct.cost_date join_date
        , ct.cost_transaction_type
        , ct.base_txn_type_id
        , ct.base_txn_source_type_id
        , ct.base_txn_action_id
        , ct.txn_source_doc_number transaction_number
        , ct.transaction_date
        , ct.inventory_item_id
        , ct.inventory_organization_id organization_id
        , ct.TRANSACTION_QUANTITY      transaction_qty
        , uom.unit_of_measure          transaction_uom
        , NULL                         po_item_description
        , NULL                         transaction_currency_code
        , ct.txn_source_ref_doc_type   reference_doc_type
        , ct.txn_source_ref_doc_number reference_doc_number
        , NULL                         val_unit_id
        , ct.cost_profile_id
        , ct.cost_date         cost_date
        , null                 resource_id
        , ct.costing_status    costing_status
        , ct.accounting_status accounting_status
        , NULL                 PROPAGATE_COST_ADJ_FLAG
        , NULL                 RECEIPT_WITHOUT_COST_CODE
        , NULL                 REFERENCED_RMA_COST_CODE
        , ct.CST_WORK_ORDER_ID
        , ct.CST_WORK_ORDER_OPERATION_ID
        , cwo.WORK_ORDER_NUMBER
        , NULL                        product_output_type
        , NULL                        cost_allocation_basis
        , NULL                        MANUAL_RECEIPT_REQD_FLAG
        , NULL                        wip_resource_id
        , ct.LE_TIMEZONE_CODE         LE_TIMEZONE_CODE
        , ctsa.LE_ENABLED_FLAG        LE_ENABLED_FLAG
        , null                        fiscal_doc_header_id
        , null                        fiscal_doc_access_knum
        , null                        fiscal_doc_line_id
        , CAST(NULL AS VARCHAR2(30))  project_reference_type
        , CAST(NULL AS NUMBER(18))    project_reference_id
        , CAST(NULL AS NUMBER(18))    project_id
        , CAST(NULL AS VARCHAR2(240)) project_name
        , CAST(NULL AS VARCHAR2(25))  project_number
        , CAST(NULL AS VARCHAR2(255)) task_name
        , CAST(NULL AS VARCHAR2(100)) task_number
        , CAST(NULL AS VARCHAR2(30))  COUNTRY_OF_ORIGIN
        , CAST(NULL AS NUMBER(18))    pjc_project_id
        , CAST(NULL AS VARCHAR2(25))  pjc_project_number
        , CAST(NULL AS VARCHAR2(100)) pjc_task_number
        FROM
          fusion.cst_operation_transactions ct
        , fusion.inv_units_of_measure_vl    uom
        , fusion.cst_work_orders            cwo
        , fusion.cst_txn_source_actions     ctsa
        WHERE
          ct.transaction_uom_code        = uom.uom_code(+)
          AND ct.cst_work_order_id       = cwo.cst_work_order_id
          AND ct.base_txn_source_type_id = ctsa.base_txn_source_type_id
          AND ct.BASE_TXN_ACTION_ID      = ctsa.BASE_TXN_ACTION_ID
        UNION ALL
        SELECT
          NULL                      distribution_id
        , ct.wo_update_event_txn_id transaction_id
        , ct.cost_org_id
        , ct.cost_book_id
        , ct.cost_date  eff_date
        , ct.event_date join_date
        , NULL          cost_transaction_type
        , ct.base_txn_type_id
        , ct.base_txn_source_type_id
        , ct.base_txn_action_id
        , ct.txn_source_doc_number transaction_number
        , ct.event_date            transaction_date
        , ct.inventory_item_id
        , ct.inventory_organization_id organization_id
        , ct.TOTAL_COMPLETION_QUANTITY transaction_qty
        , uom.unit_of_measure          transaction_uom
        , NULL                         po_item_description
        , NULL                         transaction_currency_code
        , ct.txn_source_ref_doc_type   reference_doc_type
        , ct.txn_source_ref_doc_number reference_doc_number
        , NULL                         val_unit_id
        , ct.cost_profile_id
        , ct.cost_date         cost_date
        , null                 resource_id
        , ct.costing_status    costing_status
        , ct.accounting_status accounting_status
        , NULL                 PROPAGATE_COST_ADJ_FLAG
        , NULL                 RECEIPT_WITHOUT_COST_CODE
        , NULL                 REFERENCED_RMA_COST_CODE
        , ct.CST_WORK_ORDER_ID
        , NULL CST_WORK_ORDER_OPERATION_ID
        , cwo.WORK_ORDER_NUMBER
        , NULL                        product_output_type
        , NULL                        cost_allocation_basis
        , NULL                        MANUAL_RECEIPT_REQD_FLAG
        , NULL                        wip_resource_id
        , ct.LE_TIMEZONE_CODE         LE_TIMEZONE_CODE
        , ctsa.LE_ENABLED_FLAG        LE_ENABLED_FLAG
        , null                        fiscal_doc_header_id
        , null                        fiscal_doc_access_knum
        , null                        fiscal_doc_line_id
        , CAST(NULL AS VARCHAR2(30))  project_reference_type
        , CAST(NULL AS NUMBER(18))    project_reference_id
        , CAST(NULL AS NUMBER(18))    project_id
        , CAST(NULL AS VARCHAR2(240)) project_name
        , CAST(NULL AS VARCHAR2(25))  project_number
        , CAST(NULL AS VARCHAR2(255)) task_name
        , CAST(NULL AS VARCHAR2(100)) task_number
        , CAST(NULL AS VARCHAR2(30))  COUNTRY_OF_ORIGIN
        , CAST(NULL AS NUMBER(18))    pjc_project_id
        , CAST(NULL AS VARCHAR2(25))  pjc_project_number
        , CAST(NULL AS VARCHAR2(100)) pjc_task_number
        FROM
          fusion.cst_wo_update_event_txns ct
        , fusion.inv_units_of_measure_vl  uom
        , fusion.cst_work_orders          cwo
        , fusion.cst_txn_source_actions   ctsa
        WHERE
          ct.uom_code                    = uom.uom_code(+)
          AND ct.costing_status         <> 'X'
          AND ct.cst_work_order_id       = cwo.cst_work_order_id
          AND ct.base_txn_source_type_id = ctsa.base_txn_source_type_id
          AND ct.BASE_TXN_ACTION_ID      = ctsa.BASE_TXN_ACTION_ID
      )
                                          ct
    , fusion.cst_cost_books_b             ccb
    , fusion.cst_cost_org_books           ccob
    , fusion.hr_all_organization_units_tl haout
    , fusion.cst_val_units_b              cvu
    , fusion.cst_val_structures_b         cvs
    , fusion.cst_cost_profiles_b          ccp
    , fusion.cst_all_txn_types_v          catt
    , fusion.egp_system_items_vl          esi
    , (
        SELECT
          eic.inventory_item_id
        , eic.category_id
        , eic.organization_id
        , ecv.category_name
        , ecv.category_code
        FROM
          fusion.egp_item_categories       eic
        , fusion.egp_default_category_sets edc
        , fusion.egp_categories_vl         ecv
        WHERE
          eic.category_set_id        = edc.category_set_id
          AND edc.functional_area_id = 5
          AND eic.category_id        = ecv.category_id
      )
                                          ec
    , fusion.inv_org_parameters           iop
    , fusion.hr_all_organization_units_tl haout1
    , fusion.fnd_lookup_values_vl         pca
    , fusion.fnd_lookup_values_vl         rwc
    , fusion.fnd_lookup_values_vl         rrc
    , fusion.wis_resources_vl             wis
    , fusion.cmf_fiscal_doc_headers       fdh
    , fusion.cmf_fiscal_doc_lines_b       fdl
    WHERE
      iop.organization_id              = ct.organization_id
      AND ct.fiscal_doc_header_id      = fdh.document_header_id(+)
      and ct.fiscal_doc_line_id        = fdl.document_line_id (+)
      AND haout1.organization_id       = ct.organization_id
      AND haout1.language              = userenv('LANG')
      AND ec.inventory_item_id(+)      = esi.inventory_item_id
      AND ec.organization_id(+)        = esi.organization_id
      AND esi.organization_id          = nvl( iop.master_organization_id , ct.organization_id )
      AND esi.inventory_item_id        = ct.inventory_item_id
      AND ccb.cost_book_id             = ct.cost_book_id
      AND ccob.cost_org_id             = haout.organization_id
      AND ccob.cost_book_id            = ccb.cost_book_id
      AND haout.organization_id        = ct.cost_org_id
      AND cvu.val_unit_id(+)           = ct.val_unit_id
      AND cvs.val_structure_id(+)      = cvu.val_structure_id
      AND ccp.cost_profile_id(+)       = ct.cost_profile_id
      AND catt.base_txn_type_id        = ct.base_txn_type_id
      AND catt.base_txn_source_type_id = ct.base_txn_source_type_id
      AND catt.base_txn_action_id      = ct.base_txn_action_id
      AND haout.language               = userenv('LANG')
      AND rwc.lookup_type(+)           = 'CST_RECEIPT_WITHOUT_COST'
      AND rwc.lookup_code(+)           = ct.RECEIPT_WITHOUT_COST_CODE
      AND rrc.lookup_type(+)           = 'CST_REFERENCED_RMA_COST'
      AND rrc.lookup_code(+)           = ct.REFERENCED_RMA_COST_CODE
      AND pca.lookup_type(+)           = 'AHM_YES_NO'
      AND pca.lookup_code(+)           = ct.PROPAGATE_COST_ADJ_FLAG
      AND ct.wip_resource_id           = wis.resource_id(+)
    UNION ALL
    SELECT
      NULL               distribution_id
    , caot.cost_org_id   cost_org_id
    , cco.NAME           cost_org_name
    , caot.cost_book_id  cost_book_id
    , ccb.cost_book_code cost_book_code
    , ccob.primary_book_flag
    , 10                                   base_txn_type_id
    , 0                                    base_txn_source_type_id
    , 10                                   base_txn_action_id
    , catt.base_txn_type_name              transaction_type_name
    , catt.base_txn_type_name              cost_transaction_type
    , 'AO'                                 cost_transaction_type_code
    , ec.category_id                       category_id
    , ec.category_code                     category_code
    , caot.inventory_item_id               inventory_item_id
    , caot.inventory_org_id                inventory_org_id
    , esi.item_number                      item_number
    , esi.description                      item_description
    , NULL                                 val_structure_id
    , NULL                                 val_structure_code
    , NULL                                 val_structure_type_code
    , NULL                                 val_unit_id
    , NULL                                 val_unit_code
    , NULL                                 cost_profile_id
    , NULL                                 cost_profile_code
    , caot.acctg_only_txns_id              transaction_id
    , TO_CHAR(caot.acctg_only_txns_id)     transaction_number
    , caot.txn_account_date                transaction_date
    , NULL                                 eff_date
    , caot.txn_account_date                join_date
    , NULL                                 transaction_qty
    , NULL                                 transaction_uom
    , 'PO'                                 reference_doc_type
    , nvl(cpod.po_number, cpod2.po_number) reference_doc_number
    , caot.txn_account_date                cost_date
    , caot.cost_status                     costing_status
    , caot.accounting_status
    , NULL PROPAGATE_COST_ADJ_FLAG
    , NULL RECEIPT_WITHOUT_COST
    , NULL REFERENCED_RMA_COST
    , caot.acctg_only_txns_id ||
      '.10.0.'                ||
        TO_CHAR(caot.txn_account_date, 'dd-mm-yyyy hh24:mi:ss FF') resource_id
    , NULL                                                         wip_resource_id
    , NULL                                                         resource_name
    , NULL                                                         work_order_id
    , NULL                                                         wo_operation_id
    , NULL                                                         WORK_ORDER_NUMBER
    , NULL                                                         product_output_type
    , NULL                                                         cost_allocation_basis
    , iop.organization_code                                        organization_code
    , iop.organization_id                                          organization_id1
    , haout.name                                                   inventory_organization
    , TO_CHAR(caot.txn_account_date, 'RRRR-MM-DD HH24:MI:SS.FF6')  eff_date_char
    , TRUNC(caot.txn_account_date)                                 transaction_date_trunc
    , TRUNC(caot.txn_account_date)                                 cost_date_trunc
    , NULL
    , caot.LE_TIMEZONE_CODE LE_TIMEZONE_CODE
    , ctsa.LE_ENABLED_FLAG  LE_ENABLED_FLAG
    , fdh.document_number   fiscal_doc_number
    , crt.fiscal_doc_access_knum
    , fdl.line_number
    , esi.outside_process_service_flag
    , CAST(NULL AS VARCHAR2(30))  project_reference_type
    , CAST(NULL AS NUMBER(18))    project_reference_id
    , CAST(NULL AS NUMBER(18))    project_id
    , CAST(NULL AS VARCHAR2(240)) project_name
    , CAST(NULL AS VARCHAR2(25))  project_number
    , CAST(NULL AS VARCHAR2(255)) task_name
    , CAST(NULL AS VARCHAR2(100)) task_number
    , CAST(NULL AS VARCHAR2(30))  COUNTRY_OF_ORIGIN
    , CAST(NULL AS NUMBER(18))    pjc_project_id
    , esi.item_number             display_item_number
    , NULL                        transaction_currency_code
    , CAST(NULL AS VARCHAR2(25))  pjc_project_number
    , CAST(NULL AS VARCHAR2(100)) pjc_task_number
    FROM
      fusion.cst_acctg_only_txns          caot
    , fusion.cst_cost_books_b             ccb
    , fusion.cst_cost_org_books           ccob
    , fusion.hr_all_organization_units_tl cco
    , fusion.cst_all_txn_types_v          catt
    , fusion.egp_system_items_vl          esi
    , fusion.inv_org_parameters           iop
    , fusion.hr_all_organization_units_tl haout
    , fusion.cst_invoice_to_exp_txns      citet
    , fusion.cmr_purchase_order_dtls      cpod
    , (
        select distinct
          po_number
        , cmr_po_line_location_id
        , active_flag
        from
          fusion.cmr_purchase_order_dtls
      )
      cpod2
    , (
        SELECT
          eic.inventory_item_id
        , eic.category_id
        , eic.organization_id
        , ecv.category_name
        , ecv.category_code
        FROM
          fusion.egp_item_categories       eic
        , fusion.egp_default_category_sets edc
        , fusion.egp_categories_vl         ecv
        WHERE
          eic.category_set_id        = edc.category_set_id
          AND edc.functional_area_id = 5
          AND eic.category_id        = ecv.category_id
      )
                                    ec
    , fusion.cst_txn_source_actions ctsa
    , fusion.cmr_rcv_transactions   crt
    , fusion.cmf_fiscal_doc_headers fdh
    , fusion.cmf_fiscal_doc_lines_b fdl
    WHERE
      iop.organization_id                 = caot.inventory_org_id
      AND citet.cmr_rcv_transaction_id    = crt.cmr_rcv_transaction_id (+)
      and crt.fiscal_doc_header_id        = fdh.document_header_id (+)
      and crt.fiscal_doc_line_id          = fdl.document_line_id (+)
      AND haout.organization_id           = caot.inventory_org_id
      AND haout.language                  = userenv('LANG')
      AND esi.organization_id             = nvl( iop.master_organization_id , caot.inventory_org_id )
      AND esi.inventory_item_id           = caot.inventory_item_id
      AND ec.inventory_item_id(+)         = esi.inventory_item_id
      AND ec.organization_id(+)           = esi.organization_id
      AND ccb.cost_book_id                = caot.cost_book_id
      AND cco.organization_id             = caot.cost_org_id
      AND ccob.cost_org_id                = cco.organization_id
      AND ccob.cost_book_id               = ccb.cost_book_id
      AND citet.invoice_to_exp_txn_id     = caot.invoice_to_exp_txn_id
      AND cpod.cmr_po_distribution_id (+) = citet.cmr_po_distribution_id
      AND cpod.active_flag (+)            = 'Y'
      AND cpod2.active_flag (+)           = 'Y'
      and citet.cmr_po_line_location_id   = cpod2.cmr_po_line_location_id (+)
      AND catt.base_txn_type_id           = 10
      AND catt.base_txn_source_type_id    = 0
      AND catt.base_txn_action_id         = 10
      AND cco.language                    = userenv('LANG')
      AND NVL(caot.cost_status, '~')     <> 'X'
      AND catt.base_txn_source_type_id    = ctsa.base_txn_source_type_id
      AND catt.BASE_TXN_ACTION_ID         = ctsa.BASE_TXN_ACTION_ID
  )
  T
where
  cost_org_id           = --Enter cost_org_id
  and cost_book_id      = --Enter  cost_book_id
  and costing_status    = 'C'
  and accounting_status = 'F'
  and transaction_date  < TO_DATE( '5 Jan 2020', 'DD MON YYYY' ) ---Enter the appropriate date
order by
  TRANSACTION_DATE desc
, COST_ORG_ID
, COST_BOOK_ID
, INVENTORY_ITEM_ID
, VAL_UNIT_CODE desc
;