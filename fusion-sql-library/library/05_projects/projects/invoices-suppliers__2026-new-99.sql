-- ============================================================
-- REPORT  : Invoices Suppliers (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : AP_INFO, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, AP_TERMS_TL, FUN_ALL_BUSINESS_UNITS_V, HR_ALL_ORGANIZATION_UNITS_F_VL, HWM_EXT_TIMECARD_DETAIL_V, HWM_TM_REC, HWM_TM_REP_S_PJC_ATRBS_V, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PJB_INV_LINE_DISTS, PJB_INVOICE_HEADERS, PJB_INVOICE_LINES, PJC_COST_DIST_LINES_ALL, PJC_EXP_ITEMS_ALL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_TXN_SOURCES_B, POZ_SUPPLIERS_V
-- PARAMS  : :FROM_BILLING_DATE, :TO_BILLING_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 99.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH cost_dist AS (
    SELECT
        pcdl.expenditure_item_id,
        SUM(pcdl.acct_raw_cost) acct_raw_cost
    FROM
        pjc_cost_dist_lines_all pcdl
    GROUP BY
        pcdl.expenditure_item_id
), ap_info AS (
    SELECT DISTINCT
        aia.invoice_id,
        aia.org_id,
        aia.vendor_id,
        aia.invoice_num,
        aia.invoice_date,
        aia.invoice_received_date,
        aia.terms_id,
        aia.description,
        aila.attribute1
    FROM
        ap_invoices_all      aia,
        ap_invoice_lines_all aila
    WHERE
        aia.invoice_id = aila.invoice_id
), time_data AS (
    SELECT
        htr.tm_rec_id,
        htr.resource_id,
        htr.measure,
        htr.start_time,
        htd.tm_rec_version,
        hta.PJC_PROJECT_ID
    FROM
        hwm_tm_rec                htr,
        hwm_ext_timecard_detail_v htd,
        hwm_tm_rep_s_pjc_atrbs_v  hta
    WHERE
            htr.unit_of_measure = 'HR'
        AND htr.latest_version = 'Y'
        AND htr.resource_type = 'PERSON'
        AND htr.layer_code = 'TIME_RPTD'
        AND htr.orig_tm_rec_id IS NOT NULL
        AND htr.tm_rec_id = htd.tm_rec_id
        AND htd.tm_rec_id = hta.usages_source_id (+)
        AND htd.tm_rec_version = hta.usages_source_version (+)
), main_data AS (
    SELECT
        pih.ra_invoice_number,
        pih.invoice_date,
        pil.invoice_line_id,
        pid.transaction_id,
        pid.transaction_date,
        pid.inv_billed_quantity,
        pid.transaction_project_id,
        pjb.project_id,
        pjt.name            project_name,
        pjc.raw_cost_rate,
        pjc.expenditure_item_id,
        papf.person_id,
        pjc.expenditure_organization_id,
        paam.ass_attribute4 agency_name,
        bu.bu_name,
        dept.name           dept_name,
        ap.invoice_num      vendor_invoice,
        ap.invoice_received_date,
        ap.description      billing_period,
        apt.name            vendor_net_terms,
        aps.due_date        vendor_due_date,
        poz.vendor_name
    FROM
        pjb_invoice_headers            pih,
        pjb_invoice_lines              pil,
        pjb_inv_line_dists             pid,
        pjf_projects_all_b             pjb,
        pjf_projects_all_tl            pjt,
        pjc_exp_items_all              pjc,
        per_all_people_f               papf,
        per_all_assignments_m          paam,
        hr_all_organization_units_f_vl dept,
        pjf_txn_sources_b              pts,
        poz_suppliers_v                poz,
        ap_info                        ap,
        ap_terms_tl                    apt,
        ap_payment_schedules_all       aps,
        fun_all_business_units_v       bu
    WHERE
            pih.invoice_id = pil.invoice_id
		--AND pih.ra_invoice_number = '200133'	
        AND pih.invoice_status_code NOT IN ( 'DRAFT', 'SUBMITTED','REJECTED','TRANSFERRED' )
        AND pil.invoice_line_id = pid.invoice_line_id
        AND pid.bill_transaction_type_code = 'EI'
        AND pjb.project_id = pid.transaction_project_id
        AND pjb.project_status_code = 'ACTIVE'
        AND pjb.project_id = pjt.project_id
        AND pjt.language = 'US'
		--AND pjt.name = 'Test Project Imp'
        AND pid.transaction_id = pjc.expenditure_item_id
        AND pjc.person_type = 'CWK'
        AND pjc.expenditure_organization_id = dept.organization_id (+)
        AND dept.effective_end_date (+) > sysdate
        AND pjc.transaction_source_id = pts.transaction_source_id
        AND pts.transaction_source = 'OTL'
        AND pjc.incurred_by_person_id = papf.person_id
        AND papf.person_id = paam.person_id
        AND paam.effective_latest_change = 'Y'
        AND paam.assignment_status_type = 'ACTIVE'
        AND paam.primary_flag = 'Y'
        AND paam.ass_attribute4 = poz.vendor_name
        AND poz.vendor_id = ap.vendor_id(+)
        AND pjt.name = ap.attribute1(+)
        AND ap.terms_id = apt.term_id(+)
        AND apt.language(+) = 'US'
        AND ap.invoice_id = aps.invoice_id(+)
        AND ap.org_id = bu.bu_id(+)
        AND to_char(pih.invoice_date, 'MM/DD/YYYY') = to_char(ap.invoice_date(+), 'MM/DD/YYYY')
        AND trunc(pid.transaction_date) BETWEEN nvl(:from_billing_date, trunc(pid.transaction_date)) AND nvl(:to_billing_date, trunc(
        pid.transaction_date))
)
SELECT
    m.ra_invoice_number                                             "AR Invoice Number",
    m.invoice_date                                                  "DATE OF INVOICE",
    SUM(m.inv_billed_quantity)                                    no_of_hours_billed_per_customer_invoice,
    SUM(cd.acct_raw_cost)                                           total_cost_invoice,
    ( m.raw_cost_rate * SUM(t.measure) )                            total_cost_proj,
    m.project_name,
    m.raw_cost_rate                                                 cost_per_hour_proj_costing,
    m.dept_name                                                     department,
    m.bu_name                                                       business_unit,
    SUM(t.measure)                                                  no_of_hours_per_timesheet,
    m.agency_name,
    m.vendor_invoice,
    to_char(m.invoice_received_date, 'MM/DD/YYYY')                  "DATE OF VENDOR INVOICE RECEIVED",
    m.vendor_net_terms,
    to_char(m.vendor_due_date, 'MM/DD/YYYY')                        "VENDOR INVOICE DUE DATE",
    m.billing_period                                                "Billing Period",
    abs((m.raw_cost_rate * SUM(t.measure)) - SUM(cd.acct_raw_cost)) "Difference"
FROM
    main_data m,
    cost_dist cd,
    time_data t
WHERE
        1 = 1
    AND m.expenditure_item_id = cd.expenditure_item_id
    AND m.person_id = t.resource_id
    AND to_char(m.transaction_date, 'MM/DD/YYYY') = to_char(t.start_time, 'MM/DD/YYYY')
    AND t.pjc_project_id = m.project_id
GROUP BY
    m.ra_invoice_number,
    m.invoice_date,
    m.project_name,
    m.raw_cost_rate,
    m.dept_name,
    m.bu_name,
    m.agency_name,
    m.vendor_invoice,
    m.invoice_received_date,
    m.vendor_net_terms,
    m.vendor_due_date,
    m.billing_period