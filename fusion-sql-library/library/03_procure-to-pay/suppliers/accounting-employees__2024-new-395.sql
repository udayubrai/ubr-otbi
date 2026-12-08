-- ============================================================
-- REPORT  : Accounting Employees (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : GL_CODE_COMBINATIONS, POZ_SITE_ASSIGNMENTS_ALL_M, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V
-- PARAMS  : :P_SITE_FLAG, :P_VENDOR_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 395.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  VENDOR_NAME Supplier
  , PRIMARY_PAY_SITE_FLAG Bill_to_site
  , GCC.SEGMENT1 Liability
  , VENDOR_SITE_CODE
  , TERMS_DATE_BASIS
FROM
  POZ_SUPPLIER_SITES_ALL_M PSSM
  , POZ_SUPPLIERS_V PSV
  , POZ_SITE_ASSIGNMENTS_ALL_M PSAA
  , GL_CODE_COMBINATIONS GCC
  -- , fun_fin_business_units_v FUN
WHERE
  1                         =1
AND PSV.VENDOR_ID           = PSSM.VENDOR_ID
AND PSSM.VENDOR_SITE_ID     =PSAA.VENDOR_SITE_ID(               +)
AND GCC.CODE_COMBINATION_ID =PSAA.ACCTS_PAY_CODE_COMBINATION_ID(+)
  -- AND PSSM.PRC_BU_ID = FUN.bu_id
AND (
    PRIMARY_PAY_SITE_FLAG IN (:P_Site_Flag )
  OR COALESCE(:P_Site_Flag, NULL) IS NULL )
AND (
    VENDOR_NAME IN (:P_VENDOR_NAME )
  OR COALESCE(:P_VENDOR_NAME, NULL) IS NULL )
Order by
  1