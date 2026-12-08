-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, HR_LOCATIONS, HZ_LOCATIONS, HZ_PARTY_SITES, INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES, XLE_ENTITY_PROFILES
-- PARAMS  : :P_DELIVERY_ID, :P_REPORT_TYPE, :P_SHIP_FROM_ORG
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 338.sql (last saved 2026-11-13)
-- FAMILY  : F130 (master)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
REPORTNAME/DATAMODELNAME: Country of Origin REPORT
DATASETNAME: MAIN
PURPOSE: Country of Origin REPORT
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR              DESCRIPTION
** --   --------        ------------       -------------------------------
** 1    28/11/2024      Shivani K           INITIAL VERSION
**************************************************************************
*/
WITH ITEM_EFF AS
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
                and     EFF.ACD_TYPE           ='PROD')
/*   ,LEGAL_ENTITY AS
(
SELECT
xep.NAME
,xep.legal_entity_id
,hrl.EMAIL_ADDRESS
,hrl.TELEPHONE_NUMBER_1
,xep.LEGAL_ENTITY_IDENTIFIER
FROM
xle_registrations xr
, xle_jurisdictions_vl xjv
, hz_locations hl
, fnd_territories_vl ftv
, xle_entity_profiles xep
, hr_locations_all_f hrl
WHERE
1 = 1
-- AND xep.legal_entity_id = :legal_entity_id
AND xr.source_table     = 'XLE_ENTITY_PROFILES'
AND xr.source_id        = xep.legal_entity_id
AND xjv.jurisdiction_id = xr.jurisdiction_id
AND hl.location_id      = xr.location_id
AND ftv.territory_code  = hl.country
AND SYSDATE BETWEEN NVL (xr.effective_from, SYSDATE        - 1)
AND NVL (xr.effective_to, SYSDATE                          + 1)
AND SYSDATE BETWEEN NVL (hrl.effective_start_date, SYSDATE - 1)
AND NVL (hrl.effective_end_date, SYSDATE                   + 1)
and hl.address1=hrl.ADDRESS_LINE_1
-- AND xep.NAME   ='Combe Incorporated'
ORDER BY
xep.NAME) */
SELECT
        *
FROM
        (
                SELECT
                        /* DISTINCT iop.organization_code */
                        WND.DELIVERY_ID
                      , ITEM.ITEM_NUMBER
                      , ITEM.DESCRIPTION
                      , 'B'                                                                                                                                                                                                           ORIGIN_CRITERIA
                      , (TO_CHAR(TRUNC(SYSDATE,'YEAR'),'MM/DD/YYYY','NLS_DATE_LANGUAGE=ENGLISH') ||CHR(9)||'TO' ||CHR (9)||TO_CHAR(ADD_MONTHS(TRUNC(SYSDATE,'YEAR'),12) - 1,'MM/DD/YYYY','NLS_DATE_LANGUAGE=ENGLISH'))                BLANKET
                      , (SHIP_FROM_LOC.ADDRESS_LINE_1||CHR(9)||SHIP_FROM_LOC.ADDRESS_LINE_2||CHR(9)||SHIP_FROM_LOC.TOWN_OR_CITY||CHR(9)||SHIP_FROM_LOC.REGION_2||CHR(9)||SHIP_FROM_LOC.POSTAL_CODE ||CHR(9) ||SHIP_FROM_LOC.COUNTRY ) AS SHIP_FROM_ADDRESS
                      , 'US'                                                                                                                                                                                                          COUNTRY_OF_ORIGIN
                      , hzl.ADDRESS1||CHR(9)||hzl.ADDRESS2||CHR(9)||hzl.city||CHR(9)||hzl.state||CHR(9)||hzl.province||CHR(9)||hzl.postal_code||CHR(9)||hzl.country                                                                   SHIP_TO_Address
                      , SHIP_FROM_LOC.location_name                                                                                                                                                                                   SHIP_FROM_SITE_NAME
                      , (
                                select
                                        PARTY_SITE_NAME
                                from
                                        hz_party_sites hps
                                where
                                        hps.location_id=hzl.location_id )SHIP_TO_SITE_NAME
                      , iop.organization_code
                      , EFF.HS_TARIFF
                      , IOP.legal_entity_id
                      , LED.NAME
                      , LED.LEGAL_ENTITY_IDENTIFIER
                      , SHIP_FROM_LOC.EMAIL_ADDRESS
                      , SHIP_FROM_LOC.TELEPHONE_NUMBER_1
                      , 'Regular' REPORT_TYPE
                FROM
                        WSH_NEW_DELIVERIES       WND
                      , WSH_DELIVERY_DETAILS     WDD
                      , WSH_DELIVERY_ASSIGNMENTS WDA
                      , EGP_SYSTEM_ITEMS_VL      ITEM
                      , HR_LOCATIONS             SHIP_FROM_LOC
                      , hz_locations             hzl
                      , INV_ORG_PARAMETERS       IOP
                      , ITEM_EFF                 EFF
                      , XLE_ENTITY_PROFILES      LED
                        -- ,LEGAL_ENTITY LED
                WHERE
                        1                               =1
                AND     WND.DELIVERY_ID                 = WDA.DELIVERY_ID
                AND     WDD.DELIVERY_DETAIL_ID          = WDA.DELIVERY_DETAIL_ID
                AND     ITEM.INVENTORY_ITEM_ID          = WDD.INVENTORY_ITEM_ID
                AND     ITEM.ORGANIZATION_ID            = WDD.ORGANIZATION_ID
                AND     WDD.SHIP_FROM_LOCATION_ID       = SHIP_FROM_LOC.LOCATION_ID
                and     wnd.ultimate_dropoff_location_id=hzl.location_id (+)
                AND     IOP.ORGANIZATION_ID             = ITEM.ORGANIZATION_ID
                AND     ITEM.INVENTORY_ITEM_ID          = EFF.INVENTORY_ITEM_ID(+)
                AND     IOP.legal_entity_id             =LED.legal_entity_id(+)
                        -- AND SHIP_FROM_LOC.EMAIL_ADDRESS IS NOT NULL
                        -- AND WND.DELIVERY_ID                 ='74001'
                        -- AND LED.NAME                 ='Combe Incorporated'
                and     WDD.SPLIT_FROM_DELIVERY_DETAIL_ID is null
                AND     WDD.RELEASED_STATUS IN ('Y'
                                              , 'I'
                                              , 'S'
                                              , 'C')
                AND     (
                                (
                                        wnd.delivery_id ) IN (:P_delivery_id)
                                OR COALESCE (:P_delivery_id,NULL) IS NULL )
                AND     (
                                iop.organization_code IN (:P_SHIP_FROM_ORG )
                                OR COALESCE(:P_SHIP_FROM_ORG, NULL) IS NULL ))
WHERE
        1=1
AND     REPORT_TYPE IN(:P_REPORT_TYPE)
ORDER BY
        DELIVERY_ID