-- ============================================================
-- REPORT  : Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : HZ_PARTIES, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 613.sql (last saved 2025-07-28)
-- FAMILY  : F332 (master)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  SITE.VENDOR_SITE_CODE SUP_SITE_CODE
  , SITE.VENDOR_SITE_ID SUP_SITE_ID
  , S.VENDOR_ID SUP_ID
  , S.SEGMENT1 SUP_NO
  , PARTY.PARTY_NAME SUP_NAME
  , S.VENDOR_TYPE_LOOKUP_CODE SUP_TYPE
  --   , S.ENABLED_FLAG            SUP_ENABLED
      , SITE.PRC_BU_ID SITE_BU_ID
    FROM
					POZ_SUPPLIER_SITES_ALL_M SITE
					, POZ_SUPPLIERS S
					, HZ_PARTIES PARTY
    WHERE
      1                = 1 AND SITE.VENDOR_ID = S.VENDOR_ID(   +)
    AND S.PARTY_ID     = PARTY.PARTY_ID(+))
	
	
