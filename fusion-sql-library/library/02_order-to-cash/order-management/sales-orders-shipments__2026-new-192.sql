-- ============================================================
-- REPORT  : Sales Orders Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_ORDER_TOTALS, EGP_SYSTEM_ITEMS_V, FND_TERRITORIES_VL, FND_UNITS_OF_MEASURE_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS, MSC_XREF_MAPPING, RA_TERMS, XLE_ENTITY_PROFILES, XLE_JURISDICTIONS_VL, XLE_REGISTRATIONS
-- PARAMS  : :P_BUSINESS_UNIT, :P_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 192.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
REPORTNAME/DATAMODELNAME: SO Acknowledgement REPORT
DATASETNAME: Main
PURPOSE: SO Acknowledgement REPORT
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR              DESCRIPTION
** --   --------        ------------       -------------------------------
** 1    14/10/2024      Uday           INITIAL VERSION
**************************************************************************
*/
WITH TOTAL_DISCOUNT AS
     (
       SELECT
         DOT.HEADER_ID
         , DOT.TOTAL_AMOUNT
       FROM DOO_ORDER_TOTALS DOT
       WHERE UPPER(DOT.TOTAL_CODE)='QP_TOTAL_DISCOUNT'
       -- AND DOT.HEADER_ID =300000004437647
     )
     , TOTAL_LIST_PRICE AS
     (
       SELECT
         DOT.HEADER_ID
         , DOT.TOTAL_AMOUNT
       FROM DOO_ORDER_TOTALS DOT
       WHERE UPPER(DOT.TOTAL_CODE)='QP_TOTAL_LIST_PRICE'
       -- AND DOT.HEADER_ID =300000004437647
     )
     , TOTAL_NET_PRICE AS
     (
       SELECT
         DOT.HEADER_ID
         , DOT.TOTAL_AMOUNT
       FROM DOO_ORDER_TOTALS DOT
       WHERE UPPER(DOT.TOTAL_CODE)='QP_TOTAL_NET_PRICE'
       -- AND DOT.HEADER_ID =300000004437647
     )
     , TOTAL_TAX AS
     (
       SELECT
         DOT.HEADER_ID
         , DOT.TOTAL_AMOUNT
       FROM DOO_ORDER_TOTALS DOT
       WHERE UPPER(DOT.TOTAL_CODE)='QP_TOTAL_TAX'
       -- AND DOT.HEADER_ID =300000004437647
     )
     , TOTAL_SHIP_CHARGE AS
     (
       SELECT
         DOT.HEADER_ID
         , DOT.TOTAL_AMOUNT
       FROM DOO_ORDER_TOTALS DOT
       WHERE UPPER(DOT.TOTAL_CODE)='QP_TOTAL_SHIP_CHARGE'
       -- AND DOT.HEADER_ID =300000004437647
     )
     , TOTAL_PAY_NOW AS
     (
       SELECT
         DOT.HEADER_ID
         , DOT.TOTAL_AMOUNT
       FROM DOO_ORDER_TOTALS DOT
       WHERE UPPER(DOT.TOTAL_CODE)='QP_TOTAL_PAY_NOW'
       -- AND DOT.HEADER_ID =300000004437647
     )
     , LEGAL_ENTITY AS
     (
       SELECT
         xep.NAME
         , xjv.registration_code_le registration_code
         , xr.registration_number
         , hl.address1
         , hl.address2
         , hl.address3
         , hl.address4
         , hl.city
         , hl.postal_code
         , hl.state
         , hl.province
         , hl.country
         , hl.county
         , ftv.territory_short_name
         , ftv.description
         , xep.legal_entity_id
       FROM xle_registrations xr
         , xle_jurisdictions_vl xjv
         , hz_locations hl
         , fnd_territories_vl ftv
         , xle_entity_profiles xep
       WHERE 1 = 1
         -- AND xep.legal_entity_id = :legal_entity_id
       AND xr.source_table = 'XLE_ENTITY_PROFILES'
       AND xr.source_id = xep.legal_entity_id
       AND xjv.jurisdiction_id = xr.jurisdiction_id
       AND hl.location_id = xr.location_id
       AND ftv.territory_code = hl.country
       AND SYSDATE BETWEEN NVL (xr.effective_from, SYSDATE - 1) AND NVL (xr.effective_to, SYSDATE + 1)
       ORDER BY xep.NAME)
     , CONTACT AS
     (
       select
         party_name
         , hr_contact_bill.relationship_id
       from hz_relationships hr_contact_bill
         , hz_parties hp_contact_bill
       where 1=1
         -- hr_contact_bill.relationship_id     = 300000002613830
       AND hr_contact_bill.object_id(+) = hp_contact_bill.party_id
       AND hr_contact_bill.relationship_code = 'CONTACT' )
     , BILL_TO_CONTACT AS
     (
       SELECT
         -- OrderAddressBillTo.ADDRESS_ID
         OrderAddressBillTo.HEADER_ID
         -- , CustomerAccountContact.RELATIONSHIP_ID
         , hp_contact_bill.party_name
       FROM DOO_ORDER_ADDRESSES OrderAddressBillTo
         , HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
         , hz_relationships hr_contact_bill
         , hz_parties hp_contact_bill
       WHERE OrderAddressBillTo.CUST_ACCOUNT_CONTACT_ID = CustomerAccountContact.CUST_ACCOUNT_ROLE_ID(+)
       AND OrderAddressBillTo.ADDRESS_USE_TYPE = 'BILL_TO'
       AND hr_contact_bill.object_id(+) = hp_contact_bill.party_id
       AND hr_contact_bill.relationship_code = 'CONTACT'
       AND CustomerAccountContact.RELATIONSHIP_ID = hr_contact_bill.RELATIONSHIP_ID(+)
       -- AND OrderAddressBillTo.HEADER_ID=300000003151030
     )
     , SHIP_TO_CONTACT AS
     (
       SELECT
         OrderAddressShipTo.HEADER_ID
         , hp_contact_bill.party_name
       FROM DOO_ORDER_ADDRESSES OrderAddressShipTo
         , hz_relationships hr_contact_bill
         , hz_parties hp_contact_bill
       WHERE 1 =1
       AND OrderAddressShipTo.ADDRESS_USE_TYPE = 'SHIP_TO'
       AND hr_contact_bill.object_id(+) = hp_contact_bill.party_id
       AND hr_contact_bill.relationship_code = 'CONTACT'
       AND OrderAddressShipTo.CONTACT_ID = hr_contact_bill.RELATIONSHIP_ID(+)
       -- AND OrderAddressShipTo.HEADER_ID=300000003151030
     )
SELECT
  DHA.ORDER_NUMBER AS ORDER_NUMBER
  , DFLA.SOURCE_ORDER_NUMBER AS SOURCE_ORDER_NUMBER
  , TO_CHAR(DHA.ORDERED_DATE, 'MM-DD-YYYY', 'NLS_DATE_LANGUAGE =ENGLISH') AS ORDER_DATE
  , DHA.CUSTOMER_PO_NUMBER AS CUSTOMER_PO_NUMBER
  , HCA_BILL.ACCOUNT_NUMBER AS BILL_ACCOUNT_NUM
  , HP_BILL.PARTY_NAME AS BILL_CUSTOMER_NAME
  , HL_BILL.ADDRESS1 AS BILL_ADDRESS1
  , HL_BILL.ADDRESS2 AS BILL_ADDRESS2
  , HL_BILL.ADDRESS3 AS BILL_ADDRESS3
  , HL_BILL.ADDRESS4 AS BILL_ADDRESS4
  , HL_BILL.COUNTRY AS BILL_COUNTRY
  , HCASA_BILL.ORIG_SYSTEM_REFERENCE AS BILL_TO_SITE_NUMBER
  , NVL2(TRIM(HL_BILL.CITY),CONCAT(TRIM(HL_BILL.CITY),', '),TRIM(HL_BILL.CITY)) || NVL2(TRIM(HL_BILL.STATE),TRIM(HL_BILL.STATE) || '. ' || TRIM(HL_BILL.POSTAL_CODE),TRIM(HL_BILL.STATE) || TRIM(HL_BILL.POSTAL_CODE)) BILL_CITY_STATE_ZIP
  , HP_SHIP.PARTY_NAME AS SHIP_CUSTOMER_NAME
  , HL_SHIP.ADDRESS1 AS SHIP_ADDRESS1
  , HL_SHIP.ADDRESS2 AS SHIP_ADDRESS2
  , HL_SHIP.ADDRESS3 AS SHIP_ADDRESS3
  , HL_SHIP.ADDRESS4 AS SHIP_ADDRESS4
  , HL_SHIP.COUNTRY AS SHIP_COUNTRY
  -- , HCASA_SHIP.ORIG_SYSTEM_REFERENCE AS SHIP_TO_SITE_NUMBER
  , nvl2(TRIM(hl_ship.city),concat(TRIM(hl_ship.city),', '),TRIM(hl_ship.city)) || nvl2(TRIM(hl_ship.state),TRIM(hl_ship.state) || '. ' || TRIM(hl_ship.postal_code),TRIM(hl_ship.state) || TRIM(hl_ship.postal_code)) ship_city_state_zip
  , DLA.DISPLAY_LINE_NUMBER AS LINE_NUMBER
  , DFLA.ORDERED_QTY AS ORDERED_QTY
  , ESIV.ITEM_NUMBER AS ITEM_NUMBER
  , ESIV.DESCRIPTION AS ITEM_DESCRIPTION
  , DFLA.SCHEDULE_SHIP_DATE AS SCHEDULE_SHIP_DATE
  , UOM.UNIT_OF_MEASURE AS UNIT_OF_MEASURE
  , DfLA.UNIT_SELLING_PRICE AS UNIT_SELLING_PRICE
  , (DFLA.UNIT_SELLING_PRICE *DFLA.ORDERED_QTY) AS AMOUNT
  , TD.TOTAL_AMOUNT AS DISCOUNT_AMOUNT
  , LISTAGG(DISTINCT RT.NAME,',')OVER
                                      (
                                        PARTITION BY DHA.ORDER_NUMBER
                                      )
  AS LINE_PAYMENT_TERMS
  , (
    Select
      PartyPEO.party_name||' '||ModeOfTransportPEO.MEANING||' '|| ServiceLevelPEO.MEANING
    from msc_xref_mapping mxm_LOS
      , msc_xref_mapping mxm_MOT
      , RCS_LOOKUPS ServiceLevelPEO
      , RCS_LOOKUPS ModeOfTransportPEO
      , msc_xref_mapping mxm_CAR
      , HZ_PARTIES PartyPEO
    where (
        dfla.SHIP_CLASS_OF_SERVICE = mxm_LOS.target_value
        AND mxm_LOS.entity_name = 'WSH_SERVICE_LEVELS')
    AND (
        dfla.SHIP_MODE_OF_TRANSPORT = mxm_MOT.target_value
        AND mxm_MOT.entity_name = 'WSH_MODE_OF_TRANSPORT' )
    AND (
        ModeOfTransportPEO.LOOKUP_CODE = MXM_MOT.SOURCE_VALUE
        AND ModeOfTransportPEO.LOOKUP_TYPE = 'WSH_MODE_OF_TRANSPORT' )
    AND (
        ServiceLevelPEO.LOOKUP_CODE = MXM_LOS.SOURCE_VALUE
        AND ServiceLevelPEO.LOOKUP_TYPE = 'WSH_SERVICE_LEVELS' )
    AND (
        TO_CHAR(dfla.CARRIER_ID) = mxm_CAR.target_value
        AND mxm_CAR.entity_name = 'CARRIERS' )
    AND PartyPEO.party_id = mxm_CAR.source_value ) AS SHIPPING_METHOD
  , TLP.TOTAL_AMOUNT AS TOTAL_LIST_PRICE
  , TNP.TOTAL_AMOUNT AS TOTAL_NET_PRICE
  , TSC.TOTAL_AMOUNT AS SHIPPING_CHARGE
  , CON.party_name AS SOLD_TO_CONTACT
  , FABV.BU_NAME
  , TT.TOTAL_AMOUNT AS TOTAL_TAX
  , DHA.TRANSACTIONAL_CURRENCY_CODE
  , TPN.TOTAL_AMOUNT AS PAY_NOW
  , REPLACE(LE.address1,CHR(10),' ')||' | '||LE.city||' | '||LE.state||' | '||LE.POSTAL_CODE as LE_ADDRESS
  , BTC.party_name AS BILL_TO_CONTACT
  , STC.party_name AS SHIP_TO_CONTACT
FROM DOO_HEADERS_ALL DHA
  , DOO_LINES_ALL DLA
  , DOO_FULFILL_LINES_ALL DFLA
  , HZ_PARTIES HP_BILL
  , HZ_CUST_ACCOUNTS HCA_BILL
  , HZ_CUST_ACCT_SITES_ALL HCASA_BILL
  , HZ_CUST_SITE_USES_ALL BLCSUA
  , HZ_LOCATIONS HL_BILL
  , HZ_PARTY_SITES HPS_BILL
  , DOO_ORDER_ADDRESSES DOA_BILL
  , doo_order_addresses doa_ship
  , hz_parties hp_ship
  /*      -- , hz_cust_accounts       hca_ship
  -- , hz_cust_acct_sites_all hcasa_ship */
  , HZ_LOCATIONS HL_SHIP
  , HZ_PARTY_SITES HPS_SHIP
  , EGP_SYSTEM_ITEMS_V ESIV
  , FND_UNITS_OF_MEASURE_VL UOM
  , RA_TERMS RT
  , TOTAL_DISCOUNT TD
  , TOTAL_LIST_PRICE TLP
  , TOTAL_NET_PRICE TNP
  , TOTAL_TAX TT
  , TOTAL_SHIP_CHARGE TSC
  , TOTAL_PAY_NOW TPN
  , FUN_ALL_BUSINESS_UNITS_V FABV
  , LEGAL_ENTITY LE
  , CONTACT CON
  , BILL_TO_CONTACT BTC
  , SHIP_TO_CONTACT STC
WHERE 1 =1
AND DHA.submitted_Flag = 'Y'
AND DHA.HEADER_ID =DLA.HEADER_ID
AND DLA.LINE_ID =DFLA.LINE_ID
  -------------------------------BILL TO-------------------------------------
AND DHA.HEADER_ID = DOA_BILL.HEADER_ID(+)
AND DOA_BILL.ADDRESS_USE_TYPE (+) = 'BILL_TO'
AND DOA_BILL.CUST_ACCT_SITE_USE_ID = BLCSUA.SITE_USE_ID (+)
AND BLCSUA.CUST_ACCT_SITE_ID = HCASA_BILL.CUST_ACCT_SITE_ID (+)
AND HCASA_BILL.PARTY_SITE_ID = HPS_BILL.PARTY_SITE_ID (+)
AND HPS_BILL.LOCATION_ID = HL_BILL.LOCATION_ID (+)
AND DOA_BILL.CUST_ACCT_ID = HCA_BILL.CUST_ACCOUNT_ID
AND HCA_BILL.PARTY_ID = HP_BILL.PARTY_ID
  -------------------------------SHIP TO-------------------------------------
AND dha.header_id = doa_ship.header_id
  -- AND hca_ship.party_id (+)         = hp_ship.party_id
AND hps_ship.party_id = hp_ship.party_id
AND hl_ship.location_id (+) = hps_ship.location_id
  -- AND hcasa_ship.party_site_id      = hps_ship.party_site_id
AND doa_ship.party_id = hp_ship.party_id(+)
and doa_ship.PARTY_SITE_ID = hps_ship.party_site_id
AND doa_ship.address_use_type (+) = 'SHIP_TO'
  -------------------------------ITEM---------------------------------------------
AND DLA.INVENTORY_ITEM_ID = ESIV.INVENTORY_ITEM_ID
AND DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
AND ESIV.PRIMARY_UOM_CODE = UOM.UOM_CODE
  ----------------------------PAYMENT TERM--------------------
and rt.term_id = (DOO_CROSS_REFERENCE.GETFULFILLMENTVALUE('TERM_ID', 'PAYMENT_TERMS', dfla.PAYMENT_TERM_ID))
AND DHA.HEADER_ID = TD.HEADER_ID(+)
AND DHA.HEADER_ID = TLP.HEADER_ID(+)
AND DHA.HEADER_ID = TNP.HEADER_ID(+)
AND DHA.HEADER_ID = TT.HEADER_ID(+)
AND DHA.HEADER_ID = TSC.HEADER_ID(+)
AND DHA.HEADER_ID = TPN.HEADER_ID(+)
AND DHA.HEADER_ID = BTC.HEADER_ID(+)
AND DHA.HEADER_ID = STC.HEADER_ID(+)
AND DHA.ORG_ID = FABV.BU_ID
AND FABV.legal_entity_id =LE.legal_entity_id(+)
AND dha.sold_to_party_contact_id= CON.relationship_id (+)
AND DFLA.status_code NOT IN('NOT_STARTED'
                            , 'CREATED'
                            , 'SCHEDULED'
                            , 'CANCELED')
AND DHA.ORDER_TYPE_CODE <>('RETURN_ORDER')
  -- AND DHA.ORDER_NUMBER='10094'
AND (
    DHA.ORDER_NUMBER IN (:P_ORDER )
    OR COALESCE(:P_ORDER, NULL) IS NULL )
AND (
    FABV.BU_NAME IN (:P_BUSINESS_UNIT)
    OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
ORDER BY
        DLA.DISPLAY_LINE_NUMBER