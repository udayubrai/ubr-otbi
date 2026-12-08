-- ============================================================
-- REPORT  : Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 969.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- RIGHT_OF_USE-300000005697101
-- LEASE_LIABILITY-13010
SELECT GCC.SEGMENT1
,GCC.SEGMENT2
,GCC.SEGMENT3
,GCC.SEGMENT4
,GCC.SEGMENT5
,GCC.SEGMENT6
,FAH.LEASE_ID

FROM
       FLA_ACCOUNTING_HEADERS_ALL FAH
     , FLA_ACCOUNTING_LINES   FAL
	 -- , FLA_LEASES_ALL FLAL
	 , GL_CODE_COMBINATIONS GCC
WHERE
       -- FLAL.LEASE_NAME='2001'
       AND FAH.TRANSACTION_ID=FAL.TRANSACTION_ID
	   AND FAL.DR_ACCOUNT_CLASS_CODE='RIGHT_OF_USE'
	   -- AND FAH.LEASE_ID = FLAL.LEASE_ID
	   and faL.DR_CODE_COMBINATION_ID= GCC.CODE_COMBINATION_ID