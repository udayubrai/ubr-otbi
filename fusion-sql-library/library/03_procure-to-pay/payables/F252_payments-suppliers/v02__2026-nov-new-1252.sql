-- ============================================================
-- REPORT  : Payments Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, HR_ALL_ORGANIZATION_UNITS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT, :P_LEGAL_ENTITY, :P_PAYMENT_DATE_FROM, :P_PAYMENT_DATE_TO, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1252.sql (last saved 2026-11-25)
-- FAMILY  : F252 (variant)
-- TAGS    : payments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName: AP 1099 Vendor Report/AP 1099 Vendor DM
DataSetName: Main DS
Purpose: To get 1099 supplier payment details (Rents Box 1, Other Income Box 3,
         Nonemployee Compensation Box 7) for Standard and Credit invoices paid
         within the given payment date range
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     23/10/26        FAIS                  Initial Version 1.0
** 2     28/10/26                              Converted to non-ANSI (+) joins; aliased all
**                                             columns; moved WITH clause to top level
*/
WITH dist_agg AS (
    SELECT
        INVOICE_ID,
        SUM(CASE WHEN TYPE_1099 = 'MISC1' THEN NVL(AMOUNT, 0) ELSE 0 END) AS RENTS_BOX1,
        SUM(CASE WHEN TYPE_1099 = 'MISC3' THEN NVL(AMOUNT, 0) ELSE 0 END) AS OTHER_INCOME_BOX3,
        SUM(CASE WHEN TYPE_1099 = 'MISC7' THEN NVL(AMOUNT, 0) ELSE 0 END) AS NONEMPLOYEE_COMP_BOX7
    FROM AP_INVOICE_DISTRIBUTIONS_ALL
    WHERE TYPE_1099 IN ('MISC1','MISC3','MISC7')
    GROUP BY INVOICE_ID
)
SELECT
    HR_ALL_ORGANIZATION_UNITS.NAME                      AS BUSINESS_UNIT,
    XLE_ENTITY_PROFILES.NAME                            AS LEGAL_ENTITY,
    XLE_ENTITY_PROFILES.LEGAL_ENTITY_IDENTIFIER         AS LEGAL_ENTITY_IDENTIFIER,
    POZ_SUPPLIERS_V.SEGMENT1                            AS SUPPLIER_NUMBER,
    POZ_SUPPLIERS_V.VENDOR_NAME                         AS SUPPLIER_NAME,
    POZ_SUPPLIERS_V.VENDOR_TYPE_LOOKUP_CODE             AS SUPPLIER_TYPE,
    POZ_SUPPLIERS_V.TYPE_1099                           AS TYPE_1099,
    HZ_PARTIES.PARTY_NAME                               AS PARTY_NAME,
    HZ_PARTIES.JGZZ_FISCAL_CODE                         AS TAX_ID,
    HZ_PARTIES.PERSON_FIRST_NAME || ' ' || HZ_PARTIES.PERSON_LAST_NAME AS PERSON_NAME,
    POZ_SUPPLIERS_V.TAX_REPORTING_NAME                  AS TAX_REPORTING_NAME,
    POZ_SUPPLIERS_V.ORGANIZATION_TYPE_LOOKUP_CODE       AS ORGANIZATION_TYPE,
    HZ_LOCATIONS.ADDRESS1                               AS ADDRESS1,
    HZ_LOCATIONS.ADDRESS2                               AS ADDRESS2,
    HZ_LOCATIONS.CITY                                   AS CITY,
    HZ_LOCATIONS.STATE                                  AS STATE,
    HZ_LOCATIONS.COUNTRY                                AS COUNTRY,
    HZ_LOCATIONS.POSTAL_CODE                            AS POSTAL_CODE,
    HZ_PARTIES.EMAIL_ADDRESS                            AS EMAIL_ADDRESS,
    dist_agg.RENTS_BOX1                                 AS RENTS_BOX1,
    dist_agg.OTHER_INCOME_BOX3                          AS OTHER_INCOME_BOX3,
    dist_agg.NONEMPLOYEE_COMP_BOX7                      AS NONEMPLOYEE_COMP_BOX7
FROM
    AP_INVOICE_PAYMENTS_ALL,
    AP_INVOICES_ALL,
    POZ_SUPPLIERS_V,
    XLE_ENTITY_PROFILES,
    HZ_PARTIES,
    POZ_SUPPLIER_SITES_ALL_M,
    HZ_PARTY_SITES,
    HZ_LOCATIONS,
    HR_ALL_ORGANIZATION_UNITS,
    AP_CHECKS_ALL,
    dist_agg
WHERE
    AP_INVOICE_PAYMENTS_ALL.INVOICE_ID           = AP_INVOICES_ALL.INVOICE_ID
    AND AP_INVOICE_PAYMENTS_ALL.CHECK_ID         = AP_CHECKS_ALL.CHECK_ID
    AND AP_INVOICES_ALL.INVOICE_ID               = dist_agg.INVOICE_ID(+)
    AND AP_INVOICES_ALL.VENDOR_ID                = POZ_SUPPLIERS_V.VENDOR_ID (+)
    AND AP_INVOICES_ALL.LEGAL_ENTITY_ID          = XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID (+)
    AND POZ_SUPPLIERS_V.PARTY_ID                 = HZ_PARTIES.PARTY_ID (+)
    AND AP_INVOICES_ALL.VENDOR_SITE_ID           = POZ_SUPPLIER_SITES_ALL_M.VENDOR_SITE_ID (+)
    AND POZ_SUPPLIER_SITES_ALL_M.PARTY_SITE_ID   = HZ_PARTY_SITES.PARTY_SITE_ID (+)
    AND HZ_PARTY_SITES.LOCATION_ID               = HZ_LOCATIONS.LOCATION_ID (+)
    AND AP_INVOICES_ALL.ORG_ID                   = HR_ALL_ORGANIZATION_UNITS.ORGANIZATION_ID (+)
    AND (AP_CHECKS_ALL.CHECK_DATE BETWEEN :P_PAYMENT_DATE_FROM AND :P_PAYMENT_DATE_TO or :P_PAYMENT_DATE_FROM is null or :P_PAYMENT_DATE_TO is null)
    AND (:P_BUSINESS_UNIT IS NULL OR HR_ALL_ORGANIZATION_UNITS.NAME IN (:P_BUSINESS_UNIT))
    AND (:P_LEGAL_ENTITY IS NULL OR XLE_ENTITY_PROFILES.NAME IN (:P_LEGAL_ENTITY))
    AND (:P_SUPPLIER_TYPE IS NULL OR POZ_SUPPLIERS_V.VENDOR_TYPE_LOOKUP_CODE IN (:P_SUPPLIER_TYPE))
    AND (NVL(:P_SUPPLIER_NAME, POZ_SUPPLIERS_V.VENDOR_NAME) = POZ_SUPPLIERS_V.VENDOR_NAME)
    AND (NVL(:P_SUPPLIER_NUMBER, POZ_SUPPLIERS_V.SEGMENT1) = POZ_SUPPLIERS_V.SEGMENT1)
    AND AP_INVOICES_ALL.INVOICE_TYPE_LOOKUP_CODE IN ('STANDARD','CREDIT')
    AND AP_INVOICE_PAYMENTS_ALL.REVERSAL_FLAG = 'N'
    AND AP_INVOICES_ALL.CANCELLED_DATE IS NULL
ORDER BY
    POZ_SUPPLIERS_V.SEGMENT1