-- ============================================================
-- REPORT  : Revenue Payments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :P_END_DATE, :P_LEG_ENT_NM, :P_START_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 247@2024-11-07_124018 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : revenue, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  *
from
  (
    SELECT
      s.currency_code||'-'||rc.meaning s_cu_reg
                      , s.currency_code s_curr
                      , rc.meaning s_regime
                      , s.period_name s_period
                      , s.schedule_date s_sch_date
                      , SUM(s.adjusted_liability_amount) s_adj_liab_amt
                      , SUM(s.opening_liability_amount) s_op_liab_amt
                      , SUM(s.interest_amount) s_int_amt
                      , SUM(s.final_payment_amount) s_pay_amt
                      , SUM(s.contingent_amount) s_cont_amt
                      , SUM(s.closing_liability_amount) s_cls_liab_amt
                      , SUM(s.lease_expense) s_ls_expense_amt
                      , SUM(DECODE(s.lease_classification_code
                      ,'FINANCE',s.adjusted_fin_rou_amount
          ,'OPERATING',s.adjusted_oper_rou_amount)) s_adj_rou_amt
      , SUM(DECODE(s.lease_classification_code
                      ,'FINANCE',s.opening_fin_rou_amount
          ,'OPERATING',s.opening_oper_rou_amount)) s_open_rou_amt
      , SUM(DECODE(s.lease_classification_code
                      ,'FINANCE',s.fin_amortization
          ,'OPERATING',s.oper_amortization)) s_amort_amt
      , SUM(DECODE(s.lease_classification_code
                      ,'FINANCE',s.closing_fin_rou_amount
          ,'OPERATING',s.closing_oper_rou_amount)) s_close_rou_amt
      , SUM(s.reclass_stl_amount) s_rec_stl_amt
      , SUM(s.closing_stl_amount) s_cls_stl_amt
      , SUM(s.reclass_ltl_amount) s_rec_ltl_amt
      , SUM(s.closing_ltl_amount) s_cls_ltl_amt
      , SUM(s.oper_lease_revenue) s_oper_ls_rev
      , SUM(s.oper_non_lease_revenue) s_oper_nonls_rev
      , SUM(s.oper_uer_amount) s_oper_uer_amt
      , s.schedule_end_date s_end_date
      , s.schedule_start_date s_start_date
      , (fla_common_utils_pkg.get_legal_entity_name(fla.legal_entity_id)) leg_ent_nm
    FROM
      (
        SELECT
          lease_id
          , payment_number
          , currency_code
          , regime_code
          , primary_regime_flag
          , period_name
          , MAX(schedule_date) schedule_date
          , MIN(NVL(opening_liability_amount,0)) KEEP(DENSE_RANK FIRST ORDER BY schedule_start_date) opening_liability_amount
          , SUM(adjusted_liability_amount) adjusted_liability_amount
          , SUM(interest_amount) interest_amount
          , SUM(final_payment_amount) final_payment_amount
          , SUM(contingent_amount) contingent_amount
          , MIN(NVL(closing_liability_amount,0)) KEEP(DENSE_RANK FIRST ORDER BY schedule_end_date DESC) closing_liability_amount
          , MIN(NVL(opening_fin_rou_amount,0)) KEEP(DENSE_RANK FIRST ORDER BY schedule_start_date) opening_fin_rou_amount
          , SUM(adjusted_fin_rou_amount) adjusted_fin_rou_amount
          , SUM(fin_amortization) fin_amortization
          , MIN(NVL(closing_fin_rou_amount,0)) KEEP(DENSE_RANK FIRST ORDER BY schedule_end_date DESC) closing_fin_rou_amount
          , SUM(adjusted_oper_rou_amount) adjusted_oper_rou_amount
          , MIN(NVL(opening_oper_rou_amount,0)) KEEP(DENSE_RANK FIRST ORDER BY schedule_start_date) opening_oper_rou_amount
          , SUM(oper_amortization) oper_amortization
          , SUM(lease_expense) lease_expense
          , MIN(NVL(closing_oper_rou_amount,0)) KEEP(DENSE_RANK FIRST ORDER BY schedule_end_date DESC) closing_oper_rou_amount
          , SUM(reclass_stl_amount) reclass_stl_amount
          , MIN(NVL(closing_stl_amount,0)) KEEP(DENSE_RANK FIRST ORDER BY schedule_end_date DESC) closing_stl_amount
          , SUM(reclass_ltl_amount) reclass_ltl_amount
          , MIN(NVL(closing_ltl_amount,0)) KEEP(DENSE_RANK FIRST ORDER BY schedule_end_date DESC) closing_ltl_amount
          , SUM(oper_lease_revenue) oper_lease_revenue
          , SUM(oper_non_lease_revenue) oper_non_lease_revenue
          , MIN(NVL(oper_uer_amount,0)) KEEP(DENSE_RANK FIRST ORDER BY schedule_end_date DESC) oper_uer_amount
          , MAX(schedule_end_date) schedule_end_date
          , MIN(schedule_start_date) schedule_start_date
          , lease_classification_code
        FROM
          fla_draft_schedules_v
        WHERE
          lease_classification_code != 'EXEMPT'
        GROUP BY
          payment_number
          , lease_id
          , currency_code
          , regime_code
          , primary_regime_flag
          , lease_classification_code
          , period_name ) s
          , fnd_lookups rc
          , fla_leases_all fla
    WHERE
      s.regime_code                     = rc.lookup_code(+)
    and rc.lookup_type(              +) = 'ORA_FLA_REGIME_CODE'
      -- and s.lease_id                      = :lease_id_ld
    and s.lease_id = fla.lease_id
	AND (s.schedule_start_date >=(:P_START_DATE) or (:P_START_DATE) is NULL)
	AND (s.schedule_end_date <=(:P_END_DATE) or (:P_END_DATE) is NULL)
    GROUP BY
      s.currency_code
      , s.primary_regime_flag
      , rc.meaning
      , s.period_name
      , s.schedule_date
      , s.schedule_end_date
      , s.schedule_start_date
      , (fla_common_utils_pkg.get_legal_entity_name(fla.legal_entity_id))
    ORDER BY
      s.currency_code
      , s.primary_regime_flag desc
      , s.schedule_date )
WHERE
  leg_ent_nm= (:p_leg_ent_nm)