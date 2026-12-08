-- ============================================================
-- REPORT  : Customers Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, EGP_TRADING_PARTNER_ITEMS, FND_LOOKUP_VALUES, FND_LOOKUP_VALUES_VL, FND_SETID_SETS_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_GLN_CUST, :P_UPC
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 191@2024-10-18_181236 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with ADDRESS_SET AS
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
  ,WALMART AS
  (
    select
      LOOKUP_CODE
      ,MEANING
      ,DESCRIPTION
    from
      fnd_lookup_values
    WHERE
      LOOKUP_TYPE            ='CMB_WALMART_GLN_CODES'
    AND LANGUAGE             ='US'
    and nvl(ENABLED_FLAG,'N')='Y'
    AND TRUNC(SYSDATE) BETWEEN TRUNC(NVL(START_DATE_ACTIVE,SYSDATE-1))
    AND TRUNC(NVL(END_DATE_ACTIVE,SYSDATE+1)))
  ,GLN_DET AS
  (
    SELECT
      HZP.PARTY_NAME
      ,HPS.PARTY_SITE_NUMBER
      ,HPS.PARTY_SITE_NAME
      ,WAL.LOOKUP_CODE ECE_TP_LOCATION_CODE
      ,HCA.ACCOUNT_NUMBER
      ,HCA. ATTRIBUTE1 CURRENCY
      ,BU.BU_NAME
      ,WAL.MEANING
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
      ,WALMART WAL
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
    AND HPS.PARTY_SITE_NUMBER  =WAL.DESCRIPTION(+)
    AND LOC.LOCATION_ID        = HPS.LOCATION_ID
      -- AND HPS.PARTY_SITE_NUMBER  ='30007'
    AND (
        (
          WAL.LOOKUP_CODE) IN (:P_GLN_CUST)
      OR COALESCE (:P_GLN_CUST,NULL) IS NULL )
    
    union ALL
    ----------------------NON WALMART-------------------------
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
    and upper(HZP.PARTY_NAME)NOT IN('WALMART'
                                    ,'WAL-MART','WALMART INC','WAL MART STORES INC','WAL-MART CANADA CORP')
    AND LOC.LOCATION_ID = HPS.LOCATION_ID
    AND (
        (
          HCAS.ECE_TP_LOCATION_CODE) IN (:P_GLN_CUST)
      OR COALESCE (:P_GLN_CUST,NULL) IS NULL ))
  ,PROMO_ITEM_DET AS
  (
    SELECT
      *
    FROM
      (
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
                                  ,EB.ATTRIBUTE_DATE1
                              )
          row_Rank_number
          ,EB.START_DATE_ACTIVE
		  ,EB.ATTRIBUTE_DATE1 EFFECTIVE_START_DATE
		  ,EB.ATTRIBUTE_DATE2 EFFECTIVE_END_DATE
          ,'TEST' TEST
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
          , egp_system_items_b er
          , egp_trading_partner_items ep
          , hz_parties hp
          ,fnd_lookup_values_vl flv
          ,GLN_DET GLN
        WHERE
          1                      = 1
        AND er.inventory_item_id = eb.inventory_item_id
        AND er.organization_id   = er.master_org_id
        AND ep.TP_ITEM_ID        = eb.TP_ITEM_ID
        AND hp.party_id          = ep.TRADING_PARTNER_ID
        AND flv.LOOKUP_CODE      = ep.tp_type
        AND flv.lookup_type      = 'EGP_TP_TYPES'
        AND ep.PART_STATUS_CODE  ='ORA_ACTIVE'
        AND sysdate between eb.ATTRIBUTE_DATE1 and NVL(eb.ATTRIBUTE_DATE2,sysdate+1)
          -- AND eb.START_DATE_ACTIVE <= SYSDATE
          -- AND eb.END_DATE_ACTIVE IS NULL
        and nvl(eb.ATTRIBUTE1,'No')='Yes'
        AND hp.party_id            =GLN.party_id
        AND UPPER(HP.PARTY_NAME) NOT IN('GENERIC CUSTOMER US'
                                        ,'GENERIC CUSTOMER CA')
        -- AND (
        -- (
        -- ep.TP_ITEM_NUMBER) IN (:P_UPC)
        -- OR COALESCE (:P_UPC,NULL) IS NULL )
      )
    WHERE
      row_Rank_number=1)
  ,NON_PROMO AS
  (
    SELECT
      *
    FROM
      (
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
                                  ,EB.ATTRIBUTE_DATE1
                              )
          row_Rank_number
          ,EB.START_DATE_ACTIVE
          ,EB.ATTRIBUTE_DATE1 EFFECTIVE_START_DATE
          ,EB.ATTRIBUTE_DATE2 EFFECTIVE_END_DATE
          ,'TEST' TEST
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
          , egp_system_items_b er
          , egp_trading_partner_items ep
          , hz_parties hp
          ,fnd_lookup_values_vl flv
          ,GLN_DET GLN
        WHERE
          1                      = 1
        AND er.inventory_item_id = eb.inventory_item_id
        AND er.organization_id   = er.master_org_id
        AND ep.TP_ITEM_ID        = eb.TP_ITEM_ID
        AND hp.party_id          = ep.TRADING_PARTNER_ID
        AND flv.LOOKUP_CODE      = ep.tp_type
        AND flv.lookup_type      = 'EGP_TP_TYPES'
        AND ep.PART_STATUS_CODE  ='ORA_ACTIVE'
        AND sysdate between eb.ATTRIBUTE_DATE1 and NVL(eb.ATTRIBUTE_DATE2,sysdate+1)
          -- AND eb.START_DATE_ACTIVE <= SYSDATE
          -- AND eb.END_DATE_ACTIVE IS NULL
        and nvl(eb.ATTRIBUTE1,'No') !='Yes'
        AND hp.party_id             =GLN.party_id
        AND UPPER(HP.PARTY_NAME) NOT IN('GENERIC CUSTOMER US'
                                        ,'GENERIC CUSTOMER CA')
        -- AND (
        -- (
        -- ep.TP_ITEM_NUMBER) IN (:P_UPC)
        -- OR COALESCE (:P_UPC,NULL) IS NULL )
      )
    WHERE
      row_Rank_number=1 )
  ,CONSUMED_QTY AS
  (
    select
      INVENTORY_ITEM_ID
      ,ORDERED_QTY CONSUMED_QUANTITY
   
    from
      (
        SELECT
          -- DHA.ORDER_NUMBER
          -- ITEM.ITEM_NUMBER
          DLA.INVENTORY_ITEM_ID
          -- ,0 REQUESTED_QUANTITY
          ,sum(DFLA.ORDERED_QTY)ORDERED_QTY
          -- ,dha.SOLD_TO_PARTY_ID party_id
        FROM
          DOO_HEADERS_ALL DHA
          ,DOO_LINES_ALL DLA
          ,DOO_FULFILL_LINES_ALL dfla
          , EGP_SYSTEM_ITEMS_VL ITEM
          ,PROMO_ITEM_DET PTD
        WHERE
          1                               =1
     and dha.submitted_flag='Y'
        AND DHA.HEADER_ID                 =DLA.HEADER_ID
        and dla.line_id                   =dfla.line_id
        AND DLA.INVENTORY_ITEM_ID         = ITEM.INVENTORY_ITEM_ID
        AND DLA.INVENTORY_ORGANIZATION_ID = ITEM.ORGANIZATION_ID
        AND DLA.INVENTORY_ITEM_ID         = PTD.INVENTORY_ITEM_ID(+)
        AND dha.SOLD_TO_PARTY_ID          = PTD.party_id(         +)
        and trunc(dha.creation_date)      >=trunc(PTD.EFFECTIVE_START_DATE)
          -- AND ITEM.ITEM_NUMBER              ='FG100108-CRP0'
          -- and  DHA.ORDER_NUMBER='10122'
          -- and dfla.STATUS_CODE='CLOSED'
        group by
          DLA.INVENTORY_ITEM_ID
      
      ) )
	  ,CONSUMED_QTY_NP AS
  (
    select
      INVENTORY_ITEM_ID
      ,ORDERED_QTY CONSUMED_QUANTITY
    from
      (
        SELECT
          -- DHA.ORDER_NUMBER
          -- ITEM.ITEM_NUMBER
          DLA.INVENTORY_ITEM_ID
          -- ,0 REQUESTED_QUANTITY
          ,sum(DFLA.ORDERED_QTY)ORDERED_QTY
          -- ,dha.SOLD_TO_PARTY_ID party_id
        FROM
          DOO_HEADERS_ALL DHA
          ,DOO_LINES_ALL DLA
          ,DOO_FULFILL_LINES_ALL dfla
          , EGP_SYSTEM_ITEMS_VL ITEM
          ,NON_PROMO NP
        WHERE
          1                               =1
     and dha.submitted_flag='Y'
        AND DHA.HEADER_ID                 =DLA.HEADER_ID
        and dla.line_id                   =dfla.line_id
        AND DLA.INVENTORY_ITEM_ID         = ITEM.INVENTORY_ITEM_ID
        AND DLA.INVENTORY_ORGANIZATION_ID = ITEM.ORGANIZATION_ID
        AND DLA.INVENTORY_ITEM_ID         = NP.INVENTORY_ITEM_ID(+)
        AND dha.SOLD_TO_PARTY_ID          = NP.party_id(         +)
        and trunc(dha.creation_date)      >=trunc(NP.EFFECTIVE_START_DATE)
       
        group by
          DLA.INVENTORY_ITEM_ID
       
      ) )
  ,CUSTOMER_DET AS
  (
    SELECT
      hp.party_id
      ,hl.country Site_country
      ,hp.party_name
      ,hp.STATUS
      ,hp.PARTY_NUMBER
    FROM
      hz_parties hp
      , hz_cust_accounts hca
      , hz_cust_acct_sites_all hcas
      , hz_cust_site_uses_all hcsu
      , hz_party_sites ps
      , hz_locations hl
      , fnd_setid_sets_vl fad
    WHERE
      hp.party_id              = hca.party_id
    AND hca.cust_account_id    = hcas.cust_account_id
    AND hcas.cust_acct_site_id = hcsu.cust_acct_site_id
    AND hp.party_id            = ps.party_id
    AND hcas.party_site_id     = ps.party_site_id
    AND hcas.status            = 'A'
    AND hcsu.status            = 'A'
    AND hcas.end_date          >= SYSDATE
    AND ps.location_id         = hl.location_id
    AND hcas.set_id            =fad.set_id(+)
    AND HCSU.SITE_USE_CODE     ='SHIP_TO'
    -- AND HCA.ACCOUNT_NUMBER='<ACCOUNT_NUMBER>'
    -- ORDER BY
    -- 1
  )
  ,GENERIC_CUSTOMER AS
  (
    select
      *
    from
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
          ,er.item_number
          ,HP.Site_country
          ,eb.START_DATE_ACTIVE
          , row_number() over
                              (
                                partition by ep.TP_ITEM_NUMBER
                                order by eb.PREFERENCE_NUMBER
                                  ,ep.TP_ITEM_NUMBER
                                  ,EB.ATTRIBUTE_DATE1
                              )
          row_Rank_number
		     ,EB.ATTRIBUTE_DATE1 EFFECTIVE_START_DATE
          ,EB.ATTRIBUTE_DATE2 EFFECTIVE_END_DATE
          ,'TEST' TEST
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
          , egp_system_items_b er
          , egp_trading_partner_items ep
          , CUSTOMER_DET hp
          -- ,hz_parties hp
          ,fnd_lookup_values_vl flv
        WHERE
          1                      = 1
        AND er.inventory_item_id = eb.inventory_item_id
        AND er.organization_id   = er.master_org_id
        AND ep.TP_ITEM_ID        = eb.TP_ITEM_ID
        AND hp.party_id          = ep.TRADING_PARTNER_ID
        AND flv.LOOKUP_CODE      = ep.tp_type
        AND flv.lookup_type      = 'EGP_TP_TYPES'
        AND UPPER(HP.PARTY_NAME) IN('GENERIC CUSTOMER US'
                                    ,'GENERIC CUSTOMER CA')
        AND ep.PART_STATUS_CODE='ORA_ACTIVE'
          -- and ep.TP_ITEM_NUMBER='011509142535'
          -- AND (
          -- (
          -- ep.TP_ITEM_NUMBER) IN (:P_UPC)
          -- OR COALESCE (:P_UPC,NULL) IS NULL )
        AND sysdate between eb.ATTRIBUTE_DATE1 and NVL(eb.ATTRIBUTE_DATE2,sysdate+1)
        -- AND eb.START_DATE_ACTIVE <= SYSDATE
        -- AND eb.END_DATE_ACTIVE IS NULL
        -- and eb.ATTRIBUTE1='Yes'
        -- AND er.inventory_item_id=100000013152820
      )
    where
      row_Rank_number=1 ) ---------
  ,GENERIC_CUSTOMER_PROMO AS
  (
    select
      *
    from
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
          ,er.item_number
          ,HP.Site_country
          ,eb.START_DATE_ACTIVE
          , row_number() over
                              (
                                partition by ep.TP_ITEM_NUMBER
                                order by eb.PREFERENCE_NUMBER
                                  ,ep.TP_ITEM_NUMBER
                                  ,EB.ATTRIBUTE_DATE1
                              )
          row_Rank_number
		  ,eb.ATTRIBUTE_DATE1 EFFECTIVE_START_DATE
		  ,eb.ATTRIBUTE_DATE2 EFFECTIVE_END_DATE
          ,'TEST' TEST
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
          , egp_system_items_b er
          , egp_trading_partner_items ep
          , CUSTOMER_DET hp
          -- ,hz_parties hp
          ,fnd_lookup_values_vl flv
        WHERE
          1                      = 1
        AND er.inventory_item_id = eb.inventory_item_id
        AND er.organization_id   = er.master_org_id
        AND ep.TP_ITEM_ID        = eb.TP_ITEM_ID
        AND hp.party_id          = ep.TRADING_PARTNER_ID
        AND flv.LOOKUP_CODE      = ep.tp_type
        AND flv.lookup_type      = 'EGP_TP_TYPES'
        AND UPPER(HP.PARTY_NAME) IN('GENERIC CUSTOMER US'
                                    ,'GENERIC CUSTOMER CA')
        AND ep.PART_STATUS_CODE='ORA_ACTIVE'
          -- and ep.TP_ITEM_NUMBER='011509142535'
          -- AND (
          -- (
          -- ep.TP_ITEM_NUMBER) IN (:P_UPC)
          -- OR COALESCE (:P_UPC,NULL) IS NULL )
        AND sysdate between eb.ATTRIBUTE_DATE1 and NVL(eb.ATTRIBUTE_DATE2,sysdate+1)
          -- AND eb.END_DATE_ACTIVE IS NULL
          -- AND eb.START_DATE_ACTIVE <= SYSDATE
          -- AND eb.END_DATE_ACTIVE IS NULL
        and nvl(eb.ATTRIBUTE1,'No')='Yes'
        -- AND er.inventory_item_id=100000013152820
      )
    where
      row_Rank_number=1 )
  ,CONSUMED_QTY_GENERIC AS
  (
    select
      INVENTORY_ITEM_ID
      ,ORDERED_QTY CONSUMED_QUANTITY
    from
      (
        SELECT
          -- DHA.ORDER_NUMBER
          -- ITEM.ITEM_NUMBER
          DLA.INVENTORY_ITEM_ID
          -- ,0 REQUESTED_QUANTITY
          ,sum(DFLA.ORDERED_QTY)ORDERED_QTY
          -- ,dha.SOLD_TO_CUSTOMER_ID party_id
        FROM
          DOO_HEADERS_ALL DHA
          ,DOO_LINES_ALL DLA
          ,DOO_FULFILL_LINES_ALL dfla
          , EGP_SYSTEM_ITEMS_VL ITEM
          ,GENERIC_CUSTOMER_PROMO gcp
        WHERE
          1                               =1
        and dha.submitted_flag='Y'
        AND DHA.HEADER_ID                 =DLA.HEADER_ID
        and dla.line_id                   =dfla.line_id
        AND DLA.INVENTORY_ITEM_ID         = ITEM.INVENTORY_ITEM_ID
        AND DLA.INVENTORY_ORGANIZATION_ID = ITEM.ORGANIZATION_ID
        AND DLA.INVENTORY_ITEM_ID         = gcp.INVENTORY_ITEM_ID(+)
        and trunc(dha.creation_date)      >=trunc(gcp.EFFECTIVE_START_DATE)
          -- AND ITEM.ITEM_NUMBER              ='FG100108-CRP0'
          -- and  DHA.ORDER_NUMBER='10122'
          -- and dfla.STATUS_CODE='CLOSED'
        group by
          DLA.INVENTORY_ITEM_ID
       
      ) ) 
	   ,CONSUMED_QTY_GENERIC_NP AS
  (
    select
      INVENTORY_ITEM_ID
      ,ORDERED_QTY CONSUMED_QUANTITY
    from
      (
        SELECT
          -- DHA.ORDER_NUMBER
          -- ITEM.ITEM_NUMBER
          DLA.INVENTORY_ITEM_ID
          -- ,0 REQUESTED_QUANTITY
          ,sum(DFLA.ORDERED_QTY)ORDERED_QTY
          -- ,dha.SOLD_TO_CUSTOMER_ID party_id
        FROM
          DOO_HEADERS_ALL DHA
          ,DOO_LINES_ALL DLA
          ,DOO_FULFILL_LINES_ALL dfla
          , EGP_SYSTEM_ITEMS_VL ITEM
          ,GENERIC_CUSTOMER gc
        WHERE
          1                               =1
        and dha.submitted_flag='Y'
        AND DHA.HEADER_ID                 =DLA.HEADER_ID
        and dla.line_id                   =dfla.line_id
        AND DLA.INVENTORY_ITEM_ID         = ITEM.INVENTORY_ITEM_ID
        AND DLA.INVENTORY_ORGANIZATION_ID = ITEM.ORGANIZATION_ID
        AND DLA.INVENTORY_ITEM_ID         = gc.INVENTORY_ITEM_ID(+)
        and trunc(dha.creation_date)      >=trunc(gc.EFFECTIVE_START_DATE)
          -- AND ITEM.ITEM_NUMBER              ='FG100108-CRP0'
          -- and  DHA.ORDER_NUMBER='10122'
          -- and dfla.STATUS_CODE='CLOSED'
        group by
          DLA.INVENTORY_ITEM_ID
      
      ) ) 
  ,MAIN AS
  (
    SELECT DISTINCT
      EP.TP_ITEM_NUMBER TP_NUMBER
    FROM
      egp_trading_partner_items EP
    WHERE
      (
        EP.TP_ITEM_NUMBER IN(:P_UPC)
      OR COALESCE (:P_UPC,NULL) IS NULL) )
Select
  PTD.Tp_number UPC_NUMBER
  ,MAIN.Tp_number MAIN_Tp_number
  ,PTD.item_number PROMO_ITEM
  ,PTD.party_name PROMO_PARTY_NAME
  ,PTD.Allocation_Quantity PROMO_ALLOCATED_QTY
  ,NVL(QTY.CONSUMED_QUANTITY,0)PROMO_CONSUMED_QUANTITY
  ,NVL(PTD.Allocation_Quantity,0)-NVL(QTY.CONSUMED_QUANTITY,0) PROMO_ITEM_QTY
  ,PTD.Promotional_Item PROMO_FLAG
  ,PTD.Rank_number PROMO_RANK
  ,PTD.row_Rank_number PROMO_ROW_RANK
  ,GCP.party_name PROMO_GENERIC_CUSTOMER
  ,GCP.Allocation_Quantity PROMO_GENERIC_CUSTOMER_ALLOCATED_QTY
  ,GCP.item_number PROMO_GENERIC_CUSTOMER_ITEM
  ,GCP.Promotional_Item PROMO_GENERIC_CUSTOMER_PROMO_FLAG
  ,GCP.Rank_number PROMO_GENERIC_CUSTOMER_RANK
  ,GCP.row_Rank_number PROMO_GENERIC_CUSTOMER_ROW_RANK
  ,NVL(GC_QTY.CONSUMED_QUANTITY,0)PROMO_GENERIC_CUSTOMER_CONSUMED_QUANTITY
  ,NVL(GCP.Allocation_Quantity,0)-NVL(GC_QTY.CONSUMED_QUANTITY,0) PROMO_GENERIC_CUSTOMER_ITEM_QTY
  ,GC.party_name GENERIC_CUSTOMER
  ,GC.item_number GENERIC_CUSTOMER_ITEM
  ,GC.Rank_number GENERIC_CUSTOMER_RANK
  ,GC.row_Rank_number GENERIC_CUSTOMER_ROW_RANK
  -- ,GC.Allocation_Quantity GENERIC_CUSTOMER_ALLOCATED_QTY
  -- ,NVL(GC_NP_QTY.CONSUMED_QUANTITY,0)GENERIC_CUSTOMER_CONSUMED_QUANTITY
  -- ,NVL(GC.Allocation_Quantity,0)-NVL(GC_NP_QTY.CONSUMED_QUANTITY,0) GENERIC_CUSTOMER_ITEM_QTY
  ,NP.item_number RANK_ITEM
  ,NP.party_name RANK_PARTY_NAME
  ,NP.Promotional_Item RANK_Promotional_Item
  ,NP.Rank_number RANK_Rank_number
  ,NP.row_Rank_number RANK_row_Rank_number
  -- ,NP.Allocation_Quantity NON_PROMO_ALLOCATED_QTY
  -- ,NVL(NP_QTY.CONSUMED_QUANTITY,0)NON_PROMO_CONSUMED_QUANTITY
  -- ,NVL(NP.Allocation_Quantity,0)-NVL(NP_QTY.CONSUMED_QUANTITY,0) NON_PROMO_ITEM_QTY
from
  MAIN
  ,PROMO_ITEM_DET PTD
  ,CONSUMED_QTY QTY
  ,CONSUMED_QTY_GENERIC GC_QTY
  ,GENERIC_CUSTOMER GC
  ,NON_PROMO NP
  ,GENERIC_CUSTOMER_PROMO GCP
  -- ,CONSUMED_QTY_NP NP_QTY
  -- ,CONSUMED_QTY_GENERIC_NP GC_NP_QTY
WHERE
  1                       =1
AND MAIN.Tp_number        =PTD.Tp_number(           +)
AND MAIN.Tp_number        =NP.Tp_number(            +)
AND MAIN.Tp_number        =GC.Tp_number(            +)
AND MAIN.Tp_number        =GCP.Tp_number(           +)
AND PTD.inventory_item_id =QTY.inventory_item_id(   +)
-- AND NP.inventory_item_id =NP_QTY.inventory_item_id(   +)
AND GCP.inventory_item_id =GC_QTY.inventory_item_id(+)
-- AND GC.inventory_item_id =GC_NP_QTY.inventory_item_id(+)
AND (
    PTD.Tp_number IS NOT NULL
  OR NP.Tp_number IS NOT NULL
  OR GC.Tp_number IS NOT NULL
  OR GCP.Tp_number IS NOT NULL)