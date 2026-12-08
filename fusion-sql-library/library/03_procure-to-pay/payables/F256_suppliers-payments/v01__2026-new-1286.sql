-- ============================================================
-- REPORT  : Suppliers Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, HR_ALL_ORGANIZATION_UNITS, HZ_CONTACT_POINTS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_PAID, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_PII, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT_NAME, :P_LEGAL_ENTITY_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_PAYMENT_FROM_DATE, :P_SUPPLIER_PAYMENT_TO_DATE, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 1286.sql (last saved 2026-11-13)
-- FAMILY  : F256 (variant)
-- TAGS    : suppliers, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName: AP 1099 Vendor Report/AP 1099 Vendor DM
DataSetName: Main DS
Purpose: To get 1099 supplier payment details (Rents Box 1, Other Income Box 3,
Nonemployee Compensation Box 7, Box 10) for Standard and Credit invoices paid
within the given payment date range
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     23/10/26        FAIS                  Initial Version 1.0
** 2     28/10/26                              Converted to non-ANSI (+) joins; aliased all
**                                             columns; moved WITH clause to top level
** 3     12/11/26                              Added Box 10 (MISC10); Email now falls back
**                                             from Supplier Address email to Supplier
**                                             Contact email; State falls back to Province
*/
WITH inv_paid AS
     (
                     SELECT DISTINCT
                                     AIPA.INVOICE_ID
                     FROM            AP_INVOICE_PAYMENTS_ALL AIPA
                                   , AP_CHECKS_ALL           ACA
                     WHERE           AIPA.CHECK_ID                   = ACA.CHECK_ID
                     AND             NVL(AIPA.REVERSAL_FLAG,'N')     = 'N'
                     AND             NVL(ACA.STATUS_LOOKUP_CODE,'X') <> 'VOIDED'
                     AND             (
                                       ACA.CHECK_DATE BETWEEN :P_SUPPLIER_PAYMENT_FROM_DATE AND :P_SUPPLIER_PAYMENT_TO_DATE
                                       OR :P_SUPPLIER_PAYMENT_FROM_DATE IS NULL
                                       OR :P_SUPPLIER_PAYMENT_TO_DATE IS NULL) )
   , dist_agg AS
     (
              SELECT
                       INVOICE_ID
                     , SUM(
                         CASE
                         WHEN
                           TYPE_1099 = 'MISC1'
                         THEN
                           NVL(AMOUNT,0)
                         ELSE
                           0
                         END) AS RENTS_BOX1
                     , SUM(
                         CASE
                         WHEN
                           TYPE_1099 = 'MISC3'
                         THEN
                           NVL(AMOUNT,0)
                         ELSE
                           0
                         END) AS OTHER_INCOME_BOX3
                     , SUM(
                         CASE
                         WHEN
                           TYPE_1099 = 'MISC7'
                         THEN
                           NVL(AMOUNT,0)
                         ELSE
                           0
                         END) AS NONEMPLOYEE_COMP_BOX7
                     , SUM(
                         CASE
                         WHEN
                           TYPE_1099 = 'MISC10'
                         THEN
                           NVL(AMOUNT,0)
                         ELSE
                           0
                         END) AS BOX10
              FROM     AP_INVOICE_DISTRIBUTIONS_ALL
              WHERE    TYPE_1099 IN ('MISC1'
                                   , 'MISC3'
                                   , 'MISC7'
                                   , 'MISC10')
              GROUP BY INVOICE_ID )
   , sup_contact AS
     (
            SELECT
                   VENDOR_ID
                 , PERSON_FIRST_NAME
                 , PERSON_LAST_NAME
                 , EMAIL_ADDRESS
            FROM   (
                          SELECT
                                 SSC.VENDOR_ID
                               , ASC_V.PERSON_FIRST_NAME
                               , ASC_V.PERSON_LAST_NAME
                               , ASC_V.EMAIL_ADDRESS
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY SSC.VENDOR_ID
                                                     ORDER BY ASC_V.PER_PARTY_ID
                                                   )
                                 AS RN
                          FROM   (
                                                 SELECT DISTINCT
                                                                 VENDOR_ID
                                                               , SUPP_PARTY_ID
                                                               , PERSON_PARTY_ID
                                                 FROM            POZ_SUPP_SITES_CONTACTS_V
                                                 WHERE           PERSON_PARTY_ID IS NOT NULL ) SSC
                               , POZ_ALL_SUPPLIER_CONTACTS_V                                   ASC_V
                               , POZ_SUPPLIER_CONTACTS                                         SAC
                          WHERE  SSC.SUPP_PARTY_ID   = ASC_V.SUP_PARTY_ID
                          AND    SSC.PERSON_PARTY_ID = ASC_V.PER_PARTY_ID
                          AND    ASC_V.PER_PARTY_ID  = SAC.PER_PARTY_ID (+)
                          AND    SAC.INACTIVE_DATE (                     +) IS NULL )
            WHERE  RN = 1 )
   , addr_email AS
     (
            SELECT
                   PARTY_SITE_ID
                 , EMAIL_ADDRESS
            FROM   (
                          SELECT
                                 HCP.OWNER_TABLE_ID AS PARTY_SITE_ID
                               , HCP.EMAIL_ADDRESS
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY HCP.OWNER_TABLE_ID
                                                     ORDER BY NVL(HCP.PRIMARY_FLAG,'N') DESC
                                                     , HCP.CONTACT_POINT_ID
                                                   )
                                                   AS RN
                          FROM   HZ_CONTACT_POINTS HCP
                          WHERE  HCP.OWNER_TABLE_NAME   = 'HZ_PARTY_SITES'
                          AND    HCP.CONTACT_POINT_TYPE = 'EMAIL'
                          AND    HCP.STATUS             = 'A'
                          AND    HCP.EMAIL_ADDRESS IS NOT NULL )
            WHERE  RN = 1 )
SELECT
         HRO.NAME                    AS BUSINESS_UNIT
       , XEP.NAME                    AS LEGAL_ENTITY
       , XEP.LEGAL_ENTITY_IDENTIFIER AS LEGAL_ENTITY_IDENTIFIER
       , POZ.SEGMENT1                AS SUPPLIER_NUMBER
       , POZ.VENDOR_NAME             AS SUPPLIER_NAME
       , POZ.VENDOR_TYPE_LOOKUP_CODE AS SUPPLIER_TYPE
       , POZ.TYPE_1099               AS TYPE_1099
       , HZ_PARTIES.PARTY_NAME       AS PARTY_NAME
       , PSP.INCOME_TAX_ID           AS TAX_ID
       , SC.PERSON_FIRST_NAME
         ||' '
         ||SC.PERSON_LAST_NAME             AS PERSON_FIRST_NAME
       , SC.PERSON_LAST_NAME               AS PERSON_LAST_NAME
       , POZ.TAX_REPORTING_NAME            AS TAX_REPORTING_NAME
       , POZ.ORGANIZATION_TYPE_LOOKUP_CODE AS ORGANIZATION_TYPE
       , POZ.VENDOR_NAME
         ||' '
         ||HZ_LOCATIONS.ADDRESS1                        AS VENDOR_BILLING_ADDRESS1
       , POZ.VENDOR_NAME_ALT                            AS VENDOR_COMPANY_NAME
       , HZ_LOCATIONS.ADDRESS1                          AS ADDRESS1
       , HZ_LOCATIONS.ADDRESS2                          AS ADDRESS2
       , HZ_LOCATIONS.CITY                              AS CITY
       , NVL(HZ_LOCATIONS.STATE, HZ_LOCATIONS.PROVINCE) AS STATE
       , HZ_LOCATIONS.COUNTRY                           AS COUNTRY
       , HZ_LOCATIONS.POSTAL_CODE                       AS POSTAL_CODE
       , NVL(AE.EMAIL_ADDRESS, SC.EMAIL_ADDRESS)        AS EMAIL_ADDRESS
       , SUM(NVL(dist_agg.RENTS_BOX1,0))                AS RENTS_BOX1
       , SUM(NVL(dist_agg.OTHER_INCOME_BOX3,0))         AS OTHER_INCOME_BOX3
       , SUM(NVL(dist_agg.NONEMPLOYEE_COMP_BOX7,0))     AS NONEMPLOYEE_COMP_BOX7
       , SUM(NVL(dist_agg.BOX10,0))                     AS BOX10
       , POZ.ATTRIBUTE1                       AS FILER_NAME
FROM     inv_paid
       , AP_INVOICES_ALL AIA
       , dist_agg
       , POZ_SUPPLIERS_V     POZ
       , sup_contact         SC
       , XLE_ENTITY_PROFILES XEP
       , HZ_PARTIES
       , POZ_SUPPLIER_SITES_ALL_M PSSA
       , HZ_PARTY_SITES
       , HZ_LOCATIONS
       , addr_email                AE
       , HR_ALL_ORGANIZATION_UNITS HRO
       , POZ_SUPPLIERS_PII         PSP
WHERE    inv_paid.INVOICE_ID          = AIA.INVOICE_ID
AND      AIA.INVOICE_ID               = dist_agg.INVOICE_ID (         +)
AND      AIA.VENDOR_ID                = POZ.VENDOR_ID (               +)
AND      POZ.VENDOR_ID                = SC.VENDOR_ID (                +)
AND      AIA.LEGAL_ENTITY_ID          = XEP.LEGAL_ENTITY_ID (         +)
AND      POZ.PARTY_ID                 = HZ_PARTIES.PARTY_ID (         +)
AND      AIA.VENDOR_SITE_ID           = PSSA.VENDOR_SITE_ID (         +)
AND      PSSA.PARTY_SITE_ID           = HZ_PARTY_SITES.PARTY_SITE_ID (+)
AND      HZ_PARTY_SITES.LOCATION_ID   = HZ_LOCATIONS.LOCATION_ID (    +)
AND      HZ_PARTY_SITES.PARTY_SITE_ID = AE.PARTY_SITE_ID (            +)
AND      AIA.ORG_ID                   = HRO.ORGANIZATION_ID (         +)
AND      POZ.VENDOR_ID                = PSP.VENDOR_ID (               +)
AND      TRUNC(SYSDATE) BETWEEN HRO.EFFECTIVE_START_DATE (            +) AND HRO.EFFECTIVE_END_DATE (+)
AND      AIA.INVOICE_TYPE_LOOKUP_CODE IN ('STANDARD'
                                        , 'CREDIT')
AND      AIA.CANCELLED_DATE IS NULL
AND      (
           HRO.ORGANIZATION_ID IN (:P_BUSINESS_UNIT_NAME)
           OR COALESCE(:P_BUSINESS_UNIT_NAME,NULL) IS NULL)
AND      (
           XEP.LEGAL_ENTITY_ID IN (:P_LEGAL_ENTITY_NAME)
           OR COALESCE(:P_LEGAL_ENTITY_NAME,NULL) IS NULL)
AND      (
           POZ.VENDOR_TYPE_LOOKUP_CODE IN (:P_SUPPLIER_TYPE)
           OR COALESCE(:P_SUPPLIER_TYPE,NULL) IS NULL)
AND      (
           POZ.VENDOR_NAME IN (:P_SUPPLIER_NAME)
           OR COALESCE(:P_SUPPLIER_NAME,NULL) IS NULL)
AND      (
           POZ.SEGMENT1 IN (:P_SUPPLIER_NUMBER)
           OR COALESCE(:P_SUPPLIER_NUMBER,NULL) IS NULL)
GROUP BY HRO.NAME
       , XEP.NAME
       , XEP.LEGAL_ENTITY_IDENTIFIER
       , POZ.SEGMENT1
       , POZ.VENDOR_NAME
       , POZ.VENDOR_TYPE_LOOKUP_CODE
       , POZ.TYPE_1099
       , HZ_PARTIES.PARTY_NAME
       , SC.PERSON_FIRST_NAME
       , SC.PERSON_LAST_NAME
       , POZ.TAX_REPORTING_NAME
       , POZ.ORGANIZATION_TYPE_LOOKUP_CODE
       , HZ_LOCATIONS.ADDRESS1
       , HZ_LOCATIONS.ADDRESS2
       , HZ_LOCATIONS.CITY
       , NVL(HZ_LOCATIONS.STATE, HZ_LOCATIONS.PROVINCE)
       , HZ_LOCATIONS.COUNTRY
       , HZ_LOCATIONS.POSTAL_CODE
       , NVL(AE.EMAIL_ADDRESS, SC.EMAIL_ADDRESS)
       , POZ.VENDOR_NAME_ALT
       , PSP.INCOME_TAX_ID
	   , POZ.ATTRIBUTE1 
ORDER BY POZ.SEGMENT1