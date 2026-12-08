-- ============================================================
-- REPORT  : Accounting Payments (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/CIH Liability acct.sql (last saved 2026-10-30)
-- FAMILY  : none (single query)
-- TAGS    : accounting, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH DEFAULT_ACCOUNTS AS
(
    SELECT BU.BU_NAME,
           FSP.ACCTS_PAY_CODE_COMBINATION_ID,
           FSP.PREPAY_CODE_COMBINATION_ID,
           FSP.FUTURE_DATED_PAYMENT_CCID,
           FSP.RATE_VAR_GAIN_CCID,
           FSP.RATE_VAR_LOSS_CCID,
           FSP.DISC_TAKEN_CODE_COMBINATION_ID
      FROM FINANCIALS_SYSTEM_PARAMS_ALL FSP,
           FUN_ALL_BUSINESS_UNITS_V     BU
     WHERE BU.BU_ID   = FSP.ORG_ID
       -- AND BU.BU_NAME = :P_BUSINESS_UNIT
),
ACCOUNT_ROWS AS
(
    SELECT BU_NAME,
           ACCOUNT_TYPE,
           CODE_COMBINATION_ID
      FROM DEFAULT_ACCOUNTS
      UNPIVOT INCLUDE NULLS
      (
          CODE_COMBINATION_ID FOR ACCOUNT_TYPE IN
          (
              ACCTS_PAY_CODE_COMBINATION_ID  AS 'Liability',
              PREPAY_CODE_COMBINATION_ID     AS 'Prepayment',
              FUTURE_DATED_PAYMENT_CCID      AS 'Bill Payable',
              RATE_VAR_GAIN_CCID             AS 'Conversion Rate Variance Gain',
              RATE_VAR_LOSS_CCID             AS 'Conversion Rate Variance Loss',
              DISC_TAKEN_CODE_COMBINATION_ID AS 'Discount Taken'
          )
      )
)
SELECT A.BU_NAME AS BUSINESS_UNIT,
       A.ACCOUNT_TYPE,
       A.CODE_COMBINATION_ID,
       CASE
           WHEN GCC.CODE_COMBINATION_ID IS NOT NULL THEN
               GCC.SEGMENT1 || '-' ||
               GCC.SEGMENT2 || '-' ||
               GCC.SEGMENT3 || '-' ||
               GCC.SEGMENT4 || '-' ||
               GCC.SEGMENT5 || '-' ||
               GCC.SEGMENT6
       END AS ACCOUNT_COMBINATION
  FROM ACCOUNT_ROWS        A,
       GL_CODE_COMBINATIONS GCC
 WHERE GCC.CODE_COMBINATION_ID (+) = A.CODE_COMBINATION_ID
 ORDER BY CASE A.ACCOUNT_TYPE
              WHEN 'Liability'                     THEN 1
              WHEN 'Prepayment'                    THEN 2
              WHEN 'Bill Payable'                  THEN 3
              WHEN 'Conversion Rate Variance Gain' THEN 4
              WHEN 'Conversion Rate Variance Loss' THEN 5
              WHEN 'Discount Taken'                THEN 6
          END