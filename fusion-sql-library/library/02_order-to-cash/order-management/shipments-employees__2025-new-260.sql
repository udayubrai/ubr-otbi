-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, FND_TERRITORIES_VL, HR_LOCATIONS_ALL_F, HZ_LOCATIONS, INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES, XLE_ENTITY_PROFILES, XLE_JURISDICTIONS_VL, XLE_REGISTRATIONS
-- PARAMS  : :P_SHIP_FROM, :P_SHIPMENT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 260@2025-01-15_141037 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
REPORTNAME/DATAMODELNAME: Combe Bug Certification Report
DATASETNAME: MAIN
Combe Bug Certification Report
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR              DESCRIPTION
** --   --------        ------------       -------------------------------
** 1    21/08/2024      SHIVANI.K          INITIAL VERSION
**************************************************************************
*/
WITH LE_TELEPHONE_NUMBER AS(
SELECT
hrl.ADDRESS_LINE_1
,hrl.TELEPHONE_NUMBER_1
FROM
 hr_locations_all_f hrl
WHERE 1=1
AND SYSDATE BETWEEN NVL (hrl.effective_start_date, SYSDATE - 1)
    AND NVL (hrl.effective_end_date, SYSDATE                   + 1)
)
,LEGAL_ENTITY AS
  (
    SELECT
      xep.NAME
      
      ,xjv.registration_code_le registration_code
      , xr.registration_number
      , hl.address1
      ,hl.address2
      ,hl.address3
      ,hl.address4
      ,hl.city
      ,hl.postal_code
      ,hl.state
      ,hl.province
      ,hl.country
      ,hl.county
      ,ftv.territory_short_name
      ,ftv.description
      ,xep.legal_entity_id
	  ,LTN.TELEPHONE_NUMBER_1
	  -- , NULL TELEPHONE_NUMBER_1
    FROM
      xle_registrations xr
      , xle_jurisdictions_vl xjv
      , hz_locations hl
      , fnd_territories_vl ftv
      , xle_entity_profiles xep
	  ,LE_TELEPHONE_NUMBER LTN
    WHERE
      1 = 1
      -- AND xep.legal_entity_id = :legal_entity_id
    AND xr.source_table     = 'XLE_ENTITY_PROFILES'
    AND xr.source_id        = xep.legal_entity_id
    AND xjv.jurisdiction_id = xr.jurisdiction_id
    AND hl.location_id      = xr.location_id
    AND ftv.territory_code  = hl.country
    AND SYSDATE BETWEEN NVL (xr.effective_from, SYSDATE - 1)
    AND NVL (xr.effective_to, SYSDATE                   + 1)
	
    and hl.address1=LTN.ADDRESS_LINE_1(+)
    ORDER BY
      xep.NAME)
  ,ITEM_EFF AS
  (
    SELECT
      EFF.inventory_item_id
      , EFF.organization_id
      , EFF.ATTRIBUTE_CHAR1 AS COUNTRY_OF_ORIGIN
      , EFF.ATTRIBUTE_CHAR2 AS HS_TARIFF
    FROM
      EGO_ITEM_EFF_B EFF
    WHERE
      UPPER(EFF.CONTEXT_CODE)='CMB_TARIFF_DETAILS'
    and EFF.ACD_TYPE         ='PROD')
SELECT
  LE.NAME             AS LE_name
 ,LE.address1
  ,LE.city
  ,LE.postal_code
  ,LE.state
  ,LE.province
  ,LE.territory_short_name
  ,SYSDATE         AS sys_Date
  ,LE.NAME            AS ShiptoLE_Name_Exporter
  ,LE.address1||','|| LE.city ||','|| LE.state ||','|| LE.postal_code ||','|| LE.territory_short_name        AS ShiptoLE_Name_Address
  ,fnd.MEANING     AS Contact_Name
  ,LE.TELEPHONE_NUMBER_1            AS Contact_telephone_number
  ,wnd.delivery_id AS CHR_Shipment_Number
  ,EFF.HS_TARIFF           AS HS_Code
  ,fnd.MEANING     AS Print_Name
  ,REPLACE(LE.address1,CHR(10),' ')||' | '||LE.city||' | '||LE.state||' | '||POSTAL_CODE as LE_ADDRESS
  
FROM
  wsh_new_deliveries wnd
  , WSH_DELIVERY_DETAILS WDD
  , WSH_DELIVERY_ASSIGNMENTS WDA
  , EGP_SYSTEM_ITEMS_VL ITEM
  , inv_org_parameters iop
  , fnd_lookups fnd
   , LEGAL_ENTITY LE
   ,ITEM_EFF EFF
WHERE
  1                       =1
  AND WND.DELIVERY_ID           = WDA.DELIVERY_ID
AND WDD.DELIVERY_DETAIL_ID    = WDA.DELIVERY_DETAIL_ID
AND ITEM.INVENTORY_ITEM_ID    = WDD.INVENTORY_ITEM_ID
AND ITEM.ORGANIZATION_ID      = WDD.ORGANIZATION_ID
AND iop.organization_id   = wnd.organization_id
AND iop.organization_code = fnd.LOOKUP_CODE(+)
AND fnd.LOOKUP_TYPE     (+)  ='CMB_PLANT_CONTACT'
AND IOP.legal_entity_id   =LE.legal_entity_id( +)
AND ITEM.INVENTORY_ITEM_ID    = EFF.INVENTORY_ITEM_ID(+)
AND WDD.RELEASED_STATUS IN ('Y'
                           ,'I'
                           ,'S'
                           ,'C')
AND (
    iop.organization_code IN (:P_Ship_From )
  OR COALESCE(:P_Ship_From, NULL) IS NULL )
AND (
    wnd.delivery_id IN (:P_Shipment_Number )
  OR COALESCE(:P_Shipment_Number, NULL) IS NULL )