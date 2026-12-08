-- ============================================================
-- REPORT  : Payments Assets (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_CURRENCIES_B, GL_DAILY_RATES, GL_LEDGERS, GL_PERIODS
-- PARAMS  : :P_LEGAL_ENTITY_ID, :P_ORG_ID, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 212@2024-10-28_211729 (last saved 2025-07-28)
-- FAMILY  : F022 (master)
-- TAGS    : payments, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  legal_entity_name f_leg_ent_nm
    , bu_name f_bu
    , func_currency f_fun_cur
    , lease_number f_ls_num
    , lease_name f_ls_nm
    , version_num f_ls_dtl_ver
    , lease_classification_meaning f_ls_cls
    , lease_start_date f_st_dt
    , lease_end_date f_end_dt
    , lease_end_date f_ter_dt
    , remaining_lease_duration f_lease_term
    , commencement_date f_acd_date
    , lease_discount_rate f_dis_rate
    , vendor_name f_vendor_name
    , ROUND(SUM(DECODE(compliance_enabled_flag
    , 'Y', NVL(non_discounted_amount, 0)
      , 0)), fc_precision) f_ndce_tot_amt
  , ROUND(SUM(
    CASE
    WHEN
      compliance_enabled_flag = 'Y'
      AND due_date            <= calander_1year_end_date
    THEN
      NVL(non_discounted_amount, 0)
    ELSE
      0
    END), fc_precision) f_ndce_1yr_amt
  , ROUND(SUM(
    CASE
    WHEN
      compliance_enabled_flag = 'Y'
      AND due_date BETWEEN calander_1year_end_date+1
      AND calander_5year_end_date
    THEN
      NVL(non_discounted_amount, 0)
    ELSE
      0
    END), fc_precision) f_ndce_2to5_amt
  , ROUND(SUM(
    CASE
    WHEN
      compliance_enabled_flag = 'Y'
      AND due_date            > calander_5year_end_date
    THEN
      NVL(non_discounted_amount, 0)
    ELSE
      0
    END), fc_precision) f_ndce_5pls_amt
  , ROUND(SUM(
    CASE
    WHEN
      compliance_enabled_flag = 'Y'
      AND due_date            <= fiscal_quarter_end_date
    THEN
      NVL(non_discounted_amount, 0)
    ELSE
      0
    END), fc_precision) f_ndce_qe_amt
  , ROUND(SUM(
    CASE
    WHEN
      compliance_enabled_flag = 'Y'
      AND due_date            <= fiscal_year_end_date
    THEN
      NVL(non_discounted_amount, 0)
    ELSE
      0
    END), fc_precision) f_ndce_ye_amt
    , ROUND(SUM(DECODE(compliance_enabled_flag
    , 'N', NVL(non_discounted_amount, 0)
      , 0)), fc_precision) f_ndcd_tot_amt
  , ROUND(SUM(
    CASE
    WHEN
      compliance_enabled_flag = 'N'
      AND due_date            <= calander_1year_end_date
    THEN
      NVL(non_discounted_amount, 0)
    ELSE
      0
    END), fc_precision) f_ndcd_1yr_amt
  , ROUND(SUM(
    CASE
    WHEN
      compliance_enabled_flag = 'N'
      AND due_date            > calander_1year_end_date
    THEN
      NVL(non_discounted_amount, 0)
    ELSE
      0
    END), fc_precision) f_ndcd_1pls_amt
    , ROUND(SUM(DECODE(compliance_enabled_flag
    , 'Y', NVL(discounted_amount, 0)
      , 0)), fc_precision) f_dce_tot_amt
  , --Bug#34637439
  ROUND(SUM(
    CASE
    WHEN
      compliance_enabled_flag = 'Y'
      AND due_date            <= calander_1year_end_date
    THEN
      NVL(discounted_amount, 0)
    ELSE
      0
    END), fc_precision) f_dce_1yr_amt
  , --Bug#34637439
  ROUND(SUM(
    CASE
    WHEN
      compliance_enabled_flag = 'Y'
      AND due_date            > calander_1year_end_date
    THEN
      NVL(ltl_amount, 0)
    ELSE
      0
    END), fc_precision) f_dce_1pls_amt --Bug#34637439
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
      , ll.lease_discount_rate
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
      ,
      CASE
      WHEN
        ll.compliance_enabled_flag = 'Y'
        AND pv.due_date            <= ll.amortization_end_date
      THEN
        ((NVL(pv.actual_amount, pv.estimated_amount) - DECODE(ll.primary_regime_code
          , 'ASC842', NVL(pv.contingent_amount, 0)
            , 0))*POWER((1+ (ROUND(power((1+ NVL(ll.discount_rate,0)/100),(1/days_per_year))-1, 8))), (-1*
        CASE
        WHEN
          ll.amortization_proration_code = '999'
        THEN
          (pv.due_date - ll.report_start_date)
        ELSE
          (
            CASE
            WHEN
              TRUNC(ll.report_start_date, 'MM') = TRUNC(pv.due_date, 'MM')
            THEN
              CASE
              WHEN
                TO_NUMBER(TO_CHAR(ll.report_start_date, 'DD')) = 31
              THEN
                0
              WHEN
                TO_NUMBER(TO_CHAR(pv.due_date, 'DD')) = 31
              THEN
                31 - TO_NUMBER(TO_CHAR(ll.report_start_date, 'DD'))
              WHEN
                LAST_DAY(pv.due_date) = pv.due_date
              THEN
                30 - TO_NUMBER(TO_CHAR(ll.report_start_date, 'DD'))
              ELSE
                TO_NUMBER(TO_CHAR(pv.due_date, 'DD')) - TO_NUMBER(TO_CHAR(ll.report_start_date, 'DD'))
              END
            WHEN
              TRUNC(ll.report_start_date, 'MM') = ll.report_start_date
            THEN
              30
            ELSE
              31 - TO_NUMBER(TO_CHAR(ll.report_start_date, 'DD'))
            END) + (
            CASE
            WHEN
              TRUNC(ll.report_start_date, 'MM') = TRUNC(pv.due_date, 'MM')
            THEN
              0
            ELSE
              MONTHS_BETWEEN(TRUNC(pv.due_date, 'MM'), LAST_DAY(ll.report_start_date) + 1) * 30
            END)                                                                      + (
            CASE
            WHEN
              TRUNC(ll.report_start_date, 'MM') = TRUNC(pv.due_date, 'MM')
            THEN
              0
            WHEN
              TO_NUMBER(TO_CHAR(pv.due_date, 'DD')) = 31
            THEN
              30
            WHEN
              LAST_DAY(pv.due_date) = pv.due_date
            THEN
              29
            ELSE
              TO_NUMBER(TO_CHAR(pv.due_date, 'DD')-1)
            END)
        END)))
      ELSE
        0
      END*conversion_rate discounted_amount
      , --Bug#34637439
      CASE
      WHEN
        ll.compliance_enabled_flag = 'Y'
        AND pv.due_date BETWEEN ll.ltl_date
        AND ll.amortization_end_date
      THEN
        ((NVL(pv.actual_amount, pv.estimated_amount) - DECODE(ll.primary_regime_code
          , 'ASC842', NVL(pv.contingent_amount, 0)
            , 0))*POWER((1+ (ROUND(power((1+ NVL(ll.discount_rate,0)/100),(1/days_per_year))-1, 8))), (-1*
        CASE
        WHEN
          ll.amortization_proration_code = '999'
        THEN
          (pv.due_date - ll.ltl_date)
        ELSE
          (
            CASE
            WHEN
              TRUNC(ll.ltl_date, 'MM') = TRUNC(pv.due_date, 'MM')
            THEN
              CASE
              WHEN
                TO_NUMBER(TO_CHAR(ll.ltl_date, 'DD')) = 31
              THEN
                0
              WHEN
                TO_NUMBER(TO_CHAR(pv.due_date, 'DD')) = 31
              THEN
                31 - TO_NUMBER(TO_CHAR(ll.ltl_date, 'DD'))
              WHEN
                LAST_DAY(pv.due_date) = pv.due_date
              THEN
                30 - TO_NUMBER(TO_CHAR(ll.ltl_date, 'DD'))
              ELSE
                TO_NUMBER(TO_CHAR(pv.due_date, 'DD')) - TO_NUMBER(TO_CHAR(ll.ltl_date, 'DD'))
              END
            WHEN
              TRUNC(ll.ltl_date, 'MM') = ll.ltl_date
            THEN
              30
            ELSE
              31 - TO_NUMBER(TO_CHAR(ll.ltl_date, 'DD'))
            END) + (
            CASE
            WHEN
              TRUNC(ll.ltl_date, 'MM') = TRUNC(pv.due_date, 'MM')
            THEN
              0
            ELSE
              MONTHS_BETWEEN(TRUNC(pv.due_date, 'MM'), LAST_DAY(ll.ltl_date) + 1) * 30
            END)                                                             + (
            CASE
            WHEN
              TRUNC(ll.ltl_date, 'MM') = TRUNC(pv.due_date, 'MM')
            THEN
              0
            WHEN
              TO_NUMBER(TO_CHAR(pv.due_date, 'DD')) = 31
            THEN
              30
            WHEN
              LAST_DAY(pv.due_date) = pv.due_date
            THEN
              29
            ELSE
              TO_NUMBER(TO_CHAR(pv.due_date, 'DD')-1)
            END)
        END)))
      ELSE
        0
      END*conversion_rate ltl_amount
      , --Bug#34637439
      CASE
      WHEN
        pv.due_date <= ll.amortization_end_date
      THEN
        NVL(pv.actual_amount, pv.estimated_amount)
      ELSE
        0
      END*conversion_rate non_discounted_amount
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
            , TRUNC (MONTHS_BETWEEN(ld.termination_date+1, per.report_start_date) / 12) || ' Years, ' || MOD (TRUNC (MONTHS_BETWEEN (ld.termination_date+1,per.report_start_date)),12) || ' Months, '|| (TO_DATE (ld.termination_date+1) - ADD_MONTHS (per.report_start_date,TRUNC (MONTHS_BETWEEN (ld.termination_date+1,per.report_start_date))))|| ' Days' remaining_lease_duration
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
          ,
          CASE
          WHEN
            ld.lease_classification_code = 'EXEMPT'
          THEN
            'N'
          ELSE
            NVL(ph.liability_flag, 'N')
          END compliance_enabled_flag
          , ph.currency_code payment_currency_code
          , NVL(pc.precision, 2) pc_precision
          , NVL(
          (
            SELECT
              MAX((NVL(interest_rate, 0) + NVL(adder_rate, 0))) KEEP(DENSE_RANK LAST ORDER BY version_num DESC)
            FROM
              fla_schedule_headers
            WHERE
              lease_detail_id  = ph.lease_detail_id
            AND payment_number = ph.payment_number
            AND regime_code    = per.primary_regime_code
            AND per.report_start_date BETWEEN amortization_start_date AND amortization_end_date ), 0) discount_rate
          ,
          CASE
          WHEN
            per.func_currency = ph.currency_code
          THEN
            1
          WHEN
            ph.conversion_rate IS NOT NULL
          THEN
            ph.conversion_rate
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
              AND conversion_date <= per.report_start_date
              AND status_code     = 'C' )
          END conversion_rate
          ,
          CASE
          WHEN
            ld.commencement_date <= per.report_start_date
          THEN
            (NVL(ld.prim_regime_interest_rate, 0) + NVL(ld.prim_regime_adder_rate, 0))
          ELSE
            NVL(
            (
              SELECT
                MAX((NVL(prim_regime_interest_rate, 0) + NVL(prim_regime_adder_rate, 0))) KEEP(DENSE_RANK LAST ORDER BY version_num)
              FROM
                fla_lease_details_hist
              WHERE
                lease_id            = la.lease_id
              AND commencement_date <= per.report_start_date),0)
          END lease_discount_rate
          , per.*
        FROM
          fla_leases_all la
          , fla_lease_details ld
          , (
            SELECT
              so.org_id
              , so.primary_regime_code
              , so.secondary_regime_code
              , gld.currency_code func_currency
              , NVL(fc.precision, 2) fc_precision
              , gp.period_name
              , gp.period_set_name
              , gp.start_date period_start_date
              , gp.end_date period_end_date
              , gp.end_date + 1 report_start_date
              , gp.year_start_date fiscal_year_start_date
              , MAX(gp.end_date) OVER
                                      (
                                        PARTITION BY gp.period_set_name
                                          , gp.period_type
                                          , gp.period_year
                                      )
              fiscal_year_end_date
              , gp.quarter_start_date fiscal_quarter_start_date
              , MAX(gp.end_date) OVER
                                      (
                                        PARTITION BY gp.period_set_name
                                          , gp.period_type
                                          , gp.period_year
                                          , gp.quarter_num
                                      )
              fiscal_quarter_end_date
                , gp.period_year
                , gp.period_num
                , gp.quarter_num
                , gp.entered_period_name
                , ADD_MONTHS(gp.end_date, 12) calander_1year_end_date
                , ADD_MONTHS(gp.end_date, 60) calander_5year_end_date
                , DECODE(so.liability_reclass_method_code
                ,'AMORTIZED_LIABILITY_BALANCE', ADD_MONTHS(gp.end_date, 12)+1
                  , gp.end_date + 1) ltl_date
            FROM
              fla_system_options_all so
              , gl_ledgers gld
              , fnd_currencies_b fc
              , gl_periods gp
            WHERE
              so.ledger_id                = gld.ledger_id
            AND gld.currency_code         = fc.currency_code
            AND gld.period_set_name       = gp.period_set_name
            AND gld.accounted_period_type = gp.period_type
            AND gp.adjustment_period_flag = 'N'
            AND so.org_id                 = :P_ORG_ID
            AND gp.start_date             >= (SYSDATE - 730) ) per
          , fla_lease_payment_headers ph
          , fla_lease_assets pa
          , fnd_currencies_b pc
          , hr_operating_units ou
          , xle_entity_profiles lp
          , poz_suppliers_v vd
          , fnd_lookups lc
        WHERE
          la.lease_id                                                  = ld.lease_id
        AND la.lease_type_code                                         = 'EXPENSE'
        AND ld.version_type_code                                       = 'F'
        AND la.org_id                                                  = per.org_id
        AND la.amortization_start_date                                 <= per.period_end_date
        AND ld.lease_detail_id                                         = ph.lease_detail_id
        AND ld.lease_id                                                = ph.lease_id
        AND ph.asset_number                                            = pa.asset_number(   +)
        AND ph.lease_detail_id                                         = pa.lease_detail_id(+)
        AND ph.lease_id                                                = pa.lease_id(       +)
        AND ph.currency_code                                           = pc.currency_code
        AND la.org_id                                                  = ou.organization_id
        AND la.legal_entity_id                                         = lp.legal_entity_id
        AND la.vendor_id                                               = vd.vendor_id
        AND ld.lease_classification_code                               = lc.lookup_code(+)
        AND lc.lookup_type(                               +)           = 'ORA_FLA_LEASE_CLASSIFICATION'
        AND NVL(lc.start_date_active(                     +), SYSDATE) <= SYSDATE
        AND NVL(lc.end_date_active, SYSDATE)                           >= SYSDATE
        AND (
            ph.option_flag = 'N'
          OR ph.option_execution_date IS NULL)
        AND la.org_id = :P_ORG_ID
        AND (
            :P_LEGAL_ENTITY_ID IS NULL
          OR la.legal_entity_id = :P_LEGAL_ENTITY_ID)
        AND (
            :P_PERIOD_NAME IS NULL
          OR per.period_name = :P_PERIOD_NAME) ) ll
      , fla_payment_items pv
    WHERE
      ll.lease_detail_id                          = pv.lease_detail_id
    AND ll.lease_id                               = pv.lease_id
    AND ll.payment_number                         = pv.payment_number
    AND pv.due_date                               > ll.period_end_date
    AND pv.due_date                               <= ll.amortization_end_date
    AND NVL(pv.actual_amount,pv.estimated_amount) <> 0 )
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
  , lease_discount_rate
  , vendor_name
  , fc_precision --Bug#34637439
ORDER BY
  f_ls_num
  , f_ls_dtl_ver