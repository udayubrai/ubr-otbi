-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, AP_TERMS, FND_CURRENCIES_VL, FND_LOOKUP_VALUES_VL, FND_VS_TYPED_VALUES_VL, FUN_BU_PERF_V, GL_CODE_COMBINATIONS, HZ_PARTIES, POZ_SUPPLIERS_V, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_LOOKUPS
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 461.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH DIST_Amount AS
  (
    SELECT
      /*+ qb_name(SubledgerJournalDistributionPVO) */
      XDL.AE_HEADER_ID
      , XDL.REF_AE_HEADER_ID
      , XDL.SOURCE_DISTRIBUTION_ID_NUM_1
      , XDL.SOURCE_DISTRIBUTION_TYPE
      , XDL.TEMP_LINE_NUM
      , XDL.UNROUNDED_ACCOUNTED_CR
      , XDL.UNROUNDED_ACCOUNTED_DR
      , XAL.ACCOUNTING_CLASS_CODE
    FROM
      XLA_DISTRIBUTION_LINKS XDL
      , XLA_AE_LINES XAL
    WHERE
      (
        XDL.AE_HEADER_ID            = XAL.AE_HEADER_ID
      AND XDL.AE_LINE_NUM           = XAL.AE_LINE_NUM
      AND XDL.APPLICATION_ID        = XAL.APPLICATION_ID)
    AND XAL.CODE_COMBINATION_ID     <> -1
    AND XDL.SOURCE_DISTRIBUTION_TYPE= 'AP_INV_DIST' )
  , Invoice_Details AS
  (
    SELECT
      AIDA.INVOICE_DISTRIBUTION_ID
      , AIA.INVOICE_CURRENCY_CODE
      , AIA.INVOICE_ID
      , AIA.INVOICE_NUM
      -- , ('AP_INV_DIST') AS SOURCEDISTRIBUTIONTYPE
    FROM
      AP_INVOICE_DISTRIBUTIONS_ALL AIDA
      , AP_INVOICE_LINES_ALL AILA
      , AP_INVOICES_ALL AIA
      , FUN_BU_PERF_V BusinessUnit
    WHERE
      AIDA.INVOICE_ID            = AILA.INVOICE_ID
    AND AIDA.INVOICE_LINE_NUMBER = AILA.LINE_NUMBER
    AND AILA.INVOICE_ID          = AIA.INVOICE_ID
    AND AIDA.ORG_ID              = BusinessUnit.BU_ID )
  , CLASS_CODE AS
  (
    SELECT
      LookupPEO.LOOKUP_CODE
      , LookupPEO.LOOKUP_TYPE
      , LookupPEO.MEANING
    FROM
      XLA_LOOKUPS LookupPEO
    WHERE
      LookupPEO.LOOKUP_TYPE = 'XLA_ACCOUNTING_CLASS')
  , AMOUNT_DEATILS AS
  (
    SELECT
      SUM(UNROUNDED_ACCOUNTED_CR) ACC_CR
      , SUM(UNROUNDED_ACCOUNTED_DR) ACC_DR
      -- , CURRENCY_CODE
      -- , MEANING
      , INVOICE_ID
    FROM
      DIST_Amount
      , Invoice_Details
      -- , CLASS_CODE
    WHERE
      1                                         =1
    AND Invoice_Details.INVOICE_DISTRIBUTION_ID = DIST_Amount.SOURCE_DISTRIBUTION_ID_NUM_1(+)
    -- AND DIST_Amount.ACCOUNTING_CLASS_CODE       = CLASS_CODE.LOOKUP_CODE(                  +)
    GROUP BY
      -- CURRENCY_CODE
      -- , MEANING
      INVOICE_ID )
-- select * from AMOUNT_DEATILS
SELECT
  T.Company
  , T.Company_Code
  , T.Account_Code
  , T.Account
  , t.supplier_no
  -- , t.ap_status
  , t.supplier_name
  -- , t.transaction_source
  -- , t.transaction_source_code
  -- , t.transaction_no
  -- , t.transaction_date
  , t.payable_accounting
  , t.account_descrp
  , t.currency
  -- , t.exchange_rate
  , t.balance_amount_enter_num
  , t.balance_amount_account
  -- , t.i_or_e
  -- , t.txn_date
  -- , t.awt_flag
  -- , t.due_date
  -- , t.date_diff
  , (
    CASE
    WHEN
      t.date_diff < 0
    THEN
      t.balance_amount_account
    ELSE
      NULL
    END) AS current_over_due
  , (
    CASE
    WHEN
      t.date_diff     >= 0
      AND t.date_diff < 30
    THEN
      t.balance_amount_account
    ELSE
      NULL
    END) AS one_month_over_due
  , (
    CASE
    WHEN
      t.date_diff     >= 30
      AND t.date_diff < 60
    THEN
      t.balance_amount_account
    ELSE
      NULL
    END) AS two_month_over_due
  , (
    CASE
    WHEN
      t.date_diff     >= 60
      AND t.date_diff < 90
    THEN
      t.balance_amount_account
    ELSE
      NULL
    END) AS three_month_over_due
  , (
    CASE
    WHEN
      t.date_diff >= 90
    THEN
      t.balance_amount_account
    ELSE
      NULL
    END) AS over_three_month_over_due
  -- added by xiaofeng.he @20190829
  -- t.po_number,
  -- t.pay_term
  -- end add
  , T.ACC_CR
  , T.ACC_DR
FROM
  (
    SELECT
      nvl(pv.segment1, hp.party_number)        AS supplier_no
      , nvl(pv.vendor_name, hp.party_name)     AS supplier_name
      , ai.wfapproval_status                   AS ap_status
      , flv.lookup_code                        AS transaction_source_code
      , flv.meaning                            AS transaction_source
      , ai.invoice_num                         AS transaction_no
      , to_char(ai.invoice_date, 'YYYY/MM/DD') AS transaction_date
      , --?  Payable Accounting
      (
        SELECT DISTINCT
          fvtv.description
        FROM
          fnd_vs_typed_values_vl fvtv
        WHERE
          fvtv.value            = gcc.segment3
        AND fvtv.value_set_code = 'Account SN_JP_Ledger'
        AND rownum              = 1) AS account_descrp
      , --? Account Descrp
      ai.invoice_currency_code AS currency
      , --?  Currency
      ai.exchange_rate AS exchange_rate
        , (decode(awt_flag
        , 'Y', amount_applicable_to_discount
          , nvl(ai.invoice_amount, 0)) -
      --Modified by guiming.chen 07/07/2018 start  ?? as of date ???????????
      decode(flv.lookup_code
        , 'PREPAYMENT', 0
          , nvl(
            (
              SELECT
                SUM(nvl(app.amount, 0)) AS amount
              FROM
                ap_invoice_payments_all app
              WHERE
                ai.invoice_id = app.invoice_id
              AND (
                  app.accounting_date <= :p_as_of_date
                OR :p_as_of_date IS NULL)), 0)) + decode(flv.lookup_code
        , 'PREPAYMENT', nvl(
          (
            SELECT
              SUM(nvl(aid1.amount, 0)) AS amount
            FROM
              ap_invoice_distributions_all aid1
              , ap_invoice_distributions_all aid
            WHERE
              aid.invoice_id                = ai.invoice_id
            AND aid.invoice_distribution_id = aid1.prepay_distribution_id
            AND aid1.line_type_lookup_code  = 'PREPAY'
            AND (
                aid1.accounting_date <= :p_as_of_date
              OR :p_as_of_date IS NULL)), 0)
          , nvl(
            (
              SELECT
                SUM(nvl(aid.amount, 0)) AS amount
              FROM
                ap_invoice_distributions_all aid
              WHERE
                aid.invoice_id = ai.invoice_id
                /* AND nvl(aid.reversal_flag, 'N') != 'Y'
                AND aid.amount < 0*/
              AND aid.line_type_lookup_code = 'PREPAY'
              AND (
                  aid.accounting_date <= :p_as_of_date
                OR :p_as_of_date IS NULL)), 0))
      /*   nvl(ai.amount_paid, 0)*/
      --Modified by guiming.chen 07/07/2018 end
      ) * decode(flv.lookup_code
        , 'PREPAYMENT', -1
          , 1) AS balance_amount_enter_num
        , to_char((decode(awt_flag
        , 'Y', amount_applicable_to_discount
          , nvl(ai.invoice_amount, 0)) -
      --Modified by guiming.chen 07/07/2018 start  ?? as of date ???????????
      decode(flv.lookup_code
        , 'PREPAYMENT', 0
          , nvl(
            (
              SELECT
                SUM(nvl(app.amount, 0)) AS amount
              FROM
                ap_invoice_payments_all app
              WHERE
                ai.invoice_id = app.invoice_id
              AND (
                  app.accounting_date <= :p_as_of_date
                OR :p_as_of_date IS NULL)), 0)) + decode(flv.lookup_code
        , 'PREPAYMENT', nvl(
          (
            SELECT
              SUM(nvl(aid1.amount, 0)) AS amount
            FROM
              ap_invoice_distributions_all aid1
              , ap_invoice_distributions_all aid
            WHERE
              aid.invoice_id                = ai.invoice_id
            AND aid.invoice_distribution_id = aid1.prepay_distribution_id
            AND aid1.line_type_lookup_code  = 'PREPAY'
            AND (
                aid1.accounting_date <= :p_as_of_date
              OR :p_as_of_date IS NULL)), 0)
          , nvl(
            (
              SELECT
                SUM(nvl(aid.amount, 0)) AS amount
              FROM
                ap_invoice_distributions_all aid
              WHERE
                aid.invoice_id              = ai.invoice_id
              AND aid.line_type_lookup_code = 'PREPAY'
              AND (
                  aid.accounting_date <= :p_as_of_date
                OR :p_as_of_date IS NULL)), 0))
      --Modified by guiming.chen 07/07/2018 end
      ) * decode(flv.lookup_code
        , 'PREPAYMENT', -1
          , 1), decode(
        (
          SELECT
            nvl(fc.precision, 2)
          FROM
            fusion.fnd_currencies_vl fc
          WHERE
            fc.currency_code  = ai.invoice_currency_code
          AND fc.enabled_flag = 'Y')
                           , 0, 'FM999,999,999,999,999,990'
          , 1              , 'FM999,999,999,999,999,990.0'
            , 2            , 'FM999,999,999,999,999,990.00'
              , 3          , 'FM999,999,999,999,999,990.000'
                , 4        , 'FM999,999,999,999,999,990.0000'
                  , 5      , 'FM999,999,999,999,999,990.00000'
                    , 6    , 'FM999,999,999,999,999,990.000000'
                      , 7  , 'FM999,999,999,999,999,990.0000000'
                        , 8, 'FM999,999,999,999,999,990.00000000'
                          , 'FM999,999,999,999,999,990.00')) AS balance_amount_enter
      , --? Balance Amount in Foreign Currency
      round(
        (
          CASE
          WHEN
            ai.invoice_currency_code = 'JPY'
          THEN
            (decode(awt_flag
              , 'Y', amount_applicable_to_discount
                , nvl(ai.invoice_amount, 0)) -
            --Modified by guiming.chen 07/07/2018 start  ?? as of date ???????????
            decode(flv.lookup_code
              , 'PREPAYMENT', 0
                , nvl(
                  (
                    SELECT
                      SUM(nvl(app.amount, 0)) AS amount
                    FROM
                      ap_invoice_payments_all app
                    WHERE
                      ai.invoice_id = app.invoice_id
                    AND (
                        app.accounting_date <= :p_as_of_date
                      OR :p_as_of_date IS NULL)), 0)) + decode(flv.lookup_code
              , 'PREPAYMENT', nvl(
                (
                  SELECT
                    SUM(nvl(aid1.amount, 0)) AS amount
                  FROM
                    ap_invoice_distributions_all aid1
                    , ap_invoice_distributions_all aid
                  WHERE
                    aid.invoice_id                = ai.invoice_id
                  AND aid.invoice_distribution_id = aid1.prepay_distribution_id
                  AND aid1.line_type_lookup_code  = 'PREPAY'
                  AND (
                      aid1.accounting_date <= :p_as_of_date
                    OR :p_as_of_date IS NULL)), 0)
                , nvl(
                  (
                    SELECT
                      SUM(nvl(aid.amount, 0)) AS amount
                    FROM
                      ap_invoice_distributions_all aid
                    WHERE
                      aid.invoice_id = ai.invoice_id
                      /* AND nvl(aid.reversal_flag, 'N') != 'Y'
                      AND aid.amount < 0*/
                    AND aid.line_type_lookup_code = 'PREPAY'
                    AND (
                        aid.accounting_date <= :p_as_of_date
                      OR :p_as_of_date IS NULL)), 0)) )
          ELSE
            (decode(awt_flag
              , 'Y', amount_applicable_to_discount
                , nvl(ai.invoice_amount, 0)) - decode(flv.lookup_code
              , 'PREPAYMENT', 0
                , nvl(
                  (
                    SELECT
                      SUM(nvl(app.amount, 0)) AS amount
                    FROM
                      ap_invoice_payments_all app
                    WHERE
                      ai.invoice_id = app.invoice_id
                    AND (
                        app.accounting_date <= :p_as_of_date
                      OR :p_as_of_date IS NULL)), 0)) + decode(flv.lookup_code
              , 'PREPAYMENT', nvl(
                (
                  SELECT
                    SUM(nvl(aid1.amount, 0)) AS amount
                  FROM
                    ap_invoice_distributions_all aid1
                    , ap_invoice_distributions_all aid
                  WHERE
                    aid.invoice_id                = ai.invoice_id
                  AND aid.invoice_distribution_id = aid1.prepay_distribution_id
                  AND aid1.line_type_lookup_code  = 'PREPAY'
                  AND (
                      aid1.accounting_date <= :p_as_of_date
                    OR :p_as_of_date IS NULL)), 0)
                , nvl(
                  (
                    SELECT
                      SUM(nvl(aid.amount, 0)) AS amount
                    FROM
                      ap_invoice_distributions_all aid
                    WHERE
                      aid.invoice_id              = ai.invoice_id
                    AND aid.line_type_lookup_code = 'PREPAY'
                    AND (
                        aid.accounting_date <= :p_as_of_date
                      OR :p_as_of_date IS NULL)), 0)) ) * nvl(ai.exchange_rate, 1)
          END))                                         * decode(flv.lookup_code
        , 'PREPAYMENT', -1
          , 1) AS balance_amount_account
        , decode(pv.vendor_type_lookup_code
        , 'INTERNAL SUPPLIER', 'Internal'
          , 'External') AS i_or_e
      , ai.gl_date      AS txn_date
      , ai.description  AS description
      , awt_flag
      , to_char(
      (
        SELECT
          aps.due_date
        FROM
          ap_payment_schedules_all aps
        WHERE
          aps.invoice_id = ai.invoice_id
        AND rownum       <= 1), 'YYYY/MM/DD') AS due_date
      , ceil(-1 * (to_date(to_char(
      (
        SELECT
          aps.due_date
        FROM
          ap_payment_schedules_all aps
        WHERE
          aps.invoice_id = ai.invoice_id
        AND rownum       <= 1), 'yyyy-MM-dd HH:mm:ss'), 'yyyy-mm-dd hh24-mi-ss') - to_date(to_char(:p_as_of_date, 'yyyy-MM-dd HH:mm:ss'), 'yyyy-mm-dd hh24-mi-ss'))) AS date_diff
      , at.name                                                                                                                                                      AS pay_term
      , SUBSTR ( GL_FLEXFIELDS_PKG.GET_DESCRIPTION_SQL ( GCC.CHART_OF_ACCOUNTS_ID, 1, GCC.SEGMENT1 ), 1, 40 ) Company
      , gcc.segment1 Company_Code
      , gcc.segment3 Account_Code
      , SUBSTR ( GL_FLEXFIELDS_PKG.GET_DESCRIPTION_SQL ( GCC.CHART_OF_ACCOUNTS_ID, 3, GCC.SEGMENT3 ), 1, 40 ) Account
      , (gcc.segment1 || '.' || gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7 || '.' || gcc.segment8 || '.' || gcc.segment9 || '.' || gcc.segment10 || '.' || gcc.segment11 || '.' || gcc.segment12) AS payable_accounting
      , AD.ACC_CR
      , AD.ACC_DR
      -- , MEANING
    FROM
      ap_invoices_all ai
      , poz_suppliers_v pv
      , hz_parties hp
      , fnd_lookup_values_vl flv
      , gl_code_combinations gcc
      , ap_terms at
      , AMOUNT_DEATILS AD
    WHERE
      ai.vendor_id                                        = pv.vendor_id(                                 +)
    AND ai.party_id                                       = hp.party_id(                                  +)
    AND ai.invoice_type_lookup_code                       = flv.lookup_code(                              +)
    AND flv.lookup_type(                                                            +) = 'INVOICE TYPE'
    AND ai.accts_pay_code_combination_id                  = gcc.code_combination_id(+)
    AND ai.terms_id                                       = at.term_id(             +)
    AND AI.invoice_id                                     = AD.Invoice_id(          +)
    AND ai.wfapproval_status                                                        IN ('WFAPPROVED'
                                , 'NOT REQUIRED')
    AND (
        (
          (
            decode(ai.awt_flag
              , 'Y', ai.amount_applicable_to_discount
                , nvl(ai.invoice_amount, 0)) - nvl(
            (
              SELECT
                SUM(nvl(app.amount, 0)) AS amount
              FROM
                ap_invoice_payments_all app
              WHERE
                ai.invoice_id = app.invoice_id
              AND (
                  app.accounting_date <= :p_as_of_date
                OR :p_as_of_date IS NULL)), 0) + nvl(
            (
              SELECT
                SUM(nvl(aid.amount, 0)) AS amount
              FROM
                ap_invoice_distributions_all aid
              WHERE
                aid.invoice_id = ai.invoice_id
                /* AND nvl(aid.reversal_flag, 'N') != 'Y'
                AND aid.amount < 0*/
              AND aid.line_type_lookup_code = 'PREPAY'
              AND (
                  aid.accounting_date           <= :p_as_of_date
                OR :p_as_of_date IS NULL)), 0)) <> 0
          --Modified by guiming.chen 08/01/2018 end
        AND ai.invoice_type_lookup_code <> 'PREPAYMENT'
        AND ai.approval_status          = 'APPROVED')
      OR (
          ai.invoice_type_lookup_code = 'PREPAYMENT'
        AND ai.payment_status_flag    = 'Y'
        AND ai.approval_status        = 'AVAILABLE'))
    AND flv.lookup_code IN ('STANDARD'
                           , 'DEBIT'
                           , 'CREDIT'
                           , 'PAYMENT REQUEST'
                           , 'AWT'
                           , 'PREPAYMENT') ) t
WHERE
  1=1
AND (
    trunc(t.txn_date) <= :p_as_of_date
  OR :p_as_of_date IS NULL)
  --and t.transaction_no='PVK2019431R1'
-- ORDER BY
  -- t.supplier_no
