-- ============================================================
-- REPORT  : Subledger Receipts (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENTS, CST_ALL_COST_TRANSACTIONS_V, CST_ALL_TXN_TYPES_V, CST_COST_BOOKS_VL, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_COST_ELEMENTS_VL, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_INV_TRANSACTIONS, CST_VAL_UNITS_VL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_LEDGERS, GL_PERIODS, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, PO_DISTRIBUTIONS_ALL, PO_LINES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BU_ID, :P_COST_ORG, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 765.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : subledger, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
      and
      (
        gp.period_name in (:P_PERIOD_NAME)
        or coalesce(:P_PERIOD_NAME, null) is null
      )
  )
, rctactxla as
  /* receipt accounting to XLA to GL */
  (
    select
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
    , b.name        gl_batch_name
    , b.description gl_batch_desc
    , b.status      gl_batch_status
    , b.je_batch_id
    , gp.period_name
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
      and
      (
        gp.period_name in (:P_PERIOD_NAME)
        or coalesce(:P_PERIOD_NAME,null) is null
      )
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
  nvl( r_organization_code, organization_code)                organization_code
, nvl(r_txn_source_ref_doc_type, txn_source_ref_doc_type)     txn_source_ref_doc_type
, nvl(r_txn_source_ref_doc_number, txn_source_ref_doc_number) txn_source_ref_doc_number
, null                                                        r_transaction_date
, nvl(r_txn_source_doc_number, txn_source_doc_number)         r_txn_source_doc_number
, nvl(r_item_number, item_number)                             item_number
, nvl(r_item_description, item_description)                   item_description
  ---,nvl(r_currency_code, currency_code) currency_code
, r_quantity
, quantity
, r_receipt_net
, cost_net
from
  (
    select
      r_subledger_name
    , r_organization_code
    , r_item_number
    , r_item_description
    , sum(r_quantity) r_quantity
    , r_txn_source_ref_doc_type
    , r_txn_source_ref_doc_number
    , r_txn_source_doc_number
    , sum(r_receipt_net) r_receipt_net
    from
      (
        select
          'Receipt_Accounting'  r_subledger_name
        , iop.organization_code r_organization_code
        , esi.item_number       r_item_number
        , regexp_replace
          (nvl(esi.description , (
              select
                po.item_description
              from
                po_line po
              where
                po.cmr_rcv_transaction_id = cre.cmr_rcv_transaction_id
            )
            )
          , '[^0-9A-Za-z]'
          , ' ')                     r_item_description
        , cre.transaction_qty        r_quantity
        , cre.event_source           r_txn_source_ref_doc_type
        , cre.source_doc_number      r_txn_source_ref_doc_number
        , cre.sla_transaction_number r_txn_source_doc_number
        , crd.ledger_amount          r_receipt_net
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
        , der_prod_line            dpl
        where
          1                           = 1
          and crd.ledger_amount      <> 0
          and cre.accounting_event_id = crd.accounting_event_id
          and cre.entity_code         = rax.source_distribution_type
          and crd.cmr_sub_ledger_id   = rax.source_distribution_id_num_1
          and cre.ledger_id           = rax.ledger_id
          --- and cre.cmr_rcv_transaction_id = po.cmr_rcv_transaction_id(+)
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
          and trim(esi.attribute1)          = trim(dpl.revcogs(+))
          and
          (
            cre.bill_to_business_unit_id in (:P_BU_ID)
            or coalesce(:P_BU_ID, null) is null
          )
          and gcc.segment2 = 131040
          ---  and cre.source_doc_number in ('73894','1417001')
          and
          (
            rax.period_name in (:P_PERIOD_NAME)
            or coalesce(:P_PERIOD_NAME,null) is null
          )
      )
      receipt_d
    group by
      r_subledger_name
    , r_organization_code
    , r_item_number
    , r_item_description
    , r_txn_source_ref_doc_type
    , r_txn_source_ref_doc_number
    , r_txn_source_doc_number
  )
  receipt
  FULL OUTER JOIN
    (
      select
        'Cost_Accounting' subledger_name
      , iop.organization_code
      , esi.item_number
      , regexp_replace
        (esi.description
        , '[^0-9A-Za-z]'
        , ' ') item_description
      , sum
          (
            Case
              When cost_element_code = 'Material'
                and (
                  xcdlv.je_category_name    = 'PO Delivery'
                  or xcdlv.je_category_name = 'In-Transit Transfer'
                )
                then ct.quantity
                else 0
            End
          )
        quantity
      , ct.txn_source_ref_doc_type
      , ct.txn_source_ref_doc_number
      , ct.txn_source_doc_number
      ,
         ---    xcdlv.currency_code,
         sum(ccdl.ledger_amount) cost_net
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
      , inv_secondary_inventories   isi
      , cst_cost_elements_vl        ccev
      , cst_val_units_vl            cvuv
      , wis_resources_vl            wrv
      , wie_wo_operations_vl        wwov
      , egp_item_classes_vl         iclass
      , xle_entity_profiles         xep
      , fun_all_business_units_v    bu
      , wie_work_orders_b           wwob
      , fnd_lookup_values_vl        wo_sub_type
      , fnd_lookup_values_vl        cst_ele_type
      , fnd_lookup_values_vl        xla_acct_class
      where
        1                                 =1
        and ccdl.ledger_amount           <> 0
        and ct.cost_org_id                = ccob.cost_org_id
        and ct.cost_book_id               = ccob.cost_book_id
        and ccob.primary_book_flag        = 'Y'
        and ccob.cost_book_id             = ccbv.cost_book_id
        and ccob.cost_org_id              = ccov.cost_org_id
        and ct.transaction_id             = ctd.transaction_id(+)
        and ctd.distribution_id           = ccdl.distribution_id(+)
        and ccdl.ae_header_id             = xcdlv.ae_header_id(+)
        and ccdl.ae_line_num              = xcdlv.ae_line_num(+)
        and ccdl.cost_element_id          = ccev.cost_element_id(+)
        and xcdlv.code_combination_id     = gcc.code_combination_id(+)
        and ct.base_txn_type_id           = itt.base_txn_type_id (+)
        and ct.base_txn_source_type_id    = itt.base_txn_source_type_id(+)
        and ct.base_txn_action_id         = itt.base_txn_action_id(+)
        and ct.inventory_item_id          = esi.inventory_item_id
        and ct.inventory_org_id           = esi.organization_id
        and ct.inventory_org_id           = iop.organization_id
        and ct.cost_status               != 'X'
        and ct.cost_status                = cst_status.lookup_code(+)
        and cst_status.lookup_type(+)     = 'CST_COST_STATUS'
        and ct.accounting_status          = acct_status.lookup_code(+)
        and acct_status.lookup_type(+)    = 'CST_ACCOUNTING_STATUS'
        and ct.cst_inv_transaction_id     = cit.cst_inv_transaction_id(+)
        and cit.subinventory_code         = isi.secondary_inventory_name(+)
        and cit.inventory_org_id          = isi.organization_id(+)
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
        ---  and ct.txn_source_ref_doc_number in ('73894','1417001')
        and
        (
          ccob.cost_org_id in (:P_COST_ORG)
          or coalesce(:P_COST_ORG, null) is null
        )
        and gcc.segment2 = '131040'
        and
        (
          xcdlv.period_name in (:P_PERIOD_NAME)
          or coalesce(:P_PERIOD_NAME, null) is null
        )
      group by
        iop.organization_code
      , esi.item_number
      , esi.description
      ,
         ---    ct.quantity,
         ct.txn_source_ref_doc_type
      , ct.txn_source_ref_doc_number
      ,
         ---   xcdlv.currency_code,
         ct.txn_source_doc_number
    )
    cost
    on
      receipt.r_organization_code = cost.organization_code
      and receipt.r_item_number   = cost.item_number
      and
      ---receipt.r_txn_source_ref_doc_type = cost.txn_source_ref_doc_type and
      receipt.r_txn_source_ref_doc_number = cost.txn_source_ref_doc_number
      and receipt.r_txn_source_doc_number = cost.txn_source_doc_number
order by
  nvl(r_txn_source_ref_doc_number, txn_source_ref_doc_number)