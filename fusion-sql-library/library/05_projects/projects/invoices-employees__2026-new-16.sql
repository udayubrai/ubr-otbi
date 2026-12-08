-- ============================================================
-- REPORT  : Invoices Employees (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL, HWM_EXT_ATTRB_DETAIL_V, HWM_EXT_TIMECARD_DETAIL_V, HWM_TCSMR_IN_SETS, HWM_TCSMRS_B, HWM_TM_REC, HWM_TM_REP_S_PJC_ATRBS_V, HZ_LOCATIONS, OKC_K_HEADERS_ALL_B, OKC_K_LINES_VL, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_LOCATIONS, PER_PERSON_NAMES_F, PJB_INV_LINE_DISTS, PJC_EXP_ITEMS_ALL, PJF_EXP_TYPES_B, PJF_EXP_TYPES_TL, PJF_PROJ_ELEMENTS_B, PJF_PROJ_ELEMENTS_TL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_RBS_ELEMENTS_VL, PJF_TXN_DOCUMENT_TL, PJF_TXN_SOURCES_TL
-- PARAMS  : :G_INVOICE_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 16.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 
CASE when dm_document_id is null THEN 'NO' ELSE 'YES' END Attachment,
main.*
FROM(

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
  , (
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
  , invoicedistributioneo.inv_billed_quantity
  , nvl(types_b.ATTRIBUTE7,9999999) Role_order
  , hz.CITY
, invoicedistributioneo.INVOICE_DIST_ID
, invoicedistributioneo.INVOICE_CURR_BILLED_AMT
, expenditureitempeo.EXPENDITURE_COMMENT
,  (SELECT
  fdt.dm_document_id
FROM
  fnd_attached_documents fad
  , fnd_documents_tl     fdt
WHERE
  fad.entity_name   = 'AP_INVOICES_ALL'
AND fad.pk1_value   = expenditureitempeo.ORIGINAL_HEADER_ID
AND fdt.document_id = fad.document_id
AND fdt.language    = 'US'
AND ROWNUM=1) dm_document_id
FROM
  pjb_inv_line_dists          invoicedistributioneo
  , okc_k_headers_all_b       contractheaderpeo
  , okc_k_lines_vl            contractlinepeo
  , pjf_proj_elements_tl      taskstructurepeo
  , pjc_exp_items_all         expenditureitempeo
  , pjf_exp_types_tl          expendituretypepeo
  , PJF_EXP_TYPES_B           types_b
  , pjf_projects_all_tl       projectpeo
  , pjf_rbs_elements_vl       resbreakdownstructurepeo
  , pjf_txn_document_tl       transactiondocumentpeo
  , hwm_tm_rec                rec
  , hwm_ext_timecard_detail_v tcdet
  , hwm_tm_rep_s_pjc_atrbs_v  tcpav
  , pjf_projects_all_b        ppab
  , pjf_proj_elements_b       preb
  , per_all_people_f          papf
  , per_all_assignments_m     paam
  , per_locations             pl
  , per_person_names_f        ppf
  , HZ_LOCATIONS              hz
WHERE
  invoicedistributioneo.contract_id                  = contractheaderpeo.id
AND invoicedistributioneo.contract_line_id           = contractlinepeo.id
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
AND expenditureitempeo.document_id                   = transactiondocumentpeo.document_id
AND transactiondocumentpeo.language                  = userenv('LANG')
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
        FROM
          okc_k_headers_all_b a
        WHERE
          a.id             = invoicedistributioneo.contract_id
        AND a.version_type = 'A' ) ) )
AND contractheaderpeo.template_yn = 'N'
AND contractlinepeo.major_version = contractheaderpeo.major_version
  ------------------------------PROJECTS TO OTL---------------------------------------
AND rec.latest_version        = 'Y'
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
AND ppf.name_type          = 'GLOBAL'
  --AND invoicedistributioneo.invoice_id = 100000005385330
AND invoicedistributioneo.invoice_id = :g_invoice_id
-- AND contractheaderpeo.CONTRACT_NUMBER='GM1-50001'
)main