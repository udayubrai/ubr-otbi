-- ============================================================
-- REPORT  : Payments Assets (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_LOCATIONS
-- PARAMS  : :LS_DET_LD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 245@2024-11-07_123729 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
payment_number_ph,
otp_flag,
ls_purpose,
payment_type,
option_type,
ls_optn,
pay_st_dt,
pay_end_dt,
ls_liab,
ls_rou,
ls_intcom,
ls_freq,
curr_cd_ph,
ast_num,
lease_detail_id_ph,
lease_id_ph,
ast_st_dt,
ast_end_dt,
ast_units,
ast_uom,
ast_sts_cd,
pay_op_sts,
excer_opt,
pay_inc_app,
fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',pay_inc_app) pay_inc_app_mean,
rev_method,
hier_prop_code,
prop_num,
prop_nm,
prop_loc,
dis_rate_prim,
rate_adder_prim,
dis_rate_sec,
rate_adder_sec,
aep_flag_yn,
amor_ex_pay_flag,
gen_inv_flag,
upfront_flag,
arrears_flag
FROM
(
SELECT  pay_hdr.payment_number payment_number_ph
       ,option_flag otp_flag
       ,fla_common_utils_pkg.get_lookup_meaning ('ORA_FLA_PAYMENT_PURPOSE'
                                                ,pay_hdr.payment_purpose_code) ls_purpose
       ,fla_common_utils_pkg.get_lookup_meaning ('ORA_FLA_PAYMENT_TYPE'
                                                ,pay_hdr.payment_type_code) payment_type
       ,fla_common_utils_pkg.get_lookup_meaning ('ORA_FLA_LEASE_OPTION_TYPE'
                                                ,pay_hdr.option_type_code) option_type
       ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',option_flag) ls_optn
       ,pay_hdr.payment_start_date pay_st_dt
       ,(SELECT max(payment_line_end_date) from fusion.fla_lease_payment_lines 
          WHERE payment_number=pay_hdr.payment_number 
          AND   lease_detail_id = pay_hdr.lease_detail_id)  pay_end_dt
       ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',liability_flag) ls_liab
       ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',rou_asset_flag) ls_rou
       ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',intercompany_flag) ls_intcom
       ,fla_common_utils_pkg.get_lookup_meaning ('ORA_FLA_PAYMENT_FREQUENCY'
                                                ,pay_hdr.payment_frequency_code) ls_freq
       ,pay_hdr.currency_code curr_cd_ph
       ,nvl (pay_hdr.asset_number
            ,'NA') ast_num
       ,pay_hdr.lease_detail_id lease_detail_id_ph
      , pay_hdr.lease_id lease_id_ph
	  ,ast.start_date ast_st_dt
	  ,ast.end_date ast_end_dt
	  ,ast.units_consumed ast_units
	  ,ast.unit_of_measure ast_uom
	  ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_ASSET_STATUS',ast.asset_status_code) ast_sts_cd
	  ,(CASE 
	       WHEN pay_hdr.option_flag = 'Y'
		       THEN fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_OPTION_STATUS',pay_hdr.option_status_code)
		   ELSE
		      fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_PAYMENT_STATUS',pay_hdr.payment_status_code)
	   END) pay_op_sts
      ,(SELECT payment_number
        FROM fla_lease_payment_headers pay_h
        WHERE pay_hdr.parent_payment_id = pay_h.payment_header_id) excer_opt
      ,( CASE WHEN EXISTS (SELECT 1 
	                 FROM fla_increment_payments fip
                     WHERE fip.lease_id = pay_hdr.lease_id 
                     AND fip.lease_detail_id = pay_hdr.lease_detail_id
                     AND fip.payment_number = pay_hdr.payment_number)
           THEN 'Y'
           ELSE 'N'
       END ) pay_inc_app
      ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_REVENUE_METHOD_CODE',pay_hdr.revenue_method_code) rev_method
      ,nvl (prop.hierarchical_property_code,'NA') hier_prop_code
      ,nvl (prop.property_number,'NA') prop_num
      ,nvl (prop.property_description,'NA') prop_nm
      ,NVL2(loc.location_id,loc.location_name||','||loc.description||','||loc.address_line_1||','||loc.town_or_city||','||loc.location_name,'NA') prop_loc
      ,NVL(pay_hdr.prim_regime_interest_rate, fld.prim_regime_interest_rate) dis_rate_prim
      ,NVL(pay_hdr.prim_regime_adder_rate, fld.prim_regime_adder_rate) rate_adder_prim
      ,NVL(pay_hdr.secd_regime_interest_rate, fld.secd_regime_interest_rate) dis_rate_sec
      ,NVL(pay_hdr.secd_regime_adder_rate, fld.secd_regime_adder_rate) rate_adder_sec
      ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',pay_hdr.amortize_exempt_payment_flag) aep_flag_yn
      ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',pay_hdr.amortize_exempt_payment_flag) amor_ex_pay_flag
      ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',pay_hdr.generate_invoice_flag) gen_inv_flag
      ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',pay_hdr.apply_upfront_tax_flag) upfront_flag
      ,fla_common_utils_pkg.get_lookup_meaning('ORA_FLA_YES_NO',pay_hdr.arrears_flag) arrears_flag
FROM    fla_lease_payment_headers pay_hdr,
        fla_lease_assets ast,
        fla_properties_all prop,
        hr_locations loc,
        fla_lease_details fld
WHERE   pay_hdr.lease_id=ast.lease_id(+)
AND     pay_hdr.lease_detail_id=ast.lease_detail_id(+)
AND     pay_hdr.asset_number = ast.asset_number(+)
AND     ast.property_id = prop.property_id(+)
AND     ast.install_site_id = loc.location_id(+)
AND     pay_hdr.lease_detail_id = fld.lease_detail_id
AND     pay_hdr.lease_detail_id = :ls_det_ld
)
ORDER BY otp_flag,
payment_number_ph