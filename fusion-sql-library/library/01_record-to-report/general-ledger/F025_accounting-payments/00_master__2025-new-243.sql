-- ============================================================
-- REPORT  : Accounting Payments (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_CURRENCIES_B, GL_CODE_COMBINATIONS, GL_DAILY_RATES, GL_LEDGERS, GL_PERIODS
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 243@2024-11-06_211907 (last saved 2025-07-28)
-- FAMILY  : F025 (master)
-- TAGS    : accounting, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH GL_CODE_COMBI AS
     (
            SELECT distinct
                   GCC.SEGMENT1
                 , GCC.SEGMENT2
                 , GCC.SEGMENT3
                 , GCC.SEGMENT4
                 , GCC.SEGMENT5
                 , GCC.SEGMENT6
                 , FAH.LEASE_ID
            FROM
                   FLA_ACCOUNTING_HEADERS_ALL FAH
                 , FLA_ACCOUNTING_LINES       FAL
                   -- , FLA_LEASES_ALL FLAL
                 , GL_CODE_COMBINATIONS GCC
            WHERE
                   1=1
                   -- FLAL.LEASE_NAME='2001'
                   AND FAH.TRANSACTION_ID =FAL.TRANSACTION_ID
                   -- AND FAL.DR_ACCOUNT_CLASS_CODE='RIGHT_OF_USE'
                   -- AND FAL.CR_ACCOUNT_CLASS_CODE = 'LEASE_LIABILITY'
                   -- AND FAH.LEASE_ID = FLAL.LEASE_ID
                   and faL.DR_CODE_COMBINATION_ID= GCC.CODE_COMBINATION_ID
     )
SELECT
         segment1                  ENTITY
       , segment2                  ACCOUNT
       , segment3                  COST_CENTER
       , segment5                  INTERCOMPANY
       , SUM(FC_NDCE_TOTAL_AMOUNT) FUNCTIONAL_AMOUNT
         ---, FC_NDCE_TOTAL_AMOUNT    FUNCTIONAL_AMOUNT
       , fun_cur FUNCTIONAL_CURRENCY
         -- bu
         -- , FC_NDCE_TOTAL_AMOUNT Funtional_Amount
         -- , fun_cur              Funtional_Currency
         -- , lease_id_sum
         -- , ls_num
         -- , SEGMENT1
         -- , SEGMENT2
         -- , SEGMENT3
         -- , SEGMENT4
         -- , SEGMENT5
         -- , SEGMENT6
from
         (
                  SELECT
                           legal_entity_name            leg_ent_nm
                         , bu_name                      bu
                         , func_currency                fun_cur
                         , lease_number                 ls_num
                         , lease_name                   ls_nm
                         , version_num                  ls_dtl_ver
                         , lease_classification_meaning ls_cls
                         , lease_start_date             st_dt
                         , lease_end_date               end_dt
                         , lease_end_date               ter_dt
                         , remaining_lease_duration     lease_term
                         , commencement_date            acd_date
                         , discount_rate                dis_rate
                         , vendor_name                  vendor_name
                         , lease_id                     lease_id_sum
                         , SUM(DECODE(compliance_enabled_flag
                                             , 'Y', NVL(fc_non_discounted_amount, 0)
                                             , 0)) fc_ndce_total_amount
                         , SUM
                                    (
                                             CASE
                                                      WHEN compliance_enabled_flag = 'Y'
                                                               AND due_date       <= calander_1year_end_date
                                                               THEN NVL(fc_non_discounted_amount, 0)
                                                               ELSE 0
                                             END
                                    )
                           fc_ndce_1year_amount
                         , SUM
                                    (
                                             CASE
                                                      WHEN compliance_enabled_flag = 'Y'
                                                               AND due_date BETWEEN calander_1year_end_date+1 AND calander_5year_end_date
                                                               THEN NVL(fc_non_discounted_amount, 0)
                                                               ELSE 0
                                             END
                                    )
                           fc_ndce_2to5_amount
                         , SUM
                                    (
                                             CASE
                                                      WHEN compliance_enabled_flag = 'Y'
                                                               AND due_date        > calander_5year_end_date
                                                               THEN NVL(fc_non_discounted_amount, 0)
                                                               ELSE 0
                                             END
                                    )
                           fc_ndce_5plus_amount
                         , SUM
                                    (
                                             CASE
                                                      WHEN compliance_enabled_flag = 'Y'
                                                               AND due_date       <= fiscal_quarter_end_date
                                                               THEN NVL(fc_non_discounted_amount, 0)
                                                               ELSE 0
                                             END
                                    )
                           fc_ndce_qe_amount
                         , SUM
                                    (
                                             CASE
                                                      WHEN compliance_enabled_flag = 'Y'
                                                               AND due_date       <= fiscal_year_end_date
                                                               THEN NVL(fc_non_discounted_amount, 0)
                                                               ELSE 0
                                             END
                                    )
                           fc_ndce_ye_amount
                         , SUM(DECODE(compliance_enabled_flag
                                             , 'N', NVL(fc_non_discounted_amount, 0)
                                             , 0)) fc_ndcd_total_amount
                         , SUM
                                    (
                                             CASE
                                                      WHEN compliance_enabled_flag = 'N'
                                                               AND due_date       <= calander_1year_end_date
                                                               THEN NVL(fc_non_discounted_amount, 0)
                                                               ELSE 0
                                             END
                                    )
                           fc_ndcd_1year_amount
                         , SUM
                                    (
                                             CASE
                                                      WHEN compliance_enabled_flag = 'N'
                                                               AND due_date        > calander_1year_end_date
                                                               THEN NVL(fc_non_discounted_amount, 0)
                                                               ELSE 0
                                             END
                                    )
                           fc_ndcd_1plus_amount
                         , ROUND(SUM(DECODE(compliance_enabled_flag
                                                   , 'Y', NVL(fc_discounted_amount, 0)
                                                   , 0)), fc_precision) fc_dce_total_amount
                         , --Bug#34637439
                           ROUND(SUM
                                    (
                                             CASE
                                                      WHEN compliance_enabled_flag = 'Y'
                                                               AND due_date       <= calander_1year_end_date
                                                               THEN NVL(fc_discounted_amount, 0)
                                                               ELSE 0
                                             END
                                    )
                           , fc_precision) fc_dce_1year_amount
                         , --Bug#34637439
                           ROUND(SUM
                                    (
                                             CASE
                                                      WHEN compliance_enabled_flag = 'Y'
                                                               AND due_date        > calander_1year_end_date
                                                               THEN NVL(fc_discounted_amount, 0)
                                                               ELSE 0
                                             END
                                    )
                           , fc_precision) fc_dce_1plus_amount --Bug#34637439
                           -- , CHARGE_ACCOUNT_CCID
                           -- , LIABILITY_ACCOUNT_CCID
                         , SEGMENT1
                         , SEGMENT2
                         , SEGMENT3
                         , SEGMENT4
                         , SEGMENT5
                         , SEGMENT6
                  FROM
                           (
                                  SELECT
                                         ll.lease_id
                                       , ll.bu_name
                                       , ll.legal_entity_name
                                       , ll.lease_number
                                       , ll.lease_name
                                       , ll.lease_classification_meaning
                                       , ll.lease_start_date
                                       , ll.lease_end_date
                                       , ll.remaining_lease_duration
                                       , ll.vendor_name
                                       , ll.discount_rate
                                       , ll.func_currency
                                       , ll.fc_precision
                                       , ll.payment_number
                                       , ll.option_flag
                                       , ll.payment_currency_code
                                       , ll.conversion_rate
                                       , ll.compliance_enabled_flag
                                       , ll.calander_1year_end_date
                                       , pv.due_date
                                       , ll.fiscal_year_end_date
                                       , ll.fiscal_quarter_end_date
                                       , ll.calander_5year_end_date
                                       , ll.commencement_date
                                       , ll.amortization_start_date
                                       , ll.amortization_end_date
                                       , ll.version_num
                                       , ll.period_name
                                       , ll.lease_detail_id
                                       , CASE
                                                WHEN pv.due_date <= ll.amortization_end_date
                                                       THEN NVL(pv.actual_amount, pv.estimated_amount)
                                                       ELSE 0
                                         END non_discounted_amount
                                       , ROUND(ROUND
                                                (
                                                       CASE
                                                              WHEN ll.compliance_enabled_flag = 'Y'
                                                                     AND pv.due_date         <= ll.amortization_end_date
                                                                     THEN ROUND((NVL(pv.actual_amount, pv.estimated_amount)*POWER((1+ (ROUND(power((1+ NVL(ll.discount_rate,0)/100),(1/days_per_year))-1, 8))), (-1*DECODE(ll.amortization_proration_code
                                                                                                                                                                                                                                ,'999', (pv.due_date - ll.report_start_date)
                                                                                                                                                                                                                                , fla_schedule_utils_pkg.get_no_of_days_360_rule(ll.period_end_date,pv.due_date) - 1)))), pc_precision)
                                                                     ELSE 0
                                                       END, ll.pc_precision
                                                )
                                         *conversion_rate, fc_precision) fc_discounted_amount
                                       , ROUND
                                                (
                                                              (
                                                                     CASE
                                                                            WHEN pv.due_date <= ll.amortization_end_date
                                                                                   THEN NVL(pv.actual_amount, pv.estimated_amount)
                                                                                   ELSE 0
                                                                     END
                                                              )
                                                       *conversion_rate, fc_precision
                                                )
                                         fc_non_discounted_amount
                                         -- , PV.CHARGE_ACCOUNT_CCID
                                         -- , PV.LIABILITY_ACCOUNT_CCID
                                       , SEGMENT1
                                       , SEGMENT2
                                       , SEGMENT3
                                       , SEGMENT4
                                       , SEGMENT5
                                       , SEGMENT6
                                  FROM
                                         (
                                                SELECT
                                                       la.org_id
                                                     , ou.name bu_name
                                                     , la.legal_entity_id
                                                     , lp.name legal_entity_name
                                                     , la.lease_id
                                                     , ld.lease_detail_id
                                                     , la.lease_number
                                                     , la.lease_name
                                                     , la.lease_start_date
                                                     , ld.termination_date lease_end_date
                                                     , ld.commencement_date
                                                     , TRUNC (MONTHS_BETWEEN(ld.termination_date+1, per.report_start_date) / 12)                                                                         ||
                                                       ' Years, '                                                                                                                                        ||
                                                              MOD (TRUNC (MONTHS_BETWEEN (ld.termination_date+1,per.report_start_date)),12)                                                              ||
                                                       ' Months, '                                                                                                                                       ||
                                                              (TO_DATE (ld.termination_date+1) - ADD_MONTHS (per.report_start_date,TRUNC (MONTHS_BETWEEN (ld.termination_date+1,per.report_start_date))))||
                                                       ' Days' remaining_lease_duration
                                                     , la.vendor_id
                                                     , vd.vendor_name vendor_name
                                                     , ld.lease_classification_code
                                                     , lc.meaning lease_classification_meaning
                                                     , la.amortization_proration_code
                                                     , DECODE(la.amortization_proration_code
                                                                   , '360', 360
                                                                   , 365) days_per_year
                                                     , la.amortization_start_date
                                                     , NVL(pa.amortization_end_date, ld.amortization_end_date) amortization_end_date
                                                     , ph.payment_number
                                                     , ph.option_flag
                                                     , ph.payment_type_code
                                                     , ph.payment_purpose_code
                                                     , ld.version_num
                                                     , CASE
                                                              WHEN ph.rou_asset_flag      = 'Y'
                                                                     OR ph.liability_flag = 'Y'
                                                                     THEN 'Y'
                                                                     ELSE 'N'
                                                       END                  compliance_enabled_flag
                                                     , ph.currency_code     payment_currency_code
                                                     , NVL(pc.precision, 2) pc_precision
                                                     , CASE
                                                              WHEN ld.commencement_date <= per.period_end_date
                                                                     THEN (NVL(ld.prim_regime_interest_rate, 0) + NVL(ld.prim_regime_adder_rate, 0))
                                                                     ELSE NVL(
                                                                               (
                                                                                        SELECT
                                                                                                 MAX((NVL(prim_regime_interest_rate, 0) + NVL(prim_regime_adder_rate, 0))) KEEP(DENSE_RANK LAST ORDER BY version_num)
                                                                                        FROM
                                                                                                 fla_lease_details_hist
                                                                                        WHERE
                                                                                                 lease_id               = la.lease_id
                                                                                                 AND commencement_date <= per.period_end_date
                                                                              )
                                                                              ,0)
                                                       END discount_rate
                                                     , CASE
                                                              WHEN per.func_currency = ph.currency_code
                                                                     THEN 1
                                                              WHEN ph.conversion_rate IS NOT NULL
                                                                     THEN ph.conversion_rate
                                                                     ELSE
                                                                          (
                                                                                   SELECT
                                                                                            ROUND(MAX(DECODE(from_currency
                                                                                                                    , ph.currency_code, conversion_rate
                                                                                                                    , 1/conversion_rate)) KEEP(DENSE_RANK FIRST ORDER BY conversion_date DESC, DECODE(from_currency
                                                                                                                                                                                                             , ph.currency_code, 1
                                                                                                                                                                                                             , 2)),8)
                                                                                   FROM
                                                                                            gl_daily_rates
                                                                                   WHERE
                                                                                            conversion_type = ph.conversion_type_code
                                                                                            AND ph.currency_code IN (from_currency
                                                                                                                   , to_currency)
                                                                                            AND per.func_currency IN (from_currency
                                                                                                                    , to_currency)
                                                                                            AND conversion_date <= per.period_end_date
                                                                                            AND status_code      = 'C'
                                                                     )
                                                       END conversion_rate
                                                     , per.*
                                                     , GCC.SEGMENT1
                                                     , GCC.SEGMENT2
                                                     , GCC.SEGMENT3
                                                     , GCC.SEGMENT4
                                                     , GCC.SEGMENT5
                                                     , GCC.SEGMENT6
                                                FROM
                                                       fla_leases_all    la
                                                     , fla_lease_details ld
                                                     , (
                                                                    SELECT
                                                                                 so.org_id
                                                                               , so.primary_regime_code
                                                                               , so.secondary_regime_code
                                                                               , gld.currency_code    func_currency
                                                                               , NVL(fc.precision, 2) fc_precision
                                                                               , gp.period_name
                                                                               , gp.period_set_name
                                                                               , gp.start_date                                                                                          period_start_date
                                                                               , gp.end_date                                                                                            period_end_date
                                                                               , gp.end_date + 1                                                                                        report_start_date
                                                                               , gp.year_start_date                                                                                     fiscal_year_start_date
                                                                               , MAX(gp.end_date) OVER(PARTITION BY gp.period_set_name, gp.period_type, gp.period_year)                 fiscal_year_end_date
                                                                               , gp.quarter_start_date                                                                                  fiscal_quarter_start_date
                                                                               , MAX(gp.end_date) OVER(PARTITION BY gp.period_set_name, gp.period_type, gp.period_year, gp.quarter_num) fiscal_quarter_end_date
                                                                               , gp.period_year
                                                                               , gp.period_num
                                                                               , gp.quarter_num
                                                                               , gp.entered_period_name
                                                                               , ADD_MONTHS(gp.end_date, 12) calander_1year_end_date
                                                                               , ADD_MONTHS(gp.end_date, 60) calander_5year_end_date
                                                                    FROM
                                                                                 fla_system_options_all so
                                                                               , gl_ledgers             gld
                                                                               , fnd_currencies_b       fc
                                                                               , gl_periods             gp
                                                                    WHERE
                                                                                 so.ledger_id                  = gld.ledger_id
                                                                                 AND gld.currency_code         = fc.currency_code
                                                                                 AND gld.period_set_name       = gp.period_set_name
                                                                                 AND gld.accounted_period_type = gp.period_type
                                                                                 AND gp.adjustment_period_flag = 'N'
                                                                                 -- AND so.org_id                 = :P_ORG_ID
                                                                                 AND gp.start_date >= (SYSDATE - 730)
                                                                                 AND GLD.NAME IN ('METCO MX PL MXN','MT MEX PL MXN')
                                                       )
                                                                                 per
                                                     , fla_lease_payment_headers ph
                                                     , fla_lease_assets          pa
                                                     , fnd_currencies_b          pc
                                                     , hr_operating_units        ou
                                                     , xle_entity_profiles       lp
                                                     , poz_suppliers_v           vd
                                                     , fnd_lookups               lc
                                                     , GL_CODE_COMBI             GCC
                                                WHERE
                                                       la.lease_id                     = ld.lease_id
                                                       AND GCC.lease_id                = ld.lease_id
                                                       AND ld.version_type_code        = 'F'
                                                       AND la.org_id                   = per.org_id
                                                       AND la.amortization_start_date <= per.period_end_date
                                                       AND ld.lease_detail_id          = ph.lease_detail_id
                                                       AND ld.lease_id                 = ph.lease_id
                                                       AND ph.asset_number             = pa.asset_number(+)
                                                       AND ph.lease_detail_id          = pa.lease_detail_id(+)
                                                       AND ph.lease_id                 = pa.lease_id(+)
                                                       AND ph.currency_code            = pc.currency_code
                                                       AND la.org_id                   = ou.organization_id
                                                       AND la.legal_entity_id          = lp.legal_entity_id
                                                       AND la.vendor_id                = vd.vendor_id
                                                       AND la.lease_start_date BETWEEN NVL(vd.start_date_active, la.lease_start_date) AND NVL(vd.end_date_active, la.lease_start_date)
                                                       AND ld.lease_classification_code           = lc.lookup_code(+)
                                                       AND lc.lookup_type(+)                      = 'ORA_FLA_LEASE_CLASSIFICATION'
                                                       AND NVL(lc.start_date_active(+), SYSDATE) <= SYSDATE
                                                       AND NVL(lc.end_date_active, SYSDATE)      >= SYSDATE
                                                       AND
                                                       (
                                                              ph.option_flag                    = 'N'
                                                              OR ph.option_execution_date IS NULL
                                                       )
                                                       -- AND la.org_id = :P_ORG_ID
                                                       /* AND
                                                       (
                                                       :P_LEGAL_ENTITY_ID IS NULL
                                                       OR la.legal_entity_id    = :P_LEGAL_ENTITY_ID
                                                       )*/
                                                       AND OU.NAME='TTI MEXICO'
                                                       AND trunc(:p_as_of_date) between trunc(period_start_date) and trunc(period_end_date)
                                                       -- and per.period_name = :P_PERIOD_NAME
                                         )
                                                           ll
                                       , fla_payment_items pv
                                  WHERE
                                         ll.lease_detail_id                             = pv.lease_detail_id
                                         AND ll.lease_id                                = pv.lease_id
                                         AND ll.payment_number                          = pv.payment_number
                                         AND pv.due_date                                > ll.period_end_date
                                         AND pv.due_date                               <= ll.amortization_end_date
                                         AND NVL(pv.actual_amount,pv.estimated_amount) <> 0
                                         -- and lease_number = '1'
                           )
                           -- where lease_id= gcc.lease_id
                  GROUP BY
                           legal_entity_name
                         , bu_name
                         , func_currency
                         , lease_number
                         , lease_name
                         , version_num
                         , lease_classification_meaning
                         , lease_start_date
                         , lease_end_date
                         , remaining_lease_duration
                         , commencement_date
                         , discount_rate
                         , vendor_name
                         , lease_id
                         , fc_precision --Bug#34637439
                           -- , CHARGE_ACCOUNT_CCID
                           -- , LIABILITY_ACCOUNT_CCID
                         , SEGMENT1
                         , SEGMENT2
                         , SEGMENT3
                         , SEGMENT4
                         , SEGMENT5
                         , SEGMENT6
                  ORDER BY
                           lease_number
                         , ls_dtl_ver
                         , vendor_name
         )
GROUP BY
         segment1
       , segment2
       , segment3
       , segment5
       , fun_cur