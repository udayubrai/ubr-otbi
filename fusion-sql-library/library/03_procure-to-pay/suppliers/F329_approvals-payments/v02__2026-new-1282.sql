-- ============================================================
-- REPORT  : Approvals Payments (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : AP_TERMS_TL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGER_NORM_SEG_VALS, HR_ALL_ORGANIZATION_UNITS, IBY_EXT_PARTY_PMT_MTHDS, PER_PERSON_NAMES_F, POZ_APPROVAL_HISTORY, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_APPROVAL_STATUS, :P_PAYMENT_METHOD, :P_SUBSIDIARY_NAME, :P_SUPPLIER_CREATED_BY_NAME, :P_SUPPLIER_CREATION_FROM_DATE, :P_SUPPLIER_CREATION_TO_DATE, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 1282.sql (last saved 2026-11-13)
-- FAMILY  : F329 (variant)
-- TAGS    : approvals, payments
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
** Ver   Date            Author                 Description
** --    --------        -------              -------------------------------------------
** 1     23/10/26        FAIS Accelerate        Initial Version 1.0
** 2     11/11/26        Uday	                Updated LE, Lib_Acc, Approval with clause
** 2     11/11/26        Uday	                Updated the parameter for multiselect option
-- ***************************************************************************************
*/
WITH LEGAL_ENTITY AS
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
                     OR GL_LEDGER_NORM_SEG_VALS.END_DATE > TRUNC(SYSDATE)) )
   , LIABILITY_ACCOUNT AS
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
   , APPROVAL AS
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
                               , NVL( ppnf.DISPLAY_NAME, 'Worklow System') AS APPROVER
                               , POZ_APPROVAL_HISTORY.ADDITIONAL_INFO AS APPROVER_COMMENTS
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY POZ_APPROVAL_HISTORY.VENDOR_ID
                                                     ORDER BY POZ_APPROVAL_HISTORY.CREATION_DATE DESC
                                                   )
                                 AS RN
                          FROM   POZ_APPROVAL_HISTORY
                               , per_person_names_f ppnf
                          WHERE  POZ_APPROVAL_HISTORY.performer_id = ppnf.person_id(+) )
            WHERE  RN = 1 )
SELECT
         PSV.VENDOR_NAME AS SUPPLIER_NAME
       , LEGAL_ENTITY.LEGAL_ENTITY_NAME AS LEGAL_ENTITY_NAME
       , PSV.VENDOR_NAME_ALT AS LEGAL_NAME
       , PSV.VENDOR_TYPE_LOOKUP_CODE AS SUPPLIER_TYPE_CODE
       , AP_TERMS_TL.NAME AS PAYMENT_TERMS
       , IBY_EXT_PARTY_PMT_MTHDS.PAYMENT_METHOD_CODE AS DEFAULT_PAYMENT_METHOD
       , LIABILITY_ACCOUNT.DEFAULT_PAYABLES_ACCOUNT AS DEFAULT_PAYABLES_ACCOUNT
       , PSV.CREATION_DATE AS DATE_CREATED
       , PSV.Last_update_DATE AS DATE_Updated
       , PSV.CREATED_BY AS SUPPLIER_CREATED_BY
       , APPROVAL.ACTION_CODE AS APPROVAL_STATUS
       , APPROVAL.APPROVER AS APPROVER
       , APPROVAL.APPROVER_COMMENTS AS APPROVER_COMMENTS
       , PSV.ATTRIBUTE7 AS SUBSIDIARY_ID
       , PSV.ATTRIBUTE6 AS COA_COM_SEG_VAL
       , HR_ALL_ORGANIZATION_UNITS.NAME AS BUSINESS_UNIT_NAME
	   , PSV.SEGMENT1
FROM     POZ_SUPPLIERS_V PSV
       , POZ_SUPPLIER_SITES_ALL_M
       , AP_TERMS_TL
       , IBY_EXT_PARTY_PMT_MTHDS
         -- , POZ_APPROVAL_HISTORY
       , APPROVAL
       , HR_ALL_ORGANIZATION_UNITS
       , LEGAL_ENTITY
       , LIABILITY_ACCOUNT
WHERE
         -- Outer join conditions
         PSV.VENDOR_ID = POZ_SUPPLIER_SITES_ALL_M.VENDOR_ID (+)
AND      POZ_SUPPLIER_SITES_ALL_M.PAY_SITE_FLAG (+)= 'Y'
         -- AND      PSV.ATTRIBUTE_CATEGORY = XLE_ENTITY_PROFILES.LE_INFORMATION1 (+)
AND      POZ_SUPPLIER_SITES_ALL_M.TERMS_ID = AP_TERMS_TL.TERM_ID (+)
AND      AP_TERMS_TL.LANGUAGE (+) = 'US'
AND      PSV.PARTY_ID = IBY_EXT_PARTY_PMT_MTHDS.EXT_PMT_PARTY_ID (+)
AND      IBY_EXT_PARTY_PMT_MTHDS.PRIMARY_FLAG (+) = 'Y'
         -- AND      PSV.VENDOR_ID = POZ_APPROVAL_HISTORY.VENDOR_ID (+)
AND      PSV.VENDOR_ID = APPROVAL.VENDOR_ID (+)
AND      POZ_SUPPLIER_SITES_ALL_M.PRC_BU_ID = HR_ALL_ORGANIZATION_UNITS.ORGANIZATION_ID (+)
AND      PSV.ATTRIBUTE6 = LEGAL_ENTITY.COMPANY_SEGMENT_VALUE (+)
AND      POZ_SUPPLIER_SITES_ALL_M.PRC_BU_ID = LIABILITY_ACCOUNT.BU_ID (+)
         -- Filters
AND      (
           :P_SUPPLIER_CREATION_FROM_DATE IS NULL
           OR PSV.CREATION_DATE >= :P_SUPPLIER_CREATION_FROM_DATE)
AND      (
           :P_SUPPLIER_CREATION_TO_DATE IS NULL
           OR PSV.CREATION_DATE <= :P_SUPPLIER_CREATION_TO_DATE)
AND      (
           PSV.VENDOR_NAME IN (:P_SUPPLIER_NAME)
           OR COALESCE(:P_SUPPLIER_NAME,NULL) IS NULL)
AND      (
           PSV.SEGMENT1 IN (:P_SUPPLIER_NUMBER)
           OR COALESCE(:P_SUPPLIER_NUMBER,NULL) IS NULL)
AND      (
           PSV.VENDOR_TYPE_LOOKUP_CODE IN (:P_SUPPLIER_TYPE)
           OR COALESCE(:P_SUPPLIER_TYPE,NULL) IS NULL)
AND      (
           APPROVAL.ACTION_CODE IN (:P_APPROVAL_STATUS)
           OR COALESCE(:P_APPROVAL_STATUS,NULL) IS NULL)
AND      (
           PSV.ATTRIBUTE7 IN (:P_SUBSIDIARY_NAME)
           OR COALESCE(:P_SUBSIDIARY_NAME,NULL) IS NULL)
AND      (
           IBY_EXT_PARTY_PMT_MTHDS.PAYMENT_METHOD_CODE IN (:P_PAYMENT_METHOD)
           OR COALESCE(:P_PAYMENT_METHOD,NULL) IS NULL)
AND      (
           PSV.CREATED_BY IN (:P_SUPPLIER_CREATED_BY_NAME)
           OR COALESCE(:P_SUPPLIER_CREATED_BY_NAME,NULL) IS NULL)
         /*AND      (
         :P_SUPPLIER_NAME IS NULL
         OR PSV.VENDOR_NAME IN (:P_SUPPLIER_NAME))
         AND      (
         :P_SUPPLIER_NUMBER IS NULL
         OR PSV.SEGMENT1 IN (:P_SUPPLIER_NUMBER))
         AND      (
         :P_SUPPLIER_TYPE IS NULL
         OR PSV.VENDOR_TYPE_LOOKUP_CODE IN (:P_SUPPLIER_TYPE))
         AND      (
         :P_APPROVAL_STATUS IS NULL
         OR APPROVAL.ACTION_CODE IN (:P_APPROVAL_STATUS))
         AND      (
         :P_SUBSIDIARY_NAME IS NULL
         OR PSV.ATTRIBUTE7 IN (:P_SUBSIDIARY_NAME))
         AND      (
         :P_PAYMENT_METHOD IS NULL
         OR IBY_EXT_PARTY_PMT_MTHDS.PAYMENT_METHOD_CODE IN (:P_PAYMENT_METHOD))
         AND      (
         :P_SUPPLIER_CREATED_BY_NAME IS NULL
         OR PSV.CREATED_BY IN (:P_SUPPLIER_CREATED_BY_NAME)) */
ORDER BY PSV.CREATION_DATE DESC
       ,
    PSV.VENDOR_NAME