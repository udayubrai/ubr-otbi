-- ============================================================
-- REPORT  : Employees Items (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_TRADING_PARTNER_ITEMS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_GLN_CUST, :P_UPC
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 144@2024-10-07_153104 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ADDRESS_SET AS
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
,GLN_DET AS
  (
    SELECT
      HZP.PARTY_NAME
      ,HPS.PARTY_SITE_NUMBER
      ,HPS.PARTY_SITE_NAME
      ,HCAS.ECE_TP_LOCATION_CODE
      ,HCA.ACCOUNT_NUMBER
      ,HCA. ATTRIBUTE1 CURRENCY
      ,BU.BU_NAME
      ,null as meaning
      ,HCSU.BILL_TO_SITE_USE_ID
      ,HCA.CUST_ACCOUNT_ID
      ,HZP.PARTY_ID
      ,HPS.PARTY_SITE_ID
      , LOC.COUNTRY AS SHIP_TO_COUNTRY
    FROM
      HZ_CUST_SITE_USES_ALL HCSU
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_CUST_ACCOUNTS HCA
      , HZ_PARTIES HZP
      , HZ_PARTY_SITES HPS
      , ADDRESS_SET BU
      ,HZ_LOCATIONS LOC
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
    and upper(HZP.PARTY_NAME)  !='WALMART'
    AND LOC.LOCATION_ID        = HPS.LOCATION_ID
    AND (
        (
          HCAS.ECE_TP_LOCATION_CODE) IN (:P_GLN_CUST)
      OR COALESCE (:P_GLN_CUST,NULL) IS NULL ))
-- SELECT
      -- *
    -- FROM
      -- (
        SELECT
          eb. inventory_item_id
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
          ,er.item_number
          , row_number() over
                              (
                                partition by ep.TP_ITEM_NUMBER
                                order by eb.PREFERENCE_NUMBER
                                  ,ep.TP_ITEM_NUMBER
                                  ,EB.START_DATE_ACTIVE
                              )
          row_Rank_number
          ,EB.START_DATE_ACTIVE
		  ,'TEST' TEST
		  , ep.TP_ITEM_ID
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
          , egp_system_items_b er
          , egp_trading_partner_items ep
          , hz_parties hp
          -- ,fnd_lookup_values_vl flv
          -- ,GLN_DET GLN
        WHERE
          1                      = 1
        AND er.inventory_item_id = eb.inventory_item_id
        AND er.organization_id   = er.master_org_id
        AND ep.TP_ITEM_ID        = eb.TP_ITEM_ID
        AND hp.party_id          = ep.TRADING_PARTNER_ID
        -- AND flv.LOOKUP_CODE      = ep.tp_type
        -- AND flv.lookup_type      = 'EGP_TP_TYPES'
        -- AND ep.PART_STATUS_CODE  ='ORA_ACTIVE'
        AND sysdate between eb.START_DATE_ACTIVE AND NVL(eb.END_DATE_ACTIVE,sysdate+1)
		-- and ep.TP_ITEM_NUMBER=''
         -- and nvl(eb.ATTRIBUTE1,'No')='Yes'
        -- AND hp.party_id   =GLN.party_id
        -- AND UPPER(HP.PARTY_NAME) NOT IN('GENERIC CUSTOMER US'
                                        -- ,'GENERIC CUSTOMER CA')
        AND (
            (
              ep.TP_ITEM_NUMBER) IN (:P_UPC)
          OR COALESCE (:P_UPC,NULL) IS NULL )
		  -- )
    -- WHERE
      -- row_Rank_number=1