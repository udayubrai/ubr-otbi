-- ============================================================
-- REPORT  : Revenue Employees (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, PER_PERSON_NAMES_F_V, PJB_BILLING_EVENTS, PJB_REV_DISTRIBUTIONS, PJF_EVENT_TYPES_TL, PJF_PROJECTS_ALL_B
-- PARAMS  : :P_CONTRACT_NUMBER, :P_CUSTOMER_NAME, :P_FROM_PERIOD, :P_PROJECT_NUMBER, :P_TO_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 88.sql (last saved 2026-11-13)
-- FAMILY  : F420 (variant)
-- TAGS    : revenue, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    data.*,
    CASE
        WHEN total_revenue > 0 THEN
            to_char(round((least(abs(total_margin), total_revenue) / total_revenue) * 100, 2))
            || '%'
        ELSE
            '0%'
    END AS total_margin_pct
FROM
    (
        SELECT DISTINCT
            rev_amount.*,
            ( us_employee_revenue + uk_employee_revenue + in_employee_revenue + us_contractor_revenue + uk_contractor_revenue ) total_revenue,
            ( us_employee_cost + uk_employee_cost + in_employee_cost + us_contractor_cost + uk_contractor_cost )                total_cost,
            ( us_employee_margin + in_employee_margin + us_contractor_margin + uk_contractor_margin )                           total_margin,

            -- US Employee %
            CASE
                WHEN us_employee_revenue > 0 THEN
                    to_char(round((least(abs(us_employee_margin), us_employee_revenue) / us_employee_revenue) * 100, 2))
                    || '%'
                ELSE
                    '0%'
            END                                                                                                                 AS us_employee_margin_pct,

            -- IN Employee %
            CASE
                WHEN in_employee_revenue > 0 THEN
                    to_char(round((least(abs(in_employee_margin), in_employee_revenue) / in_employee_revenue) * 100, 2))
                    || '%'
                ELSE
                    '0%'
            END                                                                                                                 AS in_employee_margin_pct,

            -- US Contractor %
            CASE
                WHEN us_contractor_revenue > 0 THEN
                    to_char(round((least(abs(us_contractor_margin), us_contractor_revenue) / us_contractor_revenue) * 100, 2))
                    || '%'
                ELSE
                    '0%'
            END                                                                                                                 AS us_contractor_margin_pct,

            -- UK Contractor %
            CASE
                WHEN uk_contractor_revenue > 0 THEN
                    to_char(round((least(abs(uk_contractor_margin), uk_contractor_revenue) / uk_contractor_revenue) * 100, 2))
                    || '%'
                ELSE
                    '0%'
            END                                                                                                                 AS uk_contractor_margin_pct
        FROM
            (
                SELECT
                    hp.party_name            customer_name,
                    prb.segment1             project_name,
                    TRIM(kh.contract_number) contract_number,
	-- Discount Offshore
                    SUM(
                        CASE
                            WHEN pje.event_type_name = 'Discount Offshore' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        discount_offshore,

    -- Discount Onshore
                    SUM(
                        CASE
                            WHEN pje.event_type_name = 'Discount Onshore' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        discount_onshore,

    -- Quarterly Patch Testing
                    SUM(
                        CASE
                            WHEN pje.event_type_name = 'Quarterly Patch Testing' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        quarterly_patch_testing,

    -- Review and Impact Analysis
                    SUM(
                        CASE
                            WHEN pje.event_type_name = 'Review and Impact Analysis' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        review_impact_analysis,

    -- Software Subscription
                    SUM(
                        CASE
                            WHEN pje.event_type_name = 'Software Subscription Revenue' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        software_subscription,

    -- Invoice Adjustment
                    SUM(
                        CASE
                            WHEN pje.event_type_name = 'Invoice Adjustment' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        invoice_adjustment,
	-------Revenue Breakdown-----
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('US-Contigent', 'US-Employee', 'US-EE', 'US-CW','US -CW')
                                 AND pje.event_type_name LIKE 'Conversion-Labor-Onshore' THEN
                                round(nvl(prd.ledger_curr_revenue_amt, 0), 2)
                            WHEN pl.legislation_code = 'US' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        us_employee_revenue,
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('UK-Employee', 'UK-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                round(nvl(prd.ledger_curr_revenue_amt, 0), 2)
                            WHEN pl.legislation_code = 'GB' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        uk_employee_revenue,
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('IN-Contigent', 'IN-Employee', 'IN-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                round(nvl(prd.ledger_curr_revenue_amt, 0), 2)
                            WHEN pl.legislation_code = 'IN' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        in_employee_revenue,
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('US-Contigent', 'US-Employee', 'US-CW', 'US -CW')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                round(nvl(prd.ledger_curr_revenue_amt, 0), 2)
                            WHEN pl.legislation_code = 'US' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        us_contractor_revenue,
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('UK-Employee', 'UK-CW')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                round(nvl(prd.ledger_curr_revenue_amt, 0), 2)
                            WHEN pl.legislation_code = 'GB' THEN
                                round(nvl(prd.project_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        uk_contractor_revenue,
	-----------Cost Breakdown
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('US-Contigent', 'US-Employee', 'US-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                round(nvl(pjb.contract_curr_amt, 0), 2)
                            WHEN pl.legislation_code = 'US' THEN
                                round(nvl(prd.cont_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        us_employee_cost,
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('UK-Employee', 'UK-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                round(nvl(pjb.contract_curr_amt, 0), 2)
                            WHEN pl.legislation_code = 'GB' THEN
                                round(nvl(prd.cont_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        uk_employee_cost,
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('IN-Contigent', 'IN-Employee', 'IN-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                round(nvl(pjb.contract_curr_amt, 0), 2)
                            WHEN pl.legislation_code = 'IN' THEN
                                round(nvl(prd.cont_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        in_employee_cost,
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('US-Contigent', 'US-Employee', 'US-CW', 'US -CW')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                round(nvl(pjb.contract_curr_amt, 0), 2)
                            WHEN pl.legislation_code = 'US' THEN
                                round(nvl(prd.cont_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        us_contractor_cost,
                    SUM(
                        CASE
                            WHEN pjb.sourcename IN('UK-Employee', 'UK-CW')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                round(nvl(pjb.contract_curr_amt, 0), 2)
                            WHEN pl.legislation_code = 'GB' THEN
                                round(nvl(prd.cont_curr_revenue_amt, 0), 2)
                            ELSE
                                0
                        END
                    )                        uk_contractor_cost,
	------- Margins (Revenue - Cost) -----
                    ( SUM(
                        CASE
                            WHEN pjb.sourcename IN('US-Contigent', 'US-Employee', 'US-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(prd.ledger_curr_revenue_amt, 0)
                            WHEN pl.legislation_code = 'US' THEN
                                nvl(prd.project_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) - SUM(
                        CASE
                            WHEN pjb.sourcename IN('US-Contigent', 'US-Employee', 'US-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(pjb.contract_curr_amt, 0)
                            WHEN pl.legislation_code = 'US' THEN
                                nvl(prd.cont_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) )                      us_employee_margin,
                    ( SUM(
                        CASE
                            WHEN pjb.sourcename IN('UK-Employee', 'UK-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(prd.ledger_curr_revenue_amt, 0)
                            WHEN pl.legislation_code = 'GB' THEN
                                nvl(prd.project_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) - SUM(
                        CASE
                            WHEN pjb.sourcename IN('UK-Employee', 'UK-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(pjb.contract_curr_amt, 0)
                            WHEN pl.legislation_code = 'GB' THEN
                                nvl(prd.cont_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) )                      uk_employee_margin,
                    ( SUM(
                        CASE
                            WHEN pjb.sourcename IN('IN-Contigent', 'IN-Employee', 'IN-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(prd.ledger_curr_revenue_amt, 0)
                            WHEN pl.legislation_code = 'IN' THEN
                                nvl(prd.project_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) - SUM(
                        CASE
                            WHEN pjb.sourcename IN('IN-Contigent', 'IN-Employee', 'IN-EE')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(pjb.contract_curr_amt, 0)
                            WHEN pl.legislation_code = 'IN' THEN
                                nvl(prd.cont_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) )                      in_employee_margin,
                    ( SUM(
                        CASE
                            WHEN pjb.sourcename IN('US-Contigent', 'US-Employee', 'US-CW', 'US -CW')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(prd.ledger_curr_revenue_amt, 0)
                            WHEN pl.legislation_code = 'US' THEN
                                nvl(prd.project_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) - SUM(
                        CASE
                            WHEN pjb.sourcename IN('US-Contigent', 'US-Employee', 'US-CW', 'US -CW')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(pjb.contract_curr_amt, 0)
                            WHEN pl.legislation_code = 'US' THEN
                                nvl(prd.cont_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) )                      us_contractor_margin,
                    ( SUM(
                        CASE
                            WHEN pjb.sourcename IN('UK-Employee', 'UK-CW')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(prd.ledger_curr_revenue_amt, 0)
                            WHEN pl.legislation_code = 'GB' THEN
                                nvl(prd.project_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) - SUM(
                        CASE
                            WHEN pjb.sourcename IN('UK-Employee', 'UK-CW')
                                 AND pje.event_type_name LIKE 'Conversion-Labor%' THEN
                                nvl(pjb.contract_curr_amt, 0)
                            WHEN pl.legislation_code = 'GB' THEN
                                nvl(prd.cont_curr_revenue_amt, 0)
                            ELSE
                                0
                        END
                    ) )                      uk_contractor_margin
    --pjb.contract_curr_amt
                FROM
                    pjb_billing_events     pjb,
                    pjf_projects_all_b     prb,
                    pjb_rev_distributions  prd,
                    okc_k_headers_all_b    kh,
                    okc_k_lines_b          kl,
                    gl_periods             gp,
                    hz_cust_site_uses_all  hcsu,
                    hz_cust_acct_sites_all hcas,
                    hz_cust_accounts       hca,
                    hz_parties             hp,
                    pjf_event_types_tl     pje,
                    per_person_names_f_v   pl
                WHERE
                        pjb.invoiced_flag = 'F'
                    AND prb.project_id = pjb.project_id
                    AND prd.transaction_id = pjb.event_id (+)
                    AND kh.version_type = 'C'
                    AND kh.template_yn = 'N'
                    AND kh.id = prd.contract_id
                    AND kh.id = kl.dnz_chr_id
                    AND kl.id = prd.contract_line_id
                    AND kl.major_version = prd.major_version
    --AND TRIM(kh.contract_number) = 'Aero P2 Imp'
                    AND gp.period_name = prd.gl_period_name
                    AND gp.period_set_name = 'US Fiscal'
                    AND gp.adjustment_period_flag = 'N'
                    AND kh.ship_to_site_use_id = hcsu.site_use_id
                    AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
                    AND hcas.cust_account_id = hca.cust_account_id
                    AND hca.party_id = hp.party_id
                    AND pjb.event_type_id = pje.event_type_id (+)
                    AND pje.language (+) = userenv('LANG')
                    AND pl.person_id (+) = prd.person_id
                    AND gp.start_date >= (
                        SELECT
                            start_date
                        FROM
                            gl_periods
                        WHERE
                                period_name = :p_from_period
                            AND period_set_name = 'US Fiscal'
                            AND adjustment_period_flag = 'N'
                    )
                    AND gp.end_date <= (
                        SELECT
                            end_date
                        FROM
                            gl_periods
                        WHERE
                                period_name = :p_to_period
                            AND period_set_name = 'US Fiscal'
                            AND adjustment_period_flag = 'N'
                    )
                    AND ( :p_customer_name IS NULL
                          OR hp.party_name = :p_customer_name )
                    AND ( :p_contract_number IS NULL
                          OR TRIM(kh.contract_number) IN ( :p_contract_number ) )
                    AND ( :p_project_number IS NULL
                          OR prb.segment1 = :p_project_number )
                GROUP BY
                    TRIM(kh.contract_number),
                    prb.segment1,
                    hp.party_name
            ) rev_amount
        ORDER BY
            rev_amount.project_name ASC
    ) data