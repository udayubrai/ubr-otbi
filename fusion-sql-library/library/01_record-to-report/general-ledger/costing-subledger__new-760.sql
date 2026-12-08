-- ============================================================
-- REPORT  : Costing Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENTS, CST_ALL_COST_TRANSACTIONS_V, CST_ALL_TXN_TYPES_V, CST_COST_BOOKS_VL, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_COST_ELEMENTS_VL, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_INV_TRANSACTIONS, CST_VAL_UNITS_VL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, GL_BATCH_NAME, GL_CODE_COMBINATIONS, GL_DATE, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_LEDGERS, GL_PERIODS, GL_TRANSFER_DATE, GL_TRANSFER_STATUS_CODE, INV_ORG_PARAMETERS, JE_BATCH_ID, JE_CATEGORY_NAME, PO_DISTRIBUTIONS_ALL, PO_LINES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL, XLE_ENTITY_PROFILES
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 760.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : costing, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- CR624370 KF Pang 29 Oct 2021
with xcdlv as
  (
    select
      hdr.ae_header_id
    , l.ae_line_num
    , hdr.gl_transfer_date
    , hdr.gl_transfer_status_code
    , hdr.ae_header_id as xla_ae_hdr_id
    , b.name              gl_batch_name
    , b.description       gl_batch_desc
    , b.status            gl_batch_status
    , b.je_batch_id
    , hdr.event_type_code
    , hdr.accounting_date
    , hdr.je_category_name
    , l.accounting_class_code
    , l.currency_code
    , l.code_combination_id
    , nvl(l.accounted_dr,0)                         accounted_dr
    , nvl(l.accounted_cr,0)                         accounted_cr
    , nvl(l.accounted_dr,0) - nvl(l.accounted_cr,0) net
    , gp.period_name
    , gl.name Ledger_name
    from
      xla_ae_lines         l
    , xla_ae_headers       hdr
    , gl_import_references ir
    , gl_je_batches        b
    , gl_je_headers        jh
    , gl_ledgers           gl
    , gl_periods           gp
    where
      1                                =1
      and hdr.application_id           = 707
      and l.ae_header_id               = hdr.ae_header_id
      and l.gl_sl_link_id              = ir.gl_sl_link_id (+)
      and l.gl_sl_link_table           = ir.gl_sl_link_table (+)
      and ir.je_batch_id               = b.je_batch_id (+)
      and nvl(b.parent_je_batch_id, 0) = 0
      and jh.je_header_id              = ir.je_header_id
      and jh.ledger_id                 = hdr.ledger_id
      and hdr.ledger_id                = gl.ledger_id
      and gl.ledger_category_code      = 'PRIMARY'
      and gl.period_set_name           = gp.period_set_name
      and gl.period_set_name           = 'COHU GLOBAL CAL'
      and hdr.accounting_date between gp.start_date and gp.end_date
      and hdr.accounting_date <=:P_AS_OF_DATE
      -- and
      -- (
      -- gp.period_name in (:P_PERIOD_NAME)
      -- or coalesce(:P_PERIOD_NAME, null) is null
      -- )
  )
, rctactxla as
  /* receipt accounting to XLA to GL */
  (
    select
      -- DL.ACCOUNTING_EVENT_ID
      -- , DL.CMR_SUB_LEDGER_ID
      l.code_combination_id
    , l.currency_code
    , l.accounting_class_code
    , nvl(l.accounted_dr,0)                         accounted_dr
    , nvl(l.accounted_cr,0)                         accounted_cr
    , nvl(l.accounted_dr,0) - nvl(l.accounted_cr,0) net
    , hdr.ledger_id
    , hdr.event_type_code
    , hdr.accounting_date
    , hdr.gl_transfer_date
    , hdr.gl_transfer_status_code
    , hdr.je_category_name
    , h.source_distribution_type
    , h.source_distribution_id_num_1
    , h.calculate_g_l_amts_flag
    , hdr.ae_header_id
      -- , H.AE_HEADER_ID   AS XLA_DIST_LINKS_AE_HDR_ID
    , b.name        gl_batch_name
    , b.description gl_batch_desc
    , b.status      gl_batch_status
    , b.je_batch_id
    , gp.period_name
    , gl.name Ledger_name
    from
      xla_distribution_links h
    , xla_ae_lines           l
    , xla_ae_headers         hdr
    , gl_import_references   ir
    , gl_je_batches          b
    , gl_ledgers             gl
    , gl_periods             gp
    where
      1                           =1
      and hdr.ledger_id           = gl.ledger_id
      and gl.ledger_category_code = 'PRIMARY'
      and gl.period_set_name      = gp.period_set_name
      and gl.period_set_name      = 'COHU GLOBAL CAL'
      and hdr.accounting_date between start_date and end_date
      and hdr.accounting_date <=:P_AS_OF_DATE
      -- and
      -- (
      -- gp.period_name in (:P_PERIOD_NAME)
      -- or coalesce(:P_PERIOD_NAME,null) is null
      -- )
      and h.calculate_g_l_amts_flag    = 'N'
      and l.ae_header_id               = h.ae_header_id
      and l.ae_line_num                = h.ae_line_num
      and hdr.ae_header_id             = h.ae_header_id
      and hdr.application_id           = 10096 -- receipt accounting
      and l.gl_sl_link_id              = ir.gl_sl_link_id (+)
      and l.gl_sl_link_table           = ir.gl_sl_link_table (+)
      and ir.je_batch_id               = b.je_batch_id (+)
      and nvl(b.parent_je_batch_id, 0) = 0
  )
, der_prod_line
  /* In Receipt accounting due to limitation of Oracle,   product line segment can't be derived automatically.  Default temporary code of 1000 is used.
  Using this REVCOGS and product line mapping below,  derived product line is shown as separate column in the report (s) for further analsys by
  Business Users
  */
  as
  (
    select
      xmpsv.input_value_constant1 revcogs
    , xmpsv.value_constant        new_product_line
    from
      xla_mapping_set_values xmpsv
    , xla_mapping_sets_vl    xmsv
    where
      1=1
      and xmsv.mapping_set_code in ('COHU_COGS_PL')
      and xmsv.mapping_set_code = xmpsv.mapping_set_code
      and sysdate between xmpsv.effective_start_date and xmpsv.effective_end_date
  )
, po_line as
  (
    select
      crt.cmr_rcv_transaction_id
    , pla.item_description
    from
      cmr_all_transactions_v crt
    , po_distributions_all   pd
    , po_lines_all           pla
    where
      1                               =1
      and crt.inventory_item_id is null
      ---and pla.inventory_item_id is null
      and crt.po_distribution_id = pd.po_distribution_id
      and pd.po_header_id        = pla.po_header_id
      and pd.po_line_id          = pla.po_line_id
  )
/* Main query starts here */
select
  Ledger_name
, entity
, account
, cost_center
, intercompany
, Ledger_Currency
, sum(net) Ledger_amount
-- , txn_source_ref_doc_number
from
  (
    select
      'Receipt_Accounting' subledger_name
    , iop.organization_code
    , esi.item_number item_number
      /*     , regexp_replace
      (nvl(esi.description, (
      select
      po.item_description
      from
      po_line po
      where
      po.cmr_rcv_transaction_id = cre.cmr_rcv_transaction_id
      )
      )
      , '[^0-9A-Za-z]'
      , ' ')                     item_description */
    , cre.transaction_type_code  transaction_type_name
    , cre.transaction_date       transaction_date
    , cre.gl_date                cost_date
    , cre.transaction_qty        quantity
    , null                       txn_source_doc_type
    , cre.sla_transaction_number txn_source_doc_number
    , cre.event_source           txn_source_ref_doc_type
    , cre.source_doc_number      txn_source_ref_doc_number
    , cre.primary_qty            transaction_qty
    , acct_status.meaning        accounting_status
    , rax.event_type_code
    , rax.accounting_date accounting_date
    , rax.gl_transfer_status_code
    , rax.gl_transfer_date gl_transfer_date
    , rax.je_category_name
    , rax.source_distribution_id_num_1 ae_line_num
    , rax.accounting_class_code
    , rax.gl_batch_name
    , rax.je_batch_id
    , gcc.segment1 entity
    , gcc.segment2 account
    , gcc.segment3 cost_center
    , gcc.segment4 product_line
    , gcc.segment5 intercompany
    , gcc.segment6 tax
    , gcc.segment7 future1
    , gcc.segment1   ||
      '-'            ||
        gcc.segment2 ||
      '-'            ||
        gcc.segment3 ||
      '-'            ||
        gcc.segment4 ||
      '-'            ||
        gcc.segment5 ||
      '-'            ||
        gcc.segment6 ||
      '-'            ||
        gcc.segment7           gl_account
    , crd.ledger_currency_code Ledger_Currency
    , case
        when crd.ledger_amount >= 0
          then crd.ledger_amount
          else null
      end amount_dr
    , case
        when crd.ledger_amount <0
          then -1.0* crd.ledger_amount
          else null
      end amount_cr
    , rax.accounted_dr
    , rax.accounted_cr
    , round(rax.net,2) net
    , rax.ae_header_id
    , null                 cost_book_id
    , null                 cost_book_code
    , null                 cost_org_id
    , null                 cost_org_name
    , null                 cost_status
    , null                 subinventory_code
    , cre.primary_uom_code uom
    , cre.gl_date
    , xla_acct_class.meaning accounting_line_type
    , iclass.item_class_name
    , esi.attribute1 revcogs
    , xep.name       legal_entity
    , bu.bu_name     business_unit
      -- , null            subinventory_type
    , rax.period_name period_name
      -- , null            subinv_type_name
    , null cost_element_type
    , null cost_element_code
    , null val_unit_code
    , null resource_description
    , null res_uom_code
    , null operation_seq_number
    , null operation_name
    , null work_order_number
    , null wo_sub_type
    , rax.Ledger_name
      -- , rax.Ledger_Currency
    from
      cmr_rcv_events           cre
    , cmr_rcv_distributions    crd
    , rctactxla                rax
    , gl_code_combinations     gcc
    , egp_system_items_v       esi
    , inv_org_parameters       iop
    , fnd_lookup_values_vl     acct_status
    , egp_item_classes_vl      iclass
    , xle_entity_profiles      xep
    , fun_all_business_units_v bu
    , fnd_lookup_values_vl     xla_acct_class
      -- , der_prod_line            dpl
    where
      1                                 = 1
      and cre.accounting_event_id       = crd.accounting_event_id
      and cre.entity_code               = rax.source_distribution_type
      and crd.cmr_sub_ledger_id         = rax.source_distribution_id_num_1
      and cre.ledger_id                 = rax.ledger_id
      and rax.code_combination_id       = gcc.code_combination_id
      and cre.inventory_item_id         = esi.inventory_item_id(+)
      and cre.inventory_org_id          = esi.organization_id(+)
      and cre.inventory_org_id          = iop.organization_id
      and cre.accounted_flag            = acct_status.lookup_code(+)
      and acct_status.lookup_type(+)    = 'CMR_ACCOUNTED_FLAG'
      and esi.item_catalog_group_id     = iclass.item_class_id(+)
      and cre.legal_entity_id           = xep.legal_entity_id(+)
      and cre.bill_to_business_unit_id  = bu.bu_id(+)
      and crd.accounting_line_type      = xla_acct_class.lookup_code(+)
      and xla_acct_class.lookup_type(+) = 'XLA_ACCOUNTING_CLASS'
      -- and trim(esi.attribute1)          = trim(dpl.revcogs(+))
      -- and
      -- (
      -- cre.bill_to_business_unit_id in (:P_BU_ID)
      -- or coalesce(:P_BU_ID, null) is null
      -- )
      and
      (
        rax.Ledger_name in (:P_Ledger)
        or coalesce(:P_Ledger, null) is null
      )
      and gcc.segment2 = '131040'
      and gcc.segment1 = '200'
      -- and cre.source_doc_number = 'PUS11931'
      and rax.accounting_date <=:P_AS_OF_DATE
    union
    select
      'Cost_Accounting' subledger_name
    , iop.organization_code
    , esi.item_number
      /*     , regexp_replace
      (esi.description
      , '[^0-9A-Za-z]'
      , ' ')                 item_description */
    , itt.base_txn_type_name transaction_type_name
    , ct.transaction_date    transaction_date
    , ct.cost_date           cost_date
    , ct.quantity
    , ct.txn_source_doc_type
    , ct.txn_source_doc_number
    , ct.txn_source_ref_doc_type
    , ct.txn_source_ref_doc_number
    , ct.transaction_qty
    , acct_status.meaning accounting_status
    , xcdlv.event_type_code
    , xcdlv.accounting_date accounting_date
    , xcdlv.gl_transfer_status_code
    , xcdlv.gl_transfer_date gl_transfer_date
    , xcdlv.je_category_name
    , xcdlv.ae_line_num
    , xcdlv.accounting_class_code
    , xcdlv.gl_batch_name
    , xcdlv.je_batch_id
    , gcc.segment1 entity
    , gcc.segment2 account
    , gcc.segment3 cost_center
    , gcc.segment4 product_line
    , gcc.segment5 intercompany
    , gcc.segment6 tax
    , gcc.segment7 future1
    , gcc.segment1   ||
      '.'            ||
        gcc.segment2 ||
      '.'            ||
        gcc.segment3 ||
      '.'            ||
        gcc.segment4 ||
      '.'            ||
        gcc.segment5 ||
      '.'            ||
        gcc.segment6 ||
      '.'            ||
        gcc.segment7      gl_account
    , xcdlv.currency_code Ledger_Currency
    , case
        when ccdl.ledger_amount >= 0
          then ccdl.ledger_amount
          else null
      end amount_dr
    , case
        when ccdl.ledger_amount <0
          then -1.0* ccdl.ledger_amount
          else null
      end                                                            amount_cr
    , nvl(xcdlv.accounted_dr,0)                                      accounted_dr
    , nvl(xcdlv.accounted_cr,0)                                      accounted_cr
    , round(nvl(xcdlv.accounted_dr,0) - nvl(xcdlv.accounted_cr,0),2) net
    , xcdlv.ae_header_id
    , ccbv.cost_book_id
    , ccbv.cost_book_code
    , ccov.cost_org_id
    , ccov.cost_org_name
    , cst_status.meaning cost_status
    , cit.subinventory_code
    , ct.uom_code            trx_uom_code
    , ctd.gl_date            gl_date
    , xla_acct_class.meaning accounting_line_type
    , iclass.item_class_name
    , esi.attribute1 revcogs
    , xep.name       legal_entity
    , bu.bu_name     business_unit
      -- , case isi.asset_inventory
      -- when 2
      -- then 'EXPENSE'
      -- when 1
      -- then 'ASSET'
      -- else null
      -- end subinventory_type
    , xcdlv.period_name
      -- , isi.subinventory_type subinv_type_name
    , cst_ele_type.meaning cost_element_type
    , ccev.cost_element_code
    , cvuv.val_unit_code
    , wrv.resource_description
    , wrv.uom_code res_uom_code
    , wwov.operation_seq_number
    , wwov.operation_name
    , wwob.work_order_number
    , wo_sub_type.meaning wo_sub_type
    , xcdlv.Ledger_name
      -- , xcdlv.Ledger_Currency
    from
      cst_cost_books_vl           ccbv
    , cst_cost_org_books          ccob
    , cst_cost_orgs_v             ccov
    , cst_all_cost_transactions_v ct
    , cst_cost_distributions      ctd
    , cst_cost_distribution_lines ccdl
    , xcdlv                       xcdlv
    , gl_code_combinations        gcc
    , cst_all_txn_types_v         itt
    , egp_system_items_v          esi
    , inv_org_parameters          iop
    , fnd_lookup_values_vl        cst_status
    , fnd_lookup_values_vl        acct_status
    , cst_inv_transactions        cit
      -- , inv_secondary_inventories   isi
    , cst_cost_elements_vl     ccev
    , cst_val_units_vl         cvuv
    , wis_resources_vl         wrv
    , wie_wo_operations_vl     wwov
    , egp_item_classes_vl      iclass
    , xle_entity_profiles      xep
    , fun_all_business_units_v bu
    , wie_work_orders_b        wwob
    , fnd_lookup_values_vl     wo_sub_type
    , fnd_lookup_values_vl     cst_ele_type
    , fnd_lookup_values_vl     xla_acct_class
    where
      1                              =1
      and ct.cost_org_id             = ccob.cost_org_id
      and ct.cost_book_id            = ccob.cost_book_id
      and ccob.primary_book_flag     = 'Y'
      and ccob.cost_book_id          = ccbv.cost_book_id
      and ccob.cost_org_id           = ccov.cost_org_id
      and ct.transaction_id          = ctd.transaction_id(+)
      and ctd.distribution_id        = ccdl.distribution_id(+)
      and ccdl.ae_header_id          = xcdlv.ae_header_id(+)
      and ccdl.ae_line_num           = xcdlv.ae_line_num(+)
      and ccdl.cost_element_id       = ccev.cost_element_id(+)
      and xcdlv.code_combination_id  = gcc.code_combination_id(+)
      and ct.base_txn_type_id        = itt.base_txn_type_id (+)
      and ct.base_txn_source_type_id = itt.base_txn_source_type_id(+)
      and ct.base_txn_action_id      = itt.base_txn_action_id(+)
      and ct.inventory_item_id       = esi.inventory_item_id
      and ct.inventory_org_id        = esi.organization_id
      and ct.inventory_org_id        = iop.organization_id
      and ct.cost_status            != 'X'
      and ct.cost_status             = cst_status.lookup_code(+)
      and cst_status.lookup_type(+)  = 'CST_COST_STATUS'
      and ct.accounting_status       = acct_status.lookup_code(+)
      and acct_status.lookup_type(+) = 'CST_ACCOUNTING_STATUS'
      and ct.cst_inv_transaction_id  = cit.cst_inv_transaction_id(+)
      -- and cit.subinventory_code         = isi.secondary_inventory_name(+)
      -- and cit.inventory_org_id          = isi.organization_id(+)
      and ct.val_unit_id                = cvuv.val_unit_id(+)
      and ct.resource_id                = wrv.resource_id(+)
      and cit.work_order_operation_id   = wwov.wo_operation_id(+)
      and esi.item_catalog_group_id     = iclass.item_class_id(+)
      and ctd.legal_entity_id           = xep.legal_entity_id(+)
      and iop.business_unit_id          = bu.bu_id(+)
      and cit.work_order_id             = wwob.work_order_id(+)
      and wwob.work_order_sub_type      = wo_sub_type.lookup_code(+)
      and wo_sub_type.lookup_type(+)    = 'ORA_WIE_WO_SUB_TYPE'
      and cst_ele_type.lookup_type(+)   = 'CST_COST_ELEMENT_TYPES'
      and ccev.cost_element_type        = cst_ele_type.lookup_code(+)
      and ccdl.accounting_line_type     = xla_acct_class.lookup_code(+)
      and xla_acct_class.lookup_type(+) = 'XLA_ACCOUNTING_CLASS'
      -- and ct.txn_source_ref_doc_number  = 'PUS11931'
      -- and
      -- (
      -- iop.business_unit_id in (:P_BU_ID)
      -- or coalesce(:P_BU_ID, null) is null
      -- )
      and
      (
        xcdlv.Ledger_name in (:P_Ledger)
        or coalesce(:P_Ledger, null) is null
      )
      and gcc.segment2           = '131040'
      and gcc.segment1           = '200'
      and xcdlv.accounting_date <=:P_AS_OF_DATE
      -- and
      -- (
      -- xcdlv.period_name in (:P_PERIOD_NAME)
      -- or coalesce(:P_PERIOD_NAME, null) is null
      -- )
  )
  groupall
where
  1=1
having
  sum(net)<>0
Group by
 Ledger_name
, entity
, account
, cost_center
, intercompany
, Ledger_Currency
-- , txn_source_ref_doc_number