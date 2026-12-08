-- ============================================================
-- REPORT  : Revenue Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : GL_PERIOD_NAME, HR_ALL_ORGANIZATION_UNITS_F_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, PAY_PAY_RELATIONSHIPS_DN, PAY_REL_GROUPS_DN, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_LOCATIONS, PJB_BILLING_EVENTS, PJB_REV_DISTRIBUTIONS, PJC_EXP_ITEMS_ALL, PJF_EVENT_TYPES_TL
-- PARAMS  : :P_CONTRACT_NUMBER, :P_CUSTOMER_NAME, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 97.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : revenue, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  rev_amount.*
  , ( us_employee_revenue + uk_employee_revenue + in_employee_revenue + us_contractor_revenue + uk_contractor_revenue ) total_revenue
  -- , ( us_employee_cost + uk_employee_cost + in_employee_cost + us_contractor_cost + uk_contractor_cost ) total_cost
  , ( us_employee_margin + in_employee_margin + us_contractor_margin + uk_contractor_margin ) total_margin
  ,
  -- US Employee %
  CASE
  WHEN
    us_employee_revenue > 0
  THEN
    to_char(round((least(abs(us_employee_margin), us_employee_revenue) / us_employee_revenue) * 100, 2)) || '%'
  ELSE
    '0%'
  END AS us_employee_margin_pct
  ,
  -- IN Employee %
  CASE
  WHEN
    in_employee_revenue > 0
  THEN
    to_char(round((least(abs(in_employee_margin), in_employee_revenue) / in_employee_revenue) * 100, 2)) || '%'
  ELSE
    '0%'
  END AS in_employee_margin_pct
  ,
  -- US Contractor %
  CASE
  WHEN
    us_contractor_revenue > 0
  THEN
    to_char(round((least(abs(us_contractor_margin), us_contractor_revenue) / us_contractor_revenue) * 100, 2)) || '%'
  ELSE
    '0%'
  END AS us_contractor_margin_pct
  ,
  -- UK Contractor %
  CASE
  WHEN
    uk_contractor_revenue > 0
  THEN
    to_char(round((least(abs(uk_contractor_margin), uk_contractor_revenue) / uk_contractor_revenue) * 100, 2)) || '%'
  ELSE
    '0%'
  END AS uk_contractor_margin_pct
FROM (
    SELECT
      hp.party_name AS customer
      , kh.contract_number
      , prd.gl_period_name
      -- , prd.transaction_id
      , SUM(nvl(prd.project_curr_revenue_amt, 0)) project_curr_revenue_amt
      , SUM(nvl(prd.ledger_curr_revenue_amt, 0)) ledger_curr_revenue_amt
      , SUM(nvl(pjb.contract_curr_amt,0)) contract_curr_amt
      , SUM(nvl(prd.cont_curr_revenue_amt,0)) cont_curr_revenue_amt
      , SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN ('US-CONTIGENT'
                                    , 'US-EMPLOYEE'
                                    , 'US-CONTIGENT'
                                    , 'US-EE' )
          AND UPPER(pje.event_type_name) IN('CONVERSION-LABOR-ONSHORE')
          AND upper(pjc.person_type) = 'EMP'
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        WHEN
          upper(pl.country) IN('US')
        THEN
          nvl(prd.project_curr_revenue_amt, 0)
        ELSE
          0
        END ) AS us_employee_revenue
      , SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN ( 'UK-EMPLOYEE'
                                     , 'UK-CW')
          AND UPPER(pje.event_type_name) IN('CONVERSION-LABOR-ONSHORE')
          AND UPPER(pjc.person_type) = 'EMP'
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        WHEN
          UPPER(pl.country) IN( 'GB')
        THEN
          nvl(prd.project_curr_revenue_amt, 0)
        ELSE
          0
        END ) AS uk_employee_revenue
      , SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN ('IN-CONTIGENT'
                                    , 'IN-EMPLOYEE'
                                    , 'IN-EE'
                                    , 'IN-CW')
          AND UPPER(pje.event_type_name) IN('CONVERSION-LABOR-OFFSHORE')
          AND UPPER(pjc.person_type) = 'EMP'
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        WHEN
          pl.country = 'IN'
        THEN
          nvl(prd.project_curr_revenue_amt, 0)
        ELSE
          0
        END ) AS in_employee_revenue
      , SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('US-CONTIGENT'
                                   , 'US-EMPLOYEE'
                                   , 'US-CW'
                                   , 'US -CW')
          AND UPPER(pje.event_type_name) IN ( 'CONVERSION-LABOR-ONSHORE')
          AND UPPER(pjc.person_type) = 'CWK'
        THEN
          round(nvl(prd.ledger_curr_revenue_amt, 0), 2)
        WHEN
          UPPER(pl.country) = 'US'
        THEN
          round(nvl(prd.project_curr_revenue_amt, 0), 2)
        ELSE
          0
        END ) us_contractor_revenue
      , SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('UK-EMPLOYEE'
                                   , 'UK-CW')
          AND UPPER(pje.event_type_name) IN ( 'CONVERSION-LABOR-ONSHORE')
          AND UPPER(pjc.person_type) = 'CWK'
        THEN
          round(nvl(prd.ledger_curr_revenue_amt, 0), 2)
        WHEN
          UPPER(pl.country) = 'GB'
        THEN
          round(nvl(prd.project_curr_revenue_amt, 0), 2)
        ELSE
          0
        END ) uk_contractor_revenue
      , SUM(
        CASE
        WHEN
          UPPER(pje.event_type_name) IN('DISCOUNT OFFSHORE')
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        ELSE
          0
        END ) AS Discount_Offshore
      , SUM(
        CASE
        WHEN
          UPPER(pje.event_type_name) IN('DISCOUNT ONSHORE')
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        ELSE
          0
        END ) AS Discount_Onshore
      , SUM(
        CASE
        WHEN
          UPPER(pje.event_type_name) = 'QUARTERLY PATCH TESTING'
        THEN
          round(nvl(prd.project_curr_revenue_amt, 0), 2)
        ELSE
          0
        END ) quarterly_patch_testing
      , SUM(
        CASE
        WHEN
          UPPER(pje.event_type_name) = 'REVIEW AND IMPACT ANALYSIS'
        THEN
          round(nvl(prd.project_curr_revenue_amt, 0), 2)
        ELSE
          0
        END ) review_impact_analysis
      , SUM(
        CASE
        WHEN
          UPPER(pje.event_type_name) = 'SOFTWARE SUBSCRIPTION REVENUE'
        THEN
          round(nvl(prd.project_curr_revenue_amt, 0), 2)
        ELSE
          0
        END ) software_subscription
      , SUM(
        CASE
        WHEN
          UPPER(pje.event_type_name) = 'INVOICE ADJUSTMENT'
        THEN
          round(nvl(prd.project_curr_revenue_amt, 0), 2)
        ELSE
          0
        END ) invoice_adjustment
      , ( SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('US-CONTIGENT'
                                   , 'US-EMPLOYEE'
                                   , 'US-EE')
          AND UPPER(pje.event_type_name) IN('CONVERSION-LABOR-ONSHORE')
          AND UPPER(pjc.person_type) = 'EMP'
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        WHEN
          UPPER(pl.country) IN('US')
        THEN
          nvl(prd.project_curr_revenue_amt, 0)
        ELSE
          0
        END ) - SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('US-CONTIGENT'
                                   , 'US-EMPLOYEE'
                                   , 'US-EE')
          AND pje.event_type_name IN('CONVERSION-LABOR-ONSHORE')
          AND pjc.person_type = 'EMP'
        THEN
          nvl(pjb.contract_curr_amt, 0)
        WHEN
          pl.country IN('US')
        THEN
          nvl(prd.cont_curr_revenue_amt, 0)
        ELSE
          0
        END ) ) us_employee_margin
      , ( SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('UK-EMPLOYEE'
                                   , 'UK-EE')
          AND UPPER(pje.event_type_name) IN('CONVERSION-LABOR-ONSHORE')
          AND UPPER(pjc.person_type) = 'EMP'
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        WHEN
          UPPER(pl.country) IN('GB')
        THEN
          nvl(prd.project_curr_revenue_amt, 0)
        ELSE
          0
        END ) - SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('UK-EMPLOYEE'
                                   , 'UK-EE')
          AND UPPER(pje.event_type_name) IN('CONVERSION-LABOR-ONSHORE')
          AND UPPER(pjc.person_type) = 'EMP'
        THEN
          nvl(pjb.contract_curr_amt, 0)
        WHEN
          UPPER(pl.country) IN('GB')
        THEN
          nvl(prd.cont_curr_revenue_amt, 0)
        ELSE
          0
        END ) ) uk_employee_margin
      , ( SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('IN-CONTIGENT'
                                   , 'IN-EMPLOYEE'
                                   , 'IN-EE')
          AND UPPER(pje.event_type_name) IN ('CONVERSION-LABOR-OFFSHORE')
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        WHEN
          UPPER(pl.country) IN ('IN')
        THEN
          nvl(prd.project_curr_revenue_amt, 0)
        ELSE
          0
        END ) - SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('IN-CONTIGENT'
                                   , 'IN-EMPLOYEE'
                                   , 'IN-EE')
          AND UPPER(pje.event_type_name) IN ('CONVERSION-LABOR-OFFSHORE')
        THEN
          nvl(pjb.contract_curr_amt, 0)
        WHEN
          UPPER(pl.country) IN ('IN')
        THEN
          nvl(prd.cont_curr_revenue_amt, 0)
        ELSE
          0
        END ) ) in_employee_margin
      , ( SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('US-CONTIGENT'
                                   , 'US-EMPLOYEE'
                                   , 'US-CW'
                                   , 'US -CW')
          AND UPPER(pje.event_type_name) IN ('CONVERSION-LABOR-ONSHORE')
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        WHEN
          UPPER(pl.country) IN ('US')
        THEN
          nvl(prd.project_curr_revenue_amt, 0)
        ELSE
          0
        END ) - SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('US-CONTIGENT'
                                   , 'US-EMPLOYEE'
                                   , 'US-CW'
                                   , 'US -CW')
          AND UPPER(pje.event_type_name) LIKE 'CONVERSION-LABOR-ONSHORE'
        THEN
          nvl(pjb.contract_curr_amt, 0)
        WHEN
          pl.country IN ('US')
        THEN
          nvl(prd.cont_curr_revenue_amt, 0)
        ELSE
          0
        END ) ) us_contractor_margin
      , ( SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('UK-EMPLOYEE'
                                   , 'UK-CW')
          AND UPPER(pje.event_type_name) IN ('CONVERSION-LABOR-ONSHORE')
        THEN
          nvl(prd.ledger_curr_revenue_amt, 0)
        WHEN
          UPPER(pl.country) IN ('GB')
        THEN
          nvl(prd.project_curr_revenue_amt, 0)
        ELSE
          0
        END ) - SUM(
        CASE
        WHEN
          UPPER(pjb.sourcename) IN('UK-EMPLOYEE'
                                   , 'UK-CW')
          AND UPPER(pje.event_type_name) IN ('CONVERSION-LABOR-ONSHORE')
        THEN
          nvl(pjb.contract_curr_amt, 0)
        WHEN
          pl.country IN ('GB')
        THEN
          nvl(prd.cont_curr_revenue_amt, 0)
        ELSE
          0
        END ) ) uk_contractor_margin
      /*   , SUM(
      CASE
      WHEN
      pjb.sourcename IN ('US-Contigent'
      , 'US-Employee'
      , 'UK-Employee'
      , 'US-Contigent'
      , 'US-EE'
      , 'UK-EE'
      , 'US-CW'
      , 'US -CW'
      , 'UK-CW')
      AND pje.event_type_name IN('Conversion-Labor-Onshore')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      WHEN
      pl.country IN('US'
      , 'GB')
      THEN
      nvl(prd.project_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Consulting Onshore (US_UK)"
      ,
      -- Offshore billing (IN)
      SUM(
      CASE
      WHEN
      pjb.sourcename IN ('IN-Contigent'
      , 'IN-Employee'
      , 'IN-EE'
      , 'IN-CW')
      AND pje.event_type_name IN('Conversion-Labor-Offshore')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      WHEN
      pl.country = 'IN'
      THEN
      nvl(prd.project_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "India Resource Billing (Consulting_Offshore)"
      ,
      -- Total billing amount
      SUM(nvl(prd.ledger_curr_revenue_amt, 0)) AS "TotalBilled Amount"
      , dept.name department
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Discount Offshore')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Discount Offshore"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Discount Onshore')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Discount Onshore"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Quarterly Patch Testing')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Quarterly Patch Testing"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Review and Impact Analysis')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Review and Impact Analysis"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Software Subscription Revenue')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Software Subscription on Revenue"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Invoice Adjustment')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Invoice Adjustment"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Deposit')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Deposit"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Conversion-Revenue')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Conversion Revenue"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('GET HI')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "GET HI"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Invoice Adjustment - IN EE')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Invoice Adjustment IN EE"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Invoice Adjustment - UK CW')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Invoice Adjustment  UK CW"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Invoice Adjustment - UK EE')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Invoice Adjustment  UK EE"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Invoice Adjustment - US CW')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Invoice Adjustment US CW"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Invoice Adjustment - US EE')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Invoice Adjustment  US EE"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Marketing Fee')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Marketing Fee"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Marketing Fee Prepaid')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Marketing Fee Prepaid"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('Minimum Bill Amount')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "Minimum Bill Amount"
      , SUM(
      CASE
      WHEN
      pje.event_type_name IN('VAT UK')
      THEN
      nvl(prd.ledger_curr_revenue_amt, 0)
      ELSE
      0
      END ) AS "VAT UK" */
    FROM okc_k_headers_all_b kh
      , okc_k_lines_b kl
      , pjb_rev_distributions prd
      , pjb_billing_events pjb
      , pjf_event_types_tl pje
      , PJC_EXP_ITEMS_ALL pjc
      , per_all_people_f papf
      , pay_pay_relationships_dn pprd
      , pay_rel_groups_dn prg
      , per_all_assignments_m paf
      , per_locations pl
      , hz_cust_site_uses_all hcsu
      , hz_cust_acct_sites_all hcas
      , hz_cust_accounts hca
      , hz_parties hp
      , hr_all_organization_units_f_vl dept
    WHERE 1 = 1
      -- AND kh.contract_number = 'Test Project AMS'
      -- AND prd.gl_period_name='Aug-25'
    AND kh.id = kl.dnz_chr_id
    AND kh.version_type = 'C'
    AND kh.template_yn = 'N'
    AND kh.id = prd.contract_id
    AND kl.id = prd.contract_line_id
    AND kl.major_version = prd.major_version
    AND prd.transaction_id = pjb.event_id (+)
    AND pjb.event_type_id = pje.event_type_id (+)
    AND pje.language(+) = 'US'
    AND prd.transaction_id=pjc.EXPENDITURE_ITEM_ID(+)
    AND pjc.incurred_by_person_id = papf.person_id(+)
    AND papf.person_id = pprd.person_id(+)
    AND pprd.payroll_relationship_id = prg.payroll_relationship_id(+)
    AND prg.group_type(+) = 'A'
    AND prg.assignment_id = paf.assignment_id(+)
    AND paf.effective_latest_change(+) = 'Y'
      -- AND paf.assignment_type(+) = 'E'
    AND paf.assignment_status_type(+) = 'ACTIVE'
    AND paf.primary_flag(+) = 'Y'
    AND paf.location_id = pl.location_id(+)
    AND paf.organization_id = dept.organization_id (+)
    AND kl.ship_to_site_use_id = hcsu.site_use_id
    AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
    AND hcas.cust_account_id = hca.cust_account_id
    AND hca.party_id = hp.party_id
    AND pjb.organization_id = dept.organization_id(+)
    AND (
        prd.gl_period_name IN (:p_period_name)
        OR coalesce(:p_period_name, NULL) IS NULL )
    AND (
        hp.party_name IN (:p_customer_name)
        OR coalesce(:p_customer_name, NULL) IS NULL )
    AND (
        kh.contract_number IN (:p_contract_number)
        OR coalesce(:p_contract_number, NULL) IS NULL )
      -------
      /* AND (
      prd.gl_period_name IN ( :p_period )
      OR least(:p_period) IS NULL )
      AND (
      dept.name IN ( :p_department )
      OR least(:p_department) IS NULL )
      AND (
      pjb.attribute1 IN ( :p_revenue_account )
      OR least(:p_revenue_account) IS NULL ) */
    GROUP BY hp.party_name
      , kh.contract_number
      , prd.gl_period_name
      , dept.name ) rev_amount
  -- , prd.transaction_id
  /* order by kh.contract_number
  ,
  prd.gl_period_name */