-- ============================================================
-- REPORT  : Payments Approvals (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : AP_TERMS_TL, HR_ALL_ORGANIZATION_UNITS, IBY_EXT_PARTY_PMT_MTHDS, POZ_APPROVAL_HISTORY, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_APPROVAL_STATUS, :P_BUSINESS_UNIT_NAME, :P_PAYMENT_METHOD, :P_SUBSIDIARY_NAME, :P_SUPPLIER_CREATED_BY_NAME, :P_SUPPLIER_CREATION_FROM_DATE, :P_SUPPLIER_CREATION_TO_DATE, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1263.sql (last saved 2026-11-25)
-- FAMILY  : F328 (master)
-- TAGS    : payments, approvals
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
SELECT
         POZ_SUPPLIERS_V.VENDOR_NAME AS SUPPLIER_NAME
       , XLE_ENTITY_PROFILES.NAME AS LEGAL_ENTITY_NAME
       , POZ_SUPPLIERS_V.VENDOR_TYPE_LOOKUP_CODE AS SUPPLIER_TYPE_CODE
       , AP_TERMS_TL.NAME AS PAYMENT_TERMS
       , IBY_EXT_PARTY_PMT_MTHDS.PAYMENT_METHOD_CODE AS DEFAULT_PAYMENT_METHOD
       , 'NA' AS DEFAULT_PAYABLES_ACCOUNT
       , POZ_SUPPLIERS_V.CREATION_DATE AS DATE_CREATED
 , POZ_SUPPLIERS_V.Last_update_DATE AS DATE_Updated
       , POZ_SUPPLIERS_V.CREATED_BY AS SUPPLIER_CREATED_BY
       , POZ_APPROVAL_HISTORY.ACTION_CODE AS APPROVAL_STATUS
       , POZ_APPROVAL_HISTORY.CREATED_BY AS APPROVER
       , POZ_APPROVAL_HISTORY.ADDITIONAL_INFO AS APPROVER_COMMENTS
       , POZ_SUPPLIERS_V.ATTRIBUTE_CATEGORY AS SUBSIDIARY_ID
       , HR_ALL_ORGANIZATION_UNITS.NAME AS BUSINESS_UNIT_NAME
FROM     POZ_SUPPLIERS_V
       , POZ_SUPPLIER_SITES_ALL_M
       , XLE_ENTITY_PROFILES
       , AP_TERMS_TL
       , IBY_EXT_PARTY_PMT_MTHDS
       , POZ_APPROVAL_HISTORY
       , HR_ALL_ORGANIZATION_UNITS
WHERE
         -- Outer join conditions
         POZ_SUPPLIERS_V.VENDOR_ID = POZ_SUPPLIER_SITES_ALL_M.VENDOR_ID (+)
AND      POZ_SUPPLIER_SITES_ALL_M.PAY_SITE_FLAG (+)= 'Y'
AND      POZ_SUPPLIERS_V.ATTRIBUTE_CATEGORY = XLE_ENTITY_PROFILES.LE_INFORMATION1 (+)
AND      POZ_SUPPLIER_SITES_ALL_M.TERMS_ID = AP_TERMS_TL.TERM_ID (+)
AND      AP_TERMS_TL.LANGUAGE (+) = 'US'
AND      POZ_SUPPLIERS_V.PARTY_ID = IBY_EXT_PARTY_PMT_MTHDS.EXT_PMT_PARTY_ID (+)
AND      IBY_EXT_PARTY_PMT_MTHDS.PRIMARY_FLAG (+) = 'Y'
AND      POZ_SUPPLIERS_V.VENDOR_ID = POZ_APPROVAL_HISTORY.VENDOR_ID (+)
AND      POZ_SUPPLIER_SITES_ALL_M.PRC_BU_ID = HR_ALL_ORGANIZATION_UNITS.ORGANIZATION_ID (+)
         -- Filters
AND      (
           :P_SUPPLIER_CREATION_FROM_DATE IS NULL
           OR POZ_SUPPLIERS_V.CREATION_DATE >= :P_SUPPLIER_CREATION_FROM_DATE)
AND      (
           :P_SUPPLIER_CREATION_TO_DATE IS NULL
           OR POZ_SUPPLIERS_V.CREATION_DATE <= :P_SUPPLIER_CREATION_TO_DATE)
AND      (
           :P_BUSINESS_UNIT_NAME IS NULL
           OR HR_ALL_ORGANIZATION_UNITS.ORGANIZATION_ID IN (:P_BUSINESS_UNIT_NAME))
AND      (
           :P_SUPPLIER_NAME IS NULL
           OR POZ_SUPPLIERS_V.VENDOR_NAME IN (:P_SUPPLIER_NAME))
AND      (
           :P_SUPPLIER_NUMBER IS NULL
           OR POZ_SUPPLIERS_V.SEGMENT1 IN (:P_SUPPLIER_NUMBER))
AND      (
           :P_SUPPLIER_TYPE IS NULL
           OR POZ_SUPPLIERS_V.VENDOR_TYPE_LOOKUP_CODE IN (:P_SUPPLIER_TYPE))
AND      (
           :P_APPROVAL_STATUS IS NULL
           OR POZ_APPROVAL_HISTORY.ACTION_CODE IN (:P_APPROVAL_STATUS))
AND      (
           :P_SUBSIDIARY_NAME IS NULL
           OR POZ_SUPPLIERS_V.ATTRIBUTE_CATEGORY IN (:P_SUBSIDIARY_NAME))
AND      (
           :P_PAYMENT_METHOD IS NULL
           OR IBY_EXT_PARTY_PMT_MTHDS.PAYMENT_METHOD_CODE IN (:P_PAYMENT_METHOD))
AND      (
           :P_SUPPLIER_CREATED_BY_NAME IS NULL
           OR POZ_SUPPLIERS_V.CREATED_BY IN (:P_SUPPLIER_CREATED_BY_NAME))
ORDER BY POZ_SUPPLIERS_V.CREATION_DATE DESC
       ,
    POZ_SUPPLIERS_V.VENDOR_NAME