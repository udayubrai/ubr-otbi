-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_V, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUSTOMER_PROFILES_F, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS, MSC_XREF_MAPPING, RA_TERMS, WSH_CARRIER_CONTACTS_V
-- PARAMS  : :ITEMNUMBER, :SALES_ORDER_LINE_NUMBER, :SCHEDULE_SHIP_DATE_FROM, :SCHEDULE_SHIP_DATE_TO, :SHIPMENTNAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 193@2024-10-21_154615 (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  unique dha.header_id     header_id
  , dha.order_number       order_number
  , dha.ORDER_TYPE_CODE    Order_TYPE_CODE
  , dha.CUSTOMER_PO_NUMBER CUSTOMER_PO_NUMBER
  , dha.Ordered_Date       ORDER_DATE
  , ESIV.item_number
  , ESIV.description
  , dla.ORDERED_UOM  UOM
  , dfla.ORDERED_QTY UNIT_SELLING_PRICE
  , (
    select
      name
    from ra_terms
    where term_id =
      (
        select
          max(STANDARD_TERMS)
        from hz_customer_profiles_f
        where cust_account_id in
          (
            select
              cust_account_id
            from hz_cust_accounts
            where account_number= hca_bill.account_number ) ) ) payment_term
  , hca_bill.account_number                                     Bill_account_num
  , TRIM(hp_bill.party_name)                                    bill_customer_name
  , TRIM(hl_bill.address1)                                      bill_address1
  , TRIM(hl_bill.address2)                                      bill_address2
  , TRIM(hl_bill.address3)                                      bill_address3
  , TRIM(hl_bill.address4)                                      bill_address4
  , TRIM(hl_bill.country)                                       bill_country
  , hcasa_bill.ORIG_SYSTEM_REFERENCE                            Bill_to_site_number
  ,
  --TRIM(hl_bill.city)                                                                                                bill_city,
  --TRIM(hl_bill.state)                                                                                              bill_state,
  nvl2(TRIM(hl_bill.city),concat(TRIM(hl_bill.city),', '),TRIM(hl_bill.city)) || nvl2(TRIM(hl_bill.state),TRIM(hl_bill.state) ||'. ' ||TRIM(hl_bill.postal_code),TRIM(hl_bill.state) ||TRIM(hl_bill.postal_code)) bill_city_state_zip
  ,
  --TRIM(hl_bill.postal_code)                                                                  bill_postal_code,
  hp_ship.party_id                   party_id
  , hp_ship.party_name               ship_customer_name
  , TRIM(hl_ship.address1)           ship_address1
  , TRIM(hl_ship.address2)           ship_address2
  , TRIM(hl_ship.address3)           ship_address3
  , TRIM(hl_ship.address4)           ship_address4
  , TRIM(hl_ship.country)            ship_country
  , hcasa_ship.ORIG_SYSTEM_REFERENCE Ship_to_site_number
  , dha.CHANGE_VERSION_NUMBER
  ,
  --TRIM(hl_ship.city)                                                                                              ship_city,
  --TRIM(hl_ship.state)                                                                                            ship_state,
  --TRIM(hl_ship.postal_code)                                                                ship_postal_code,
  nvl2(TRIM(hl_ship.city),concat(TRIM(hl_ship.city),', '),TRIM(hl_ship.city)) || nvl2(TRIM(hl_ship.state),TRIM(hl_ship.state) ||'. ' ||TRIM(hl_ship.postal_code),TRIM(hl_ship.state) ||TRIM(hl_ship.postal_code)) ship_city_state_zip
  , (
    select
      party_name
    from hz_relationships hr_contact_bill
      , hz_parties        hp_contact_bill
    where hr_contact_bill.relationship_id = dha.sold_to_party_contact_id
    AND hr_contact_bill.object_id(+)      = hp_contact_bill.party_id
    AND hr_contact_bill.relationship_code = 'CONTACT' ) Ship_contact
  , dha.PACKING_INSTRUCTIONS                            pack_header
  , dha.SHIPPING_INSTRUCTIONS                           ship_header
  , dfla.SHIPPING_INSTRUCTIONS
  , dfla.PACKING_INSTRUCTIONS
  , houft.Bu_name                                          BUSINESS_UNIT
  , dfla.SOURCE_LINE_NUMBER||'.'||dfla.FULFILL_LINE_NUMBER as FULFILL_LINE_NUMBER
  , (
    Select
      PartyPEO.party_name||' '||ModeOfTransportPEO.MEANING||' '|| ServiceLevelPEO.MEANING
    from msc_xref_mapping                                         mxm_LOS
      , msc_xref_mapping                                          mxm_MOT
      , RCS_LOOKUPS                                               ServiceLevelPEO
      , RCS_LOOKUPS                                               ModeOfTransportPEO
      , msc_xref_mapping                                          mxm_CAR
      , HZ_PARTIES                                                PartyPEO
    where (
        dfla.SHIP_CLASS_OF_SERVICE = mxm_LOS.target_value
        AND mxm_LOS.entity_name    = 'WSH_SERVICE_LEVELS')
    AND (
        dfla.SHIP_MODE_OF_TRANSPORT = mxm_MOT.target_value
        AND mxm_MOT.entity_name     = 'WSH_MODE_OF_TRANSPORT' )
    AND (
        ModeOfTransportPEO.LOOKUP_CODE     = MXM_MOT.SOURCE_VALUE
        AND ModeOfTransportPEO.LOOKUP_TYPE = 'WSH_MODE_OF_TRANSPORT' )
    AND (
        ServiceLevelPEO.LOOKUP_CODE     = MXM_LOS.SOURCE_VALUE
        AND ServiceLevelPEO.LOOKUP_TYPE = 'WSH_SERVICE_LEVELS' )
    AND (
        TO_CHAR(dfla.CARRIER_ID) = mxm_CAR.target_value
        AND mxm_CAR.entity_name  = 'CARRIERS' )
    AND PartyPEO.party_id = mxm_CAR.source_value ) As Carrier
  , (
    Select
      listagg(WCCV.EMAIL_ADDRESS,',')
    from msc_xref_mapping      mxm_LOS
      , msc_xref_mapping       mxm_MOT
      , RCS_LOOKUPS            ServiceLevelPEO
      , RCS_LOOKUPS            ModeOfTransportPEO
      , msc_xref_mapping       mxm_CAR
      , HZ_PARTIES             PartyPEO
      , WSH_CARRIER_CONTACTS_V WCCV
    where (
        dfla.SHIP_CLASS_OF_SERVICE = mxm_LOS.target_value
        AND mxm_LOS.entity_name    = 'WSH_SERVICE_LEVELS')
    AND (
        dfla.SHIP_MODE_OF_TRANSPORT = mxm_MOT.target_value
        AND mxm_MOT.entity_name     = 'WSH_MODE_OF_TRANSPORT' )
    AND (
        ModeOfTransportPEO.LOOKUP_CODE     = MXM_MOT.SOURCE_VALUE
        AND ModeOfTransportPEO.LOOKUP_TYPE = 'WSH_MODE_OF_TRANSPORT' )
    AND (
        ServiceLevelPEO.LOOKUP_CODE     = MXM_LOS.SOURCE_VALUE
        AND ServiceLevelPEO.LOOKUP_TYPE = 'WSH_SERVICE_LEVELS' )
    AND (
        TO_CHAR(dfla.CARRIER_ID) = mxm_CAR.target_value
        AND mxm_CAR.entity_name  = 'CARRIERS' )
    AND PartyPEO.party_id = mxm_CAR.source_value
    AND PartyPEO.party_id =WCCV.CARRIER_ID ) As Carrier_Email_Address
  , dfla.SCHEDULE_SHIP_DATE
FROM doo_headers_all         dha
  , doo_lines_all            dla
  , doo_fulfill_lines_all    dfla
  , hz_parties               hp_bill
  , hz_cust_accounts         hca_bill
  , hz_cust_acct_sites_all   hcasa_bill
  , hz_locations             hl_bill
  , hz_party_sites           hps_bill
  , doo_order_addresses      doa_bill
  , doo_order_addresses      doa_ship
  , hz_parties               hp_ship
  , hz_cust_accounts         hca_ship
  , hz_cust_acct_sites_all   hcasa_ship
  , hz_locations             hl_ship
  , hz_party_sites           hps_ship
  , egp_system_items_v       esiv
  , fun_all_business_units_v houft
WHERE dha.status_code                 <> 'DOO_REFERENCE'
AND dha.ORG_ID                        = houft.BU_ID
AND hca_bill.party_id (+)             = hp_bill.party_id
AND hps_bill.party_id                 = hp_bill.party_id
AND hl_bill.location_id (+)           = hps_bill.location_id
AND hcasa_bill.party_site_id          = hps_bill.party_site_id
AND dha.header_id                     = doa_bill.header_id
AND doa_bill.party_id                 = hp_bill.party_id
AND doa_bill.CUST_ACCT_ID             = hca_bill.cust_account_id -- added siva on 03/26/19
AND doa_bill.address_use_type         = 'BILL_TO'
AND dha.header_id                     = doa_ship.header_id
AND hca_ship.party_id (+)             = hp_ship.party_id
AND hps_ship.party_id                 = hp_ship.party_id
AND hl_ship.location_id (+)           = hps_ship.location_id
AND hcasa_ship.party_site_id          = hps_ship.party_site_id
AND dha.header_id                     = doa_ship.header_id
AND doa_ship.party_id                 = hp_ship.party_id
and doa_ship.PARTY_SITE_ID            = hps_ship.party_site_id
AND doa_ship.address_use_type         = 'SHIP_TO'
AND hps_bill.identifying_address_flag = 'Y'
and dha.header_id                     =dla.header_id
and dla.line_id                       =dfla.line_id
AND dla.INVENTORY_ITEM_ID             = ESIV.INVENTORY_ITEM_ID
AND dla.INVENTORY_ORGANIZATION_ID     = ESIV.ORGANIZATION_ID
  -- AND dha.order_number='93'
AND (
    dha.order_number IN (:ShipmentName)
    OR Coalesce(:ShipmentName, NULL) IS NULL )
AND (
    ESIV.item_number IN (:ItemNumber)
    OR Coalesce(:ItemNumber, NULL) IS NULL )
AND (
    dfla.FULFILL_LINE_NUMBER IN (:sales_order_line_number)
    OR 'All'                 IN (:sales_order_line_number || 'All'))
AND (
    trunc(dfla.SCHEDULE_SHIP_DATE) between nvl(:schedule_ship_date_from,trunc(dfla.SCHEDULE_SHIP_DATE)) and nvl(:schedule_ship_date_to,trunc(dfla.SCHEDULE_SHIP_DATE)))
order by dha.order_number
  ,FULFILL_LINE_NUMBER