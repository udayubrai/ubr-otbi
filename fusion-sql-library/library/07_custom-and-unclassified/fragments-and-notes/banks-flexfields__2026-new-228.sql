-- ============================================================
-- REPORT  : Banks Flexfields (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_LOOKUP_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 228.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : banks, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
(SELECT
  TAG           AS Currency_Code
  , DESCRIPTION AS BU_Name
  , ATTRIBUTE1  AS Bank_Name
  , ATTRIBUTE2  AS Branch
  , ATTRIBUTE3  AS BSB_Number
  , ATTRIBUTE4  AS Account_Number
  , ATTRIBUTE5  AS Account_Name
  , ATTRIBUTE6  AS SWIFT
  , ATTRIBUTE7  AS IBAN
FROM FND_LOOKUP_VALUES_VL
WHERE 1               =1
AND LOOKUP_TYPE       ='VRRM_GSI_ARREPORT_BANK_DETAIL'
AND ATTRIBUTE_CATEGORY='GSI_REMIT_BANK_ARREPORT')