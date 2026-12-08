-- ============================================================
-- REPORT  : Accounting Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, XLE_ENTITY_PROFILES
-- PARAMS  : :P_CCID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 26.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  Legal_Entity
  , Business_Unit
  ,Distribution_Combination
from
  (
    SELECT
      XEP.NAME Legal_Entity
      ,FABU.BU_NAME Business_Unit
      -- ,GCC.SEGMENT3                Distribution_Combination
      ,GCC.segment1 || '.' || GCC.segment2 || '.' || GCC.segment3 || '.' || GCC.segment4 || '.' || GCC.segment5 || '.' || GCC.segment6 || '.' || GCC.segment7 || '.' || GCC.segment8 || '.' || GCC.segment9 || '.' || GCC.segment10 || '.' || GCC.segment11 || '.' || GCC.segment12 Distribution_Combination
    FROM
      AP_INVOICES_ALL AIA
      ,AP_INVOICE_LINES_ALL AILA
      ,AP_INVOICE_DISTRIBUTIONS_ALL AIDA
      ,XLE_ENTITY_PROFILES XEP
      ,FUN_ALL_BUSINESS_UNITS_V FABU
      ,GL_CODE_COMBINATIONS GCC
    WHERE
      1                               =1
    AND AIA.LEGAL_ENTITY_ID           = XEP.LEGAL_ENTITY_ID
    AND AIA.INVOICE_ID                = AILA.INVOICE_ID
    AND AIA.ORG_ID                    = FABU.BU_ID
    AND AILA.INVOICE_ID               = AIDA.INVOICE_ID
    AND AILA.LINE_NUMBER              =AIDA.INVOICE_LINE_NUMBER
    AND AIDA.DIST_CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID
    AND AIDA.LINE_TYPE_LOOKUP_CODE    = 'ITEM' )
where
  1=1
AND (
    Distribution_Combination IN (:P_CCID )
  OR COALESCE(:P_CCID, NULL) IS NULL )