-- ============================================================
-- REPORT  : Assets (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 116.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT issues.*
FROM 
CSE_ASSETS_B asset
   ,ENQ_ISSUES_B issues
WHERE 1=1
-- issues.EXTN_ATTRIBUTE_CHAR034

  and issues.EXTN_ATTRIBUTE_CHAR034 like ('%'||asset.ASSET_NUMBER||'%')
  and asset.ITEM_ORGANIZATION_ID = issues.ORGANIZATION_ID
  -- and issues.EXTN_ATTRIBUTE_CHAR034 =  asset.ASSET_NUMBER
  -- and issues.EXTN_ATTRIBUTE_CHAR034 like asset.ASSET_NUMBER
  
  
  
  
  -- AND LIKE '%asset.ASSET_NUMBER%' CFG27066000002:100000170277453
  -- and asset.ASSET_NUMBER like ('%'||'100000170277453.wertyui'||'%')
  
  -- CONCAT('%',100000170277453,'%')