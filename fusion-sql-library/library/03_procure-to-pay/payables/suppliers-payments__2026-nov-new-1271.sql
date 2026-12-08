-- ============================================================
-- REPORT  : Suppliers Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_TERMS_TL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGER_NORM_SEG_VALS, IBY_EXT_PARTY_PMT_MTHDS, IBY_EXTERNAL_PAYEES_ALL, PAY_SITES, POZ_APPROVAL_HISTORY, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_APPROVAL_STATUS, :P_PAYMENT_METHOD, :P_SUBSIDIARY_NAME, :P_SUPPLIER_CREATED_BY_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1271.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/******************************************************************************************
ReportName/DataModelName : AP TRADE | NEW VENDORS YTD Results / Vendors Needing Approval DM
DataSetName              : Main
Purpose                  : This Report lists Suppliers created by Business Unit/Legal Entity
over a range of dates with Approval Status.
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     03/11/26        FAIS Accelerate       Initial Version 1.0
******************************************************************************************/
WITH
-- ---------------------------------------------------------------------------------------
-- 1. Supplier header + Subsidiary ID DFF (Attribute Category = 'External Reference')
-- ---------------------------------------------------------------------------------------
SUPPLIER_BASE AS
(
       SELECT
              POZ_SUPPLIERS_V.VENDOR_ID
            , POZ_SUPPLIERS_V.PARTY_ID
            , POZ_SUPPLIERS_V.SEGMENT1 AS SUPPLIER_NUMBER
            , POZ_SUPPLIERS_V.VENDOR_NAME AS SUPPLIER_NAME
            , POZ_SUPPLIERS_V.VENDOR_NAME_ALT AS LEGAL_NAME
            , POZ_SUPPLIERS_V.VENDOR_TYPE_LOOKUP_CODE AS SUPPLIER_TYPE_CODE
            , CAST(POZ_SUPPLIERS_V.CREATION_DATE AS DATE) AS DATE_CREATED
            , CAST(POZ_SUPPLIERS_V.LAST_UPDATE_DATE AS DATE) AS DATE_UPDATED
            , POZ_SUPPLIERS_V.CREATED_BY AS SUPPLIER_CREATED_BY
            ,
              CASE
              WHEN
                POZ_SUPPLIERS.ATTRIBUTE_CATEGORY = 'External Reference'
              THEN
                POZ_SUPPLIERS.ATTRIBUTE7
              END AS SUBSIDIARY_ID_DFF
       FROM   POZ_SUPPLIERS_V
            , POZ_SUPPLIERS
       WHERE  POZ_SUPPLIERS_V.VENDOR_ID = POZ_SUPPLIERS.VENDOR_ID
              -- Prospective and Spend Authorized suppliers (verify column name in your pod)
              -- AND POZ_SUPPLIERS.BUSINESS_RELATIONSHIP IN ('PROSPECTIVE', 'SPEND_AUTHORIZED')
              -- Active suppliers only
       AND    NVL(POZ_SUPPLIERS.ENABLED_FLAG, 'Y') = 'Y'
       AND    (
                POZ_SUPPLIERS.END_DATE_ACTIVE IS NULL
                OR POZ_SUPPLIERS.END_DATE_ACTIVE > TRUNC(SYSDATE)) ),
-- ---------------------------------------------------------------------------------------
-- 2. Legal Entity derived from Company Segment value
--    (Task: Assign Balancing Segment Values to Legal Entities)
-- ---------------------------------------------------------------------------------------
LEGAL_ENTITY AS
(
       SELECT
              GL_LEDGER_NORM_SEG_VALS.SEGMENT_VALUE AS COMPANY_SEGMENT_VALUE
            , XLE_ENTITY_PROFILES.NAME AS LEGAL_ENTITY_NAME
            , GL_LEDGER_NORM_SEG_VALS.SEGMENT_TYPE_CODE
       FROM   GL_LEDGER_NORM_SEG_VALS
            , XLE_ENTITY_PROFILES
       WHERE  XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID = GL_LEDGER_NORM_SEG_VALS.LEGAL_ENTITY_ID
       AND    GL_LEDGER_NORM_SEG_VALS.SEGMENT_TYPE_CODE = 'B'
       AND    (
                GL_LEDGER_NORM_SEG_VALS.END_DATE IS NULL
                OR GL_LEDGER_NORM_SEG_VALS.END_DATE > TRUNC(SYSDATE)) ),
-- ---------------------------------------------------------------------------------------
-- 3. Pay sites with Payment Terms and Procurement BU
-- ---------------------------------------------------------------------------------------
PAY_SITES AS
(
       SELECT
              POZ_SUPPLIER_SITES_ALL_M.VENDOR_ID
            , POZ_SUPPLIER_SITES_ALL_M.VENDOR_SITE_ID
            , POZ_SUPPLIER_SITES_ALL_M.PRC_BU_ID
            , FUN_ALL_BUSINESS_UNITS_V.BU_NAME AS BUSINESS_UNIT_NAME
            , AP_TERMS_TL.NAME AS PAYMENT_TERMS
       FROM   POZ_SUPPLIER_SITES_ALL_M
            , AP_TERMS_TL
            , FUN_ALL_BUSINESS_UNITS_V
       WHERE  POZ_SUPPLIER_SITES_ALL_M.PAY_SITE_FLAG = 'Y'
       AND    POZ_SUPPLIER_SITES_ALL_M.TERMS_ID = AP_TERMS_TL.TERM_ID (+)
       AND    AP_TERMS_TL.LANGUAGE (+) = 'US'
       AND    POZ_SUPPLIER_SITES_ALL_M.PRC_BU_ID = FUN_ALL_BUSINESS_UNITS_V.BU_ID (+) ),
-- ---------------------------------------------------------------------------------------
-- 4. Default Payment Method (primary) at supplier site level
-- ---------------------------------------------------------------------------------------
PAYMENT_METHOD AS
(
       SELECT
              IBY_EXTERNAL_PAYEES_ALL.PAYEE_PARTY_ID
            , IBY_EXTERNAL_PAYEES_ALL.SUPPLIER_SITE_ID
            , IBY_EXT_PARTY_PMT_MTHDS.PAYMENT_METHOD_CODE
       FROM   IBY_EXTERNAL_PAYEES_ALL
            , IBY_EXT_PARTY_PMT_MTHDS
       WHERE  IBY_EXT_PARTY_PMT_MTHDS.EXT_PMT_PARTY_ID = IBY_EXTERNAL_PAYEES_ALL.EXT_PAYEE_ID
       AND    IBY_EXTERNAL_PAYEES_ALL.PAYMENT_FUNCTION = 'PAYABLES_DISB'
       AND    IBY_EXT_PARTY_PMT_MTHDS.PRIMARY_FLAG = 'Y'
       AND    (
                IBY_EXT_PARTY_PMT_MTHDS.INACTIVE_DATE IS NULL
                OR IBY_EXT_PARTY_PMT_MTHDS.INACTIVE_DATE > TRUNC(SYSDATE)) ),
-- ---------------------------------------------------------------------------------------
-- 5. Latest approval record per supplier
-- ---------------------------------------------------------------------------------------
APPROVAL AS
(
       SELECT
              VENDOR_ID
            , ACTION_CODE
            , APPROVER
            , APPROVER_COMMENTS
       FROM   (
                     SELECT
                            POZ_APPROVAL_HISTORY.VENDOR_ID
                          , POZ_APPROVAL_HISTORY.ACTION_CODE
                          , POZ_APPROVAL_HISTORY.CREATED_BY AS APPROVER
                          , POZ_APPROVAL_HISTORY.ADDITIONAL_INFO AS APPROVER_COMMENTS
                          , ROW_NUMBER() OVER
                                              (
                                                PARTITION BY POZ_APPROVAL_HISTORY.VENDOR_ID
                                                ORDER BY POZ_APPROVAL_HISTORY.CREATION_DATE DESC
                                              )
                            AS RN
                     FROM   POZ_APPROVAL_HISTORY )
       WHERE  RN = 1 ),
-- ---------------------------------------------------------------------------------------
-- 6. Default Payables (Liability) account by Business Unit
--    (Manage Common Options for Payables and Procurement > Default Distributions)
-- ---------------------------------------------------------------------------------------
LIABILITY_ACCOUNT AS
(
       SELECT
              BU.BU_ID
            , BU.BU_NAME
            , GCC.SEGMENT1
              ||'-'
              ||GCC.SEGMENT2
              ||'-'
              ||GCC.SEGMENT3
              ||'-'
              ||GCC.SEGMENT4
              ||'-'
              ||GCC.SEGMENT5
              ||'-'
              ||GCC.SEGMENT6 AS DEFAULT_PAYABLES_ACCOUNT
       FROM   FINANCIALS_SYSTEM_PARAMS_ALL FSP
            , FUN_ALL_BUSINESS_UNITS_V BU
            , GL_CODE_COMBINATIONS GCC
       WHERE  BU.BU_ID = FSP.ORG_ID
       AND    GCC.CODE_COMBINATION_ID = FSP.ACCTS_PAY_CODE_COMBINATION_ID )
-- ---------------------------------------------------------------------------------------
-- Main query
-- ---------------------------------------------------------------------------------------
SELECT
         SUPPLIER_BASE.SUPPLIER_NAME AS NAME
       , SUPPLIER_BASE.LEGAL_NAME AS LEGAL_NAME
       , NULL AS SERVICE_DESCRIPTION
         -- , NVL(FND_LOOKUP_VALUES_VL.MEANING, SUPPLIER_BASE.SUPPLIER_TYPE_CODE) AS CATEGORY
       , LEGAL_ENTITY.LEGAL_ENTITY_NAME AS PRIMARY_SUBSIDIARY
       , PAY_SITES.PAYMENT_TERMS AS PAYMENT_TERMS
       , PAYMENT_METHOD.PAYMENT_METHOD_CODE AS DEFAULT_PAYMENT_METHOD
       , LIABILITY_ACCOUNT.DEFAULT_PAYABLES_ACCOUNT AS DEFAULT_PAYABLES_ACCOUNT
       , SUPPLIER_BASE.DATE_CREATED AS DATE_CREATED
       , SUPPLIER_BASE.DATE_UPDATED AS LAST_REFRESHED
       , SUPPLIER_BASE.SUPPLIER_CREATED_BY AS CREATED_BY
       , APPROVAL.ACTION_CODE AS APPROVAL_STATUS
       , NULL AS CAN_APPR -- Pending confirmation from CIH team
       , APPROVAL.APPROVER AS APPROVED_BY
       , APPROVAL.APPROVER_COMMENTS AS APPROVER_COMMENTS
       , PAY_SITES.BUSINESS_UNIT_NAME AS BUSINESS_UNIT_NAME
FROM     SUPPLIER_BASE
       , PAY_SITES
       , LEGAL_ENTITY
       , PAYMENT_METHOD
       , APPROVAL
       , LIABILITY_ACCOUNT
         -- , FND_LOOKUP_VALUES_VL
         -- Outer join conditions
WHERE    1=0
AND      SUPPLIER_BASE.VENDOR_ID = PAY_SITES.VENDOR_ID (+)
AND      SUPPLIER_BASE.SUBSIDIARY_ID_DFF = LEGAL_ENTITY.COMPANY_SEGMENT_VALUE (+)
AND      SUPPLIER_BASE.PARTY_ID = PAYMENT_METHOD.PAYEE_PARTY_ID (+)
AND      PAY_SITES.VENDOR_SITE_ID = PAYMENT_METHOD.SUPPLIER_SITE_ID (+)
AND      SUPPLIER_BASE.VENDOR_ID = APPROVAL.VENDOR_ID (+)
AND      PAY_SITES.PRC_BU_ID = LIABILITY_ACCOUNT.BU_ID (+)
         -- AND FND_LOOKUP_VALUES_VL.LOOKUP_TYPE (+) = 'VENDOR TYPE'
         -- AND FND_LOOKUP_VALUES_VL.LOOKUP_CODE (+) = SUPPLIER_BASE.SUPPLIER_TYPE_CODE
         -- Filters
         -- Dates are cast to DATE: CREATION_DATE is a TIMESTAMP and BIP binds date parameters as TIMESTAMP (avoids ORA-00932)
         -- AND (:P_SUPPLIER_CREATION_FROM_DATE IS NULL
         -- OR TRUNC(CAST(SUPPLIER_BASE.DATE_CREATED AS DATE)) >= TRUNC(CAST(:P_SUPPLIER_CREATION_FROM_DATE AS DATE)))
         -- AND TRUNC(CAST(SUPPLIER_BASE.DATE_CREATED AS DATE))
         -- <= TRUNC(CAST(NVL(:P_SUPPLIER_CREATION_TO_DATE, SYSDATE) AS DATE))   -- To Date defaults to system date
         -- AND (:P_BUSINESS_UNIT_NAME IS NULL
         -- OR PAY_SITES.BUSINESS_UNIT_NAME IN :P_BUSINESS_UNIT_NAME)
AND      (
           :P_SUPPLIER_NAME IS NULL
           OR SUPPLIER_BASE.SUPPLIER_NAME IN :P_SUPPLIER_NAME)
AND      (
           :P_SUPPLIER_NUMBER IS NULL
           OR SUPPLIER_BASE.SUPPLIER_NUMBER IN :P_SUPPLIER_NUMBER)
AND      (
           (
             :P_SUPPLIER_TYPE) IS NULL -- Multi-value parameter
           OR SUPPLIER_BASE.SUPPLIER_TYPE_CODE IN (:P_SUPPLIER_TYPE))
AND      (
           :P_APPROVAL_STATUS IS NULL
           OR APPROVAL.ACTION_CODE = :P_APPROVAL_STATUS)
AND      (
           :P_SUBSIDIARY_NAME IS NULL
           OR SUPPLIER_BASE.SUBSIDIARY_ID_DFF IN :P_SUBSIDIARY_NAME)
AND      (
           :P_PAYMENT_METHOD IS NULL
           OR PAYMENT_METHOD.PAYMENT_METHOD_CODE IN :P_PAYMENT_METHOD)
AND      (
           :P_SUPPLIER_CREATED_BY_NAME IS NULL
           OR SUPPLIER_BASE.SUPPLIER_CREATED_BY IN :P_SUPPLIER_CREATED_BY_NAME)
ORDER BY SUPPLIER_BASE.DATE_CREATED DESC
       , SUPPLIER_BASE.SUPPLIER_NAME