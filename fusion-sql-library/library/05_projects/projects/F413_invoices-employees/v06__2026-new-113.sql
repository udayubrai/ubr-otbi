-- ============================================================
-- REPORT  : Invoices Employees (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FND_VS_VALUES_VL, HWM_EXT_ATTRB_DETAIL_V, HWM_EXT_TIMECARD_DETAIL_V, HWM_TCSMR_IN_SETS, HWM_TCSMRS_B, HWM_TM_REC, HWM_TM_REP_S_PJC_ATRBS_V, HZ_LOCATIONS, OKC_K_HEADERS_ALL_B, OKC_K_LINES_VL, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_LOCATIONS, PER_PERSON_NAMES_F, PJB_INV_LINE_DISTS, PJC_EXP_ITEMS_ALL, PJF_EXP_TYPES_B, PJF_EXP_TYPES_TL, PJF_PROJ_ELEMENTS_B, PJF_PROJ_ELEMENTS_TL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_RBS_ELEMENTS_VL, PJF_TXN_DOCUMENT_TL, PJF_TXN_SOURCES_TL
-- PARAMS  : :G_INVOICE_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 113.sql (last saved 2026-11-13)
-- FAMILY  : F413 (variant)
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
| 09 Aug 2025    		| Uday Bhasker      | Added subquery to pick the latest Record from HCM.			|
| 09 Aug 2025    		| Uday Bhasker      | Removed latest_version and delete_flag .						|
*===========================================================================================================*
*/
SELECT
  bill_transaction_type_code
  -- , transaction_date
  , transaction_project_id
  , transaction_task_id
  , bill_rate
  , bill_employee_billing_title
  , bill_job_billing_title
  , billing_type_code
  , proj_element_id
  , task
  ,
  -- expenditure_item_id,
  billable_flag
  , bill_hold_flag
  , unit_of_measure
  , expenditure_type_name
  , project_id
  , project_name
  , project_description
  , start_time
  , additional_info
  , service_period
  , location
  , consultant
  , servic_aggregate
  ,
  -- inv_billed_quantity,
  payroll_from
  , payroll_to
  , Role_order
  , CITY
  , SUM(day_1) day_1
  , SUM(day_2) day_2
  , SUM(day_3) day_3
  , SUM(day_4) day_4
  , SUM(day_5) day_5
  , SUM(day_6) day_6
  , SUM(day_7) day_7
  , SUM(day_8) day_8
  , SUM(day_9) day_9
  , SUM(day_10) day_10
  , SUM(day_11) day_11
  , SUM(day_12) day_12
  , SUM(day_13) day_13
  , SUM(day_14) day_14
  , SUM(day_15) day_15
  , SUM(day_16) day_16
  , SUM(day_17) day_17
  , SUM(day_18) day_18
  , SUM(day_19) day_19
  , SUM(day_20) day_20
  , SUM(day_21) day_21
  , SUM(day_22) day_22
  , SUM(day_23) day_23
  , SUM(day_24) day_24
  , SUM(day_25) day_25
  , SUM(day_26) day_26
  , SUM(day_27) day_27
  , SUM(day_28) day_28
  , SUM(day_29) day_29
  , SUM(day_30) day_30
  , SUM(day_31) day_31
  , SUM(inv_billed_quantity) inv_billed_quantity
  , Category_flag
  , decode(category
           , 'Not Applicable', ''
           , category) category
  , SUM(inv_billed_quantity * NB_BILL_RATE) total_measure_rate
  , SUM(
    CASE
    WHEN
      task = 'Non-billable'
    THEN
      inv_billed_quantity * bill_rate
    ELSE
      0
    END ) AS total_NB_bill_rate
  , PO_NUMBER
  , INVOICE_LINE_ID
FROM (
    SELECT
      invoicedistributioneo.bill_transaction_type_code
      -- , to_char(invoicedistributioneo.transaction_date, 'YYYY-MM-DD') transaction_date
      
      , invoicedistributioneo.transaction_project_id
      , invoicedistributioneo.transaction_task_id
      ,
      CASE
      WHEN
        taskstructurepeo.name = 'Non-billable'
      THEN
        0.00
      ELSE
        invoicedistributioneo.bill_rate
      END NB_BILL_RATE
      , invoicedistributioneo.bill_rate bill_rate
      , invoicedistributioneo.bill_employee_billing_title
      , invoicedistributioneo.bill_job_billing_title
      , invoicedistributioneo.trns_currency_code
      ,
      -- InvoiceDistributionEO.invoice_curr_billed_amt,
      invoicedistributioneo.billing_type_code
      , taskstructurepeo.proj_element_id
      , taskstructurepeo.name task
      ,
      -- expenditureitempeo.expenditure_item_id,
      expenditureitempeo.billable_flag
      , expenditureitempeo.bill_hold_flag
      ,
      --expenditureitempeo.quantity,
      expenditureitempeo.unit_of_measure
      , substr(expendituretypepeo.expenditure_type_name, 1, 27) expenditure_type_name
      , projectpeo.project_id
      , projectpeo.name project_name
      , projectpeo.description project_description
      ,
      CASE
      WHEN
        ( to_number(substr(rec.start_time, 9, 2)) < 16 )
      THEN
        '01'
      ELSE
        '16'
      END start_time
      , (
        SELECT
          htra.attribute_varchar1
        FROM hwm_ext_attrb_detail_v htra
        WHERE rec.tm_rec_id = htra.usages_source_id
        AND rec.tm_rec_version = htra.usages_source_version
        AND rec.tm_rec_id = htra.tm_rec_id
        AND attribute_category = 'ORA_CUSTOM' ) additional_info
      , to_char(rec.part_date, 'MM-DD-YYYY') service_period
      , to_char(to_date(to_char(rec.part_date, 'MM-DD-YYYY'), 'MM-DD-YYYY') -
      CASE
      WHEN
        to_char(rec.part_date, 'DD') = '15'
        OR to_char(rec.part_date, 'DD') = '30'
      THEN
        INTERVAL '14' DAY
      WHEN
        to_char(rec.part_date, 'DD') = '31'
      THEN
        INTERVAL '15' DAY
      ELSE
        INTERVAL '14' DAY
      END, 'MM-DD-YYYY') payroll_from
      , to_char(rec.part_date, 'MM-DD-YYYY') payroll_to
      ,
      CASE
      WHEN
        pl.internal_location_code = 'US HQ'
      THEN
        (
          SELECT
            fvl.description
          FROM hwm_ext_attrb_detail_v htra
            , fnd_vs_values_vl fvl
          WHERE rec.tm_rec_id = htra.usages_source_id
            AND rec.tm_rec_version = htra.usages_source_version
            AND rec.tm_rec_id = htra.tm_rec_id
            AND htra.attribute_category = 'ORA_CUSTOM'
            AND TO_CHAR(fvl.value_id) = TO_CHAR(htra.attribute_varchar2)
            AND fvl.attribute_category = 'CUSTOM_US_STATES' )
      ELSE
        pl.internal_location_code
      END location
      ,
      --  pl.internal_location_code                                                                                   location,
      ppf.display_name consultant
      , to_char(rec.part_date, 'MM-DD-YYYY') servic_aggregate
      , invoicedistributioneo.inv_billed_quantity
      , nvl(types_b.ATTRIBUTE7,9999999) Role_order
      , hz.CITY
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 1, invoicedistributioneo.inv_billed_quantity) day_1
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 2, invoicedistributioneo.inv_billed_quantity) day_2
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 3, invoicedistributioneo.inv_billed_quantity) day_3
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 4, invoicedistributioneo.inv_billed_quantity) day_4
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 5, invoicedistributioneo.inv_billed_quantity) day_5
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 6, invoicedistributioneo.inv_billed_quantity) day_6
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 7, invoicedistributioneo.inv_billed_quantity) day_7
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 8, invoicedistributioneo.inv_billed_quantity) day_8
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 9, invoicedistributioneo.inv_billed_quantity) day_9
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 10, invoicedistributioneo.inv_billed_quantity) day_10
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 11, invoicedistributioneo.inv_billed_quantity) day_11
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 12, invoicedistributioneo.inv_billed_quantity) day_12
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 13, invoicedistributioneo.inv_billed_quantity) day_13
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 14, invoicedistributioneo.inv_billed_quantity) day_14
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 15, invoicedistributioneo.inv_billed_quantity) day_15
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 16, invoicedistributioneo.inv_billed_quantity) day_16
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 17, invoicedistributioneo.inv_billed_quantity) day_17
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 18, invoicedistributioneo.inv_billed_quantity) day_18
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 19, invoicedistributioneo.inv_billed_quantity) day_19
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 20, invoicedistributioneo.inv_billed_quantity) day_20
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 21, invoicedistributioneo.inv_billed_quantity) day_21
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 22, invoicedistributioneo.inv_billed_quantity) day_22
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 23, invoicedistributioneo.inv_billed_quantity) day_23
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 24, invoicedistributioneo.inv_billed_quantity) day_24
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 25, invoicedistributioneo.inv_billed_quantity) day_25
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 26, invoicedistributioneo.inv_billed_quantity) day_26
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 27, invoicedistributioneo.inv_billed_quantity) day_27
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 28, invoicedistributioneo.inv_billed_quantity) day_28
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 29, invoicedistributioneo.inv_billed_quantity) day_29
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 30, invoicedistributioneo.inv_billed_quantity) day_30
      , decode(substr(invoicedistributioneo.transaction_date, 9, 2)
               , 31, invoicedistributioneo.inv_billed_quantity) day_31
      , ppab.ATTRIBUTE2 Category_flag
      , (
        SELECT
          htra.ATTRIBUTE_VARCHAR3
        FROM hwm_ext_attrb_detail_v htra
        WHERE rec.tm_rec_id = htra.usages_source_id
        AND rec.tm_rec_version = htra.usages_source_version
        AND rec.tm_rec_id = htra.tm_rec_id
        AND attribute_category = 'ORA_CUSTOM' ) category
      , contractheaderpeo.CUST_PO_NUMBER PO_NUMBER
	  , INVOICE_LINE_ID
    FROM pjb_inv_line_dists invoicedistributioneo
      , okc_k_headers_all_b contractheaderpeo
      , okc_k_lines_vl contractlinepeo
      , pjf_proj_elements_tl taskstructurepeo
      , pjc_exp_items_all expenditureitempeo
      , pjf_exp_types_tl expendituretypepeo
      , PJF_EXP_TYPES_B types_b
      , pjf_projects_all_tl projectpeo
      , pjf_rbs_elements_vl resbreakdownstructurepeo
      , pjf_txn_document_tl transactiondocumentpeo
      , hwm_tm_rec rec
      , hwm_ext_timecard_detail_v tcdet
      , hwm_tm_rep_s_pjc_atrbs_v tcpav
      , pjf_projects_all_b ppab
      , pjf_proj_elements_b preb
      , per_all_people_f papf
      , per_all_assignments_m paam
      , per_locations pl
      , per_person_names_f ppf
      , HZ_LOCATIONS hz
    WHERE (
        invoicedistributioneo.contract_id = contractheaderpeo.id )
    AND (
        invoicedistributioneo.contract_line_id = contractlinepeo.id )
    AND (
        invoicedistributioneo.transaction_task_id = taskstructurepeo.proj_element_id (+) )
    AND (
        taskstructurepeo.language = userenv('LANG') )
    AND (
        invoicedistributioneo.transaction_id = expenditureitempeo.expenditure_item_id )
    AND (
        invoicedistributioneo.transaction_type_id = expendituretypepeo.expenditure_type_id )
    AND (
        expendituretypepeo.language = userenv('LANG') )
    AND (
        invoicedistributioneo.transaction_type_id = types_b.expenditure_type_id )
    AND (
        invoicedistributioneo.transaction_project_id = projectpeo.project_id (+) )
    AND (
        projectpeo.language = userenv('LANG') )
    AND (
        invoicedistributioneo.rbs_element_id = resbreakdownstructurepeo.rbs_element_id (+) )
    AND (
        invoicedistributioneo.bill_transaction_type_code = 'EI' )
    AND (
        expenditureitempeo.document_id = transactiondocumentpeo.document_id )
    AND (
        transactiondocumentpeo.language = userenv('LANG') )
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
            WHERE a.id = invoicedistributioneo.contract_id
            AND a.version_type = 'A' ) ) )
    AND (
        contractheaderpeo.template_yn = 'N' )
    AND contractlinepeo.major_version = contractheaderpeo.major_version
      ------------------------------PROJECTS TO OTL---------------------------------------
      -- AND NVL(rec.latest_version, 'Y') = 'Y'
      -- AND rec.latest_version = 'Y'
      -- AND NVL(rec.delete_flag, 'N') <> 'Y'
    AND REC.TM_REC_VERSION IN
      (
        SELECT
          MAX(REC1.TM_REC_VERSION)
        FROM hwm_tm_rec REC1
        WHERE REC.TM_REC_ID= REC1.TM_REC_ID)
    AND rec.tcsmr_set_id IN
      (
        SELECT
          tcsmr_set_id
        FROM fusion.hwm_tcsmr_in_sets
        WHERE tcsmrs_id =
          (
            SELECT
              tcsmrs_id
            FROM fusion.hwm_tcsmrs_b
            WHERE tcsmrs_code = 'PJC' ) )
    AND expenditureitempeo.original_line_number = rec.tm_rec_id
    AND expenditureitempeo.transaction_source_id IN
      (
        SELECT
          transaction_source_id
        FROM fusion.pjf_txn_sources_tl
        WHERE user_transaction_source = 'Oracle Fusion Time and Labor' )
    AND rec.tm_rec_id = tcdet.tm_rec_id(+)
    AND tcdet.tm_rec_id = tcpav.usages_source_id(+)
    AND tcdet.tm_rec_version = tcpav.usages_source_version(+)
    AND tcpav.pjc_project_id(+) = projectpeo.project_id
    AND projectpeo.project_id = ppab.project_id
    AND ppab.project_id = preb.project_id(+)
    AND tcpav.pjc_task_id = preb.proj_element_id(+)
    AND rec.resource_id = papf.person_id
    AND papf.person_id = paam.person_id
    AND papf.effective_end_date >= sysdate
    AND paam.assignment_status_type = 'ACTIVE'
    AND paam.assignment_type IN ( 'E'
                                  , 'C' )
    AND paam.location_id = pl.location_id
    and paam.location_id=hz.location_id(+)
    and ppf.EFFECTIVE_END_DATE >=sysdate
    AND papf.person_id = ppf.person_id
    AND rec.resource_id = ppf.person_id
    AND ppf.name_type = 'GLOBAL'
      --AND invoicedistributioneo.invoice_id = 100000005385330
    AND paam.effective_end_date >= sysdate
    AND invoicedistributioneo.invoice_id = :g_invoice_id  ORDER BY  INVOICE_LINE_ID)
GROUP BY bill_transaction_type_code
  -- , transaction_date
  , transaction_project_id
  , transaction_task_id
  , bill_rate
  , bill_employee_billing_title
  , bill_job_billing_title
  , billing_type_code
  , proj_element_id
  , task
  ,
  --  expenditure_item_id,
  billable_flag
  , bill_hold_flag
  ,
  --   quantity,
  unit_of_measure
  , expenditure_type_name
  , project_id
  , project_name
  , project_description
  , start_time
  , additional_info
  , service_period
  , location
  , consultant
  , servic_aggregate
  ,
  -- inv_billed_quantity,
  payroll_from
  , payroll_to
  , Role_order
  , CITY
  , Category_flag
  , category
  , PO_NUMBER
  , INVOICE_LINE_ID
   ORDER BY  bill_rate DESC
--ORDER BY start_time ASC
  --, consultant ASC