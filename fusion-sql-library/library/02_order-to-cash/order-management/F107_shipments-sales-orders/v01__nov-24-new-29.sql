-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_VL, EGP_TRADING_PARTNER_ITEMS, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, PER_PERSON_NAMES_F, PER_USERS, WSH_CARRIERS_V, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :SHIPMENTNAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 29.sql (last saved 2025-07-28)
-- FAMILY  : F107 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with BILL_TO AS
     (
            SELECT distinct
                   hcas.cust_account_id
                 , hcsu.site_use_id
                 , hzp.party_name        AS party_name
                 , hca.account_number    AS account_number
                 , hcsu.location         AS bill_site_loc
                 , hps.PARTY_SITE_NUMBER AS bill_to_site_num
                 , a_bill_loc.address1   AS ADDRESS1
                 , a_bill_loc.address2   AS ADDRESS2
                 , a_bill_loc.CITY
                 , a_bill_loc.postal_code AS POSTAL_CODE
                 , a_bill_loc.country     AS bill_to_country
                 , a_bill_loc.county      AS bill_to_county
                 , hcas.PARTY_SITE_ID
                 , a_bill_loc.location_id Bill_to_Location
            FROM
                   hz_cust_site_uses_all  hcsu
                 , hz_cust_acct_sites_all hcas
                 , hz_cust_accounts       hca
                 , hz_parties             hzp
                 , hz_party_sites         hps
                 , hz_locations           a_bill_loc
            WHERE
                   1                          = 1
                   AND hcas.cust_acct_site_id = hcsu.cust_acct_site_id
                   AND hcas.cust_account_id   = hca.cust_account_id
                   AND hzp.party_id           = hca.party_id
                   AND hzp.party_id           = hps.party_id
                   AND hcas.party_site_id     = hps.party_site_id
                   AND a_bill_loc.location_id = hps.location_id
                   AND hcsu.site_use_code     ='BILL_TO'
                   AND hcsu.STATUS            ='A'
     )
   , SHIP_TO AS
		( select *from
		 (SELECT
                   hzp.party_id
				 ,ROW_NUMBER() over (partition by hpsu.PARTY_SITE_ID  order by  hzp.party_id) as myaccount
                 , hpsu.party_site_use_id
                 , hzp.party_name     as ship_to_party_name
                 , hca.account_number as ship_acct_num
                 , hps.party_site_name
                 , hps.party_site_number as ship_site_num
                 , hcsu.location         as ship_site_loc
                 , hps.party_site_id
                 , a_ship_loc.ADDRESS1
                 , a_ship_loc.address2
                 , a_ship_loc.CITY
                 , a_ship_loc.postal_code
                 , a_ship_loc.country
                 , a_ship_loc.county
                 , hcas.cust_acct_site_id
                 , hcas.cust_account_id
                 , hcas.orig_system_reference
                 , hca.account_name
                 , a_ship_loc.location_id SHip_to_Location
            FROM
                   hz_parties             hzp
                 , hz_party_sites         hps
                 , hz_party_site_uses     hpsu
                 , hz_cust_accounts       hca
                 , hz_cust_acct_sites_all hcas
                 , hz_cust_site_uses_all  hcsu
                 , hz_locations           a_ship_loc
            WHERE
                   1                          =1
                   AND hzp.party_id           = hps.party_id
                   AND hzp.party_id           = hca.party_id
                   AND hcas.party_site_id     = hps.party_site_id
                   AND hcas.cust_account_id   = hca.cust_account_id
                   AND hcas.cust_acct_site_id = hcsu.cust_acct_site_id
                   AND hps.party_site_id      = hpsu.party_site_id
                   AND hpsu.site_use_type     = hcsu.site_use_code
				   AND hcsu.STATUS='A'
                   AND a_ship_loc.location_id = hps.location_id)
				where 1=1
				and myaccount=1
   /*  (
            SELECT
                   hzp.party_id
                 , hpsu.party_site_use_id
                 , hzp.party_name     as ship_to_party_name
                 , hca.account_number as ship_acct_num
                 , hps.party_site_name
                 , hps.party_site_number as ship_site_num
                 , hcsu.location         as ship_site_loc
                 , hps.party_site_id
                 , a_ship_loc.ADDRESS1
                 , a_ship_loc.address2
                 , a_ship_loc.CITY
                 , a_ship_loc.postal_code
                 , a_ship_loc.country
                 , a_ship_loc.county
                 , hcas.cust_acct_site_id
                 , hcas.cust_account_id
                 , hcas.orig_system_reference
                 , hca.ACCOUNT_NAME
                 , a_ship_loc.location_id SHip_to_Location
            FROM
                   hz_parties             hzp
                 , hz_party_sites         hps
                 , hz_party_site_uses     hpsu
                 , hz_cust_accounts       hca
                 , hz_cust_acct_sites_all hcas
                 , hz_cust_site_uses_all  hcsu
                 , hz_locations           a_ship_loc
            WHERE
                   1                          =1
                   AND hzp.party_id           = hps.party_id
                   AND hzp.party_id           = hca.party_id
                   AND hcas.party_site_id     = hps.party_site_id
                   AND hcas.cust_account_id   = hca.cust_account_id
                   AND hcas.cust_acct_site_id = hcsu.cust_acct_site_id
                   AND hps.party_site_id      = hpsu.party_site_id
                   AND hpsu.site_use_type     = hcsu.site_use_code
                   AND a_ship_loc.location_id = hps.location_id
                   -- AND hcsu.site_use_code     ='SHIP_TO'
                   AND hcsu.STATUS='A'*/
     )
   , Person_Name AS
     (
            SELECT distinct
                   ppn.full_name
                 , wnd.DELIVERY_NAME
            from
                   wsh_new_deliveries wnd
                 , per_users          pu
                 , PER_PERSON_NAMES_F ppn
            where
                   1                    =1
                   AND wnd.CONFIRMED_BY = pu.USERNAME
                   and pu.person_id     = ppn.person_id
                   AND name_type        = 'GLOBAL'
     )
   , Trading_partner as
     (
            SELECT
                   eb.inventory_item_id
                 , ep.TP_ITEM_NUMBER Tp_number
                 , ep.TP_ITEM_DESC
                 , ep.tp_type
                 , hp.party_name
                 , ep.part_status_code part_status_code
                 , eb.Status_code      Status_code
                 , eb.PREFERENCE_NUMBER
                 , hp.PARTY_NUMBER
                 , hp.party_id
            FROM
                   EGP_ITEM_RELATIONSHIPS_B  eb
                 , egp_system_items_vl       er
                 , egp_trading_partner_items ep
                 , hz_parties                hp
                 , fnd_lookup_values_vl      flv
            WHERE
                   1                        = 1
                   AND er.inventory_item_id = eb.inventory_item_id
                   AND er.organization_id   = er.master_org_id
                   AND ep.TP_ITEM_ID        = eb.TP_ITEM_ID
                   and hp.party_id          =ep.TRADING_PARTNER_ID
                   and flv.LOOKUP_CODE      =ep.tp_type
                   and flv.lookup_type      ='EGP_TP_TYPES'
     )
SELECT
             dha.CUSTOMER_PO_NUMBER AS cust_po_number
           , ship_to.ship_to_party_name
           , ship_to.ACCOUNT_NAME
           , ship_to.ADDRESS1
           , ship_to.ADDRESS2
           , ship_to.CITY
           , ship_to.POSTAL_CODE
           , ship_to.COUNTRY
           , del.delivery_name
           , NVL2(dheb.ATTRIBUTE_CHAR7,dheb.ATTRIBUTE_CHAR7,deldet.sales_order_number)sales_order_number
           ,(NVL2(dheb.ATTRIBUTE_CHAR7,dheb.ATTRIBUTE_CHAR7,deldet.sales_order_number))
                          ||'-'
                          ||LISTAGG(deldet.source_shipment_number,' , ') within group (order by deldet.source_shipment_number) over ( PARTITION BY deldet.sales_order_number ) Delivery_Note
           , to_Char(del.ACTUAL_SHIP_DATE,'DD-MM-YYYY')                                                                                                                        scheduled_date
           , NVL2(del.ATTRIBUTE4,del.ATTRIBUTE4,car.carrier_name)                                                                                                              Shipping_Method
           , Case when dla.ORDERED_UOM IN ('CR','CTN')                       -----Added on 3SEP24
		          Then ROUND(sum(DelDet.CONVERTED_QUANTITY))
                  Else sum(DelDet.CONVERTED_QUANTITY)
             End  ORDERED_QTY
             -- , sum(DelDet.SHIPPED_QUANTITY) ORDERED_QTY
             -- ,  CONVERTED_QUANTITY
           , del.ATTRIBUTE2
           , msik.item_number
           , msik.description
           , dla.ORDERED_UOM
           , pn.full_name
           , deldet.sales_order_line_number
           , del.ATTRIBUTE1
           , msik.LONG_DESCRIPTION
           , del.ATTRIBUTE3
           , del.ATTRIBUTE5
           , DelDet.delivery_detail_id
           , TP.Tp_number
		   , houft.bu_name as BUSINESS_UNIT
             -- , DFla.SHIP_TO_PARTY_SITE_ID DFla_SHIP_TO_PARTY_SITE_ID
             -- , DelDet.SHIP_TO_PARTY_SITE_ID DelDet_SHIP_TO_PARTY_SITE_ID
from
             doo_headers_all          dha
           , doo_lines_all            dla
           , wsh_delivery_details     DelDet
           , doo_fulfill_lines_all    dfla
           , wsh_delivery_assignments DelAssgn
           , wsh_new_deliveries       del
           , wsh_carriers_v           car
           , hz_parties               sold_party
           , egp_system_items_vl      msik
           , doo_headers_eff_b        dheb
           , ship_to
             -- , bill_to
           , Person_Name     PN
           , Trading_partner TP
		   ,fun_all_business_units_v houft
where
             1                                 =1
			   AND DelDet.ORG_ID = houft.BU_ID
             and dha.header_id                 =dla.header_id
             and dha.submitted_flag            = 'Y'
             and dla.header_id                 = dfla.header_id
             and dla.line_id                   = dfla.line_id
             AND dla.INVENTORY_ITEM_ID         = msik.INVENTORY_ITEM_ID(+)
             AND dla.INVENTORY_ORGANIZATION_ID = msik.ORGANIZATION_ID( +)
             AND DelDet.source_shipment_id     = Dfla.fulfill_line_id
             and DelDet.source_header_number   = dha.order_number
             AND DelDet.delivery_detail_id     = delassgn.delivery_detail_id
             AND DelAssgn.delivery_id          = Del.delivery_id
             AND  del.carrier_id = car.carrier_id(+)               
             AND deldet.sold_to_party_id       = sold_party.party_id
             -- AND DelDet.requested_quantity_uom2 = iuom2.uom_code (+)
             AND DelDet.ship_to_location_id = ship_to.SHip_to_Location -- corrected with location ID
             -- AND DelDet.bill_to_party_site_id   = bill_to.PARTY_SITE_ID-- Removed as it is not in use
			 -- AND DelDet.ship_to_location_id   = NVL(ship_to.SHip_to_Location,hz.location_id)  -- corrected with location ID 
             -- AND DelDet.inv_interfaced_flag ='Y'
             -- and DelDet.SPLIT_FROM_DELIVERY_DETAIL_ID is null
             AND del.DELIVERY_NAME          = pn.DELIVERY_NAME(+)
             AND dheb.header_id(+)          = dha.header_id
             AND msik.INVENTORY_ITEM_ID     = TP.inventory_item_id(+)
             AND ship_to.ship_to_party_name = TP.party_name(+)
             -- AND del.DELIVERY_NAME='67003'
			 -- and houft.bu_name = 'USCA'
             AND
             (
                          del.DELIVERY_NAME IN (:ShipmentName)
                          OR Coalesce(:ShipmentName, NULL) IS NULL
             )
group by
             dha.CUSTOMER_PO_NUMBER
           , ship_to.ship_to_party_name
           , ship_to.ACCOUNT_NAME
           , ship_to.ADDRESS1
           , ship_to.ADDRESS2
           , ship_to.CITY
           , ship_to.POSTAL_CODE
           , ship_to.COUNTRY
           , del.delivery_name
           , dheb.ATTRIBUTE_CHAR7
           , NVL2(dheb.ATTRIBUTE_CHAR7,dheb.ATTRIBUTE_CHAR7,deldet.sales_order_number)
           , deldet.sales_order_number
           , deldet.source_shipment_number
           , to_Char(del.ACTUAL_SHIP_DATE,'DD-MM-YYYY')
           , NVL2(del.ATTRIBUTE4,del.ATTRIBUTE4,car.carrier_name)
           , del.ATTRIBUTE2
           , msik.item_number
           , msik.description
           , dla.ORDERED_UOM
           , pn.full_name
           , deldet.sales_order_line_number
           , del.ATTRIBUTE1
           , msik.LONG_DESCRIPTION
           , del.ATTRIBUTE3
           , del.ATTRIBUTE5
           , DelDet.delivery_detail_id
           , TP.Tp_number
		   ,houft.bu_name
             -- , DFla.SHIP_TO_PARTY_SITE_ID
             -- , DelDet.SHIP_TO_PARTY_SITE_ID