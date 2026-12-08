-- ============================================================
-- REPORT  : Invoices Customers (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : HWM_EXT_TIMECARD_DETAIL_V, HWM_TCSMR_IN_SETS, HWM_TCSMRS_B, HWM_TM_REC, HWM_TM_REP_S_PJC_ATRBS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTY_SITES, PJB_INV_LINE_DISTS, PJB_INVOICE_HEADERS, PJB_INVOICE_LINES, PJB_LOOKUPS, PJC_EXP_ITEMS_ALL, PJF_EXP_TYPES_B, PJF_EXP_TYPES_TL, PJF_PROJ_ELEMENTS_B, PJF_PROJ_ELEMENTS_TL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_TXN_SOURCES_TL
-- PARAMS  : :G_INVOICE_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 114.sql (last saved 2026-11-13)
-- FAMILY  : F414 (master)
-- TAGS    : invoices, customers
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
| 18 Sep 2025    		| Uday Bhasker      | Added Order by invoice_line_num								|
*===========================================================================================================*
*/
SELECT
  *
FROM (
    SELECT
      invoicelineeo.invoice_line_id
      , invoicelineeo.invoice_id
      , to_number(invoicelineeo.invoice_line_num) invoice_line_num
      , invoicelineeo.invoice_line_type
      ,
      CASE
      WHEN
        preb.element_number = 'Non Billable'
      THEN
        invoicelineeo.invoice_line_desc || ' - Non Billable'
      ELSE
        REGEXP_SUBSTR(invoicelineeo.invoice_line_desc, '[^|]+', 1, 3)
      END invoice_line_desc
      , invoicelineeo.output_tax_class_code
      , invoicelineeo.invoice_currency_code
      , invoicelineeo.contract_currency_code
      , invoicelineeo.contract_currency_inv_amt
      , invoicelineeo.acctd_currency_code
      , invoicelineeo.acctd_currency_amt
      , invoicelineeo.output_tax_amt
      ,
      CASE
      WHEN
        pild.bill_rate = 0.01
      THEN
        0.00
      ELSE
        invoicelineeo.inv_curr_line_amt
      END inv_curr_line_amt
      , pjblookuppeo.meaning
      , customeraccountpeo1.account_name ship_to_customer_name
      , sitelocationpeo1.address1 ship_to_address1
      , sitelocationpeo1.address2 ship_to_address2
      , sitelocationpeo1.address3 ship_to_address3
      , sitelocationpeo1.address4 ship_to_address4
      , sitelocationpeo1.province ship_to_province
      , sitelocationpeo1.city ship_to_city
      , sitelocationpeo1.state ship_to_state
      , sitelocationpeo1.postal_code ship_to_postal_code
      , sitelocationpeo1.country ship_to_country
      ,
      /*nvl(invoicelineeo.inv_curr_unit_price,(
      SELECT
      bill_rate
      FROM
      pjb_inv_line_dists
      WHERE
      invoice_line_id = invoicelineeo.invoice_line_id
      AND ROWNUM = 1
      AND bill_transaction_type_code = 'EI'
      ))                                                       unit_price   */
      CASE
      WHEN
        pild.bill_rate = 0.01
      THEN
        0.00
      ELSE
        pild.bill_rate
      END unit_price
      ,
      CASE
      WHEN
        pild.bill_rate = 0.01
      THEN
        0.00
      ELSE
        invoicelineeo.inv_curr_line_amt
      END extended_amt
      -- invoicelineeo.inv_curr_line_amt extended_amt
      , nvl(invoicelineeo.inv_billed_quantity,(
        SELECT
          SUM(quantity)
        FROM fusion.pjb_inv_line_dists disteo
          , pjc_exp_items_all expeo
        WHERE disteo.transaction_id = expeo.expenditure_item_id
        AND invoice_line_id = invoicelineeo.invoice_line_id )) quantity
      , to_char(rec.part_date, 'MM-DD-YYYY') line_service_period
      ,
      CASE
      WHEN
        preb.element_number = 'Non Billable'
      THEN
        invoicelineeo.invoice_line_desc || ' - Non Billable'
      ELSE
        invoicelineeo.invoice_line_desc
      END person
      , SUBSTR(expendituretypepeo.expenditure_type_name, 1, 27) role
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
      , pild.inv_billed_quantity line_qty
      , nvl(types_b.ATTRIBUTE7,999999999) Role_order
      , taskstructurepeo.name task
    FROM pjb_invoice_lines invoicelineeo
      , pjb_lookups pjblookuppeo
      , hz_locations sitelocationpeo1
      , hz_cust_accounts customeraccountpeo1
      , hz_party_sites sitepartypeo1
      , hz_cust_acct_sites_all acctsitepeo1
      , hz_cust_site_uses_all siteusepeo1
      , pjb_invoice_headers invoiceheadereo
      , pjb_inv_line_dists pild
      , pjf_projects_all_b ppab
      , pjf_projects_all_tl prj
      , pjc_exp_items_all expenditureitempeo
      , hwm_tm_rec rec
      , hwm_ext_timecard_detail_v tcdet
      , hwm_tm_rep_s_pjc_atrbs_v tcpav
      , pjf_proj_elements_b preb
      , pjf_exp_types_tl expendituretypepeo
      , PJF_EXP_TYPES_B types_b
      , pjf_proj_elements_tl taskstructurepeo
    WHERE 1=1
    AND invoicelineeo.invoice_line_type = pjblookuppeo.lookup_code
    AND pjblookuppeo.lookup_type = 'PJB_INVOICE_LINE_TYPE'
    AND invoicelineeo.ship_to_site_use_id = siteusepeo1.site_use_id
    AND siteusepeo1.cust_acct_site_id = acctsitepeo1.cust_acct_site_id
    AND acctsitepeo1.party_site_id = sitepartypeo1.party_site_id
    AND sitepartypeo1.location_id = sitelocationpeo1.location_id
    AND (
        invoicelineeo.ship_to_cust_acct_id = customeraccountpeo1.cust_account_id )
      ---------------------------------------------------------------------------------------
    AND invoicelineeo.invoice_id = invoiceheadereo.invoice_id
    AND invoicelineeo.invoice_id = pild.invoice_id
    AND pild.invoice_line_id = invoicelineeo.invoice_line_id
    AND ppab.project_id = pild.transaction_project_id (+)
    AND (
        pild.transaction_id = expenditureitempeo.expenditure_item_id )
    AND REC.TM_REC_VERSION IN
      (
        SELECT
          MAX(REC1.TM_REC_VERSION)
        FROM hwm_tm_rec REC1
        WHERE REC.TM_REC_ID= REC1.TM_REC_ID)
      -- AND rec.latest_version = 'Y'
      -- AND NVL(rec.latest_version, 'Y') = 'Y'
      -- AND nvl(rec.delete_flag, 'N') <> 'Y'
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
    AND tcpav.pjc_project_id(+) = prj.project_id
    AND prj.project_id = ppab.project_id
    AND ppab.project_id = preb.project_id(+)
    AND tcpav.pjc_task_id = preb.proj_element_id(+)
    AND (
        pild.transaction_type_id = expendituretypepeo.expenditure_type_id )
    AND (
        expendituretypepeo.language = userenv('LANG') )
    AND (
        pild.transaction_type_id = types_b.expenditure_type_id )
    AND (
        pild.transaction_task_id = taskstructurepeo.proj_element_id (+) )
    AND (
        taskstructurepeo.language = userenv('LANG') )
      ---------------------------------------------------------------------------------------
    AND invoicelineeo.invoice_id = :g_invoice_id )
ORDER BY unit_price DESC
  --  types_b.ATTRIBUTE7 asc,invoicelineeo.invoice_line_desc asc