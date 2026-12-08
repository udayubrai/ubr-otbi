-- ============================================================
-- REPORT  : Receipts Journals (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICES_ALL, CMR_AP_INVOICE_DTLS, CMR_PURCHASE_ORDER_DTLS, CMR_RCV_EVENTS, CMR_TRANSACTIONS, CST_ALL_COST_TRANSACTIONS_V, CST_COST_DISTRIBUTIONS, FND_APPLICATION_VL, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITES, IBY_PAYMENTS_ALL, JE_LINE_NUM, PO_HEADERS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V, RCV_TRANSACTIONS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENT_CLASSES_TL, XLA_EVENT_TYPES_TL, XLA_EVENTS, XLA_GL_LEDGERS_V, XLA_LOOKUPS, XLA_TRANSACTION_ENTITIES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_APP_NAME, :P_LEDGER_NAME, :P_PERIOD_NAME, :P_SEGMENT1, :P_SEGMENT2, :P_SEGMENT3, :P_SEGMENT4, :P_SEGMENT5, :P_SEGMENT6, :P_SEGMENT7, :P_SEGMENT8, :P_SEGMENT9
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 837.sql (last saved 2025-07-28)
-- FAMILY  : F036 (master)
-- TAGS    : receipts, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  A.je_header_id
  , A.je_line_num
  , A.code_combination_id
  , A.CONCATENATED_SEG
  , A.ACCT_DESC
  , A.accounting_class_code
  , A.accounting_class
  , A.completion_acct_seq_name
  , A.completion_acct_seq_value
  , A.completion_acct_seq_ver_id
  , A.completion_acct_seq_ver_name
  , A.balance_type_code
  , A.balance_type
  , A.budget_version_id
  , A.completed_date
  , A.accounted_dr
  , A.accounted_cr
  , A.created_by
  , A. created_by_user
  , A.creation_date
  , A.currency_code
  , A. line_description
  , A.doc_sequence_id
  , A.doc_sequence_name
  , A.doc_sequence_value
  , A.encumbrance_type_id
  , A.encumbrance_type
  , A.entered_dr
  , A.entered_cr
  , A.event_class_code
  , A.event_class
  , A. event_creation_date
  , A.event_date
  , A.event_type
  , A.event_number
  , A.currency_conversion_date
  , A.currency_conversion_rate
  , A.currency_conversion_type
  , A.user_conversion_type
  , A. funds_status
  , A. funds_status_code
  , A.accounting_date
  , A.gl_sl_link_id
  , A.gl_sl_link_table
  , A.period_name
  , A.header_description
  , A.je_category_name
  , A. user_je_cat_name
  , A.ae_header_id
  , A.journal_entry_name
  , A.ledger_currency
  , A.ledger_id
  , A.ledger_name
  , A.legal_entity_id
  , A.legal_entity_name
  , A.legal_entity_taxpayer_id
  , A.ae_line_num
  , A.product_rule_type_code
  , A.prod_rule_type_dsp
  , A.product_rule_code
  , A.prod_rule_name
  , A.prod_rule_version
  , A.jgzz_recon_ref
  , A.reference_date
  , A.close_acct_seq_name
  , A.close_acct_seq_value
  , A.close_acct_seq_ver_id
  , A.close_acct_seq_ver_name
  , A.statistical_amount
  , A.event_type_code
  , A.accounting_entry_status_code
  , A.ae_status
  , A.accounting_entry_type_code
  , A.ae_type
  , A.customer_id
  , A.customer_name
  , A.customer_number
  , A.customer_taxpayer_id
  , A.customer_site_id
  , A.customer_site_name
  , A.party_type_code
  , A.party_type_dsp
  , A.POSTED_DATE gl_transfer_date
  , A.gl_transfer_status_code
  , A.gl_transfer_status
  , A.ussgl_transaction_code
  , A.event_created_by
  , A.transaction_number
  , A.entity_code
  , A.batch_name
  , A.application_id
  , A.application_name
  , A.source_id_int_1
  , A.source_id_int_2
  , A.source_id_int_3
  , A.source_id_int_4
  , A.source_id_char_1
  , A.source_id_char_2
  , A.source_id_char_3
  , A.source_id_char_4
  , A.event_id
  , A.security_id_int_1
  , A.security_id_int_2
  , A.security_id_int_3
  , A.security_id_char_1
  , A.security_id_char_2
  , A.security_id_char_3
  , A.valuation_method
  , A.supplier_name
  , A.supplier_number
  , A.supplier_site_name
  , A.supplier_id
  , A.supplier_site_id
  , A.populate_hdr_flag
  , A.populate_line_flag
  , A.populate_gl_flag
  , A.populate_seq_flag
  , A.populate_supp_flag
  , A.populate_cust_flag
  , A.balancing_seg
  , A.management_seg
  , A.cost_center_seg
  , A.natural_acct_seg
  , A.parent_ae_header_id
  , A.parent_ae_line_num
  , A.trx_ledger_id
  , A.displayed_line_number
  , A.upg_batch_id
  , A.segment1
  , A.segment2
  , A.segment3
  , A.segment4
  , A.segment5
  , A.segment6
  , A.segment7
  , A.segment8
  , A.segment9
  , case
      when
        A.application_name='Receipt Accounting'
      then
	  (select SOURCE_DOC_NUMBER from 
             cmr_rcv_events cre
             where  A.SOURCE_ID_INT_1      =cre.accounting_event_id(+))
		    else (substr(A.PO,1,instr(A.PO,chr(32))-1)) end PO_No
  , case
      when
        A.application_name='Receipt Accounting'
      then A.TRANSACTION_NUMBER
	  else (substr(A.Receipt,1,instr(A.Receipt,chr(32))-1)) end Receipt_No
	, (replace (replace (A.Item_Description, chr (13), ''), chr (10), ' ')) Item_Description
, Case  when A.application_name='Payables' and A.entity_code='AP_INVOICES' then (select INVOICE_DATE from ap_invoices_all where invoice_id=A.source_id_int_1)
        when A.application_name='Receipt Accounting' then (select TRANSACTION_DATE from  cmr_rcv_events where accounting_event_id=A.source_id_int_1)
	    when A.application_name='Payables' and A.entity_code='AP_PAYMENTS' then (select PAYMENT_DATE
                                                                           		   from  IBY_PAYMENTS_ALL IBY, AP_CHECKS_ALL ACP
					                                                               where A.source_id_int_1 = ACP.check_id
					                                                               and ACP.PAYMENT_ID=IBY.PAYMENT_ID) 
        when A.application_name='Cost Management' then (select ct.TRANSACTION_DATE
		                                                from cst_cost_distributions ccd,
                                                             cst_all_cost_transactions_v ct
												        where  A.source_id_int_1 = ccd.distribution_id
                                                          AND ccd.transaction_id = ct.transaction_id) else Null end Transaction_date
,Case   when A.application_name='Receipt Accounting' then (select TRANSACTION_UOM_CODE from cmr_rcv_events where accounting_event_id=A.source_id_int_1) 
        when A.application_name='Cost Management' then (select ct.TRANSACTION_UOM_CODE 
		                                                  from cst_cost_distributions ccd,
                                                               cst_all_cost_transactions_v ct
												          where  A.source_id_int_1 = ccd.distribution_id
                                                            AND ccd.transaction_id = ct.transaction_id) 
        when A.application_name='Payables' then	(select UNIT_OF_MEASURE 
	                                               from CMR_AP_INVOICE_DTLS	
                                                  where invoice_id=A.source_id_int_1
                              					    and INVOICE_LINE_TYPE='ITEM'
                                                    and rownum=1) else Null end UOM
,Case when A.application_name='Payables' then (select sum(QUANTITY_INVOICED) 
                                                 from AP_INVOICE_DISTRIBUTIONS_ALL aida,
                                                      XLA_DISTRIBUTION_LINKS xdl 
                                                 where xdl.ae_header_id=A.ae_header_id
                                                 and xdl.ae_line_num=A.AE_LINE_NUM
                                                 and xdl.event_id=A.event_id
                                                 and xdl.application_id=A.application_id
                                                 and  xdl.SOURCE_DISTRIBUTION_TYPE='AP_INV_DIST'
                                                 and xdl.ROUNDING_CLASS_CODE='ACCRUAL'
                                                 and xdl.source_distribution_id_num_1=aida.invoice_distribution_id
										
                                                 -- and rownum=1
                                                 )
    Else(select QUANTITY_BILLED from RCV_TRANSACTIONS where transaction_id=A.source_id_int_1) end QUANTITY_BILLED 
,Case when  A.application_name='Receipt Accounting' then (select TRANSACTION_QTY from  cmr_rcv_events where accounting_event_id=A.source_id_int_1) 
      when A.application_name='Payables' then (select sum(cmrt.TRANSACTION_QTY)
                                                 from AP_INVOICE_DISTRIBUTIONS_ALL aida,
                                                      XLA_DISTRIBUTION_LINKS xdl,
                                                      CMR_TRANSACTIONS cmrt 
                                                 where xdl.ae_header_id=A.ae_header_id
                                                 and xdl.ae_line_num=A.AE_LINE_NUM
                                                 and xdl.event_id=A.event_id
                                                 and xdl.application_id=A.application_id
                                                 and  xdl.SOURCE_DISTRIBUTION_TYPE='AP_INV_DIST'
                                                 and xdl.ROUNDING_CLASS_CODE='ACCRUAL'
                                                 and xdl.source_distribution_id_num_1=aida.invoice_distribution_id
                                                 and aida.rcv_transaction_id=cmrt.rcv_transaction_id
                                                                   )
          when A.application_name='Cost Management' then (select ct.TRANSACTION_QTY 
		                                                   from cst_cost_distributions ccd,
                                                                cst_all_cost_transactions_v ct
												           where  A.source_id_int_1 = ccd.distribution_id
                                                             AND ccd.transaction_id = ct.transaction_id)  else Null end QUANTITY_RECEIVED
,Case when A.application_name='Receipt Accounting' then (select sum(cpod.QUANTITY_ORDERED) 
                                                         from cmr_rcv_events cre,
                                                              cmr_purchase_order_dtls cpod
                                                         where cre.accounting_event_id=A.source_id_int_1
                                                         and cre.SOURCE_DOC_NUMBER=cpod.Po_number
                                                         and cre.CMR_PO_DISTRIBUTION_ID =cpod.CMR_PO_DISTRIBUTION_ID
                                                         and cre.CMR_PO_LINE_LOCATION_ID=cpod.CMR_PO_LINE_LOCATION_ID
                                                         )
     when A.application_name='Payables' then (select sum(INVOICE_QTY) 
	                                          from CMR_AP_INVOICE_DTLS caid,
                                                   XLA_DISTRIBUTION_LINKS xdl 
                                              where xdl.ae_header_id=A.ae_header_id
                                                and xdl.ae_line_num=A.AE_LINE_NUM
                                                and xdl.event_id=A.event_id
                                                and xdl.application_id=A.application_id
                                                and xdl.ROUNDING_CLASS_CODE='ACCRUAL'
                                                and xdl.SOURCE_DISTRIBUTION_TYPE='AP_INV_DIST'
                                                and xdl.ALLOC_TO_ENTITY_CODE='AP_INVOICES'
                                                and xdl.APPLIED_TO_DIST_ID_NUM_1=caid.PO_DISTRIBUTION_ID
						                        and caid.INVOICE_DISTRIBUTION_TYPE='ACCRUAL'
                                                and caid.invoice_id=A.source_id_int_1
                                                 --and rownum=1
												  ) else Null end QUANTITY_ORDERED
  --, A.header_description
  --, replace(A.Receipt,chr(32),'*' ) repl_str
  --, instr(A.Receipt,' ') intrs
  --, A.Receipt asci
  --, ascii(substr(A.Receipt,8,1)) ts
  , A.PO PO_No_full
FROM
  (
    SELECT
      /*+ leading(ir,l,h) cardinality(ir,10) use_hash(lk5,lk7) */
      --Removed distinct on 07052019 instead the views were used from Apps_Appl instead of xla schema
      --DISTINCT --Added on 05052019  Until fixing the below view as it gives 2 records
      --xla.xla_event_types_tl et,
      --xla.xla_event_classes_tl ec,
      ir.je_header_id
      , ir.je_line_num
      , l.code_combination_id
      -- , fnd_flex_ext.get_segs ('SQLGL', 'GL#', gl.chart_of_accounts_id, l.code_combination_id) account
      , (FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')) AS CONCATENATED_SEG
      , ((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','FULL_DESCRIPTION'))) ACCT_DESC
      /* xla_oa_functions_pkg.get_ccid_description (
      gl.chart_of_accounts_id,
      l.code_combination_id)
      account_description,*/
	  ,regexp_substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')),'[^.-]+',1,1) as Segment1
      ,regexp_substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')),'[^.-]+',1,2) as Segment2
      ,regexp_substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')),'[^.-]+',1,3) as Segment3
      ,regexp_substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')),'[^.-]+',1,4) as Segment4
      ,regexp_substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')),'[^.-]+',1,5) as Segment5
      ,regexp_substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')),'[^.-]+',1,6) as Segment6
      ,regexp_substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')),'[^.-]+',1,7) as Segment7
      ,regexp_substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')),'[^.-]+',1,8) as Segment8
      ,regexp_substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',gl.CHART_OF_ACCOUNTS_ID,NULL,L.CODE_COMBINATION_ID,'ALL','Y','VALUE')),'[^.-]+',1,9) as Segment9
      , l.accounting_class_code
      , NVL (lk7.meaning, l.accounting_class_code) accounting_class
      , NULL completion_acct_seq_name
      , h.completion_acct_seq_value
      , h.completion_acct_seq_version_id completion_acct_seq_ver_id
      , NULL completion_acct_seq_ver_name
      , h.balance_type_code
      , NULL balance_type
      , h.budget_version_id
      ,
      -- bud.budget_name,
      h.completed_date
      , l.accounted_dr
      , l.accounted_cr
      , l.created_by
      , NULL created_by_user
      , l.creation_date
      , l.currency_code
      , l.description line_description
      , h.doc_sequence_id
      , NULL doc_sequence_name
      , h.doc_sequence_value
      , l.encumbrance_type_id
      , NULL encumbrance_type
      , l.entered_dr
      , l.entered_cr
      , et.event_class_code
      , ec.name event_class
      ,
      -- ue.user_name                                     event_created_by_user,
      e.creation_date event_creation_date
        , e.event_date
        , et.name event_type
        , e.event_number
        , l.currency_conversion_date
        , l.currency_conversion_rate
        , l.currency_conversion_type
        , NULL user_conversion_type
        , DECODE (gl.enable_budgetary_control_flag
        , 'N', NULL
        , lk5.meaning) funds_status
        , NVL (h.funds_status_code, DECODE (gl.enable_budgetary_control_flag
        , 'REQUIRED', NULL)) funds_status_code
        , h.accounting_date
        , l.gl_sl_link_id
        , l.gl_sl_link_table
        , h.period_name
        , h.description header_description   
        , h.je_category_name
        , NULL user_je_cat_name
        , h.ae_header_id
        , jeh.NAME journal_entry_name
        , gl.currency_code ledger_currency
        , h.ledger_id
        , gl.name ledger_name
        , te.legal_entity_id
        , le.name legal_entity_name
        , le.legal_entity_identifier legal_entity_taxpayer_id
        , l.ae_line_num
        , h.product_rule_type_code
        , NULL prod_rule_type_dsp
        , h.product_rule_code
        , NULL prod_rule_name
        , h.product_rule_version prod_rule_version
        , l.jgzz_recon_ref
        , h.reference_date
        , NULL close_acct_seq_name
        , h.close_acct_seq_value
        , h.close_acct_seq_version_id close_acct_seq_ver_id
        , NULL close_acct_seq_ver_name
        , l.statistical_amount
        , h.event_type_code
        , h.accounting_entry_status_code
        , NULL ae_status
        , h.accounting_entry_type_code
        , NULL ae_type
        , DECODE (l.party_type_code
        , 'C', l.party_id) customer_id
        , (
        select
          hp.PARTY_NAME
        from
          hz_cust_accounts hca
          , hz_parties HP
        where
          hca.CUST_ACCOUNT_ID=l.party_id
        and hca.party_id     =hp.party_id
        and l.party_type_code='C') customer_name
        , (
        select
          hca.ACCOUNT_NUMBER
        from
          hz_cust_accounts hca
        where
          hca.CUST_ACCOUNT_ID=l.party_id
        and l.party_type_code='C') customer_number
        , NULL customer_taxpayer_id
        , DECODE (l.party_type_code
        , 'C', l.party_site_id) customer_site_id
        , (
        select
          hps.PARTY_SITE_NUMBER
        from
          HZ_PARTY_SITES hps
          , HZ_CUST_ACCT_SITES_ALL hcas
          , hz_cust_site_uses_all hcsu
        where
          hcsu.site_use_id        =l.party_site_id
        and hps.party_site_id     = hcas.party_site_id
        AND hcas.cust_acct_site_id= hcsu.cust_acct_site_id
        and l.party_type_code     ='C' ) customer_site_name
      , l.party_type_code
      , NULL party_type_dsp
      , h.gl_transfer_date
      , h.gl_transfer_status_code
      , NULL gl_transfer_status
      , l.ussgl_transaction_code
      , e.created_by event_created_by
      , te.transaction_number
      , et.entity_code
      , (
        select
          name
        from
          gl_je_batches b
        where
          jeh.je_batch_id = b.je_batch_id)batch_name
      , h.application_id
      , app.application_name
      , te.source_id_int_1
      , te.source_id_int_2
      , te.source_id_int_3
      , te.source_id_int_4
      , te.source_id_char_1
      , te.source_id_char_2
      , te.source_id_char_3
      , te.source_id_char_4
      , h.event_id
      , te.security_id_int_1
      , te.security_id_int_2
      , te.security_id_int_3
      , te.security_id_char_1
      , te.security_id_char_2
      , te.security_id_char_3
      , te.valuation_method
      ,
      case
      when
        app.application_name='Receipt Accounting'
      then
        (
          select
            POZ.vendor_name
          from
            po_headers_all poh
            , poz_suppliers_v poz
            , cmr_rcv_events cre
          where
            te.SOURCE_ID_INT_1      =cre.accounting_event_id(+)
          AND cre.SOURCE_DOC_NUMBER = poh.segment1(          +)
          AND poh.vendor_id         =poz.vendor_id(          +) )
      else
        (
          select
            VENDOR_NAME
          from
            poz_suppliers_v
          where
            vendor_id          =l.party_id
          and l.party_type_code='S')
      end supplier_name
      ,
      case
      when
        app.application_name='Receipt Accounting'
      then
        (
          select
            POZ.segment1
          from
            po_headers_all poh
            , poz_suppliers_v poz
            , cmr_rcv_events cre
          where
            te.SOURCE_ID_INT_1      =cre.accounting_event_id(+)
          AND cre.SOURCE_DOC_NUMBER = poh.segment1(          +)
          AND poh.vendor_id         =poz.vendor_id(          +) )
      else
        (
          select
            segment1
          from
            poz_suppliers_v
          where
            vendor_id          =l.party_id
          and l.party_type_code='S')
      end supplier_number
      , NULL supplier_taxpayer_id
     ,case
      when
        app.application_name='Receipt Accounting'
      then
        (
          select
            POZM.VENDOR_SITE_CODE
          from
            POZ_SUPPLIER_SITES_ALL_M POZM
            , cmr_rcv_events cre
			, po_headers_all poh
            where
            te.SOURCE_ID_INT_1      =cre.accounting_event_id(+)
          AND cre.SOURCE_DOC_NUMBER = poh.segment1(+)
          AND poh.vendor_id         =POZM.vendor_id(+)
          AND poh.VENDOR_SITE_ID    =POZM.VENDOR_SITE_ID(+))
      else
        (
          select
          VENDOR_SITE_CODE
        from
          POZ_SUPPLIER_SITES_ALL_M
        where
          Vendor_SITE_ID     =l.party_site_id
        and l.party_type_code='S')
      end supplier_site_name 
        , DECODE (l.party_type_code
        , 'S', l.party_id) supplier_id
      , DECODE (l.party_type_code
        , 'S', l.party_site_id) supplier_site_id
      , 'N' populate_hdr_flag
      , 'N' populate_line_flag
      , 'N' populate_gl_flag
      , 'N' populate_seq_flag
      , 'N' populate_supp_flag
      , 'N' populate_cust_flag
      , NULL balancing_seg
      , NULL management_seg
      , NULL cost_center_seg
      , NULL natural_acct_seg
      , h.parent_ae_header_id
      , h.parent_ae_line_num
      , te.ledger_id trx_ledger_id
      , l.displayed_line_number
	  ,jeh.POSTED_DATE			  
      ,
      --REMOVED ALL NULL Columns
      h.upg_batch_id
      ,
      case
      when
        h.je_category_name ='Purchase Invoices'
        and(
          h.description       like '%PO-%'
          OR h.description    like '%PO#%'
           OR h.description    like '%PO:%')
        and h.description not like '%PO INV%'
      then
        substr((h.description),(instr(h.description,'PO')),20)
      else
        null
      end PO
      ,
      case
      when
        h.je_category_name    ='Purchase Invoices'
        and h.description     like '%R#%'
        and h.description not like '%MTR#%'
      then
        substr((h.description),(instr(h.description,'R#')),30)
      else
        null
      end Receipt
	   , case
      when
        app.application_name='Receipt Accounting'
      then
	  (select cpod.ITEM_DESCRIPTION from 
             cmr_rcv_events cre,
             cmr_purchase_order_dtls cpod
           where    te.SOURCE_ID_INT_1 =cre.accounting_event_id(+)
		   And cre.SOURCE_DOC_NUMBER=cpod.Po_number(+)
          -- AND cre.CMR_PO_LINE_LOCATION_ID=cpod.CMR_PO_LINE_LOCATION_ID(+)
           AND cre.CMR_PO_DISTRIBUTION_ID =cpod.CMR_PO_DISTRIBUTION_ID(+)
           And rownum=1
 )
		   else NULL end Item_Description
  FROM
      xla_ae_headers h
      , xla_ae_lines l
      , xla_events e
      , xla_transaction_entities te
      , xla_gl_ledgers_v gl
      ,
      --gl_budget_versions             bud,
      xle_entity_profiles le
      ,
      --PER_userS                       ue,
      fnd_application_vl app
      , xla_event_types_tl et
      , --xla.xla_event_types_tl  changed on 07052019 from xla schema to apps_appl
      xla_event_classes_tl ec
      , --xla.xla_event_classes_tl changed on 07052019 from xla schema to apps_appl
      xla_lookups lk5
      , xla_lookups lk7
      , gl_import_references ir
      ,GL_JE_HEADERS jeh
      ,gl_je_lines jel
    WHERE
      gl.ledger_id = h.ledger_id
      -- AND bud.budget_version_id(+) = h.budget_version_id
    AND le.legal_entity_id(+) = te.legal_entity_id
      -- AND ue.user_id = e.created_by
    AND ec.application_id   = et.application_id
    AND ec.entity_code      = et.entity_code
    AND ec.event_class_code = et.event_class_code
    AND ec.language         = USERENV ('LANG')
    AND et.application_id   = h.application_id
    AND et.entity_code      = te.entity_code
    AND e.entity_id         = te.entity_id
    AND e.application_id    = te.application_id
    AND e.application_id    = et.application_id
    AND e.event_type_code   = et.event_type_code
    AND et.event_type_code  = h.event_type_code
    AND et.language         = USERENV ('LANG')
    AND app.application_id  = h.application_id
    AND et.application_id   = te.application_id
    AND te.application_id   = h.application_id
    AND te.entity_id        = h.entity_id
    AND e.event_id          = h.event_id
    AND e.application_id    = h.application_id
    AND h.ae_header_id      = l.ae_header_id
    AND h.application_id    = l.application_id
    AND lk5.lookup_code     = NVL (h.funds_status_code, 'REQUIRED')
    AND lk5.lookup_type     = 'XLA_FUNDS_STATUS'
    AND lk7.lookup_code(+)  = l.accounting_class_code
    AND lk7.lookup_type(+)  = 'XLA_ACCOUNTING_CLASS'
    AND l.gl_sl_link_id     = ir.gl_sl_link_id
    AND l.gl_sl_link_table  = ir.gl_sl_link_table
    AND ir.je_header_id     =jel.je_header_id(+)
    AND ir.je_line_num      =jel.je_line_num( +)
    AND jeh.je_header_id    = jel.je_header_id
      -- AND h.budget_version_id is not null
      -- and app.application_name='Payables'
    AND (
        NVL (NVL (l.accounted_cr, l.accounted_dr), 0) <> 0
      OR fnd_profile.VALUE ('XLA_SHOW_ZERO_AMT_JRNL') = 'Y')
    AND (
        app.application_name IN (:P_App_Name)
      OR 'ALL'               IN ('ALL' || :P_App_Name))
    AND (
        h.period_name IN (:P_Period_Name)
      OR 'ALL'        IN ('ALL' || :P_Period_Name))
    AND (
        gl.name IN (:P_Ledger_Name)
      OR 'ALL'  IN ('ALL' || :P_Ledger_Name))
    	)A
	where 1=1
	  AND (
        A.segment1 IN (:P_segment1)
      OR 'ALL'        IN ('ALL' || :P_segment1))
      AND (
        A.segment2 IN (:P_segment2)
      OR 'ALL'        IN ('ALL' || :P_segment2))
      AND (
        A.segment3 IN (:P_segment3)
      OR 'ALL'        IN ('ALL' || :P_segment3))
     AND (
        A.segment4 IN (:P_segment4)
      OR 'ALL'        IN ('ALL' || :P_segment4))
      AND (
        A.segment5 IN (:P_segment5)
      OR 'ALL'        IN ('ALL' || :P_segment5))
      AND (
        A.segment6 IN (:P_segment6)
      OR 'ALL'        IN ('ALL' || :P_segment6))
        AND (
        A.segment7 IN (:P_segment7)
      OR 'ALL'        IN ('ALL' || :P_segment7))
      AND (
        A.segment8 IN (:P_segment8)
      OR 'ALL'        IN ('ALL' || :P_segment8))
      AND (
        A.segment9 IN (:P_segment9)
      OR 'ALL'        IN ('ALL' || :P_segment9))