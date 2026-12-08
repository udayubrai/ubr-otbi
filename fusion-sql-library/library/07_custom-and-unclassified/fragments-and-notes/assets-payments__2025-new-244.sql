-- ============================================================
-- REPORT  : Assets Payments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :P_LEASE_ID, :P_LEG_ENT_NM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 244@2024-11-07_101917 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : assets, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT * FROM (
SELECT
  (fla_common_utils_pkg.get_legal_entity_name(fla.legal_entity_id)) leg_ent_nm
    ,(fla_common_utils_pkg.get_business_unit_name(fla.org_id)) ls_bu
    ,fla_accounting_utils_pkg.get_ledger_currency((fla_common_utils_pkg.get_ledger_id(fla.org_id)))fun_cur
    ,fla.lease_number ls_num
    ,fla.lease_name ls_nm
    ,fld.version_num ls_dtl_ver
    ,fla.lease_start_date st_dt
    ,fld.termination_date ter_dt
    ,fla.amortization_start_date amor_st_dt
    ,fld.amortization_end_date amor_end_dt
    ,fla_common_utils_pkg.get_lease_year_month_days(fla.lease_start_date,fld.termination_date) lease_term
    ,DECODE(nvl(fld.transaction_type_code,'BOOKING')
    ,'BOOKING',null
      ,fld.commencement_date) acd_date
    ,DECODE(nvl(fld.transaction_type_code,'BOOKING')
    ,'BOOKING',null
      ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_ACCT_TRN_TYPE',fld.transaction_type_code)) amend_type
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_TRN_SUBTYPE',fld.transaction_subtype_code) amend_subtype
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_AMORT_PRORATION_RULE',fla.amortization_proration_code) pron_rul
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_LEASE_STATUS',fla.lease_status_code) ls_sts_cd
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_LEASE_CLASSIFICATION',fld.lease_classification_code) ls_class
  ,NVL(fld.prim_regime_interest_rate,0) dis_rate
  ,NVL(fld.prim_regime_adder_rate,0) addr_rate
  ,fld.lease_detail_id ls_det_ld
  ,fla.lease_id lease_id_ld
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',NVL(fla.increase_applicable_flag,'N')) incr_flag
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_LEASE_TYPE',fla.lease_type_code) lease_type
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_LEASE_ASSET_TYPE',fla.lease_asset_type_code) ast_type
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_LEASE_CLASSIFICATION',fld.lease_secondary_classif_code) ls_sec_class
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',NVL(fla.enable_subleases_flag,'N')) enable_subleases_flag
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',NVL(
  (
    select
      'Y'
    from
      fla_leases_all
    where
      headlease_lease_id = fla.lease_id
    and sublease_flag    = 'Y'
    and lease_status_code in ('DRAFT'
                             ,'ACT')
    AND ROWNUM = 1),'N')) sl_assets
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',NVL(sublease_flag,'N')) sublease_flag
  ,(
    select
      lease_number
    from
      fla_leases_all
    where
      lease_id = fla.headlease_lease_id) headlease_number
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_REGIME_CODE',sys_all.primary_regime_code) ls_prm_reg
  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_REGIME_CODE',sys_all.secondary_regime_code) ls_sec_reg
  ,(
    case
    when
      (
        select
          count(*)
        from
          fla_lease_payment_headers
        where
          APPLY_UPFRONT_TAX_FLAG = 'Y'
        and lease_id             = :p_lease_id) = 0
    then
      'N'
    else
      'Y'
    end) ls_upt_yn
FROM
  fla_leases_all fla
  ,fla_lease_details fld
  ,fla_system_options_all sys_all
WHERE
  -- fla.lease_id            = :p_lease_id
AND fla.lease_id          = fld.lease_id
and fla.org_id            = sys_all.org_id
AND fld.version_type_code = 'F'
)
WHERE leg_ent_nm= (:p_leg_ent_nm)
-- AND 