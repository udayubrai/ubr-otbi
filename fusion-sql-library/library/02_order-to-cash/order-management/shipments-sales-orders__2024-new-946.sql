-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGP_SYSTEM_ITEMS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, WSH_CARRIERS_V, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 946.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SHIP_TO AS
     (
     SELECT hzp.party_id
           , hpsu.party_site_use_id
           , hzp.party_name          as party_name
           , hca.account_number  as ship_acct_num
           , hps.party_site_name
           , hps.party_site_number as ship_site_num
           , hcsu.location         as ship_site_loc
           , hps.party_site_id
           , a_ship_loc.address1
           , a_ship_loc.address2
           , a_ship_loc.postal_code
           , a_ship_loc.country
           , a_ship_loc.county
                                 ,a_ship_loc.location_id
                                                                                                                   ,hcsu.site_use_code
      FROM
             hz_parties             hzp
           , hz_party_sites         hps
           , hz_party_site_uses     hpsu
           , hz_cust_accounts       hca
           , hz_cust_acct_sites_all hcas
           , hz_cust_site_uses_all  hcsu
           , hz_locations           a_ship_loc
      WHERE  1=1
             AND HZP.PARTY_TYPE             = 'ORGANIZATION'
             AND hzp.party_id           = hps.party_id
             AND hzp.party_id           = hca.party_id
             AND hcas.party_site_id     = hps.party_site_id
             AND hcas.cust_account_id   = hca.cust_account_id
             AND hcas.cust_acct_site_id = hcsu.cust_acct_site_id
             AND hps.party_site_id      = hpsu.party_site_id
             AND hpsu.site_use_type     = hcsu.site_use_code
             AND a_ship_loc.location_id = hps.location_id
                and    hcsu.site_use_code ='SHIP_TO'                         
     )
Select  
del.delivery_name
       , del.delivery_type
       , deldet.sales_order_number
       , deldet.sales_order_line_number
       , deldet.cust_po_number
       , deldet.sales_order_shipment_number
       , deldet.source_shipment_number
       , deldet.service_level
       , deldet.DATE_SCHEDULED
       , deldet.DATE_REQUESTED
       , deldet.shipped_quantity
       , deldet.subinventory
       , itm.item_number
       , itm.description
       , itm.PRIMARY_UOM_CODE  UOM
                  ,ship_to.address1
     , ship_to.address2
     , ship_to.postal_code
     , ship_to.country
     , ship_to.county
     , ship_to.site_use_code
FROM  
         wsh_new_deliveries       del
       , wsh_delivery_assignments DelAssgn
       , wsh_delivery_details     DelDet
       , wsh_carriers_v           wc
       , egp_system_items         itm
       , SHIP_TO
      -- , hz_cust_site_uses_all    hcsu_ship
       -- , hz_cust_acct_sites_all   hcas_ship
       -- , hz_cust_site_uses_all    hcsu_bill
       -- , hz_cust_acct_sites_all   hcas_bill
       -- , hr_locations             hl
       -- , fnd_territories_tl       terr_from
       -- , hz_locations             hl_bill
                  -- , fnd_territories_tl       terr_billto
       -- , hz_locations             hl_ship
       -- , hr_locations             ship_from_loc

                  -- , INV_LOT_NUMBERS ilt
WHERE
         1                                   =1
AND deldet.sales_order_number  ='11036'
                              -- AND ilt.LOT_NUMBER    = DelDet.LOT_NUMBER
         AND DelAssgn.DELIVERY_ID            = Del.DELIVERY_ID(+)
         AND DelDet.delivery_detail_id       = delassgn.delivery_detail_id
         AND wc.carrier_id(+)                = del.carrier_id
         AND itm.inventory_item_id           = DelDet.Inventory_item_id
         AND DelDet.organization_id          = itm.organization_id
                             AND DelDet.ship_to_location_id                                        = SHIP_TO.location_id
         -- AND deldet.ship_to_party_id         = SHIP_TO.party_id
         -- AND SHIP_TO.party_site_id   = deldet.ship_to_party_site_id
                              AND SHIP_TO.location_id(+) = deldet.ship_to_location_id
