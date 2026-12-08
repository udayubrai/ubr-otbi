-- ============================================================
-- REPORT  : Payments Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, HR_ALL_ORGANIZATION_UNITS, HZ_LOCATIONS, HZ_PARTY_SITES, PER_PERSON_NAMES_F, POZ_SUPPLIER_CONTACTS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT_NAME, :P_LEGAL_ENTITY_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_PAYMENT_FROM_DATE, :P_SUPPLIER_PAYMENT_TO_DATE, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 1251.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : payments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       *
FROM   (
                SELECT
                         HR_ALL_ORGANIZATION_UNITS.NAME              AS BUSINESS_UNIT
                       , XLE_ENTITY_PROFILES.NAME                    AS SUBSIDIARY
                       , XLE_ENTITY_PROFILES.LEGAL_ENTITY_IDENTIFIER AS SUBSIDIARY_TAX_ID
                       , POZ_SUPPLIERS.SEGMENT1                      AS INTERNAL_ID
                       , POZ_SUPPLIERS.VENDOR_TYPE_LOOKUP_CODE       AS CATEGORY
                       , POZ_SUPPLIERS.ATTRIBUTE1                    AS FILER_NAME
                       , POZ_SUPPLIERS.INCOME_TAX_ID_FLAG            AS RECIPIENT_IDENTIFICATION_NUMBER
                       , AP_CHECKS_ALL.VENDOR_NAME                   AS VENDOR_NAME
                       , PER_PERSON_NAMES_F.FIRST_NAME
                         ||' '
                         ||PER_PERSON_NAMES_F.LAST_NAME                    AS INDIVIDUAL_NAME
                       , POZ_SUPPLIERS_V.VENDOR_NAME_ALT                   AS VENDOR_COMPANY_NAME
                       , POZ_SUPPLIERS.ORGANIZATION_TYPE_LOOKUP_CODE       AS VENDOR_TYPE
                       , HZ_PARTY_SITES.PARTY_SITE_NAME                    AS VENDOR_BILLING_ADDRESS_1_CONCAT
                       , NVL(POZ_SUPPLIER_SITES_ALL_M.EMAIL_ADDRESS, 'NA') AS EMAIL
                       , HZ_LOCATIONS.ADDRESS1                             AS BILLING_ADDRESS_1
                       , HZ_LOCATIONS.ADDRESS2                             AS BILLING_ADDRESS_2
                       , HZ_LOCATIONS.CITY                                 AS BILLING_CITY
                       , HZ_LOCATIONS.STATE                                AS BILLING_STATE_PROVINCE
                       , HZ_LOCATIONS.COUNTRY                              AS BILLING_COUNTRY
                       , HZ_LOCATIONS.POSTAL_CODE                          AS BILLING_ZIP
                       , NVL(SUBQ_1099.RENTS_BOX_1, 0)                     AS RENTS_BOX_1
                       , NVL(SUBQ_1099.OTHER_INCOME_BOX_3, 0)              AS OTHER_INCOME_BOX_3
                       , NVL(SUBQ_1099.NONEMPLOYEE_COMP_BOX_7, 0)          AS NONEMPLOYEE_COMP_BOX_7
                       , POZ_SUPPLIERS.ATTRIBUTE2                          AS COMMENTS
                FROM     AP_CHECKS_ALL
                       , AP_INVOICE_PAYMENTS_ALL
                       , AP_INVOICES_ALL
                       , POZ_SUPPLIERS
                       , XLE_ENTITY_PROFILES
                       , POZ_SUPPLIER_SITES_ALL_M
                       , HZ_PARTY_SITES
                       , HZ_LOCATIONS
                       , POZ_SUPPLIER_CONTACTS
                       , PER_PERSON_NAMES_F
                       , HR_ALL_ORGANIZATION_UNITS
                       , POZ_SUPPLIERS_V
                       , (
                                  SELECT
                                           AP_INVOICE_PAYMENTS_ALL.CHECK_ID
                                         , SUM(
                                             CASE
                                             WHEN
                                               AP_INVOICE_DISTRIBUTIONS_ALL.TYPE_1099 = 'MISC1'
                                             THEN
                                               AP_INVOICE_PAYMENTS_ALL.AMOUNT
                                             ELSE
                                               0
                                             END) AS RENTS_BOX_1
                                         , SUM(
                                             CASE
                                             WHEN
                                               AP_INVOICE_DISTRIBUTIONS_ALL.TYPE_1099 = 'MISC3'
                                             THEN
                                               AP_INVOICE_PAYMENTS_ALL.AMOUNT
                                             ELSE
                                               0
                                             END) AS OTHER_INCOME_BOX_3
                                         , SUM(
                                             CASE
                                             WHEN
                                               AP_INVOICE_DISTRIBUTIONS_ALL.TYPE_1099 = 'MISC7'
                                             THEN
                                               AP_INVOICE_PAYMENTS_ALL.AMOUNT
                                             ELSE
                                               0
                                             END) AS NONEMPLOYEE_COMP_BOX_7
                                  FROM     AP_INVOICE_PAYMENTS_ALL
                                         , AP_INVOICE_DISTRIBUTIONS_ALL
                                  WHERE    AP_INVOICE_DISTRIBUTIONS_ALL.INVOICE_ID = AP_INVOICE_PAYMENTS_ALL.INVOICE_ID
                                  AND      AP_INVOICE_DISTRIBUTIONS_ALL.TYPE_1099 IN ('MISC1'
                                                                                    , 'MISC3'
                                                                                    , 'MISC7')
                                  GROUP BY AP_INVOICE_PAYMENTS_ALL.CHECK_ID ) SUBQ_1099
                WHERE    AP_INVOICE_PAYMENTS_ALL.CHECK_ID              = AP_CHECKS_ALL.CHECK_ID
                AND      AP_INVOICES_ALL.INVOICE_ID                    = AP_INVOICE_PAYMENTS_ALL.INVOICE_ID
                AND      POZ_SUPPLIERS.VENDOR_ID                       = AP_INVOICES_ALL.VENDOR_ID
                AND      XLE_ENTITY_PROFILES.LEGAL_ENTITY_ID           = AP_INVOICES_ALL.LEGAL_ENTITY_ID
                AND      POZ_SUPPLIER_SITES_ALL_M.VENDOR_SITE_ID (  +) = AP_INVOICES_ALL.VENDOR_SITE_ID
                AND      HZ_PARTY_SITES.PARTY_SITE_ID (             +) = POZ_SUPPLIER_SITES_ALL_M.PARTY_SITE_ID
                AND      HZ_LOCATIONS.LOCATION_ID (                 +) = HZ_PARTY_SITES.LOCATION_ID
                AND      POZ_SUPPLIER_CONTACTS.VENDOR_CONTACT_ID (  +) = AP_INVOICES_ALL.VENDOR_CONTACT_ID
                AND      PER_PERSON_NAMES_F.PERSON_ID (             +) = POZ_SUPPLIER_CONTACTS.PER_PARTY_ID
                AND      HR_ALL_ORGANIZATION_UNITS.ORGANIZATION_ID (+) = AP_INVOICES_ALL.ORG_ID
                AND      SUBQ_1099.CHECK_ID (                       +) = AP_CHECKS_ALL.CHECK_ID
                AND      POZ_SUPPLIERS_V.VENDOR_ID (                +) = POZ_SUPPLIERS.VENDOR_ID
                AND      AP_CHECKS_ALL.CHECK_DATE BETWEEN :P_SUPPLIER_PAYMENT_FROM_DATE AND :P_SUPPLIER_PAYMENT_TO_DATE
                AND      (
                           HR_ALL_ORGANIZATION_UNITS.NAME                                = :P_BUSINESS_UNIT_NAME
                           OR NVL(:P_BUSINESS_UNIT_NAME, HR_ALL_ORGANIZATION_UNITS.NAME) = HR_ALL_ORGANIZATION_UNITS.NAME)
                AND      (
                           XLE_ENTITY_PROFILES.NAME                               = :P_LEGAL_ENTITY_NAME
                           OR NVL(:P_LEGAL_ENTITY_NAME, XLE_ENTITY_PROFILES.NAME) = XLE_ENTITY_PROFILES.NAME)
                AND      (
                           POZ_SUPPLIERS.VENDOR_TYPE_LOOKUP_CODE                           = :P_SUPPLIER_TYPE
                           OR NVL(:P_SUPPLIER_TYPE, POZ_SUPPLIERS.VENDOR_TYPE_LOOKUP_CODE) = POZ_SUPPLIERS.VENDOR_TYPE_LOOKUP_CODE)
                AND      (
                           AP_CHECKS_ALL.VENDOR_NAME                           = :P_SUPPLIER_NAME
                           OR NVL(:P_SUPPLIER_NAME, AP_CHECKS_ALL.VENDOR_NAME) = AP_CHECKS_ALL.VENDOR_NAME)
                AND      (
                           POZ_SUPPLIERS.SEGMENT1                             = :P_SUPPLIER_NUMBER
                           OR NVL(:P_SUPPLIER_NUMBER, POZ_SUPPLIERS.SEGMENT1) = POZ_SUPPLIERS.SEGMENT1)
                AND      AP_CHECKS_ALL.STATUS_LOOKUP_CODE = 'NEGOTIABLE'
                AND      AP_CHECKS_ALL.VOID_DATE IS NULL
                ORDER BY POZ_SUPPLIERS.SEGMENT1
                FETCH FIRST 100 ROWS ONLY)