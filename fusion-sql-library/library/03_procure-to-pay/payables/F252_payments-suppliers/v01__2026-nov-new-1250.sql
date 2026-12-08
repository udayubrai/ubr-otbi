-- ============================================================
-- REPORT  : Payments Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, HR_ALL_ORGANIZATION_UNITS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT, :P_LEGAL_ENTITY, :P_PAYMENT_DATE_FROM, :P_PAYMENT_DATE_TO, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1250.sql (last saved 2026-11-25)
-- FAMILY  : F252 (variant)
-- TAGS    : payments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH dist_agg AS (
    SELECT
        aid.INVOICE_ID AS INVOICE_ID,
       SUM(CASE WHEN aid.TYPE_1099 = 'MISC1' THEN NVL(aid.AMOUNT, 0) ELSE 0 END) AS RENTS_BOX1,
       SUM(CASE WHEN aid.TYPE_1099 = 'MISC3' THEN NVL(aid.AMOUNT, 0) ELSE 0 END) AS OTHER_INCOME_BOX3,
       SUM(CASE WHEN aid.TYPE_1099 = 'MISC7' THEN NVL(aid.AMOUNT, 0) ELSE 0 END) AS NONEMPLOYEE_COMP_BOX7
FROM AP_INVOICE_DISTRIBUTIONS_ALL aid
    WHERE aid.TYPE_1099 IN ('MISC1','MISC3','MISC7')
    GROUP BY aid.INVOICE_ID
)
SELECT
    hou.NAME AS business_unit,
    xep.NAME AS subsidiary,
    xep.LEGAL_ENTITY_IDENTIFIER AS subsidiary_tax_id,
    psv.SEGMENT1 AS internal_id,
    psv.VENDOR_TYPE_LOOKUP_CODE AS category,
    hp.JGZZ_FISCAL_CODE AS recipient_identification_number,
    psv.VENDOR_NAME AS vendor_name,
    hp.PERSON_FIRST_NAME || ' ' || hp.PERSON_LAST_NAME AS individual_name,
    psv.TAX_REPORTING_NAME AS vendor_company_name,
    psv.ORGANIZATION_TYPE_LOOKUP_CODE AS vendor_type,
    hl.ADDRESS1 AS billing_address_1,
    hl.ADDRESS2 AS billing_address_2,
    hl.CITY AS billing_city,
    hl.STATE AS billing_state_province,
    hl.COUNTRY AS billing_country,
    hl.POSTAL_CODE AS billing_zip,
    hp.EMAIL_ADDRESS AS email,
    da.RENTS_BOX1 AS rents_box1,
    da.OTHER_INCOME_BOX3 AS other_income_box3,
    da.NONEMPLOYEE_COMP_BOX7 AS nonemployee_comp_box7
FROM
    AP_INVOICE_PAYMENTS_ALL aip,
    AP_INVOICES_ALL ai,
    POZ_SUPPLIERS_V psv,
    XLE_ENTITY_PROFILES xep,
    HZ_PARTIES hp,
    POZ_SUPPLIER_SITES_ALL_M pss,
    HZ_PARTY_SITES hps,
    HZ_LOCATIONS hl,
    HR_ALL_ORGANIZATION_UNITS hou,
    AP_CHECKS_ALL ac,
    dist_agg da
WHERE
    aip.INVOICE_ID = ai.INVOICE_ID (+)
    AND ai.VENDOR_ID = psv.VENDOR_ID (+)
    AND ai.LEGAL_ENTITY_ID = xep.LEGAL_ENTITY_ID (+)
    AND psv.PARTY_ID = hp.PARTY_ID (+)
    AND ai.VENDOR_SITE_ID = pss.VENDOR_SITE_ID (+)
    AND pss.PARTY_SITE_ID = hps.PARTY_SITE_ID (+)
    AND hps.LOCATION_ID = hl.LOCATION_ID (+)
    AND ai.ORG_ID = hou.ORGANIZATION_ID (+)
    AND aip.CHECK_ID = ac.CHECK_ID (+)
    AND ai.INVOICE_ID = da.INVOICE_ID (+)
    AND ac.CHECK_DATE BETWEEN :P_PAYMENT_DATE_FROM AND :P_PAYMENT_DATE_TO
    AND (:P_BUSINESS_UNIT IS NULL OR hou.NAME IN (:P_BUSINESS_UNIT))
    AND (:P_LEGAL_ENTITY IS NULL OR xep.NAME IN (:P_LEGAL_ENTITY))
    AND (:P_SUPPLIER_TYPE IS NULL OR psv.VENDOR_TYPE_LOOKUP_CODE IN (:P_SUPPLIER_TYPE))
    AND (NVL(:P_SUPPLIER_NAME, psv.VENDOR_NAME) = psv.VENDOR_NAME)
    AND (NVL(:P_SUPPLIER_NUMBER, psv.SEGMENT1) = psv.SEGMENT1)
    AND ai.INVOICE_TYPE_LOOKUP_CODE IN ('STANDARD','CREDIT')
    AND aip.REVERSAL_FLAG = 'N'
    AND ai.CANCELLED_DATE IS NULL
ORDER BY
    psv.SEGMENT1
FETCH FIRST 100 ROWS ONLY