-- ============================================================
-- REPORT  : Items (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_TRADING_PARTNER_ITEMS, FND_LOOKUP_VALUES_VL, FND_SETID_SETS_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 118@2024-10-01_095302 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH CUSTOMER_DET AS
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
                                order by eb.PREFERENCE_NUMBER,ep.TP_ITEM_NUMBER
                                  ,EB.START_DATE_ACTIVE
                              )
          row_Rank_number
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
          , egp_system_items_b er
          , egp_trading_partner_items ep
          , CUSTOMER_DET hp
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
          and ep.TP_ITEM_NUMBER='1150904902'
        -- AND (
            -- (
              -- ep.TP_ITEM_NUMBER) IN (:P_UPC)
          -- OR COALESCE (:P_UPC,NULL) IS NULL )
        -- AND eb.START_DATE_ACTIVE <= SYSDATE
        -- AND eb.END_DATE_ACTIVE IS NULL
        -- and eb.ATTRIBUTE1='Yes'
        -- AND er.inventory_item_id=100000013152820