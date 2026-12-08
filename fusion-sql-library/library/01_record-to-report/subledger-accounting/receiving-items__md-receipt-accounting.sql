-- ============================================================
-- REPORT  : Receiving Items (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENTS, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_LEDGERS, GL_PERIODS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ACCT_STATUS, :P_BU_ID, :P_EVENT, :P_FROM_TRX_DATE, :P_INV_ORG, :P_ITEM, :P_PERIOD_NAME, :P_TO_TRX_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : MD_receipt_accounting.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receiving, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
Report Name: Receipt Accounting Distributions Report
Changes:
__________________________________________________________________
Ver. Date          DESCRIPTION          by        Ticket#       Requester
__________________________________________________________________
Creation of report
1.0 27-Feb-2023   Amol Badgujar
__________________________________________________________________
*/
WITH rctactxla AS
     /* receipt accounting to XLA to GL */
     (
            SELECT
                   -- DL.ACCOUNTING_EVENT_ID
                   -- , DL.CMR_SUB_LEDGER_ID
                   L.CODE_COMBINATION_ID
                 , l.currency_code
                 , l.accounting_class_code
                 , NVL(l.ACCOUNTED_DR,0)                         ACCOUNTED_DR
                 , NVL(l.ACCOUNTED_CR,0)                         ACCOUNTED_CR
                 , NVL(l.ACCOUNTED_DR,0) - NVL(l.ACCOUNTED_CR,0) NET
                 , HDR.LEDGER_ID
                 , HDR.event_type_code
                 , HDR.accounting_date
                 , HDR.GL_TRANSFER_DATE
                 , HDR.GL_TRANSFER_STATUS_CODE
                 , HDR.je_category_name
                 , H.SOURCE_DISTRIBUTION_TYPE
                 , H.SOURCE_DISTRIBUTION_ID_NUM_1
                 , H.CALCULATE_G_L_AMTS_FLAG
                 , HDR.AE_HEADER_ID
                   -- , H.AE_HEADER_ID   AS XLA_DIST_LINKS_AE_HDR_ID
                 , B.NAME        GL_BATCH_NAME
                 , B.DESCRIPTION GL_BATCH_DESC
                 , B.STATUS      GL_BATCH_STATUS
                 , b.je_batch_id
                 , gp.period_name
            FROM
                   XLA_DISTRIBUTION_LINKS H
                 , XLA_AE_LINES           L
                 , XLA_AE_HEADERS         HDR
                 , GL_IMPORT_REFERENCES   IR
                 , GL_JE_BATCHES          B
                 , gl_ledgers             gl
                 , gl_periods             gp
            WHERE
                   1                           =1
                   AND HDR.LEDGER_ID           = gl.LEDGER_ID
                   AND gl.ledger_category_code = 'PRIMARY'
                   AND gl.period_set_name      = gp.period_set_name
                   AND hdr.accounting_date BETWEEN start_date AND end_date
                   AND
                   (
                          gp.period_name IN (:p_period_name)
                          OR COALESCE(:p_period_name,NULL) IS NULL
                   )
                   AND H.CALCULATE_G_L_AMTS_FLAG = 'N'
                   AND L.AE_HEADER_ID            = H.AE_HEADER_ID
                   AND L.AE_LINE_NUM             = H.AE_LINE_NUM
                   AND HDR.AE_HEADER_ID          = H.AE_HEADER_ID
                   --AND HDR.APPLICATION_ID             = 10096  -- receipt accounting
                   AND L.GL_SL_LINK_ID              = IR.GL_SL_LINK_ID (+)
                   AND L.GL_SL_LINK_TABLE           = IR.GL_SL_LINK_TABLE (+)
                   AND IR.JE_BATCH_ID               = B.JE_BATCH_ID (+)
                   AND NVL(B.PARENT_JE_BATCH_ID, 0) = 0
     )
   , der_prod_line AS
     (
            SELECT
                   xmpsv.INPUT_VALUE_CONSTANT1 revcogs
                 , xmpsv.value_constant        new_product_line
            FROM
                   XLA_MAPPING_SET_VALUES xmpsv
                 , xla_mapping_sets_vl    xmsv
            WHERE
                   1                         =1
                   AND xmsv.mapping_set_code = xmpsv.mapping_set_code
                   AND SYSDATE BETWEEN xmpsv.effective_start_date AND xmpsv.effective_end_date
     )
--
-- Main query
--
SELECT
       'Receipt_Accounting' Subledger_Name
     , iop.organization_code
     , '' invenentory_trx_id
     ,
        -- ecs.category_set_name,
        -- ecv.category_name,
        esi.item_number
     ,
        --            esi.description              item_description,
        REPLACE(REPLACE(esi.description, CHR(13), ' '), CHR(10), ' ') AS item_description
     , cre.TRANSACTION_TYPE_CODE                                         transaction_type_name
     , cre.transaction_date                                              transaction_date
     , cre.gl_date                                                       cost_date
     , cre.transaction_qty                                               quantity
     , NULL                                                              txn_source_doc_type
     , cre.sla_transaction_number                                        txn_source_doc_number
     , DECODE (cre.event_source
                    ,'PO','PURCHASE ORDER'
                    ,'TO','TRANSFER ORDER') txn_source_ref_doc_type
     , cre.source_doc_number                txn_source_ref_doc_number
     , cre.primary_qty                      transaction_qty
     , NULL                                 cogs_posted_flag
     , acct_status.meaning                  accounting_status
     , rax.event_type_code
     , rax.accounting_date accounting_date
     , rax.gl_transfer_status_code
     , rax.gl_transfer_date gl_transfer_date
     , rax.je_category_name
     , rax.SOURCE_DISTRIBUTION_ID_NUM_1 ae_line_num
     , rax.accounting_class_code
     , rax.GL_BATCH_NAME
     , rax.je_batch_id
     , GCC.SEGMENT1 COMPANY
     , GCC.SEGMENT2 COST_CENTER
     , GCC.SEGMENT3 ACCOUNT
     , GCC.SEGMENT4 LOCATION
     , GCC.SEGMENT5 PRODUCT
     , GCC.SEGMENT6 PROJECT
     , GCC.SEGMENT7 FUTURE1
     , GCC.SEGMENT1        ||
       '-'                 ||
              GCC.SEGMENT2 ||
       '-'                 ||
              GCC.SEGMENT3 ||
       '-'                 ||
              GCC.SEGMENT4 ||
       '-'                 ||
              GCC.SEGMENT5 ||
       '-'                 ||
              GCC.SEGMENT6 ||
       '-'                 ||
              GCC.SEGMENT7      gl_account
     , crd.ledger_currency_code currency_code
     , CASE
              WHEN crd.ledger_amount >= 0
                     THEN crd.ledger_amount
                     ELSE NULL
       END Amount_DR
     , CASE
              WHEN crd.ledger_amount <0
                     THEN -1.0* crd.ledger_amount
                     ELSE NULL
       END Amount_CR
     , rax.accounted_dr
     , rax.accounted_cr
     , rax.net net
     , rax.ae_header_id
     , rax.period_name
     , NULL                 cost_book_id
     , NULL                 cost_organization_id
     , iuom.UNIT_OF_MEASURE UOM
     , cre.gl_date
     , xla_acct_class.meaning accounting_line_type
     , iclass.ITEM_CLASS_NAME
     , esi.attribute1       RevCogs
     , xep.name             Legal_Entity
     , bu.bu_name           Business_Unit
     , NULL                 null_value
     , dpl.new_product_line npl
FROM
       cmr_rcv_events           cre
     , cmr_rcv_distributions    crd
     , rctactxla                rax
     , gl_code_combinations     gcc
     , egp_system_items_v       esi
     , inv_org_parameters       iop
     , fnd_lookup_values_vl     acct_status
     , egp_item_classes_vl      iclass
     , XLE_ENTITY_PROFILES      xep
     , FUN_ALL_BUSINESS_UNITS_V bu
     , fnd_lookup_values_vl     xla_acct_class
     , der_prod_line            dpl
     , INV_UNITS_OF_MEASURE_VL  iuom
WHERE
       1                           = 1
       AND cre.accounting_event_id = crd.accounting_event_id
       AND cre.ENTITY_CODE         = rax.SOURCE_DISTRIBUTION_TYPE
       AND crd.CMR_SUB_LEDGER_ID   = rax.SOURCE_DISTRIBUTION_ID_NUM_1
       AND cre.ledger_id           = rax.ledger_id
       AND rax.code_combination_id = gcc.code_combination_id
       AND cre.inventory_item_id   = esi.inventory_item_id(+)
       AND ESI.ORGANIZATION_ID     =
       (
              SELECT
                     MIN(esi2.ORGANIZATION_ID)
              FROM
                     egp_system_items_v esi2
              WHERE
                     esi.inventory_item_id = esi2.inventory_item_id
       )
       AND iuom.UOM_CODE                 = cre.SOURCE_DOC_UOM_CODE
       AND cre.accounted_flag            = acct_status.lookup_code(+)
       AND acct_status.lookup_type(+)    = 'CMR_ACCOUNTED_FLAG'
       AND ESI.ITEM_CATALOG_GROUP_ID     = iclass.item_class_id(+)
       AND cre.legal_entity_id           = xep.legal_entity_id(+)
       AND cre.BILL_TO_BUSINESS_UNIT_ID  = bu.bu_id(+)
       AND crd.accounting_line_type      = xla_acct_class.lookup_code(+)
       AND xla_acct_class.lookup_type(+) = 'XLA_ACCOUNTING_CLASS'
       AND trim(esi.attribute1)          = trim(dpl.revcogs(+))
       AND
       (
              cre.BILL_TO_BUSINESS_UNIT_ID IN (:p_bu_id)
              OR COALESCE(:p_bu_id, NULL) IS NULL
       )
       -- AND
       -- (
       -- GCC.SEGMENT2 IN (:p_natural_account)
       -- OR COALESCE(:p_natural_account,NULL) IS NULL
       -- )
       AND
       (
              rax.period_name IN (:p_period_name)
              OR COALESCE(:p_period_name,NULL) IS NULL
       )
       AND TRUNC(cre.TRANSACTION_DATE) BETWEEN NVL(:p_from_trx_date,TRUNC(cre.transaction_date)) AND NVL(:p_to_trx_date,TRUNC(cre.transaction_date))
       AND
       (
              rax.event_type_code IN ( :p_event)
              OR COALESCE(:p_event, NULL) IS NULL
       )
       AND
       (
              iop.organization_id IN (:p_inv_org )
              OR COALESCE(:p_inv_org, NULL) IS NULL
       )
       AND
       (
              cre.accounted_flag IN (:p_acct_status)
              OR COALESCE(:p_acct_status,NULL) IS NULL
       )
       AND
       (
              :P_Item IS NULL
              OR
              (
                     UPPER(esi.item_number) LIKE UPPER('%' ||
                            :P_Item                        ||
                     '%')
              )
       )