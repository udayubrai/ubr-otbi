-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, AP_TERMS, FND_CURRENCIES_VL, FND_LOOKUP_VALUES_VL, FND_VS_TYPED_VALUES_VL, GL_CODE_COMBINATIONS, HZ_PARTIES, PO_HEADERS_ALL, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V
-- PARAMS  : :P_AS_OF_DATE, :P_BU_ID, :P_SUPPLIER_NO_FROM, :P_SUPPLIER_NO_TO, :P_TRANSACTION_SOURCE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 527.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 'Y' AS link_flag,
       t.supplier_no,
       t.supplier_no AS supplier_no_sum,
       t.ap_status,
       t.supplier_name,
       t.vendor_site_code,-- Supplier Site added by zhoug@hand 2021/11/4
       t.transaction_source,
       t.transaction_source_code,
       t.transaction_no,
       t.transaction_date,
       t.payable_accounting,
       t.account_descrp,
       t.currency,
       t.invoice_amount,--add by zhoug@hand 2021/09/16
       t.pay_group_lookup_code,--add by zhoug@hand 2021/10/15
       t.exchange_rate,
       t.balance_amount_enter,
       t.balance_amount_enter_num,       
       t.balance_amount_account,
       t.i_or_e,
       t.txn_date,
       t.awt_flag,
       t.due_date,
       t.date_diff,
       --Modified by zhoug@hand 2021/10/10 begin change 30to31 60to61 ...
       (CASE
         WHEN t.date_diff < 0 THEN
          t.balance_amount_account
         ELSE
          NULL
       END) AS current_over_due,
       (CASE
         WHEN t.date_diff >= 0
              AND t.date_diff < 31 THEN
          t.balance_amount_account
         ELSE
          NULL
       END) AS one_month_over_due,
       (CASE
         WHEN t.date_diff >= 31
              AND t.date_diff < 61 THEN
          t.balance_amount_account
         ELSE
          NULL
       END) AS two_month_over_due,
       (CASE
         WHEN t.date_diff >= 61
              AND t.date_diff < 91 THEN
          t.balance_amount_account
         ELSE
          NULL
       END) AS three_month_over_due,
       (CASE
         WHEN t.date_diff >= 91 THEN
          t.balance_amount_account
         ELSE
          NULL
       END) AS over_three_month_over_due,
       --added by zhoug@hand 2021/09/16 begin
       (CASE
         WHEN t.date_diff >= 91
              AND t.date_diff < 181 THEN
          t.balance_amount_account
         ELSE
          NULL
       END) AS half_year_over_due,
       (CASE
         WHEN t.date_diff >= 181
              AND t.date_diff < 361 THEN
          t.balance_amount_account
         ELSE
          NULL
       END) AS one_year_over_due,
       (CASE
         WHEN t.date_diff >= 361
              AND t.date_diff < 721 THEN
          t.balance_amount_account
         ELSE
          NULL
       END) AS two_year_over_due,
       (CASE
         WHEN t.date_diff >= 721 THEN
          t.balance_amount_account
         ELSE
          NULL
       END) AS over_two_year_over_due,
       --added by zhoug@hand 2021/09/16 end
       --Modified by zhoug@hand 2021/10/10 end
       -- added by xiaofeng.he @20190829
       t.po_number,
       t.pay_term
-- end add
  FROM (
        --Others
        SELECT nvl(pv.segment1,
                    hp.party_number) AS supplier_no, --?  Supplier NO.
                nvl(pv.vendor_name,
                    hp.party_name) AS supplier_name, --? Supplier Name
                pssv.vendor_site_code AS vendor_site_code,-- Supplier Site added by zhoug@hand 2021/11/4
                ai.wfapproval_status ap_status,
                flv.lookup_code AS transaction_source_code,
                flv.meaning AS transaction_source, --?  Transaction Source
                ai.invoice_num AS transaction_no, --? Transaction NO.
                to_char(ai.invoice_date,
                        'yyyy-MM-dd') AS transaction_date, --? Transaction Date
                gcc.segment1 || '.' || gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' ||
                gcc.segment7 || '.' || gcc.segment8 || '.' || gcc.segment9 || '.' || gcc.segment10 || '.' || gcc.segment11 || '.' || gcc.segment12 AS payable_accounting, --?  Payable Accounting
                (SELECT DISTINCT fvtv.description
                   FROM fnd_vs_typed_values_vl fvtv
                  WHERE fvtv.value = gcc.segment3
                    AND fvtv.value_set_code = 'Account SN_JP_Ledger'
                    AND rownum = 1) AS account_descrp, --? Account Descrp
                ai.invoice_currency_code AS currency, --?  Currency
                round(ai.invoice_amount,2) AS invoice_amount,--add by zhoug@hand 2021/09/16
                ai.AMOUNT_PAID as AMOUNT_PAID,--add by Tianyu.ye 2023/03/17
                ai.pay_group_lookup_code AS pay_group_lookup_code,--add by zhoug@hand 2021/10/15
                ai.exchange_rate AS exchange_rate, --?  Exchange Rate
                /*to_char(ai.invoice_amount,
                        decode((SELECT nvl(fc.precision, 2)
                                 FROM fusion.fnd_currencies_vl fc
                                WHERE fc.currency_code =
                                      ai.invoice_currency_code
                                  AND fc.enabled_flag = 'Y'),
                               0,
                               'FM999,999,999,999,999,990',
                               1,
                               'FM999,999,999,999,999,990.0',
                               2,
                               'FM999,999,999,999,999,990.00',
                               3,
                               'FM999,999,999,999,999,990.000',
                               4,
                               'FM999,999,999,999,999,990.0000',
                               5,
                               'FM999,999,999,999,999,990.00000',
                               6,
                               'FM999,999,999,999,999,990.000000',
                               7,
                               'FM999,999,999,999,999,990.0000000',
                               8,
                               'FM999,999,999,999,990.00000000',
                               'FM999,999,999,999,990.00')) AS original_amount_enter, --?  Original Amount in Foreign Currency
                round((CASE
                        WHEN ai.invoice_currency_code = 'JPY' THEN
                         ai.invoice_amount
                        ELSE
                         ai.invoice_amount * nvl(ai.exchange_rate, 1)
                      END)) AS original_amount_account, --? Original Amount in Functional Currency*/
                round((decode(awt_flag,
                        'Y',
                        amount_applicable_to_discount,
                        nvl(ai.invoice_amount,
                            0)) -
                --Modified by guiming.chen 07/07/2018 start  修改 as of date 逻辑为动态获取核销数据
                decode(flv.lookup_code,
                        'PREPAYMENT',
                        0,
                        nvl((SELECT SUM(nvl(app.amount,
                                           0)) AS amount
                              FROM ap_invoice_payments_all app
                             WHERE ai.invoice_id = app.invoice_id
                               AND (app.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                            0))
                
                + decode(flv.lookup_code,
                          'PREPAYMENT',
                          nvl((SELECT SUM(nvl(aid1.amount,
                                             0)) AS amount
                                FROM ap_invoice_distributions_all aid1,
                                     ap_invoice_distributions_all aid
                               WHERE aid.invoice_id = ai.invoice_id
                                 AND aid.invoice_distribution_id = aid1.prepay_distribution_id
                                 AND aid1.line_type_lookup_code = 'PREPAY'
                                 AND (aid1.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                              0),
                          nvl((SELECT SUM(nvl(aid.amount,
                                             0)) AS amount
                                FROM ap_invoice_distributions_all aid
                               WHERE aid.invoice_id = ai.invoice_id
                                    /* AND nvl(aid.reversal_flag, 'N') != 'Y'
                                    AND aid.amount < 0*/
                                 AND aid.line_type_lookup_code = 'PREPAY'
                                 AND (aid.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                              0))
                
                /*   nvl(ai.amount_paid, 0)*/
                --Modified by guiming.chen 07/07/2018 end
                
                ) /** decode(flv.lookup_code,
                           'PREPAYMENT',
                           -1,
                           1)*/,2) AS balance_amount_enter_num,
                to_char(round((decode(awt_flag,
                                'Y',
                                amount_applicable_to_discount,
                                nvl(ai.invoice_amount,
                                    0)) -
                        --Modified by guiming.chen 07/07/2018 start  修改 as of date 逻辑为动态获取核销数据
                        decode(flv.lookup_code,
                                'PREPAYMENT',
                                0,
                                nvl((SELECT SUM(nvl(app.amount,
                                                   0)) AS amount
                                      FROM ap_invoice_payments_all app
                                     WHERE ai.invoice_id = app.invoice_id
                                       AND (app.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                    0))
                        
                        + decode(flv.lookup_code,
                                  'PREPAYMENT',
                                  nvl((SELECT SUM(nvl(aid1.amount,
                                                     0)) AS amount
                                        FROM ap_invoice_distributions_all aid1,
                                             ap_invoice_distributions_all aid
                                       WHERE aid.invoice_id = ai.invoice_id
                                         AND aid.invoice_distribution_id = aid1.prepay_distribution_id
                                         AND aid1.line_type_lookup_code = 'PREPAY'
                                         AND (aid1.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                      0),
                                  nvl((SELECT SUM(nvl(aid.amount,
                                                     0)) AS amount
                                        FROM ap_invoice_distributions_all aid
                                       WHERE aid.invoice_id = ai.invoice_id
                                            /* AND nvl(aid.reversal_flag, 'N') != 'Y'
                                            AND aid.amount < 0*/
                                         AND aid.line_type_lookup_code = 'PREPAY'
                                         AND (aid.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                      0))
                        
                        /*   nvl(ai.amount_paid, 0)*/
                        --Modified by guiming.chen 07/07/2018 end
                        ) /** decode(flv.lookup_code,
                                   'PREPAYMENT',
                                   -1,
                                   1)*/,2),
                        decode((SELECT nvl(fc.precision,
                                          2)
                                 FROM fusion.fnd_currencies_vl fc
                                WHERE fc.currency_code = ai.invoice_currency_code
                                  AND fc.enabled_flag = 'Y'),
                               0,
                               'FM999,999,999,999,999,990',
                               1,
                               'FM999,999,999,999,999,990.0',
                               2,
                               'FM999,999,999,999,999,990.00',
                               3,
                               'FM999,999,999,999,999,990.000',
                               4,
                               'FM999,999,999,999,999,990.0000',
                               5,
                               'FM999,999,999,999,999,990.00000',
                               6,
                               'FM999,999,999,999,999,990.000000',
                               7,
                               'FM999,999,999,999,999,990.0000000',
                               8,
                               'FM999,999,999,999,999,990.00000000',
                               'FM999,999,999,999,999,990.00')) AS balance_amount_enter, --? Balance Amount in Foreign Currency
                
                round((CASE
                        WHEN ai.invoice_currency_code = 'JPY' THEN
                         (decode(awt_flag,
                                 'Y',
                                 amount_applicable_to_discount,
                                 nvl(ai.invoice_amount,
                                     0)) -
                         --Modified by guiming.chen 07/07/2018 start  修改 as of date 逻辑为动态获取核销数据
                         decode(flv.lookup_code,
                                 'PREPAYMENT',
                                 0,
                                 nvl((SELECT SUM(nvl(app.amount,
                                                    0)) AS amount
                                       FROM ap_invoice_payments_all app
                                      WHERE ai.invoice_id = app.invoice_id
                                        AND (app.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                     0))
                         
                         + decode(flv.lookup_code,
                                   'PREPAYMENT',
                                   nvl((SELECT SUM(nvl(aid1.amount,
                                                      0)) AS amount
                                         FROM ap_invoice_distributions_all aid1,
                                              ap_invoice_distributions_all aid
                                        WHERE aid.invoice_id = ai.invoice_id
                                          AND aid.invoice_distribution_id = aid1.prepay_distribution_id
                                          AND aid1.line_type_lookup_code = 'PREPAY'
                                          AND (aid1.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                       0),
                                   nvl((SELECT SUM(nvl(aid.amount,
                                                      0)) AS amount
                                         FROM ap_invoice_distributions_all aid
                                        WHERE aid.invoice_id = ai.invoice_id
                                             /* AND nvl(aid.reversal_flag, 'N') != 'Y'
                                             AND aid.amount < 0*/
                                          AND aid.line_type_lookup_code = 'PREPAY'
                                          AND (aid.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                       0))
                         
                         /*   nvl(ai.amount_paid, 0)*/
                         --Modified by guiming.chen 07/07/2018 end
                         )
                        ELSE
                         (decode(awt_flag,
                                 'Y',
                                 amount_applicable_to_discount,
                                 nvl(ai.invoice_amount,
                                     0)) -
                         --Modified by guiming.chen 07/07/2018 start  修改 as of date 逻辑为动态获取核销数据
                         decode(flv.lookup_code,
                                 'PREPAYMENT',
                                 0,
                                 nvl((SELECT SUM(nvl(app.amount,
                                                    0)) AS amount
                                       FROM ap_invoice_payments_all app
                                      WHERE ai.invoice_id = app.invoice_id
                                        AND (app.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                     0))
                         
                         + decode(flv.lookup_code,
                                   'PREPAYMENT',
                                   nvl((SELECT SUM(nvl(aid1.amount,
                                                      0)) AS amount
                                         FROM ap_invoice_distributions_all aid1,
                                              ap_invoice_distributions_all aid
                                        WHERE aid.invoice_id = ai.invoice_id
                                          AND aid.invoice_distribution_id = aid1.prepay_distribution_id
                                          AND aid1.line_type_lookup_code = 'PREPAY'
                                          AND (aid1.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                       0),
                                   nvl((SELECT SUM(nvl(aid.amount,
                                                      0)) AS amount
                                         FROM ap_invoice_distributions_all aid
                                        WHERE aid.invoice_id = ai.invoice_id
                                             /* AND nvl(aid.reversal_flag, 'N') != 'Y'
                                             AND aid.amount < 0*/
                                          AND aid.line_type_lookup_code = 'PREPAY'
                                          AND (aid.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                       0))
                         
                         /*   nvl(ai.amount_paid, 0)*/
                         --Modified by guiming.chen 07/07/2018 end
                         ) * nvl(ai.exchange_rate,
                                 1)
                      END),2) * decode(flv.lookup_code,
                                     'PREPAYMENT',
                                     -1,
                                     1) AS balance_amount_account_old, --?  Balance Amount in Functional Currency
                                     --Modified by Tianyu.ye 2023/03/17
                                     round((ai.invoice_amount-nvl((SELECT SUM(nvl(app.amount,
                                                    0)) AS amount
                                       FROM ap_invoice_payments_all app
                                      WHERE ai.invoice_id = app.invoice_id
                                        AND (app.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                     0))*nvl(ai.exchange_rate,1),2) as balance_amount_account,
                decode(pv.vendor_type_lookup_code,
                       'INTERNAL SUPPLIER',
                       'Internal',
                       'External') AS i_or_e,
                to_char(ai.gl_date,'yyyy-MM-dd') AS txn_date, --modifed by Twinkle@2018-06-13 需求变更，原来为invoice_date --modifed by zhoug@hand 2021/10/10 add to_char
                ai.description AS description,
                awt_flag,
                
                --new
                to_char((SELECT aps.due_date
                          FROM ap_payment_schedules_all aps
                         WHERE aps.invoice_id = ai.invoice_id
                           AND rownum <= 1),
                        'yyyy-MM-dd') AS due_date,
                ceil(-1 * (to_date(to_char((SELECT aps.due_date
                                             FROM ap_payment_schedules_all aps
                                            WHERE aps.invoice_id = ai.invoice_id
                                              AND rownum <= 1),
                                           'yyyy-MM-dd HH:mm:ss'),
                                   'yyyy-mm-dd hh24-mi-ss') - to_date(to_char(:p_as_of_date,
                                                                                    'yyyy-MM-dd HH:mm:ss'),
                                                                            'yyyy-mm-dd hh24-mi-ss'))) AS date_diff,
                -- added by xiaofeng.he @20190829
                
                (SELECT listagg(pha.segment1,
                                '/') within GROUP(ORDER BY pha.segment1)
                   FROM po_headers_all       pha,
                        ap_invoice_lines_all aila
                  WHERE aila.po_header_id = pha.po_header_id
                    AND aila.invoice_id = ai.invoice_id
                    AND aila.line_type_lookup_code = 'ITEM') AS po_number,
                at.name AS pay_term
        -- end add
          FROM ap_invoices_all      ai,
                poz_suppliers_v      pv,
                poz_supplier_sites_v      pssv,
                hz_parties           hp,
                fnd_lookup_values_vl flv,
                --fnd_lookup_values_vl flv2,
                gl_code_combinations gcc,
                -- added by xiaofeng.he @20190829
                -- po_headers_all pha,
                ap_terms at
        -- end add
         WHERE ai.vendor_id = pv.vendor_id(+)
           AND ai.vendor_site_id = pssv.vendor_site_id(+)
           AND ai.party_id = hp.party_id(+)
           AND ai.invoice_type_lookup_code = flv.lookup_code(+)
           AND flv.lookup_type(+) = 'INVOICE TYPE'
              --AND flv2.lookup_type(+) = 'PREPAY STATUS'
           AND ai.accts_pay_code_combination_id = gcc.code_combination_id(+)
              -- added by xiaofeng.he @20190829
              -- AND ai.po_header_id = pha.po_header_id(+)
           AND ai.terms_id = at.term_id(+)
              -- end add
              
              /*AND ap_invoices_pkg.get_approval_status(ai.invoice_id,
                                                  ai.invoice_amount,
                                                  ai.payment_status_flag,
                                                  ai.invoice_type_lookup_code) =
              'APPROVED'*/
           AND ai.wfapproval_status IN ('WFAPPROVED',
                                        'NOT REQUIRED',
                                        'MANUALLY APPROVED')
           AND ((
               --Modified by guiming.chen 08/01/2018 start  修改限制付清状态，由as of date 获取当时的余额
               --  AND ai.payment_status_flag IN ('N', 'P')
                (decode(ai.awt_flag,
                         'Y',
                         ai.amount_applicable_to_discount,
                         nvl(ai.invoice_amount,
                             0)) - nvl((SELECT SUM(nvl(app.amount,
                                                        0)) AS amount
                                           FROM ap_invoice_payments_all app
                                          WHERE ai.invoice_id = app.invoice_id
                                            AND (app.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                         0) + nvl((SELECT SUM(nvl(aid.amount,
                                                                   0)) AS amount
                                                      FROM ap_invoice_distributions_all aid
                                                     WHERE aid.invoice_id = ai.invoice_id
                                                          /* AND nvl(aid.reversal_flag, 'N') != 'Y'
                                                          AND aid.amount < 0*/
                                                       AND aid.line_type_lookup_code = 'PREPAY'
                                                       AND (aid.accounting_date <= :p_as_of_date OR :p_as_of_date IS NULL)),
                                                    0)) <> 0
               --Modified by guiming.chen 08/01/2018 end
                AND ai.invoice_type_lookup_code <> 'PREPAYMENT' AND ai.approval_status = 'APPROVED') OR
               (ai.invoice_type_lookup_code = 'PREPAYMENT' /*AND ai.payment_status_flag = 'Y' AND ai.approval_status = 'AVAILABLE'*/))
              
           AND flv.lookup_code IN ('STANDARD',
                                   'DEBIT',
                                   'CREDIT',
                                   'PAYMENT REQUEST',
                                   'AWT',
                                   'PREPAYMENT')
              -----------------parameters----------------
           AND (ai.org_id = :p_bu_id OR :p_bu_id IS NULL)
        
        ) t
 WHERE (t.supplier_no >= :p_supplier_no_from OR :p_supplier_no_from IS NULL)
   AND (t.supplier_no <= :p_supplier_no_to OR :p_supplier_no_to IS NULL)
   AND (t.transaction_source_code IN (:p_transaction_source) OR least(:p_transaction_source) IS NULL)
      --   AND (t.i_or_e = :p_i_or_e OR :p_i_or_e IS NULL) QF去掉这个参数
   AND (to_date(t.txn_date,'yyyy-MM-dd') <= :p_as_of_date OR :p_as_of_date IS NULL) --Modified by zhoug@hand 2021/10/15 add to_date
   and t.balance_amount_account <> 0
--and t.transaction_no='PVK2019431R1'
 ORDER BY t.supplier_no,
          t.transaction_no