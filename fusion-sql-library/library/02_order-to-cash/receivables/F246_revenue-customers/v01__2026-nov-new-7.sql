-- ============================================================
-- REPORT  : Customers Revenue (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_MEMO_LINES_ALL_B, AR_MEMO_LINES_ALL_TL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_RULES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_ACCOUNT, :P_BU_NAME, :P_CUST_NAME, :P_CUST_NUMBER, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 7.sql (last saved 2026-11-25)
-- FAMILY  : F246 (variant)
-- TAGS    : customers, revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* ============================================================================
Report  : Revenue Deferral Accrual Search
Source  : FDD 17_CIH - Revenue Deferral Accrual Search - Report Specification
Target  : Oracle Fusion Applications DB (BI Publisher data model)
Style   : Non-ANSI (+) joins, WITH clause, each source aggregated separately
BIP bind parameters
:p_bu_name     Business Unit      (mandatory)  FUN_FIN_BUSINESS_UNITS_V.BU_NAME
:p_period      Accounting Period  (mandatory, default ALL)  GL_PERIODS.PERIOD_NAME
:p_account     Natural Account    (optional, default ALL)   GL_CODE_COMBINATIONS.SEGMENT4
:p_cust_name   Customer Name      (optional, default ALL)   HZ_PARTIES.PARTY_NAME
:p_cust_number Customer Number    (optional, default ALL)   HZ_PARTIES.PARTY_NUMBER
:p_deal_id     Compass Deal ID    (optional, default ALL)   RA_CUSTOMER_TRX_ALL.ATTRIBUTE5
(listed in the FDD LOV table but not in the parameter table;
remove this filter if it is not required)
Optional parameters use the 'ALL' IN (:param) pattern; set the LOV default to ALL.
Grain: one row per AR transaction x Unbilled/Unearned natural account.
============================================================================ */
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
            , gl_ledgers gl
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
            , gp.period_name
            , gp.period_set_name
            , gp.start_date
            , gp.end_date
       FROM   bu_ledger bl
            , gl_periods gp
       WHERE  gp.period_set_name = bl.period_set_name
       AND    gp.period_type = bl.accounted_period_type
       AND    gp.adjustment_period_flag = 'N'
              -- AND ('ALL' IN (:p_period) OR gp.period_name IN (:p_period))
       AND    (
                gp.period_name IN (:p_period)
                OR COALESCE(:p_period,NULL) IS NULL) ),
/* 3. Report cut-off per BU = end date of the latest selected period */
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
                , MIN(gld.gl_date) AS trx_gl_date
         FROM     ra_cust_trx_line_gl_dist_all gld
         WHERE    gld.account_class = 'REC'
         AND      gld.latest_rec_flag = 'Y'
         AND      gld.gl_date IS NOT NULL
         GROUP BY gld.customer_trx_id ),
/* 5. Base population: accounted, completed invoices with invoicing rule,
revenue scheduling rule, and an UNBILL/UNEARN account */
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
            , trx_gl tg
            , sel_periods sp
            , (
                       SELECT
                                gld.customer_trx_id
                              , gld.code_combination_id
                              , MAX(gld.account_class) AS account_class
                       FROM     ra_cust_trx_line_gl_dist_all gld
                       WHERE    1=1
                                -- gld.account_class IN ('UNBILL', 'UNEARN')
                       AND      gld.account_set_flag = 'N'
                       GROUP BY gld.customer_trx_id
                              , gld.code_combination_id) da
       WHERE  rct.customer_trx_id = tg.customer_trx_id
       AND    rct.customer_trx_id = da.customer_trx_id
       AND    rct.org_id = sp.bu_id
       AND    rct.complete_flag = 'Y'
       AND    rct.invoicing_rule_id IS NOT NULL -- invoicing rule enabled
       AND    EXISTS
              (
                     SELECT
                            1
                     FROM   ra_customer_trx_lines_all l
                     WHERE  l.customer_trx_id = rct.customer_trx_id
                     AND    l.line_type = 'LINE'
                     AND    l.accounting_rule_id IS NOT NULL) -- revenue scheduling enabled
       AND    tg.trx_gl_date BETWEEN sp.start_date AND sp.end_date -- accounting period parameter
       -- AND ('ALL' IN (:p_deal_id) OR rct.attribute5 IN (:p_deal_id))
),
/* 6. Transaction lines: memo line (Item) and revenue scheduling rule details */
line_info AS
(
         SELECT
                  l.customer_trx_id
                , LISTAGG(DISTINCT aml.name, '; ') WITHIN GROUP (ORDER BY aml.name) AS item_name
                , MIN(l.accounting_rule_id) AS accounting_rule_id
                , MIN(l.rule_start_date) AS rule_start_date
                , MAX(l.rule_end_date) AS rule_end_date
                , MAX(l.accounting_rule_duration) AS number_of_periods
         FROM     ra_customer_trx_lines_all l
                , ar_memo_lines_all_b amb
                , ar_memo_lines_all_tl aml
                , trx_base tb
         WHERE    l.customer_trx_id = tb.customer_trx_id
         AND      l.line_type = 'LINE'
         AND      l.memo_line_seq_id = amb.memo_line_seq_id (+)
         AND      amb.memo_line_id = aml.memo_line_id (+)
         AND      aml.language (+) = USERENV('LANG')
         GROUP BY l.customer_trx_id ),
/* 7. Beginning balance / status / date closed (payment schedules) */
ps_amt AS
(
         SELECT
                  ps.customer_trx_id
                , SUM(ps.amount_due_original) AS beginning_balance
                , SUM(ps.amount_due_remaining) AS amount_remaining
                , MAX(ps.actual_date_closed) AS last_date_closed
         FROM     ar_payment_schedules_all ps
                , trx_base tb
         WHERE    ps.customer_trx_id = tb.customer_trx_id
         GROUP BY ps.customer_trx_id ),
/* 8. New Transactions = approved credit memo applications up to cut-off */
cm_amt AS
(
         SELECT
                  ra.applied_customer_trx_id AS customer_trx_id
                , SUM(ra.amount_applied) AS new_transactions
         FROM     ar_receivable_applications_all ra
                , (
                                  SELECT DISTINCT
                                                  customer_trx_id
                                                , bu_id
                                  FROM            trx_base) tb
                , cutoff co
         WHERE    ra.applied_customer_trx_id = tb.customer_trx_id
         AND      tb.bu_id = co.bu_id
         AND      ra.application_type = 'CM'
         AND      ra.status = 'APP'
         AND      ra.gl_date <= co.cutoff_date
         GROUP BY ra.applied_customer_trx_id ),
/* 9. Adjustments = approved adjustments up to cut-off */
adj_amt AS
(
         SELECT
                  adj.customer_trx_id
                , SUM(adj.amount) AS adjustments
         FROM     ar_adjustments_all adj
                , (
                                  SELECT DISTINCT
                                                  customer_trx_id
                                                , bu_id
                                  FROM            trx_base) tb
                , cutoff co
         WHERE    adj.customer_trx_id = tb.customer_trx_id
         AND      tb.bu_id = co.bu_id
         AND      adj.status = 'A'
         AND      adj.gl_date <= co.cutoff_date
         GROUP BY adj.customer_trx_id ),
/* 10. Revenue = actual revenue distributions recognized through period end */
rev_amt AS
(
         SELECT
                  gld.customer_trx_id
                , SUM(gld.amount) AS revenue
                , MAX(gld.gl_date) AS last_rev_gl_date
         FROM     ra_cust_trx_line_gl_dist_all gld
                , (
                                  SELECT DISTINCT
                                                  customer_trx_id
                                                , bu_id
                                  FROM            trx_base) tb
                , cutoff co
         WHERE    gld.customer_trx_id = tb.customer_trx_id
         AND      tb.bu_id = co.bu_id
         AND      gld.account_class = 'REV'
         AND      gld.account_set_flag = 'N'
         AND      gld.gl_date <= co.cutoff_date
         GROUP BY gld.customer_trx_id )
/* ============================ Final select ================================ */
SELECT
         tb.customer_trx_id AS internal_id
       , tb.trx_date AS trx_date
       , tb.trx_period_name AS period
       , xep.name AS subsidiary_name
       , bl.bu_name AS business_unit
       , hp.party_name AS customer
       , hp.party_number AS customer_number
       , hca.account_number AS customer_account_number
       , rctt.name AS source_document_type
       , tb.trx_number AS source_document_number
       , li.item_name AS item
       , tb.comments AS memo
       , gcc.segment4 AS account
       , gcc.segment2 AS location
       , gcc.segment3 AS department
       , tb.creation_date AS date_created
       , tb.created_by AS created_by
       , DECODE(NVL(ps.amount_remaining, 0)
              , 0, 'Paid Fully'
              , 'InProgress') AS status
       ,
         CASE
         WHEN
           NVL(ps.amount_remaining, 0) = 0
         THEN
           ps.last_date_closed
         END AS date_closed
       , rinv.name AS invoicing_rule
       , racc.name AS revenue_scheduling_rule
       , rctt.type AS type
       , gprev.period_name AS revenue_period
       , li.rule_start_date AS revenue_element_start_date
       , li.rule_end_date AS revenue_element_end_date
       , li.number_of_periods AS number_of_periods
       , ROUND(NVL(ps.beginning_balance, 0), 2) AS beginning_balance
       , ROUND(NVL(cm.new_transactions, 0), 2) AS new_transactions
       , ROUND(NVL(adj.adjustments, 0), 2) AS adjustments
       , ROUND(NVL(rev.revenue, 0), 2) AS revenue
       , ROUND((NVL(ps.beginning_balance, 0) - NVL(cm.new_transactions, 0)) - NVL(rev.revenue, 0), 2) AS ending_balance
FROM     trx_base tb
       , bu_ledger bl
       , line_info li
       , ps_amt ps
       , cm_amt cm
       , adj_amt adj
       , rev_amt rev
       , ra_cust_trx_types_all rctt
       , ra_rules rinv
       , ra_rules racc
       , hz_cust_accounts hca
       , hz_parties hp
       , xle_entity_profiles xep
       , gl_code_combinations gcc
       , gl_periods gprev
WHERE    tb.bu_id = bl.bu_id
AND      tb.customer_trx_id = li.customer_trx_id (+)
AND      tb.customer_trx_id = ps.customer_trx_id (+)
AND      tb.customer_trx_id = cm.customer_trx_id (+)
AND      tb.customer_trx_id = adj.customer_trx_id (+)
AND      tb.customer_trx_id = rev.customer_trx_id (+)
AND      tb.cust_trx_type_seq_id = rctt.cust_trx_type_seq_id (+)
AND      tb.org_id = rctt.org_id (+)
AND      tb.invoicing_rule_id = rinv.rule_id (+)
AND      li.accounting_rule_id = racc.rule_id (+)
AND      tb.bill_to_customer_id = hca.cust_account_id (+)
AND      hca.party_id = hp.party_id (+)
AND      tb.legal_entity_id = xep.legal_entity_id (+)
AND      tb.code_combination_id = gcc.code_combination_id
AND      rev.last_rev_gl_date >= gprev.start_date (+)
AND      rev.last_rev_gl_date <= gprev.end_date (+)
AND      gprev.period_set_name (+)= bl.period_set_name
AND      gprev.period_type (+) = bl.accounted_period_type
AND      gprev.adjustment_period_flag (+) = 'N'
         /* optional parameters */
         -- AND ('ALL' IN (:p_account)     OR gcc.segment4    IN (:p_account))
         -- AND ('ALL' IN (:p_cust_name)   OR hp.party_name   IN (:p_cust_name))
         -- AND ('ALL' IN (:p_cust_number) OR hp.party_number IN (:p_cust_number)
AND      (
           gcc.segment4 IN (:p_account)
           OR COALESCE(:p_account,NULL) IS NULL)
AND      (
           hp.party_name IN (:p_cust_name)
           OR COALESCE(:p_cust_name,NULL) IS NULL)
AND      (
           hp.party_number IN (:p_cust_number)
           OR COALESCE(:p_cust_number,NULL) IS NULL)
ORDER BY tb.trx_date
       , tb.trx_number
       ,
          gcc.segment4