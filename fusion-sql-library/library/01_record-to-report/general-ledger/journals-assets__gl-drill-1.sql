-- ============================================================
-- REPORT  : Journals Assets (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_CHECKS_ALL, AP_INVOICES_ALL, AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, CE_BANK_ACCOUNTS, CE_EXTERNAL_TRANSACTIONS, CMR_RCV_EVENTS, CST_ALL_COST_TRANSACTIONS_V, CST_COST_DISTRIBUTIONS, EGP_SYSTEM_ITEMS_VL, FA_ADDITIONS_VL, FA_CATEGORIES_VL, FA_TRANSACTION_HEADERS, FND_SESSION_USERS, FND_TREE_NODE, FND_TREE_VERSION, FND_VS_TYPED_VALUES_VL, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_CATEGORIES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGER_ACCESS, GL_LEDGERS, GL_MAIN_DATA, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, INV_ORGANIZATION_DEFINITIONS_V, POZ_SUPPLIERS_V, RA_CUSTOMER_TRX_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENT_CLASSES_VL, XLA_EVENT_TYPES_VL, XLA_LOOKUPS, XLA_SUBLEDGERS_VL, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_ACCOUNT, :P_ACCOUNTING_PERIOD, :P_CHANNEL, :P_COMPANY, :P_JOURNAL_CATEGORY, :P_JOURNAL_SOURCE, :P_LEDGER_NAME, :P_PARENT_ACCOUNT, :P_PARTY, :P_POSTED_DATE_FROM, :P_POSTED_DATE_TO, :P_POSTING_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : GL drill 1.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : journals, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH gl_ledger_access AS
 (SELECT DISTINCT gl.name,
                  gl.ledger_id,
                  gl.currency_code,
                  gl.period_set_name
    FROM fnd_session_users           fsu,
         fun_user_role_data_asgnmnts fur,
         gl_access_set_ledgers       acc,
         gl_ledgers                  gl
   WHERE fsu.user_name = fnd_global.user_name
     AND fsu.user_guid = fur.user_guid
     AND acc.access_set_id = fur.access_set_id
     AND gl.ledger_id = acc.ledger_id
     AND (gl.name IN (:p_ledger_name) OR least(:p_ledger_name) IS NULL)),
segment3_data AS
 (SELECT MAX(all_code) AS all_code,
         actual_code,
         nvl(MAX(parent_code),
             'T') AS parent_code
    FROM (SELECT sys_connect_by_path(ftn.pk1_start_value,
                                     '/') AS all_code,
                 nvl(substr(sys_connect_by_path(ftn.pk1_start_value,
                                                '/'),
                            instr(sys_connect_by_path(ftn.pk1_start_value,
                                                      '/'),
                                  '/',
                                  1,
                                  1) + 1,
                            instr(sys_connect_by_path(ftn.pk1_start_value,
                                                      '/'),
                                  '/',
                                  1,
                                  2) - 1 - instr(sys_connect_by_path(ftn.pk1_start_value,
                                                                     '/'),
                                                 '/',
                                                 1,
                                                 1)),
                     ftn.pk1_start_value) actual_code,
                 substr(sys_connect_by_path(ftn.pk1_start_value,
                                            '/'),
                        instr(sys_connect_by_path(ftn.pk1_start_value,
                                                  '/'),
                              '/',
                              1,
                              2) + 1,
                        instr(sys_connect_by_path(ftn.pk1_start_value,
                                                  '/'),
                              '/',
                              1,
                              3) - instr(sys_connect_by_path(ftn.pk1_start_value,
                                                             '/'),
                                         '/',
                                         1,
                                         2) - 1) parent_code
            FROM fnd_tree_version ftv,
                 fnd_tree_node    ftn
           WHERE ftv.tree_version_id = ftn.tree_version_id
             AND ftv.tree_structure_code = 'GL_ACCT_FLEX'
             AND ftn.tree_structure_code = 'GL_ACCT_FLEX'
             AND (SYSDATE BETWEEN ftv.effective_start_date AND
                 nvl(ftv.effective_end_date,
                      SYSDATE + 1))
           START WITH child_count = 0
          CONNECT BY ftn.tree_node_id = PRIOR ftn.parent_tree_node_id)
  --WHERE all_value LIKE '%12100%'
   GROUP BY actual_code),
gl_main_data AS
 (
SELECT gl.name AS ledger_name,
       b.je_batch_id AS journal_batch_id,
       b.name AS journal_batch_name,
       h.je_header_id AS journal_header_id,
       h.name AS journal_header_name,
       s.user_je_source_name AS journal_source,
       c.user_je_category_name AS journal_category,
       h.period_name AS accounting_period,
       l.je_line_num AS journal_line_num,
       l.currency_code AS entered_currency,
       decode(nvl(h.je_from_sla_flag,
                  'N'),
              'Y',
              nvl(xal.entered_dr,
                  0) - nvl(xal.entered_cr,
                           0),
              nvl(l.entered_dr,
                  0) - nvl(l.entered_cr,
                           0)) AS entered_amount,
       gl.currency_code AS accounted_currency,
       decode(nvl(h.je_from_sla_flag,
                  'N'),
              'Y',
              nvl(xal.accounted_dr,
                  0) - nvl(xal.accounted_cr,
                           0),
              nvl(l.accounted_dr,
                  0) - nvl(l.accounted_cr,
                           0)) AS accounted_amount,
       l.description journal_line_description,
       gcc.segment1 AS company,
       gcc.segment2 AS cost_center,
       account_data.parent_code AS parent_account,
       (SELECT fvtv.description
          FROM fnd_vs_typed_values_vl fvtv
         WHERE fvtv.value_set_code = 'Account SN_JP_Ledger'
           AND fvtv.value = account_data.parent_code
           AND rownum = 1) AS parent_account_desc,
       gcc.segment3 AS account,
       gcc.segment4 AS sub_category,
       gcc.segment5 AS party,
       gcc.segment6 AS channel,
       gcc.segment7 AS region,
       gcc.segment8 AS intercompany,
       gcc.segment9 AS project,
       gcc.segment10 AS spare1,
       gcc.segment11 AS spare2,
       gcc.segment12 AS spare3,
       gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id,
                                             3,
                                             gcc.segment3) AS account_name,
       decode(l.status,
              'P',
              'Posted',
              'U',
              'Unposted',
              NULL) AS posting_status,
       xs.application_name AS subledger_name,
       xec.name AS event_class,
       xet.name AS event_type,
       xac.meaning AS accounting_class,
       xte.transaction_number AS transaction_number,
       decode(nvl(h.je_from_sla_flag,
                  'N'),
              'Y',
              nvl(xal.entered_dr,
                  0) - nvl(xal.entered_cr,
                           0),
              NULL) AS sl_journal_entered_amount,
       decode(nvl(h.je_from_sla_flag,
                  'N'),
              'Y',
              nvl(xal.accounted_dr,
                  0) - nvl(xal.accounted_cr,
                           0),
              NULL) AS sl_journal_accounted_amount,
       xal.description AS sl_line_description,
       0 AS distribution_entered_amount,
       0 AS distribution_accounted_amount,
       xah.event_type_code AS event_type_code,
       xte.entity_code AS entity_code,
       nvl(xte.source_id_int_1,
           -99) AS source_id_int_1,
       nvl(xte.source_id_int_2,
           -99) AS source_id_int_2,
       nvl(xte.source_id_int_3,
           -99) AS source_id_int_3,
       source_id_char_1 AS source_id_char_1,
       xte.ledger_id AS ledger_id,
       NULL AS applied_to_dist_id_num_1,
       nvl(h.je_from_sla_flag,
           'N') AS je_from_sla_flag,
       to_char(h.default_effective_date + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                               1,
                                                               3)),
                                              0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') AS accounting_date,
       to_char(h.posted_date + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                    1,
                                                    3)),
                                   0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') AS posted_date,
       decode(s.user_je_source_name,
              'Manual',
              h.created_by,
              'Spreadsheet',
              h.created_by,
              NULL) AS journal_created_by
  FROM gl_ledger_access         gl,
       gl_je_headers            h,
       gl_je_lines              l,
       gl_je_batches            b,
       gl_je_sources            s,
       gl_je_categories         c,
       gl_code_combinations     gcc,
       gl_periods               p,
       gl_import_references     gir,
       xla_ae_lines             xal,
       xla_ae_headers           xah,
       xla_subledgers_vl        xs,
       xla_transaction_entities xte,
       xla_event_types_vl       xet,
       xla_event_classes_vl     xec,
       xla_lookups              xac,
       segment3_data            account_data
 WHERE gl.ledger_id = h.ledger_id
   AND h.je_header_id = l.je_header_id
   AND h.je_batch_id = b.je_batch_id
   AND h.je_source = s.je_source_name
   AND h.je_category = c.je_category_name
   AND l.code_combination_id = gcc.code_combination_id
   AND gl.period_set_name = p.period_set_name
   AND l.period_name = p.period_name
   AND l.je_header_id = gir.je_header_id(+)
   AND l.je_line_num = gir.je_line_num(+)
   AND gir.gl_sl_link_id = xal.gl_sl_link_id(+)
   AND gir.gl_sl_link_table = xal.gl_sl_link_table(+)
   AND xal.ae_header_id = xah.ae_header_id(+)
   AND xal.application_id = xah.application_id(+)
   AND xal.application_id = xs.application_id(+)
   AND xah.entity_id = xte.entity_id(+)
   AND xah.application_id = xte.application_id(+)
   AND xah.event_type_code = xet.event_type_code(+)
   AND xte.application_id = xet.application_id(+)
   AND xte.entity_code = xec.entity_code(+)
   AND xte.application_id = xec.application_id(+)
   AND xet.event_class_code = xec.event_class_code(+)
   AND xal.accounting_class_code = xac.lookup_code(+)
   AND xac.lookup_type(+) = 'XLA_ACCOUNTING_CLASS'
   AND gcc.segment3 = account_data.actual_code
      ----------------parameters----------------
   AND (s.user_je_source_name IN (:p_journal_source) OR least(:p_journal_source) IS NULL)
   AND (c.user_je_category_name IN (:p_journal_category) OR least(:p_journal_category) IS NULL)
   AND (p.period_year || lpad(p.period_num,
                              2,
                              0) IN (:p_accounting_period) OR least(:p_accounting_period) IS NULL)
   AND (gcc.segment1 IN (:p_company) OR least(:p_company) IS NULL)
   AND (gcc.segment3 IN (:p_account) OR least(:p_account) IS NULL)
   AND (account_data.parent_code IN (:p_parent_account) OR least(:p_parent_account) IS NULL)
   AND (l.status IN (:p_posting_status) OR least(:p_posting_status) IS NULL)
      --added by tingwei.liang 20230621
   AND (gcc.segment5 IN (:p_party) OR least(:p_party) IS NULL)
      --end added by tingwei.liang 20230621
   --ITSD-83369 @person 20230718 Add for New parameters Begin
   AND (gcc.segment6 IN (:p_channel) OR least(:p_channel) IS NULL)
   AND (trunc(h.posted_date + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                     1,
                                                     3)),
                                    0) / 24) >= :p_posted_date_from OR :p_posted_date_from IS NULL)
   AND (trunc(h.posted_date + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                     1,
                                                     3)),
                                    0) / 24) <= :p_posted_date_to OR :p_posted_date_to IS NULL))
   --ITSD-83369 @person 20230718 Add for New parameters End
SELECT *
  FROM ( ----------------Assets (Not Transactions)----------------
        SELECT gld.ledger_name,
                (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
                gld.journal_batch_name,
                gld.journal_header_name,
                gld.journal_source,
                gld.journal_category,
                gld.accounting_period,
                gld.journal_line_num,
                gld.entered_currency,
                gld.entered_amount,
                gld.accounted_currency,
                gld.accounted_amount,
                gld.journal_line_description,
                gld.company,
                gld.cost_center,
                gld.account,
                gld.sub_category,
                gld.party,
                gld.channel,
                gld.region,
                gld.intercompany,
                gld.project,
                gld.spare1,
                gld.spare2,
                gld.spare3,
                gld.account_name,
                gld.posting_status,
                gld.subledger_name,
                gld.event_class,
                gld.event_type,
                gld.accounting_class,
                gld.transaction_number,
                gld.sl_journal_entered_amount,
                gld.sl_journal_accounted_amount,
                gld.sl_line_description,
                gld.distribution_entered_amount,
                gld.distribution_accounted_amount,
                gld.je_from_sla_flag,
                gld.accounting_date,
                gld.posted_date,
                NULL AS txn_number,
                NULL AS party_number,
                NULL AS party_name,
                NULL AS coupa_po_number,
                NULL AS project_sku,
                to_char(fa.asset_number) AS asset_number,
                fc.segment1 || '-' || fc.segment2 AS asset_category,
                NULL AS inventory_org,
                NULL AS item_number,
                NULL AS item_sku,
                NULL AS bank_account_name,
                NULL AS reference,
                NULL AS description,
                gld.parent_account,
                gld.parent_account_desc,
                gld.journal_created_by,
                --added by tingwei.liang 20230621
                null as transaction_date
                --end added by tingwei.liang 20230621
          FROM gl_main_data     gld,
                fa_additions_vl  fa,
                fa_categories_vl fc
         WHERE gld.subledger_name = 'Assets'
           AND gld.entity_code <> 'TRANSACTIONS'
           AND gld.source_id_int_1 = fa.asset_id(+)
           AND fa.asset_category_id = fc.category_id(+)
        --AND gld.journal_batch_name = 'Assets A 13899674000001 13899675 4 N'
        --AND gld.journal_header_name LIKE 'Jan-21%Depreciation%041%'
        ----------------Assets (Transactions)----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               NULL AS txn_number,
               NULL AS party_number,
               NULL AS party_name,
               NULL AS coupa_po_number,
               NULL AS project_sku,
               to_char(fa.asset_number) AS asset_number,
               fc.segment1 || '-' || fc.segment2 AS asset_category,
               NULL AS inventory_org,
               NULL AS item_number,
               NULL AS item_sku,
               NULL AS bank_account_name,
               NULL AS reference,
               NULL AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               to_char(fth.TRANSACTION_DATE_ENTERED + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                                 1,
                                                                 3)),
                                                0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data           gld,
               fa_transaction_headers fth,
               fa_additions_vl        fa,
               fa_categories_vl       fc
         WHERE gld.subledger_name = 'Assets'
           AND gld.entity_code = 'TRANSACTIONS'
           AND gld.source_id_int_1 = fth.transaction_header_id(+)
           AND fth.asset_id = fa.asset_id(+)
           AND fa.asset_category_id = fc.category_id(+)
        --AND gld.journal_batch_name = 'Assets A 13899674000001 13899675 4 N'
        --AND gld.journal_header_name LIKE 'Jan-21%Depreciation%041%'
        ----------------Cash Management----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               to_char(cet.transaction_id) AS txn_number,
               NULL AS party_number,
               NULL AS party_name,
               NULL AS coupa_po_number,
               NULL AS project_sku,
               NULL AS asset_number,
               NULL AS asset_category,
               NULL AS inventory_org,
               NULL AS item_number,
               NULL AS item_sku,
               to_char(cba.bank_account_name) AS bank_account_name,
               to_char(cet.reference_text) AS reference,
               to_char(cet.description) AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               to_char(cet.TRANSACTION_DATE + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                                 1,
                                                                 3)),
                                                0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data             gld,
               ce_external_transactions cet,
               ce_bank_accounts         cba
         WHERE gld.subledger_name = 'Cash Management'
           AND gld.source_id_int_1 = cet.transaction_id(+)
           AND cet.bank_account_id = cba.bank_account_id(+)
        --AND gld.journal_batch_name = 'Cash Management A 13861454000001 13861455 N'
        --AND gld.journal_header_name LIKE '%Jan-21 Miscellaneous%041%'
        ----------------Cost Management----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               gld.transaction_number AS txn_number,
               NULL AS party_number,
               NULL AS party_name,
               NULL AS coupa_po_number,
               NULL AS project_sku,
               NULL AS asset_number,
               NULL AS asset_category,
               to_char(org.organization_code) AS inventory_org,
               to_char(item.item_number) AS item_number,
               to_char(substr(item.description,
                              1,
                              instr(item.description,
                                    ',',
                                    1,
                                    1) - 1)) AS item_sku,
               NULL AS bank_account_name,
               --modified by tingwei.liang 20230621
               --NULL AS reference,
               (CASE WHEN ct.txn_source_ref_doc_type in ('PO', 'TO')
                THEN ct.txn_source_ref_doc_number
                ELSE ''
                END) AS reference,
               --end modified by tingwei.liang 20230621
               NULL AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               to_char(ct.TRANSACTION_DATE + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                                 1,
                                                                 3)),
                                                0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data                   gld,
               cst_cost_distributions         ccd,
               cst_all_cost_transactions_v    ct,
               egp_system_items_vl            item,
               inv_organization_definitions_v org
         WHERE gld.subledger_name = 'Cost Management'
           AND gld.source_id_int_1 = ccd.distribution_id
           AND ccd.transaction_id = ct.transaction_id(+)
           AND ct.inventory_item_id = item.inventory_item_id(+)
           --AND ct.inventory_org_id = item.organization_id(+)
           AND ct.item_organization_id = item.organization_id(+)
           AND ct.inventory_org_id = org.organization_id(+)
        --AND gld.journal_batch_name = 'Cost Accounting A 13857904000001 13857913 3 N'
        --AND gld.journal_header_name LIKE '%Jan-21%Acquisition%Cost%041%'
        ----------------Payables (Invoices)----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               to_char(ai.invoice_num) AS txn_number,
               to_char(pv.segment1) AS party_number,
               to_char(nvl(pv.vendor_name,
                           hp.party_name)) AS party_name,
               (SELECT listagg(attribute1,
                               ',') within GROUP(ORDER BY attribute1) attribute1
                  FROM (SELECT DISTINCT ail.attribute1 attribute1
                          FROM ap_invoice_lines_all ail
                         WHERE ai.invoice_id = ail.invoice_id)) AS coupa_po_number,
               (SELECT listagg(attribute2,
                               ',') within GROUP(ORDER BY attribute2) attribute2
                  FROM (SELECT DISTINCT ail.attribute2 attribute2
                          FROM ap_invoice_lines_all ail
                         WHERE ai.invoice_id = ail.invoice_id)) AS project_sku,
               NULL AS asset_number,
               NULL AS asset_category,
               NULL AS inventory_org,
               NULL AS item_number,
               NULL AS item_sku,
               NULL AS bank_account_name,
               NULL AS reference,
               NULL AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               to_char(ai.INVOICE_DATE + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                                 1,
                                                                 3)),
                                                0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data    gld,
               ap_invoices_all ai,
               poz_suppliers_v pv,
               hz_parties      hp
         WHERE gld.subledger_name = 'Payables'
           AND gld.entity_code = 'AP_INVOICES'
           AND gld.source_id_int_1 = ai.invoice_id(+)
           AND ai.vendor_id = pv.vendor_id(+)
           AND ai.party_id = hp.party_id(+)
        ----------------Payables (Payments)----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               to_char(ac.check_number) AS txn_number,
               to_char(pv.segment1) AS party_number,
               to_char(nvl(pv.vendor_name,
                           hp.party_name)) AS party_name,
               NULL AS coupa_po_number,
               NULL AS project_sku,
               NULL AS asset_number,
               NULL AS asset_category,
               NULL AS inventory_org,
               NULL AS item_number,
               NULL AS item_sku,
               NULL AS bank_account_name,
               NULL AS reference,
               NULL AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               to_char(ac.CHECK_DATE + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                                 1,
                                                                 3)),
                                                0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data    gld,
               ap_checks_all   ac,
               poz_suppliers_v pv,
               hz_parties      hp
         WHERE gld.subledger_name = 'Payables'
           AND gld.entity_code = 'AP_PAYMENTS'
           AND gld.source_id_int_1 = ac.check_id(+)
           AND ac.vendor_id = pv.vendor_id(+)
           AND ac.party_id = hp.party_id(+)
        --AND gld.journal_batch_name = 'Payables A 13818697000001 13818697 N'
        --AND gld.journal_header_name LIKE '%Jan-21 Payments%041%'
        /* AND nvl(gld.distribution_accounted_amount,
        0) <> 0 */
        ----------------Receipt Accounting----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               NULL AS txn_number,
               NULL AS party_number,
               NULL AS party_name,
               NULL AS coupa_po_number,
               NULL AS project_sku,
               NULL AS asset_number,
               NULL AS asset_category,
               to_char(org.organization_code) AS inventory_org,
               to_char(item.item_number) AS item_number,
               to_char(substr(item.description,
                              1,
                              instr(item.description,
                                    ',',
                                    1,
                                    1) - 1)) AS item_sku,
               NULL AS bank_account_name,
               --modified by tingwei.liang 20230621
               --NULL AS reference,
               (CASE WHEN cre.event_source in ('PO', 'TO')
                THEN cre.SOURCE_DOC_NUMBER
                ELSE ''
                END) AS reference,
               --end modified by tingwei.liang 20230621
               NULL AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               to_char(cre.TRANSACTION_DATE + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                                 1,
                                                                 3)),
                                                0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data                   gld,
               cmr_rcv_events                 cre,
               egp_system_items_vl            item,
               inv_organization_definitions_v org
         WHERE gld.subledger_name = 'Receipt Accounting'
           AND gld.source_id_int_1 = cre.accounting_event_id(+)
           AND cre.inventory_item_id = item.inventory_item_id(+)
           AND cre.inventory_org_id = item.organization_id(+)
           AND cre.inventory_org_id = org.organization_id(+)
        --AND gld.journal_batch_name = 'Receipt Accounting A 13857908000001 13857915 3 N'
        --AND gld.journal_header_name LIKE '%Jan-21 Invoice Price Adjust%041%'
        ----------------Receivables(Invoices)----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               to_char(ct.trx_number) AS txn_number,
               to_char(hca.account_number) AS party_number,
               to_char(hp.party_name) AS party_name,
               NULL AS coupa_po_number,
               NULL AS project_sku,
               NULL AS asset_number,
               NULL AS asset_category,
               NULL AS inventory_org,
               NULL AS item_number,
               NULL AS item_sku,
               NULL AS bank_account_name,
               NULL AS reference,
               NULL AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               to_char(ct.TRX_DATE + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                                 1,
                                                                 3)),
                                                0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data        gld,
               ra_customer_trx_all ct,
               hz_cust_accounts    hca,
               hz_parties          hp
         WHERE gld.subledger_name = 'Receivables'
           AND gld.entity_code IN ('TRANSACTIONS')
           AND gld.source_id_int_1 = ct.customer_trx_id(+)
           AND ct.bill_to_customer_id = hca.cust_account_id(+)
           AND hca.party_id = hp.party_id(+)
        --AND gld.journal_batch_name = 'Receivables A 13819197000001 13819197 N'
        --AND gld.journal_header_name LIKE '%Jan-21 Sales Invoices%041%'
        ----------------Receivables(Adjustment)----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               to_char(ct.trx_number) AS txn_number,
               to_char(hca.account_number) AS party_number,
               to_char(hp.party_name) AS party_name,
               NULL AS coupa_po_number,
               NULL AS project_sku,
               NULL AS asset_number,
               NULL AS asset_category,
               NULL AS inventory_org,
               NULL AS item_number,
               NULL AS item_sku,
               NULL AS bank_account_name,
               NULL AS reference,
               NULL AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               to_char(ct.TRX_DATE + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                                 1,
                                                                 3)),
                                                0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data        gld,
               ar_adjustments_all  ad,
               ra_customer_trx_all ct,
               hz_cust_accounts    hca,
               hz_parties          hp
         WHERE gld.subledger_name = 'Receivables'
           AND gld.entity_code IN ('ADJUSTMENTS')
           AND gld.source_id_int_1 = ad.adjustment_id(+)
           AND ad.customer_trx_id = ct.customer_trx_id(+)
           AND ct.bill_to_customer_id = hca.cust_account_id(+)
           AND hca.party_id = hp.party_id(+)
        --AND gld.journal_batch_name = 'Receivables A 13819197000001 13819197 N'
        --AND gld.journal_header_name LIKE '%Jan-21 Sales Invoices%041%'
        ----------------Receivables(Receipts)----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               to_char(cr.receipt_number) AS txn_number,
               to_char(hca.account_number) AS party_number,
               to_char(hp.party_name) AS party_name,
               NULL AS coupa_po_number,
               NULL AS project_sku,
               NULL AS asset_number,
               NULL AS asset_category,
               NULL AS inventory_org,
               NULL AS item_number,
               NULL AS item_sku,
               NULL AS bank_account_name,
               NULL AS reference,
               NULL AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               to_char(cr.RECEIPT_DATE + nvl(to_number(substr(tz_offset(fnd_profile.value('FND_TIMEZONE')),
                                                                 1,
                                                                 3)),
                                                0) / 24,
               'DD-fmMON-YYYY',
               'NLS_DATE_LANGUAGE=AMERICAN') as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data           gld,
               ar_cash_receipts_all   cr,
               hz_cust_site_uses_all  hcsu,
               hz_cust_acct_sites_all hcas,
               hz_cust_accounts       hca,
               hz_parties             hp
         WHERE gld.subledger_name = 'Receivables'
           AND gld.entity_code IN ('RECEIPTS',
                                   'MISC_RECP_CREATE')
           AND gld.source_id_int_1 = cr.cash_receipt_id(+)
           AND cr.customer_site_use_id = hcsu.site_use_id(+)
           AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id(+)
           AND hcas.cust_account_id = hca.cust_account_id(+)
           AND hca.party_id = hp.party_id(+)
        --AND gld.journal_batch_name = 'Receivables A 13819206000001 13819206 N'
        --AND gld.journal_header_name LIKE '%Jan-21 Receipts%041%'
        ----------------Others----------------
        UNION ALL
        SELECT gld.ledger_name,
               (gld.journal_batch_id || '-' || gld.journal_header_id || '-' || gld.journal_line_num) AS journal_unique_reference,
               gld.journal_batch_name,
               gld.journal_header_name,
               gld.journal_source,
               gld.journal_category,
               gld.accounting_period,
               gld.journal_line_num,
               gld.entered_currency,
               gld.entered_amount,
               gld.accounted_currency,
               gld.accounted_amount,
               gld.journal_line_description,
               gld.company,
               gld.cost_center,
               gld.account,
               gld.sub_category,
               gld.party,
               gld.channel,
               gld.region,
               gld.intercompany,
               gld.project,
               gld.spare1,
               gld.spare2,
               gld.spare3,
               gld.account_name,
               gld.posting_status,
               gld.subledger_name,
               gld.event_class,
               gld.event_type,
               gld.accounting_class,
               gld.transaction_number,
               gld.sl_journal_entered_amount,
               gld.sl_journal_accounted_amount,
               gld.sl_line_description,
               gld.distribution_entered_amount,
               gld.distribution_accounted_amount,
               gld.je_from_sla_flag,
               gld.accounting_date,
               gld.posted_date,
               NULL                              AS txn_number,
               NULL                              AS party_number,
               NULL                              AS party_name,
               NULL                              AS coupa_po_number,
               NULL                              AS project_sku,
               NULL                              AS asset_number,
               NULL                              AS asset_category,
               NULL                              AS inventory_org,
               NULL                              AS item_number,
               NULL                              AS item_sku,
               NULL                              AS bank_account_name,
               NULL                              AS reference,
               NULL                              AS description,
               gld.parent_account,
               gld.parent_account_desc,
               gld.journal_created_by,
               --added by tingwei.liang 20230621
               null as transaction_date
               --end added by tingwei.liang 20230621
          FROM gl_main_data gld
         WHERE gld.subledger_name IS NULL)
/*WHERE (sl_journal_entered_amount <> 0 OR sl_journal_accounted_amount <> 0)
AND (distribution_entered_amount <> 0 OR distribution_accounted_amount <> 0)*/
 ORDER BY ledger_name,
          journal_unique_reference,
          journal_batch_name,
          journal_header_name,
          journal_source,
          journal_category,
          accounting_period,
          journal_line_num