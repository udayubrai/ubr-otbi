-- ============================================================
-- REPORT  : Payments Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, HR_ALL_ORGANIZATION_UNITS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_PAID, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT_NAME, :P_LEGAL_ENTITY_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_PAYMENT_FROM_DATE, :P_SUPPLIER_PAYMENT_TO_DATE, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1260.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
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
** 2     02/11/26 							   Added inv_paidto exclude the duplicate
*/
WITH inv_paid AS
     (
        SELECT DISTINCT AIPA.INVOICE_ID
        FROM   AP_INVOICE_PAYMENTS_ALL AIPA
             , AP_CHECKS_ALL           ACA
        WHERE  AIPA.CHECK_ID = ACA.CHECK_ID
        AND    NVL(AIPA.REVERSAL_FLAG,'N') = 'N'
        AND    NVL(ACA.STATUS_LOOKUP_CODE,'X') <> 'VOIDED'
        AND    (   ACA.CHECK_DATE BETWEEN :P_SUPPLIER_PAYMENT_FROM_DATE
                                      AND :P_SUPPLIER_PAYMENT_TO_DATE
                OR :P_SUPPLIER_PAYMENT_FROM_DATE IS NULL
                OR :P_SUPPLIER_PAYMENT_TO_DATE   IS NULL)
     ),
dist_agg AS
     (
        SELECT   INVOICE_ID
               , SUM(CASE WHEN TYPE_1099 = 'MISC1' THEN NVL(AMOUNT,0) ELSE 0 END) AS RENTS_BOX1
               , SUM(CASE WHEN TYPE_1099 = 'MISC3' THEN NVL(AMOUNT,0) ELSE 0 END) AS OTHER_INCOME_BOX3
               , SUM(CASE WHEN TYPE_1099 = 'MISC7' THEN NVL(AMOUNT,0) ELSE 0 END) AS NONEMPLOYEE_COMP_BOX7
        FROM     AP_INVOICE_DISTRIBUTIONS_ALL
        WHERE    TYPE_1099 IN ('MISC1','MISC3','MISC7')
        GROUP BY INVOICE_ID
     )
SELECT
         HRO.NAME                          AS BUSINESS_UNIT
       , XEP.NAME                          AS LEGAL_ENTITY
       , XEP.LEGAL_ENTITY_IDENTIFIER       AS LEGAL_ENTITY_IDENTIFIER
       , POZ.SEGMENT1                      AS SUPPLIER_NUMBER
       , POZ.VENDOR_NAME                   AS SUPPLIER_NAME
       , POZ.VENDOR_TYPE_LOOKUP_CODE       AS SUPPLIER_TYPE
       , POZ.TYPE_1099                     AS TYPE_1099
       , HZ_PARTIES.PARTY_NAME             AS PARTY_NAME
       , HZ_PARTIES.JGZZ_FISCAL_CODE       AS TAX_ID
       , HZ_PARTIES.PERSON_FIRST_NAME||' '||HZ_PARTIES.PERSON_LAST_NAME AS PERSON_NAME
       , POZ.TAX_REPORTING_NAME            AS TAX_REPORTING_NAME
       , POZ.ORGANIZATION_TYPE_LOOKUP_CODE AS ORGANIZATION_TYPE
       , HZ_LOCATIONS.ADDRESS1             AS ADDRESS1
       , HZ_LOCATIONS.ADDRESS2             AS ADDRESS2
       , HZ_LOCATIONS.CITY                 AS CITY
       , HZ_LOCATIONS.STATE                AS STATE
       , HZ_LOCATIONS.COUNTRY              AS COUNTRY
       , HZ_LOCATIONS.POSTAL_CODE          AS POSTAL_CODE
       , HZ_PARTIES.EMAIL_ADDRESS          AS EMAIL_ADDRESS
       , SUM(NVL(dist_agg.RENTS_BOX1,0))            AS RENTS_BOX1
       , SUM(NVL(dist_agg.OTHER_INCOME_BOX3,0))     AS OTHER_INCOME_BOX3
       , SUM(NVL(dist_agg.NONEMPLOYEE_COMP_BOX7,0)) AS NONEMPLOYEE_COMP_BOX7
FROM     inv_paid
       , AP_INVOICES_ALL           AIA
       , dist_agg
       , POZ_SUPPLIERS_V           POZ
       , XLE_ENTITY_PROFILES       XEP
       , HZ_PARTIES
       , POZ_SUPPLIER_SITES_ALL_M  PSSA
       , HZ_PARTY_SITES
       , HZ_LOCATIONS
       , HR_ALL_ORGANIZATION_UNITS HRO
WHERE    inv_paid.INVOICE_ID        = AIA.INVOICE_ID
AND      AIA.INVOICE_ID             = dist_agg.INVOICE_ID (+)
AND      AIA.VENDOR_ID              = POZ.VENDOR_ID (+)
AND      AIA.LEGAL_ENTITY_ID        = XEP.LEGAL_ENTITY_ID (+)
AND      POZ.PARTY_ID               = HZ_PARTIES.PARTY_ID (+)
AND      AIA.VENDOR_SITE_ID         = PSSA.VENDOR_SITE_ID (+)
AND      PSSA.PARTY_SITE_ID         = HZ_PARTY_SITES.PARTY_SITE_ID (+)
AND      HZ_PARTY_SITES.LOCATION_ID = HZ_LOCATIONS.LOCATION_ID (+)
AND      AIA.ORG_ID                 = HRO.ORGANIZATION_ID (+)
AND      TRUNC(SYSDATE) BETWEEN HRO.EFFECTIVE_START_DATE (+) AND HRO.EFFECTIVE_END_DATE (+)
AND      AIA.INVOICE_TYPE_LOOKUP_CODE IN ('STANDARD','CREDIT')
AND      AIA.CANCELLED_DATE IS NULL
AND      (:P_BUSINESS_UNIT_NAME IS NULL OR HRO.NAME IN (:P_BUSINESS_UNIT_NAME))
AND      (:P_LEGAL_ENTITY_NAME  IS NULL OR XEP.NAME IN (:P_LEGAL_ENTITY_NAME))
AND      (:P_SUPPLIER_TYPE      IS NULL OR POZ.VENDOR_TYPE_LOOKUP_CODE IN (:P_SUPPLIER_TYPE))
AND      NVL(:P_SUPPLIER_NAME,   POZ.VENDOR_NAME) = POZ.VENDOR_NAME
AND      NVL(:P_SUPPLIER_NUMBER, POZ.SEGMENT1)    = POZ.SEGMENT1
GROUP BY HRO.NAME, XEP.NAME, XEP.LEGAL_ENTITY_IDENTIFIER
       , POZ.SEGMENT1, POZ.VENDOR_NAME, POZ.VENDOR_TYPE_LOOKUP_CODE, POZ.TYPE_1099
       , HZ_PARTIES.PARTY_NAME, HZ_PARTIES.JGZZ_FISCAL_CODE
       , HZ_PARTIES.PERSON_FIRST_NAME||' '||HZ_PARTIES.PERSON_LAST_NAME
       , POZ.TAX_REPORTING_NAME, POZ.ORGANIZATION_TYPE_LOOKUP_CODE
       , HZ_LOCATIONS.ADDRESS1, HZ_LOCATIONS.ADDRESS2, HZ_LOCATIONS.CITY
       , HZ_LOCATIONS.STATE, HZ_LOCATIONS.COUNTRY, HZ_LOCATIONS.POSTAL_CODE
       , HZ_PARTIES.EMAIL_ADDRESS
ORDER BY POZ.SEGMENT1
