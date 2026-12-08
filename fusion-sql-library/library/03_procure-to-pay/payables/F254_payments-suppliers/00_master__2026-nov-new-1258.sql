-- ============================================================
-- REPORT  : Payments Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_TERMS_TL, GL_LEGAL_ENTITIES_BSVS, HR_ALL_ORGANIZATION_UNITS, IBY_EXT_PARTY_PMT_MTHDS, IBY_PAYMENT_METHODS_TL, MSC_PAYMENT_TERMS_TL, PER_PERSON_NAMES_F, POZ_APPROVAL_HISTORY, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIER_SITES_INT, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_APPROVAL_STATUS, :P_BUSINESS_UNIT_NAME, :P_PAYMENT_METHOD, :P_SUBSIDIARY_NAME, :P_SUPPLIER_CREATED_BY_NAME, :P_SUPPLIER_CREATION_FROM_DATE, :P_SUPPLIER_CREATION_TO_DATE, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1258.sql (last saved 2026-11-25)
-- FAMILY  : F254 (master)
-- TAGS    : payments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName:Vendors Needing Approval Report/Vendors Needing Approval DM
DataSetName: Main
Purpose: This Report lists Suppliers created by Business Unit/Legal Entity over a range of dates with Approval Status.
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     23/10/26        FAIS Accelerate                Initial Version 1.0
-- ***************************************************************************************
*/
WITH supplier_base AS
(
    SELECT
        s.vendor_id AS VENDOR_ID,
       s.vendor_name AS VENDOR_NAME,
       s.segment1 AS SUPPLIER_NUMBER,
       s.creation_date AS CREATION_DATE,
       s.vendor_name_alt AS LEGAL_NAME,
       s.vendor_type_lookup_code AS VENDOR_TYPE_LOOKUP_CODE,
       s.attribute_category AS ATTRIBUTE_CATEGORY,
       TO_CHAR(s.attribute7) AS SUBSIDIARY_ID_DFF,
       s.created_by AS CREATED_BY,
       s.party_id AS PARTY_ID
FROM poz_suppliers_v s
    WHERE s.creation_date >= NVL(:P_SUPPLIER_CREATION_FROM_DATE, s.creation_date)
      AND s.creation_date <= NVL(:P_SUPPLIER_CREATION_TO_DATE, SYSDATE)
      AND (NVL(:P_SUPPLIER_NAME, s.vendor_name) = s.vendor_name OR :P_SUPPLIER_NAME IS NULL)
      AND (NVL(:P_SUPPLIER_NUMBER, s.segment1) = s.segment1 OR :P_SUPPLIER_NUMBER IS NULL)
      AND (NVL(:P_SUPPLIER_TYPE, s.vendor_type_lookup_code) = s.vendor_type_lookup_code OR :P_SUPPLIER_TYPE IS NULL)
      AND (NVL(:P_SUBSIDIARY_NAME, s.attribute_category) = s.attribute_category OR :P_SUBSIDIARY_NAME IS NULL)
      AND (NVL(:P_SUPPLIER_CREATED_BY_NAME, s.created_by) = s.created_by OR :P_SUPPLIER_CREATED_BY_NAME IS NULL)
      -- AND s.vendor_type_lookup_code IN ('PROSPECTIVE', 'SPEND_AUTHORIZED')
      AND s.enabled_flag = 'Y'
),
POZ_SUPPLIER_SITES_INT AS
(
    SELECT
        ss.vendor_id,
        ss.vendor_site_id,
        ss.terms_id AS payment_term_id,
        ss.prc_bu_id
    FROM poz_supplier_sites_all_m ss
    WHERE ss.pay_site_flag = 'Y'
      AND ss.effective_end_date > SYSDATE
),
MSC_PAYMENT_TERMS_TL AS
(
    SELECT
        att.term_id,
        att.name AS payment_term_name
    FROM ap_terms_tl att
    WHERE att.language = 'US'
),
IBY_PAYMENT_METHODS_TL AS
(
    SELECT
        ppm.ext_pmt_party_id,
        ppm.payment_method_code
    FROM iby_ext_party_pmt_mthds ppm
    WHERE ppm.primary_flag = 'Y'
      AND ppm.payment_function = 'PAYABLES_DISB'
),
legal_entity_derivation AS
(
    SELECT
        TO_CHAR(nsv.flex_segment_value) AS company_segment_value,
        xep.name AS legal_entity_name
    FROM gl_legal_entities_bsvs nsv
    LEFT JOIN xle_entity_profiles xep ON xep.legal_entity_id = nsv.legal_entity_id
),
supplier_approval_status AS
(
    SELECT
        pah.vendor_id,
        pah.action_code AS approval_status,
        pah.created_by AS approval_created_by,
        pah.additional_info AS approver_comments,
        ROW_NUMBER() OVER (PARTITION BY pah.vendor_id ORDER BY pah.creation_date DESC, pah.approval_history_id DESC) AS rn,
        ROW_NUMBER() OVER (PARTITION BY pah.vendor_id ORDER BY CASE WHEN pah.action_code = 'APPROVE' THEN 0 ELSE 1 END, pah.creation_date DESC, pah.approval_history_id DESC) AS approve_rn
    FROM poz_approval_history pah
),
approval_status_latest AS
(
    SELECT
        sas.vendor_id,
        sas.approval_status,
        sas.approval_created_by,
        sas.approver_comments
    FROM supplier_approval_status sas
    WHERE sas.rn = 1
),
approver_name_data AS
(
    SELECT
        ppnf.person_id,
        ppnf.display_name
    FROM per_person_names_f ppnf
    WHERE ppnf.name_type = 'GLOBAL'
      AND TRUNC(SYSDATE) BETWEEN ppnf.effective_start_date AND ppnf.effective_end_date
)
SELECT
    sb.vendor_name AS supplier_name,
    sb.legal_name AS legal_name,
    sb.vendor_type_lookup_code AS supplier_type,
    ptd.payment_term_name AS payment_terms,
    pmd.payment_method_code AS default_payment_method,
    'NA' AS default_payables_account,
    sb.creation_date AS date_created,
    sb.created_by AS created_by,
    asl.approval_status AS approval_status,
    asl.approval_created_by AS approved_by,
    asl.approver_comments AS approver_comments,
    hou.name AS business_unit
FROM supplier_base sb
LEFT JOIN POZ_SUPPLIER_SITES_INT ssd ON sb.vendor_id = ssd.vendor_id
LEFT JOIN MSC_PAYMENT_TERMS_TL ptd ON ssd.payment_term_id = ptd.term_id
LEFT JOIN IBY_PAYMENT_METHODS_TL pmd ON sb.party_id = pmd.ext_pmt_party_id
LEFT JOIN legal_entity_derivation led ON sb.subsidiary_id_dff = led.company_segment_value
LEFT JOIN approval_status_latest asl ON sb.vendor_id = asl.vendor_id
LEFT JOIN approver_name_data and_ ON asl.approval_created_by = and_.person_id
LEFT JOIN hr_all_organization_units hou ON ssd.prc_bu_id = hou.organization_id
WHERE (NVL(:P_BUSINESS_UNIT_NAME, hou.name) = hou.name OR :P_BUSINESS_UNIT_NAME IS NULL)
  AND (NVL(:P_APPROVAL_STATUS, asl.approval_status) = asl.approval_status OR :P_APPROVAL_STATUS IS NULL)
  AND (NVL(:P_PAYMENT_METHOD, pmd.payment_method_code) = pmd.payment_method_code OR :P_PAYMENT_METHOD IS NULL)
ORDER BY sb.creation_date DESC, sb.vendor_name