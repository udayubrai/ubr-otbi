-- ============================================================
-- REPORT  : Invoices Employees (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PER_PERSON_NAMES_F, PJB_INV_LINE_DISTS, PJC_EXP_COMMENTS, PJC_EXP_ITEMS_ALL, PJF_EXP_TYPES_B, PJF_EXP_TYPES_TL, PJF_PROJ_ELEMENTS_TL, PJF_PROJECTS_ALL_TL, PJF_RBS_ELEMENTS_VL, PJF_TXN_DOCUMENT_TL
-- PARAMS  : :G_INVOICE_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 138.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			Project Preview Invoice STD Report                        	 		|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 30 Aug 2025    		| Uday Bhasker      | Added EXPENDITURE_COMMENT as per Mallik requirement 			|
*===========================================================================================================*
*/

SELECT distinct
  invoicedistributioneo.bill_transaction_type_code
  , substr(expendituretypepeo.expenditure_type_name, 1, 27) expenditure_type_name
  , invoicedistributioneo.transaction_project_id
  , invoicedistributioneo.transaction_task_id
  , invoicedistributioneo.bill_rate bill_rate
  , invoicedistributioneo.bill_employee_billing_title
  , invoicedistributioneo.bill_job_billing_title
  , invoicedistributioneo.trns_currency_code
  , invoicedistributioneo.billing_type_code
  , taskstructurepeo.proj_element_id
  , taskstructurepeo.name task
  , expenditureitempeo.billable_flag
  , expenditureitempeo.bill_hold_flag
  , expenditureitempeo.unit_of_measure
  , projectpeo.project_id
  , projectpeo.name        project_name
  , projectpeo.description project_description
  , ppf.display_name       consultant
, invoicedistributioneo.TRANSACTION_DATE
  /*   , (
  SELECT
  htra.attribute_varchar1
  FROM
  hwm_ext_attrb_detail_v htra
  WHERE
  rec.tm_rec_id        = htra.usages_source_id
  AND rec.tm_rec_version = htra.usages_source_version
  AND rec.tm_rec_id      = htra.tm_rec_id
  AND attribute_category = 'ORA_CUSTOM' ) additional_info
  , to_char(rec.part_date, 'MM-DD-YYYY')    service_period
  , pl.internal_location_code               location
  , ppf.display_name                        consultant
  , to_char(rec.part_date, 'MM-DD-YYYY')    servic_aggregate
  , hz.CITY*/
  , invoicedistributioneo.inv_billed_quantity
  , nvl(types_b.ATTRIBUTE7,9999999) Role_order
  , invoicedistributioneo.INVOICE_DIST_ID
  , invoicedistributioneo.INVOICE_CURR_BILLED_AMT
    , Comments.EXPENDITURE_COMMENT
FROM pjb_inv_line_dists invoicedistributioneo
  -- , okc_k_headers_all_b  contractheaderpeo
  -- , okc_k_lines_vl       contractlinepeo
  , pjf_proj_elements_tl taskstructurepeo
  , pjc_exp_items_all    expenditureitempeo
  , pjf_exp_types_tl     expendituretypepeo
  , PJF_EXP_TYPES_B      types_b
  , pjf_projects_all_tl  projectpeo
  , pjf_rbs_elements_vl  resbreakdownstructurepeo
  , pjf_txn_document_tl  transactiondocumentpeo
  , per_person_names_f   ppf
    , PJC_EXP_COMMENTS     Comments
  /*   , hwm_tm_rec                rec
  , hwm_ext_timecard_detail_v tcdet
  , hwm_tm_rep_s_pjc_atrbs_v  tcpav
  , pjf_projects_all_b        ppab
  , pjf_proj_elements_b       preb
  , per_all_people_f          papf
  , per_all_assignments_m     paam
  , per_locations             pl
  , HZ_LOCATIONS              hz */
WHERE 1                                              =1
AND invoicedistributioneo.transaction_task_id        = taskstructurepeo.proj_element_id (+)
AND taskstructurepeo.language                        = userenv('LANG')
AND invoicedistributioneo.transaction_id             = expenditureitempeo.expenditure_item_id
AND invoicedistributioneo.transaction_type_id        = expendituretypepeo.expenditure_type_id
AND expendituretypepeo.language                      = userenv('LANG')
AND invoicedistributioneo.transaction_type_id        = types_b.expenditure_type_id
AND invoicedistributioneo.transaction_project_id     = projectpeo.project_id (+)
AND projectpeo.language                              = userenv('LANG')
AND invoicedistributioneo.rbs_element_id             = resbreakdownstructurepeo.rbs_element_id (+)
AND invoicedistributioneo.bill_transaction_type_code = 'EI'
  /*------------------Person Details----------------*/
AND ppf.name_type                            = 'GLOBAL'
AND expenditureitempeo.INCURRED_BY_PERSON_ID = ppf.person_id
AND InvoiceDistributionEO.TRANSACTION_ID=Comments.EXPENDITURE_ITEM_ID
  -- AND expenditureitempeo.document_id                   = transactiondocumentpeo.document_id
  -- AND transactiondocumentpeo.language                  = userenv('LANG')
  /*   -------------Contract Details-------------- */
  /*   AND invoicedistributioneo.contract_id                = contractheaderpeo.id
  AND invoicedistributioneo.contract_line_id           = contractlinepeo.id
  AND (
  (
  contractheaderpeo.version_type IN ( 'A'
  , 'C' )
  AND contractheaderpeo.sts_code IN ( 'ACTIVE'
  , 'EXPIRED'
  , 'HOLD'
  , 'CLOSED' ) )
  OR (
  contractheaderpeo.version_type = 'C'
  AND contractheaderpeo.sts_code = 'UNDER_AMENDMENT'
  AND NOT EXISTS
  (
  SELECT
  1
  FROM okc_k_headers_all_b a
  WHERE a.id         = invoicedistributioneo.contract_id
  AND a.version_type = 'A' ) ) )
  AND contractheaderpeo.template_yn = 'N'
  AND contractlinepeo.major_version = contractheaderpeo.major_version */
  ------------------------------PROJECTS TO OTL---------------------------------------
  /* AND rec.latest_version        = 'Y'
  AND nvl(rec.delete_flag, 'N') <> 'Y'
  AND rec.tcsmr_set_id IN
  (
  SELECT
  tcsmr_set_id
  FROM
  fusion.hwm_tcsmr_in_sets
  WHERE
  tcsmrs_id =
  (
  SELECT
  tcsmrs_id
  FROM
  fusion.hwm_tcsmrs_b
  WHERE
  tcsmrs_code = 'PJC' ) )
  AND expenditureitempeo.original_line_number = rec.tm_rec_id
  AND expenditureitempeo.transaction_source_id IN
  (
  SELECT
  transaction_source_id
  FROM
  fusion.pjf_txn_sources_tl
  WHERE
  user_transaction_source = 'Oracle Fusion Time and Labor' )
  AND rec.tm_rec_id               = tcdet.tm_rec_id
  AND tcdet.tm_rec_id             = tcpav.usages_source_id
  AND tcdet.tm_rec_version        = tcpav.usages_source_version
  AND tcpav.pjc_project_id        = projectpeo.project_id
  AND projectpeo.project_id       = ppab.project_id
  AND ppab.project_id             = preb.project_id
  AND tcpav.pjc_task_id           = preb.proj_element_id
  AND rec.resource_id             = papf.person_id
  AND papf.person_id              = paam.person_id
  AND papf.effective_end_date     >= sysdate
  AND paam.assignment_status_type = 'ACTIVE'
  AND paam.assignment_type IN ( 'E'
  , 'C' )
  AND paam.location_id       = pl.location_id
  and paam.location_id       =hz.location_id(+)
  and ppf.EFFECTIVE_END_DATE >=sysdate
  AND papf.person_id         = ppf.person_id
  AND rec.resource_id        = ppf.person_id
  AND ppf.name_type          = 'GLOBAL' */
  -- AND invoicedistributioneo.invoice_id = 100000009900066
AND invoicedistributioneo.invoice_id = :g_invoice_id