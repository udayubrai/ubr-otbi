-- ============================================================
-- REPORT  : Adjustments Subledger (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ALL_COST_TRANSACTIONS_V, CST_ALL_TXN_TYPES_V, CST_COST_BOOKS_VL, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_COST_ELEMENTS_VL, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_INV_TRANSACTIONS, CST_USER_ADJUSTMENT_HEADERS, CST_VAL_UNITS_VL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_LEDGERS, GL_PERIODS, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, INV_UNITS_OF_MEASURE_ALL_VL, XLA_AE_HEADERS, XLA_AE_LINES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ACCT_STATUS, :P_COST_ELEMENT_TYPE, :P_COST_ORG, :P_COST_STATUS, :P_EVENT, :P_FROM_ACC_DATE, :P_FROM_GLTRANS_DATE, :P_FROM_TRX_DATE, :P_INV_ORG, :P_ITEM, :P_PERIOD_NAME, :P_REF_DOC_NO, :P_TO_ACC_DATE, :P_TO_GLTRANS_DATE, :P_TO_TRX_DATE, :P_TRX_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 13.sql (last saved 2025-07-28)
-- FAMILY  : F349 (master)
-- TAGS    : adjustments, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
Report Name: Cost Accounting Period Activity Report
--*----------------------------------------------------------------------------------------------*
--*$*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date            Programmer    Description
--* ----------     ------------  ----------------------------------------------------------------*
--* 13 March 2023  Uday Bhasker  Creation of the report as per the initial discussion
--*----------------------------------------------------------------------------------------------*
*/
with xcdlv as
        (
                SELECT
                        /*+ materialize */
                        HDR.AE_HEADER_ID
                      , L.AE_LINE_NUM
                      , HDR.GL_TRANSFER_DATE
                      , HDR.GL_TRANSFER_STATUS_CODE
                      , HDR.AE_HEADER_ID AS XLA_AE_HDR_ID
                      , B.NAME GL_BATCH_NAME
                      , B.DESCRIPTION GL_BATCH_DESC
                      , B.STATUS GL_BATCH_STATUS
                      , B.JE_BATCH_ID
                      , hdr.EVENT_TYPE_CODE
                      , hdr.ACCOUNTING_DATE
                      , hdr.je_category_name
                      , l.accounting_class_code
                      , l.currency_code
                      , l.code_combination_id
                      , NVL(l.ACCOUNTED_DR,0) ACCOUNTED_DR
                      , NVL(l.ACCOUNTED_CR,0) ACCOUNTED_CR
                      , NVL(l.ACCOUNTED_DR,0) - NVL(l.ACCOUNTED_CR,0) NET
                      , gp.period_name
                FROM
                        XLA_AE_LINES L
                      , XLA_AE_HEADERS HDR
                      , GL_IMPORT_REFERENCES IR
                      , GL_JE_BATCHES B
                      , GL_JE_HEADERS JH
                      , gl_ledgers gl
                      , gl_periods gp
                WHERE
                        1 =1
                        --AND HDR.APPLICATION_ID           = 140
                AND     L.AE_HEADER_ID               = HDR.AE_HEADER_ID
                AND     L.GL_SL_LINK_ID              = IR.GL_SL_LINK_ID (   +)
                AND     L.GL_SL_LINK_TABLE           = IR.GL_SL_LINK_TABLE (+)
                AND     IR.JE_BATCH_ID               = B.JE_BATCH_ID (      +)
                AND     NVL(B.PARENT_JE_BATCH_ID, 0) = 0
                AND     JH.JE_HEADER_ID              = IR.JE_HEADER_ID
                AND     JH.LEDGER_ID                 = HDR.LEDGER_ID
                AND     HDR.Ledger_id                = gl.ledger_id
                AND     gl.ledger_category_code      = 'PRIMARY'
                AND     gl.period_set_name           = gp.period_set_name
                and     gl.period_set_name           = 'MD Fiscal'
                and     hdr.accounting_date between gp.start_date and gp.end_date
                AND     (
                                gp.period_name IN (:p_period_name)
                        OR coalesce(:p_period_name, NULL) IS NULL ) )
        -- , SO_EFF as
        -- (
        -- select
        -- dhel.FULFILL_LINE_ID
        -- , dhel.ATTRIBUTE_CHAR4
        -- , dhel.ATTRIBUTE_CHAR5
        -- , dhel.ATTRIBUTE_CHAR11
        -- , dha.order_type_code
        -- from
        -- DOO_FULFILL_LINES_EFF_B dhel
        -- , doo_headers_all         dha
        -- , doo_fulfill_lines_all   dfla
        -- where
        -- 1                        =1
        -- and submitted_flag       = 'Y'
        -- AND dha.header_id        = dfla.header_id
        -- and dfla.FULFILL_LINE_ID = dhel.FULFILL_LINE_ID
        -- and upper(dhel.CONTEXT_CODE )   ='PASS_THRU'
        -- )
      ,adj_trx as
        (
                select
                        cuah.transaction_id
                      , ccd.distribution_id
                      , cuah.adjustment_type
                      , cuah.adjustment_number
                from
                        cst_user_adjustment_headers cuah
                      , CST_COST_DISTRIBUTIONS ccd
                where
                        1                         =1
                and     ccd.transaction_id        = cuah.transaction_id
                and     ccd.cost_transaction_type = 'ADJUST') --
        --
        --
        SELECT
                a.*
              , NVL(a.Amount_DR,0) - NVL(a.Amount_CR,0) AS NET
        FROM
                (
                        /* Main query starts here */
                        SELECT
                                /*+ materialize */
                                'Cost_Accounting' Subledger_Name
                              , IOP.ORGANIZATION_CODE
                              ,
                                -- ECS.CATEGORY_SET_NAME,
                                -- ECV.CATEGORY_NAME,
                                ESI.ITEM_NUMBER
                                --     , ESI.DESCRIPTION ITEM_DESCRIPTION
                              ,REPLACE(REPLACE(esi.description, CHR(13), ' '), CHR(10), ' ') AS item_description
                              ,
                                -- nvl(ITT.TRANSACTION_TYPE_NAME,ct.COST_TRANSACTION_TYPE) TRANSACTION_TYPE_NAME,
                                itt.BASE_TXN_TYPE_NAME TRANSACTION_TYPE_NAME
                              -- , TO_CHAR(CT.TRANSACTION_DATE,'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') TRANSACTION_DATE
                              , CT.TRANSACTION_DATE
                              -- , TO_CHAR(CT.COST_DATE,'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') COST_DATE
                              , CT.COST_DATE COST_DATE
                              , CT.QUANTITY
                              ,
                                -- CT.PREPROCESSING_STATUS,  /* revisit */
                                -- CT.POSTED_FLAG, /* revist */
                                CT.TXN_SOURCE_DOC_TYPE
                              , CT.TXN_SOURCE_DOC_NUMBER
                              , nvl(ref_code.MEANING,ct.TXN_SOURCE_REF_DOC_TYPE) TXN_SOURCE_REF_DOC_TYPE
                              , CT.TXN_SOURCE_REF_DOC_NUMBER
                              , CT.TRANSACTION_QTY
                              ,
                                -- CT.COGS_POSTED_FLAG,  /* revist */
                                acct_status.meaning ACCOUNTING_STATUS
                              , xcdlv.EVENT_TYPE_CODE
                              -- , TO_CHAR(xcdlv.ACCOUNTING_DATE ,'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') ACCOUNTING_DATE
                              , xcdlv.ACCOUNTING_DATE ACCOUNTING_DATE
                              , xcdlv.GL_TRANSFER_STATUS_CODE
                              -- , TO_CHAR(xcdlv.GL_TRANSFER_DATE ,'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') GL_TRANSFER_DATE
                              , xcdlv.GL_TRANSFER_DATE GL_TRANSFER_DATE
                              , xcdlv.JE_CATEGORY_NAME
                              , xcdlv.AE_LINE_NUM
                              , xcdlv.ACCOUNTING_CLASS_CODE
                              , xcdlv.gl_batch_name
                              , xcdlv.JE_BATCH_ID
                              , GCC.SEGMENT1 ENTITY
                              , GCC.SEGMENT2 ACCOUNT
                              , GCC.SEGMENT3 COST_CENTER
                              , GCC.SEGMENT4 PRODUCT_LINE
                              , GCC.SEGMENT5 INTERCOMPANY
                              , GCC.SEGMENT6 TAX
                              , GCC.SEGMENT7 FUTURE1
                              , GCC.SEGMENT1
                                ||      '.'
                                ||      GCC.SEGMENT2
                                ||      '.'
                                ||      GCC.SEGMENT3
                                ||      '.'
                                ||      GCC.SEGMENT4
                                ||      '.'
                                ||      GCC.SEGMENT5
                                ||      '.'
                                ||      GCC.SEGMENT6
                                ||      '.'
                                ||      GCC.SEGMENT7 gl_account
                              , xcdlv.CURRENCY_CODE
                              ,
                                CASE
                                WHEN
                                        CCDL.ledger_amount >= 0
                                THEN
                                        CCDL.ledger_amount
                                ELSE
                                        NULL
                                END Amount_DR
                              ,
                                CASE
                                WHEN
                                        CCDL.ledger_amount <0
                                THEN
                                        -1.0* CCDL.ledger_amount
                                ELSE
                                        NULL
                                END Amount_CR
                              , NVL(xcdlv.ACCOUNTED_DR,0) ACCOUNTED_DR
                              , NVL(xcdlv.ACCOUNTED_CR,0) ACCOUNTED_CR
                              , NVL(xcdlv.Accounted_DR,0)-NVL(xcdlv.ACCOUNTED_CR,0) ACCOUNTED_NET
                              , xcdlv.AE_HEADER_ID
                              , ccbv.cost_book_id
                              , ccbv.cost_book_code
                              , ccov.cost_org_id
                              , ccov.cost_org_name
                              , cst_status.meaning cost_status
                              , cit.subinventory_code
                              ,
                                CASE
                                        isi.asset_inventory
                                when
                                        2
                                then
                                        'EXPENSE'
                                when
                                        1
                                then
                                        'ASSET'
                                ELSE
                                        NULL
                                END subinventory_type
                              , isi.SUBINVENTORY_TYPE subinv_type_name
                                --XAL.UNROUNDED_ACCOUNTED_DR,
                                --XAL.UNROUNDED_ACCOUNTED_CR,  	
                              , cst_ele_type.meaning cost_element_type
                              , INITCAP(ccev.cost_element_code) cost_element_code
                              , ct.transaction_id
                              , CTD.distribution_id
                              , TO_CHAR(CTD.gl_date,'DD-MON-YYYY','NLS_DATE_LANGUAGE=AMERICAN') gl_date
                              , ccdl.distribution_line_id
                              , xla_acct_class.meaning accounting_line_type
                              , ccdl.entered_currency_amount
                              , ccdl.ledger_amount
                              , ccdl.entered_currency_code
                              , cvuv.VAL_UNIT_CODE
                              , wrv.resource_description
                              , wrv.uom_code res_uom_code
                              , wwov.OPERATION_SEQ_NUMBER
                              , wwov.operation_name
                              , iclass.ITEM_CLASS_NAME
                              , inv_uom.UNIT_OF_MEASURE trx_uom_code
                              , ct.cost_transaction_type
                              , esi.attribute1 RevCogs
                              , xep.name Legal_Entity
                              , bu.bu_name Business_Unit
                              , wwob.work_order_number
                              , wo_sub_type.meaning ur
                              , xcdlv.period_name
                              , ct.DOO_FULLFILL_LINE_ID
                                -- , seff.order_type_code
                                -- , seff.ATTRIBUTE_CHAR11 PS_Reason
                              , xcdlv.CODE_COMBINATION_ID
                        FROM
                                CST_COST_BOOKS_vl ccbv
                              , CST_COST_ORG_BOOKS ccob
                              , cst_cost_orgs_v ccov
                              , CST_ALL_COST_TRANSACTIONS_V CT
                              , CST_COST_DISTRIBUTIONS CTD
                              , CST_COST_DISTRIBUTION_LINES CCDL
                              , xcdlv xcdlv
                                -- XLA_AE_HEADERS      XAH,
                                -- XLA_AE_LINES      XAL,
                              , GL_CODE_COMBINATIONS GCC
                              , CST_ALL_TXN_TYPES_V ITT
                              , EGP_SYSTEM_ITEMS_VL ESI
                              ,
                                -- EGP_ITEM_CATEGORIES     EIC,
                                -- EGP_CATEGORIES_VL      ECV,
                                -- EGP_CATEGORY_SETS_VL    ECS,
                                /* EGP_DEFAULT_CATEGORY_SETS   DCS, */
                                INV_ORG_PARAMETERS IOP
                              , fnd_lookup_values_vl cst_status
                              , fnd_lookup_values_vl acct_status
                              , CST_INV_TRANSACTIONS cit
                              , inv_secondary_inventories isi
                              , cst_cost_elements_vl ccev
                              , cst_val_units_vl cvuv
                              , wis_resources_vl wrv
                              , wie_wo_operations_vl wwov
                              , egp_item_classes_vl iclass
                              , XLE_ENTITY_PROFILES xep
                              , FUN_ALL_BUSINESS_UNITS_V bu
                              , wie_work_orders_b wwob
                              , fnd_lookup_values_vl wo_sub_type
                              , fnd_lookup_values_vl cst_ele_type
                              , fnd_lookup_values_vl xla_acct_class
                                -- , so_eff                    SEFF
                              , fnd_lookup_values_vl ref_code
                              , INV_UNITS_OF_MEASURE_ALL_VL inv_uom
                              , adj_trx atrx
                        WHERE
                                1                                                     =1
                        and     ct.cost_org_id                                        = ccob.cost_org_id
                        and     ct.cost_book_id                                       = ccob.cost_book_id
                        and     ccob.primary_book_flag                                = 'Y'
                        and     ccob.cost_book_id                                     = ccbv.cost_book_id
                        and     ccob.cost_org_id                                      = ccov.cost_org_id
                        and     CT.TRANSACTION_ID                                     = CTD.TRANSACTION_ID(       +)
                        AND     CTD.DISTRIBUTION_ID                                   = CCDL.DISTRIBUTION_ID(     +)
                        and     ccdl.AE_HEADER_ID                                     = xcdlv.AE_HEADER_ID(       +)
                        and     ccdl.AE_LINE_NUM                                      = xcdlv.AE_LINE_NUM(        +)
                        and     nvl(ccdl.CODE_COMBINATION_ID,SLA_CODE_COMBINATION_ID) = xcdlv.CODE_COMBINATION_ID(+) --new added
                        and     ccdl.cost_element_id                                  = ccev.cost_element_id(     +)
                        AND     nvl(ccdl.CODE_COMBINATION_ID,SLA_CODE_COMBINATION_ID) = GCC.CODE_COMBINATION_ID(  +)
                        and     ctd.distribution_id                                   = atrx.distribution_id(     +)
                                /* identify adjustment type */
                        AND
                                CASE
                                when
                                        atrx.adjustment_type = 'R'
                                THEN
                                        3
                                        /* Receipt adjustment */
                                when
                                        atrx.adjustment_type = 'L'
                                THEN
                                        11
                                        /* Layer cost adjustment */
                                else
                                        CT.BASE_TXN_TYPE_ID
                                end = ITT.BASE_TXN_TYPE_ID (+)
                        and
                                CASE
                                when
                                        atrx.adjustment_type = 'R'
                                THEN
                                        0
                                when
                                        atrx.adjustment_type = 'L'
                                THEN
                                        0
                                else
                                        ct.BASE_TXN_SOURCE_TYPE_ID
                                end = itt.BASE_TXN_SOURCE_TYPE_ID(+)
                        and
                                CASE
                                when
                                        atrx.adjustment_type = 'R'
                                THEN
                                        3
                                        /* Receipt adjustment */
                                when
                                        atrx.adjustment_type = 'L'
                                THEN
                                        11
                                        /* Layer cost adjustment */
                                else
                                        ct.BASE_TXN_ACTION_ID
                                end                  = itt.BASE_TXN_ACTION_ID(+)
                        AND     CT.INVENTORY_ITEM_ID = ESI.INVENTORY_ITEM_ID
                        AND     ESI.ORGANIZATION_ID  = iop.master_organization_id
                        AND     CT.INVENTORY_ORG_ID  = IOP.ORGANIZATION_ID
                        and     ct.cost_status in ('P'
                                                ,'E'
                                                ,'N'
                                                ,'C')
                        and     ct.cost_status                                                                                                                            = cst_status.lookup_code(                                                                                               +)
                        and     cst_status.lookup_type(                                                                                                                +)                                                                                                = 'CST_COST_STATUS'
                        and     ct.accounting_status                                                                                                                      = acct_status.lookup_code(                                                                  +)
                        and     acct_status.lookup_type(                                                                                                               +)                                                                   = 'CST_ACCOUNTING_STATUS'
                        and     ct.CST_INV_TRANSACTION_ID                                                                                                                 = cit.CST_INV_TRANSACTION_ID(                                  +)
                        and     cit.subinventory_code                                                                                                                     = isi.secondary_inventory_name(                                +)
                        and     cit.inventory_org_id                                                                                                                      = isi.organization_id(                                         +)
                        and     ct.val_unit_id                                                                                                                            = cvuv.val_unit_id(                                            +)
                        and     ct.resource_id                                                                                                                            = wrv.resource_id(                                             +)
                        and     cit.WORK_ORDER_OPERATION_ID                                                                                                               = wwov.wo_operation_id(                                        +)
                        and     ESI.ITEM_CATALOG_GROUP_ID                                                                                                                 = iclass.item_class_id(                                        +)
                        and     bu.legal_entity_id                                                                                                                        = xep.legal_entity_id(                                         +)
                        and     iop.business_unit_id                                                                                                                      = bu.bu_id(                                                    +)
                        and     cit.WORK_ORDER_ID                                                                                                                         = wwob.work_order_id(                                          +)
                        and     wwob.WORK_ORDER_SUB_TYPE                                                                                                                  = wo_sub_type.lookup_code(                                     +)
                        and     wo_sub_type.lookup_type(                                                                                                               +)                                 = 'ORA_WIE_WO_SUB_TYPE'
                        and     cst_ele_type.lookup_type(                                                                                                              +)                                 = 'CST_COST_ELEMENT_TYPES'
                        and     ccev.cost_element_type                                                                                                                    = cst_ele_type.lookup_code(  +)
                        and     CCDL.accounting_line_type                                                                                                                 = xla_acct_class.lookup_code(+)
                        and     xla_acct_class.lookup_type(                                                                                                            +) = 'XLA_ACCOUNTING_CLASS'
                                -- and seff.FULFILL_LINE_ID(+)       = ct.DOO_FULLFILL_LINE_ID
                        AND     ref_code.LOOKUP_TYPE(                             +)                              = 'ORA_CST_DOC_FLOW_TYPES'
                        and     ct.TXN_SOURCE_REF_DOC_TYPE                           = ref_code.lookup_code(+)
                        AND     inv_uom.UOM_CODE(                                 +) = ct.uom_code
                        AND     (
                                        :p_ref_doc_no IS null
                                or (
                                                :p_ref_doc_no = CT.TXN_SOURCE_REF_DOC_NUMBER ) )
                        AND     (
                                        ccob.cost_org_id IN (:p_cost_org)
                                OR coalesce(:p_cost_org, NULL) IS NULL )
                        AND     (
                                        iop.organization_id IN (:p_inv_org )
                                OR coalesce(:p_inv_org, NULL) IS NULL )
                        AND     trunc(CT.TRANSACTION_DATE) between nvl(:p_from_trx_date,trunc(ct.transaction_date))
                        and     nvl(:p_to_trx_date,trunc(ct.transaction_date))
                        AND     (
                                        itt.BASE_TXN_TYPE_NAME IN ( :p_trx_type )
                                OR coalesce(:p_trx_type, NULL) IS NULL )
                        AND     (
                                        esi.item_number IN ( :p_item)
                                OR coalesce(:p_item, NULL) IS NULL )
                        AND     (
                                        xcdlv.event_type_code IN ( :p_event)
                                OR coalesce(:p_event, NULL) IS NULL )
                        AND     (
                                        xcdlv.accounting_date is null
                                OR trunc(xcdlv.accounting_date) BETWEEN nvl(:p_from_acc_date, trunc(xcdlv.accounting_date))
                                AND nvl(:p_to_acc_date, trunc(xcdlv.accounting_date )) )
                        AND     (
                                        xcdlv.GL_TRANSFER_DATE is null
                                OR trunc(xcdlv.GL_TRANSFER_DATE) BETWEEN nvl(:p_from_gltrans_date, trunc(xcdlv.GL_TRANSFER_DATE))
                                AND nvl(:p_to_gltrans_date, trunc(xcdlv.GL_TRANSFER_DATE )) )
                        and     (
                                        ct.cost_status in (:p_cost_status)
                                OR coalesce(:p_cost_status,NULL) IS NULL )
                        and     (
                                        ct.accounting_status in (:p_acct_status)
                                OR coalesce(:p_acct_status,NULL) IS NULL )
                                -- and
                                -- (
                                -- GCC.SEGMENT2 in (:p_natural_account)
                                -- or coalesce(:p_natural_account,NULL) is NULL
                                -- )
                        AND     (
                                        --:p_period_name  IS NULL OR
                                        --  xcdlv.period_name is null OR
                                        (
                                                xcdlv.period_name IN (:p_period_name)
                                        OR coalesce(:p_period_name, NULL) IS NULL ) )
                        AND     (
                                        INITCAP(ccev.cost_element_code) IN (:p_cost_element_type)
                                OR COALESCE(:p_cost_element_type, NULL) IS NULL ) )a