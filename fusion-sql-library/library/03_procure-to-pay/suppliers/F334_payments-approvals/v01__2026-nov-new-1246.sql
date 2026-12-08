-- ============================================================
-- REPORT  : Payments Approvals (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : AP_TERMS_TL, GL_LEDGER_NORM_SEG_VALS, IBY_EXT_PARTY_PMT_MTHDS, POZ_APPROVAL_HISTORY, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_APPROVAL_STATUS_NAME, :P_BUSINESS_UNIT_NAME, :P_PAYMENT_METHOD_NAME, :P_SUBSIDIARY_ID_NAME, :P_SUPPLIER_CREATED_BY_NAME, :P_SUPPLIER_CREATION_FROM_DATE, :P_SUPPLIER_CREATION_TO_DATE, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1246.sql (last saved 2026-11-25)
-- FAMILY  : F334 (variant)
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
          POZ_SUPPLIERS_V.VENDOR_NAME                 AS NAME
        , XLE_ENTITY_PROFILES.NAME                    AS LEGAL_NAME
        , POZ_SUPPLIERS_V.VENDOR_TYPE_LOOKUP_CODE     AS SERVICE_DESCRIPTION
        , POZ_SUPPLIERS_V.VENDOR_TYPE_LOOKUP_CODE     AS CATEGORY
        , XLE_ENTITY_PROFILES.NAME                    AS PRIMARY_SUBSIDIARY
        , AP_TERMS_TL.NAME                            AS PAYMENT_TERMS
        , IBY_EXT_PARTY_PMT_MTHDS.PAYMENT_METHOD_CODE AS DEFAULT_PAYMENT_METHOD
        , 'NA'                                        AS DEFAULT_PAYABLES_ACCOUNT
        , POZ_SUPPLIERS_V.CREATION_DATE               AS DATE_CREATED
        , POZ_SUPPLIERS_V.LAST_UPDATE_DATE            AS LAST_REFRESHED
        , POZ_SUPPLIERS_V.CREATED_BY                  AS CREATED_BY
        , POZ_APPROVAL_HISTORY_LATEST.ACTION_CODE     AS APPROVAL_STATUS
        , 'NA'                                        AS CAN_APPR
        , POZ_APPROVAL_HISTORY_LATEST.CREATED_BY      AS APPROVED_BY
        , POZ_APPROVAL_HISTORY_LATEST.ADDITIONAL_INFO AS APPROVER_COMMENTS
FROM      POZ_SUPPLIERS_V
LEFT JOIN POZ_SUPPLIERS
ON        POZ_SUPPLIERS.VENDOR_ID = POZ_SUPPLIERS_V.VENDOR_ID
LEFT JOIN POZ_SUPPLIER_SITES_ALL_M
ON        POZ_SUPPLIER_SITES_ALL_M.VENDOR_ID = POZ_SUPPLIERS_V.VENDOR_ID
LEFT JOIN AP_TERMS_TL
ON        AP_TERMS_TL.TERM_ID = POZ_SUPPLIER_SITES_ALL_M.TERMS_ID
LEFT JOIN IBY_EXT_PARTY_PMT_MTHDS
ON        IBY_EXT_PARTY_PMT_MTHDS.EXT_PMT_PARTY_ID = POZ_SUPPLIER_SITES_ALL_M.PARTY_SITE_ID
LEFT JOIN GL_LEDGER_NORM_SEG_VALS
ON        GL_LEDGER_NORM_SEG_VALS.SEGMENT_VALUE     = POZ_SUPPLIERS.ATTRIBUTE1
AND       GL_LEDGER_NORM_SEG_VALS.SEGMENT_TYPE_CODE = 'BALANCING'
LEFT JOIN XLE_ENTITY_PROFILES
ON        XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID = GL_LEDGER_NORM_SEG_VALS.LEGAL_ENTITY_ID
LEFT JOIN
          (
                 SELECT
                        VENDOR_ID
                      , ACTION_CODE
                      , CREATED_BY
                      , ADDITIONAL_INFO
                 FROM   (
                               SELECT
                                      VENDOR_ID
                                    , ACTION_CODE
                                    , CREATED_BY
                                    , ADDITIONAL_INFO
                                    , ROW_NUMBER() OVER
                                                        (
                                                          PARTITION BY VENDOR_ID
                                                          ORDER BY ACTION_DATE DESC
                                                          , APPROVAL_HISTORY_ID DESC
                                                        )
                                      rn
                               FROM   POZ_APPROVAL_HISTORY )
                 WHERE  rn = 1 ) POZ_APPROVAL_HISTORY_LATEST
ON        POZ_APPROVAL_HISTORY_LATEST.VENDOR_ID = POZ_SUPPLIERS_V.VENDOR_ID
WHERE     POZ_SUPPLIERS_V.CREATION_DATE BETWEEN NVL(:P_SUPPLIER_CREATION_FROM_DATE, POZ_SUPPLIERS_V.CREATION_DATE) AND NVL(:P_SUPPLIER_CREATION_TO_DATE, POZ_SUPPLIERS_V.CREATION_DATE)
AND       NVL(:P_BUSINESS_UNIT_NAME, XLE_ENTITY_PROFILES.NAME)                     = XLE_ENTITY_PROFILES.NAME
AND       NVL(:P_SUPPLIER_NAME, POZ_SUPPLIERS_V.VENDOR_NAME)                       = POZ_SUPPLIERS_V.VENDOR_NAME
AND       NVL(:P_SUPPLIER_NUMBER, POZ_SUPPLIERS_V.SEGMENT1)                        = POZ_SUPPLIERS_V.SEGMENT1
AND       NVL(:P_SUPPLIER_TYPE_NAME, POZ_SUPPLIERS_V.VENDOR_TYPE_LOOKUP_CODE)      = POZ_SUPPLIERS_V.VENDOR_TYPE_LOOKUP_CODE
AND       NVL(:P_APPROVAL_STATUS_NAME, POZ_APPROVAL_HISTORY_LATEST.ACTION_CODE)    = POZ_APPROVAL_HISTORY_LATEST.ACTION_CODE
AND       NVL(:P_SUBSIDIARY_ID_NAME, POZ_SUPPLIERS.ATTRIBUTE1)                     = POZ_SUPPLIERS.ATTRIBUTE1
AND       NVL(:P_PAYMENT_METHOD_NAME, IBY_EXT_PARTY_PMT_MTHDS.PAYMENT_METHOD_CODE) = IBY_EXT_PARTY_PMT_MTHDS.PAYMENT_METHOD_CODE
AND       NVL(:P_SUPPLIER_CREATED_BY_NAME, POZ_SUPPLIERS_V.CREATED_BY)             = POZ_SUPPLIERS_V.CREATED_BY
AND       POZ_SUPPLIERS.ATTRIBUTE_CATEGORY                                         = 'External Reference'
ORDER BY
 POZ_SUPPLIERS_V.CREATION_DATE