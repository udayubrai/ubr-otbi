-- ============================================================
-- REPORT  : Employees Items (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_TRADING_PARTNER_ITEMS, FND_LOOKUP_VALUES_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_COMMON_VALUES
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 83@2024-09-18_190734 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Trading_partner AS
  (
    SELECT
      eb.inventory_item_id
      ,ep.TP_ITEM_NUMBER Tp_number
      ,ep.TP_ITEM_DESC
      ,ep.tp_type
      ,hp.party_name
      ,hp.STATUS
      ,ep.part_status_code part_status_code
      ,eb.Status_code Status_code
      ,hp.PARTY_NUMBER
      ,hp.party_id
      ,eb.ATTRIBUTE_NUMBER1 Allocation_Quantity
      ,eb.ATTRIBUTE1 Promotional_Item
      ,eb.PREFERENCE_NUMBER Rank_number
    FROM
      EGP_ITEM_RELATIONSHIPS_B eb
      , egp_system_items_b er
      , egp_trading_partner_items ep
      , hz_parties hp
      ,fnd_lookup_values_vl flv
    WHERE
      1                      = 1
    AND er.inventory_item_id = eb.inventory_item_id
    AND er.organization_id   = er.master_org_id
    AND ep.TP_ITEM_ID        = eb.TP_ITEM_ID
    AND hp.party_id          = ep.TRADING_PARTNER_ID
    AND flv.LOOKUP_CODE      = ep.tp_type
    AND flv.lookup_type      = 'EGP_TP_TYPES'
    AND eb.START_DATE_ACTIVE <= SYSDATE
    AND eb.END_DATE_ACTIVE IS NULL
	-- AND er.inventory_item_id=100000013152820
	)
  , ITEM_UPC AS
  (
    SELECT
      EFF.inventory_item_id
      , EFF.organization_id
      , EFF.ATTRIBUTE_CHAR1 AS item_UPC_Code
    FROM
      EGO_ITEM_EFF_B EFF
    WHERE
      UPPER(EFF.CONTEXT_CODE)='CMB_PRODUCT_IDENTIFIERS'
    and EFF.ACD_TYPE         ='PROD')
  ,ADDRESS_SET AS
  (
    select
      "FND_SETID_SETS_VL"."SET_ID"                   as "SET_ID"
      , "FND_SETID_SETS_VL"."SET_CODE"               as "SET_CODE"
      , "FND_SETID_SETS_VL"."SET_NAME"               as "SET_NAME"
      , "FND_SETID_ASSIGNMENTS"."DETERMINANT_VALUE"  as "DETERMINANT_VALUE"
      , "FUN_ALL_BUSINESS_UNITS_V_1"."BU_NAME"       as "BU_NAME"
      , "HZ_CUST_ACCT_SITES_ALL"."CUST_ACCT_SITE_ID" as "CUST_ACCT_SITE_ID"
      , "HZ_CUST_ACCT_SITES_ALL"."CUST_ACCOUNT_ID"   as "CUST_ACCOUNT_ID"
      , "HZ_CUST_ACCT_SITES_ALL"."PARTY_SITE_ID"     as "PARTY_SITE_ID"
    from
      "FUSION"."HZ_CUST_ACCT_SITES_ALL" "HZ_CUST_ACCT_SITES_ALL"
      , "FUSION"."FUN_ALL_BUSINESS_UNITS_V" "FUN_ALL_BUSINESS_UNITS_V_1"
      , "FUSION"."FND_SETID_ASSIGNMENTS" "FND_SETID_ASSIGNMENTS"
      , "FUSION"."FND_SETID_SETS_VL" "FND_SETID_SETS_VL"
    where
      "FND_SETID_ASSIGNMENTS"."SET_ID"                 ="FND_SETID_SETS_VL"."SET_ID"
    and "FND_SETID_ASSIGNMENTS"."DETERMINANT_VALUE"    ="FUN_ALL_BUSINESS_UNITS_V_1"."BU_ID"
    and "FND_SETID_SETS_VL"."SET_ID"                   ="HZ_CUST_ACCT_SITES_ALL"."SET_ID"
    and "FND_SETID_ASSIGNMENTS"."DETERMINANT_TYPE"     ='BU'
    and "FND_SETID_ASSIGNMENTS"."REFERENCE_GROUP_NAME" ='HZ_CUSTOMER_ACCOUNT_SITE')
  ,item as
  (
    SELECT
      esi.inventory_item_id
      , esi.item_number
      , tp.tp_number
      , tp.TP_ITEM_DESC
      , tp.party_name
      , tp.Allocation_Quantity
      , tp.Promotional_Item
      , tp.part_status_code
      , tp.Status_code
      , tp.STATUS
	  , tp.Rank_number
      -- , MIN(tp.Rank_number) Rank_number
    FROM
      egp_system_items_b esi
      , Trading_partner tp
    WHERE
      1 =1
      -- AND UPPER(item_number) IN ('FG100001-CRP1'
      -- , 'FG100800-CRP1')
    AND esi.master_org_id     = esi.inventory_organization_id
    AND esi.inventory_item_id = tp.inventory_item_id
    AND tp.Promotional_Item   = 'Yes'
    AND (
        tp.tp_number IN
        (
          SELECT
            TRIM(REGEXP_SUBSTR(:P_COMMON_VALUES, '[^,]+', 1, 1))
          FROM
            dual)
      OR COALESCE(:P_COMMON_VALUES, NULL) IS NULL )
    -- GROUP BY
      -- esi.inventory_item_id
      -- , esi.item_number
      -- , tp.tp_number
      -- , tp.TP_ITEM_DESC
      -- , tp.party_name
      -- , tp.Allocation_Quantity
      -- , tp.Promotional_Item
      -- , tp.part_status_code
      -- , tp.Status_code
      -- , tp.STATUS
       )
      ,CUSTOMER AS
  (
    SELECT
      HZP.PARTY_NAME
      ,HPS.PARTY_SITE_NUMBER
      ,HPS.PARTY_SITE_NAME
      ,HCAS.ECE_TP_LOCATION_CODE
      ,HCA.ACCOUNT_NUMBER
      ,BU.BU_NAME
    FROM
      HZ_CUST_SITE_USES_ALL HCSU
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_CUST_ACCOUNTS HCA
      , HZ_PARTIES HZP
      , HZ_PARTY_SITES HPS
      , ADDRESS_SET BU
    WHERE
      1                        = 1
    AND HZP.PARTY_TYPE         = 'ORGANIZATION'
    AND HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
    AND HCAS.CUST_ACCOUNT_ID   = HCA.CUST_ACCOUNT_ID
    AND HZP.PARTY_ID           = HCA.PARTY_ID
    AND HZP.PARTY_ID           = HPS.PARTY_ID
    AND HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
    AND HCA.CUST_ACCOUNT_ID    = BU.CUST_ACCOUNT_ID(  +)
    AND HCAS.CUST_ACCT_SITE_ID = BU.CUST_ACCT_SITE_ID(+)
    AND NVL(HCSU.STATUS,'A')   ='A'
    AND HCSU.SITE_USE_CODE     ='SHIP_TO'
    AND (
        HCAS.ECE_TP_LOCATION_CODE IN
        (
          SELECT
            TRIM(REGEXP_SUBSTR(:P_COMMON_VALUES, '[^,]+', 1, 2))
          FROM
            dual)
      OR COALESCE(:P_COMMON_VALUES, NULL) IS NULL )
    -- AND HZP.PARTY_NAME= 'Combe Corp BU'
	)
SELECT
  ITM.item_number
  , ITM.Allocation_Quantity
  , ITM.tp_number
  , ITM.TP_ITEM_DESC
  , ITM.Promotional_Item
  , ITM.Rank_number
  , ITM.party_name TP_PARTY
  , ITM.part_status_code
  , ITM.Status_code
  , ITM.STATUS
  , CUS.ECE_TP_LOCATION_CODE
  , CUS.PARTY_NAME
  , CUS.PARTY_SITE_NUMBER
  , CUS.ACCOUNT_NUMBER
  , CUS.BU_NAME
from
  ITEM ITM
  ,CUSTOMER CUS
WHERE
  1=1