-- ============================================================
-- REPORT  : Invoices Employees (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, HR_ALL_ORGANIZATION_UNITS_F_VL, HWM_EXT_TIMECARD_DETAIL_V, HWM_TM_REC, HWM_TM_REP_S_PJC_ATRBS_V, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F, PJB_INV_LINE_DISTS, PJB_INVOICE_HEADERS, PJB_INVOICE_LINES, PJC_EXP_ITEMS_ALL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_TXN_SOURCES_B, POZ_SUPPLIERS_V
-- PARAMS  : :FROM_BILLING_DATE, :TO_BILLING_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 72.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Invoice_Table AS
     (
       SELECT DISTINCT
         aia.invoice_id
         , aia.org_id
         , aia.vendor_id
         , aia.invoice_num
         , aia.invoice_date
         , aia.invoice_received_date
         , aia.terms_id
         , aia.description
         , aila.attribute1
       FROM ap_invoices_all aia
         , ap_invoice_lines_all aila
       WHERE 1=1
       AND aia.invoice_id = aila.invoice_id )
SELECT
  pih.ra_invoice_number "AR Invoice Number"
  , pih.invoice_date "DATE OF INVOICE"
  , SUM(pid.inv_billed_quantity) no_of_hours_billed_per_customer_invoice
  , SUM(pid.inv_curr_unit_price * pid.inv_billed_quantity) total_cost_invoice
  , ( pjc.raw_cost_rate * SUM(htr.measure) ) total_cost_proj
  , pjt.name project_name
  , pjc.raw_cost_rate cost_per_hour_proj_costing
  , dept.name department
  -- , bu.bu_name Business_unit
  , SUM(htr.measure) no_of_hours_per_timesheet
  , paam.ass_attribute4 agency_name
  -- , IT.invoice_num vendor_invoice
  -- , ap.invoice_num vendor_invoice
  -- , to_char(ap.invoice_received_date, 'MM/DD/YYYY') "DATE OF VENDOR INVOICE RECEIVED"
  -- , apt.name vendor_net_terms
  -- , to_char(aps.due_date, 'MM/DD/YYYY') "VENDOR INVOICE DUE DATE"
  -- , ap.description "Billing Period"
  , ABS((pjc.raw_cost_rate * SUM(htr.measure))-(SUM(pid.inv_curr_unit_price * pid.inv_billed_quantity))) "Difference"
FROM pjb_invoice_headers pih
  , pjb_invoice_lines pil
  , pjb_inv_line_dists pid
  , pjf_projects_all_b pjb
  , pjf_projects_all_tl pjt
  , pjc_exp_items_all pjc
  , hr_all_organization_units_f_vl dept
  , pjf_txn_sources_b pts
  , per_all_people_f papf
  , per_person_names_f ppf
  , hwm_tm_rec htr
  , hwm_ext_timecard_detail_v htd
  , hwm_tm_rep_s_pjc_atrbs_v hta
  , per_all_assignments_m paam
  , poz_suppliers_v poz
  -- , Invoice_Table IT
  /*   , (
  SELECT DISTINCT
  aia.invoice_id
  , aia.org_id
  , aia.vendor_id
  , aia.invoice_num
  , aia.invoice_date
  , aia.invoice_received_date
  , aia.terms_id
  , aia.description
  , aila.attribute1
  FROM ap_invoices_all aia
  , ap_invoice_lines_all aila
  WHERE 1=1
  AND aia.invoice_id = aila.invoice_id ) ap */
  -- , ap_terms_tl apt
  -- , ap_payment_schedules_all aps
  -- , fun_all_business_units_v bu
WHERE 1 = 1
AND pih.invoice_id = pil.invoice_id
AND pih.ra_invoice_number = '200132'
  --AND pil.invoice_line_num='3'
  --AND pid.transaction_id='93005'--'93005',104389
AND pih.invoice_status_code <> 'DRAFT'
AND pil.invoice_line_id = pid.invoice_line_id
AND pid.bill_transaction_type_code = 'EI'
AND pjb.project_id = pid.transaction_project_id
AND pjb.project_status_code = 'ACTIVE'
AND pjb.project_id = pjt.project_id
AND pjt.language = 'US'
  --AND pjt.name = 'Test Project Imp'
AND pid.transaction_id = pjc.expenditure_item_id
AND pjc.person_type = 'CWK'
AND pjc.expenditure_organization_id = dept.organization_id(+)
AND dept.effective_end_date(+) > SYSDATE
AND pjc.transaction_source_id = pts.transaction_source_id
AND pts.transaction_source = 'OTL'
AND pjc.incurred_by_person_id = papf.person_id
AND papf.person_id = ppf.person_id
AND ppf.name_type = 'GLOBAL'
AND papf.person_id = htr.resource_id
AND TO_CHAR(pid.transaction_date, 'MM/DD/YYYY') = TO_CHAR(htr.start_time, 'MM/DD/YYYY')
AND htr.unit_of_measure = 'HR'
AND htr.latest_version = 'Y'
AND htr.resource_type = 'PERSON'
AND htr.layer_code = 'TIME_RPTD'
AND htr.orig_tm_rec_id IS NOT NULL
AND htr.tm_rec_id = htd.tm_rec_id
AND htd.tm_rec_id = hta.usages_source_id(+)
AND htd.tm_rec_version = hta.usages_source_version(+)
AND hta.pjc_project_unit = pjb.project_unit_id
AND papf.person_id = paam.person_id
AND paam.effective_latest_change = 'Y'
AND paam.assignment_status_type = 'ACTIVE'
AND paam.primary_flag = 'Y'
AND paam.ass_attribute4 = poz.vendor_name
-- AND poz.vendor_id = IT.vendor_id
-- AND pjt.name = IT.attribute1
  /* AND poz.vendor_id = ap.vendor_id
  AND pjt.name = ap.attribute1
  AND ap.terms_id = apt.term_id
  AND apt.language = 'US'
  AND ap.invoice_id = aps.invoice_id
  AND ap.org_id=bu.bu_id 
-- AND TO_CHAR(pih.invoice_date, 'MM/DD/YYYY') = TO_CHAR(ap.invoice_date, 'MM/DD/YYYY')*/
AND TRUNC(pid.transaction_date) BETWEEN ( NVL(:from_billing_date, TRUNC(pid.transaction_date)) ) AND (
    NVL(:to_billing_date, TRUNC(pid.transaction_date)) )
GROUP BY pih.ra_invoice_number
  , pih.invoice_date
  , pjt.name
  , pjc.raw_cost_rate
  , dept.name
  -- , bu.bu_name
  , paam.ass_attribute4
  -- , IT.invoice_num
  -- , ap.invoice_received_date
  -- , apt.name
  -- , aps.due_date
  -- , ap.description