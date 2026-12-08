-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : FUN_FIN_BUSINESS_UNITS_V, GL_LEDGERS, GL_PERIODS, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_BU_NAME, :P_FIN_YEAR, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 20.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH
/* 1. Business unit -> ledger -> calendar, with data security */
bu_ledger AS
(
       SELECT
              /*+ MATERIALIZE */
              bu.bu_id
            , bu.bu_name
            , gl.ledger_id
            , gl.period_set_name
            , gl.accounted_period_type
       FROM   fun_fin_business_units_v bu
            , gl_ledgers               gl
       WHERE  bu.primary_ledger_id = gl.ledger_id
       AND    (
                bu.bu_id IN (:p_bu_name)
                OR COALESCE(:p_bu_name,NULL) IS NULL)
       -- AND EXISTS (SELECT 1
       -- FROM fun_user_role_data_asgnmnts fura
       -- WHERE fura.org_id    = bu.bu_id
       -- AND fura.user_guid = fnd_global.user_guid)
       -- AND    bu.bu_name IN (:p_bu_name)	   -- BU data security
),
/* 2. Selected accounting periods (ALL supported) */
sel_periods AS
(
       SELECT
              bl.bu_id
            , bL.bu_name
            , gp.period_name
            , gp.period_set_name
            , gp.start_date
            , gp.end_date
       FROM   bu_ledger  bl
            , gl_periods gp
       WHERE  gp.period_set_name        = bl.period_set_name
       AND    gp.period_type            = bl.accounted_period_type
       AND    gp.adjustment_period_flag = 'N'
              -- AND ('ALL' IN (:p_period) OR gp.period_name IN (:p_period))
       AND    (
                gp.period_name IN (:p_period)
                OR COALESCE(:p_period,NULL) IS NULL)
       AND    (
                :P_FIN_YEAR IS NULL
                OR EXISTS
                (
                       SELECT
                              1
                       FROM   GL_PERIODS GP
                       WHERE  GP.PERIOD_SET_NAME = 'CORPORATE'
                       AND    GP.PERIOD_NAME     = gp.PERIOD_NAME
                       AND    GP.FISCAL_YEAR IN (:P_FIN_YEAR) ) )) ,
cutoff AS
(
         SELECT
                  bu_id
                , MAX(end_date) AS cutoff_date
         FROM     sel_periods
         GROUP BY bu_id ),
/* 4. Accounting (GL) date of each AR transaction = REC distribution GL date */
trx_gl AS
(
         SELECT
                  gld.customer_trx_id
                , MIN(gld.gl_date)             AS trx_gl_date
         FROM     ra_cust_trx_line_gl_dist_all gld
         WHERE    gld.account_class   = 'REC'
         AND      gld.latest_rec_flag = 'Y'
         AND      gld.gl_date IS NOT NULL
         GROUP BY gld.customer_trx_id ),
trx_base AS
(
       SELECT
              /*+ MATERIALIZE */
              rct.customer_trx_id
            , rct.trx_number
            , rct.trx_date
            , rct.org_id
            , rct.legal_entity_id
            , rct.invoicing_rule_id
            , rct.comments
            , rct.creation_date
            , rct.created_by
            , rct.bill_to_customer_id
            , rct.cust_trx_type_seq_id
            , tg.trx_gl_date
            , sp.period_name AS trx_period_name
            , sp.bu_id
            , da.code_combination_id
            , da.account_class
       FROM   ra_customer_trx_all rct
            , trx_gl              tg
            , sel_periods         sp
            , (
                       SELECT
                                gld.customer_trx_id
                              , gld.code_combination_id
                              , MAX(gld.account_class)       AS account_class
                       FROM     ra_cust_trx_line_gl_dist_all gld
                       WHERE    1=1
                       AND      gld.account_class IN ('UNBILL'
                                                    , 'UNEARN')
                                -- AND      gld.account_set_flag = 'N'
                       GROUP BY gld.customer_trx_id
                              , gld.code_combination_id) da
       WHERE  rct.customer_trx_id = tg.customer_trx_id
       AND    rct.customer_trx_id = da.customer_trx_id
       AND    rct.org_id          = sp.bu_id
       AND    rct.complete_flag   = 'Y'
       AND    rct.invoicing_rule_id IS NOT NULL -- invoicing rule enabled
       AND    EXISTS
              (
                     SELECT
                            1
                     FROM   ra_customer_trx_lines_all l
                     WHERE  l.customer_trx_id = rct.customer_trx_id
                     AND    l.line_type       = 'LINE'
                     AND    l.accounting_rule_id IS NOT NULL)      -- revenue scheduling enabled
       AND    tg.trx_gl_date BETWEEN sp.start_date AND sp.end_date -- accounting period parameter
       -- AND ('ALL' IN (:p_deal_id) OR rct.attribute5 IN (:p_deal_id))
)
SELECT
       *
FROM trx_base