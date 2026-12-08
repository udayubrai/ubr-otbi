-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINE_DETAILS, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, DOO_STATUSES_VL, EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_VL, EGP_ITEM_CATEGORIES, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORGANIZATION_DEFINITIONS_V, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :ORDER_CREATION_FROM, :ORDER_CREATION_TO, :P_BUSINESS_UNIT, :P_CUST_NAME, :P_CUST_NUM, :P_LINE_STATUS, :P_ORDER, :P_ORDER_GROUP, :P_ORDER_REGION, :P_SALES_CHANNEL, :P_SHIPPING_STATUS, :P_SKU_TYPE, :P_WAREHOUSE, :SCHEDULE_SHIP_DATE_FROM, :SCHEDULE_SHIP_DATE_TO, :SHIPMENT_DATE_FROM, :SHIPMENT_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 130@2024-10-02_142932 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--* $*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date             Programmer           Change Req#  Description
--* -------------   -------------------  ----------   -------------------------------------------*
--* 20 Dec 2023   Shivani Kurlapally Intial Development of the report
--* 02 OCT 2024   Uday Bhaskar  Cat detail brought in with clause, released status brought from fnd, added not null for ACTUAL_SHIP_DATE,SCHEDULE_SHIP_DATE
--*----------------------------------------------------------------------------------------------*
WITH STATUS AS
  (
    SELECT
      INITCAP (DSV.DISPLAY_NAME)DISPLAY_NAME
      ,DSV.STATUS_CODE
    FROM
      DOO_STATUSES_VL DSV)
  ,category_Details AS
  (
    SELECT
      ecv.category_name
      ,eic.inventory_item_id
      ,eic.organization_id
      , ecs.category_set_name
    FROM
      egp_item_categories eic
      , egp_categories_vl ecv
      , egp_category_sets_vl ecs
    WHERE
      1                     =1
    AND eic.category_set_id = ecs.category_set_id
    AND eic.category_id     = ecv.category_id )
select
  *
from
  (
    SELECT
      HP_BILL.PARTY_NUMBER                                                        AS CUSTOMER_NUMBER
      , HP_BILL.PARTY_NAME                                                        AS CUSTOMER_NAME
      , (replace (replace (DHA.CUSTOMER_PO_NUMBER, chr (13), ''), chr (10), ' ')) AS CUSTOMER_PO_NUMBER
      , DHA.ORDER_NUMBER                                                          AS ORDER_NUMBER
      , DHA.ORDERED_DATE                                                          AS ORDERED_DATE
      , DSV.DISPLAY_NAME                                                          AS LINE_STATUS
      , ESIV.ITEM_NUMBER                                                          AS ITEM_NUMBER
      , (replace (replace (ESIV.DESCRIPTION, chr (13), ''), chr (10), ' '))       AS ITEM_DESCRIPTION
      , DFLA.ORDERED_UOM                                                          AS ORDERED_UOM
      , DFLA.ORDERED_QTY                                                          AS ORDERED_QTY
      , DFLA.SCHEDULE_SHIP_DATE                                                   AS SCHEDULED_DATE
      , DFLA.FULFILL_LINE_NUMBER                                                  AS FULFILL_LINE_NUMBER
      , (DLA.DISPLAY_LINE_NUMBER||'.'||DFLA.FULFILL_LINE_NUMBER)                  AS LINE_NUMBER
      , DLA.DISPLAY_LINE_NUMBER                                                   AS DISPLAY_LINE_NUMBER
      , INITCAP (DHA.STATUS_CODE)                                                 AS STATUS
      , HP_SHIP.PARTY_NAME                                                        AS SHIP_CUSTOMER_NAME
      ,HZ_FORMAT_PUB.FORMAT_ADDRESS(HL_SHIP.LOCATION_ID)                          AS SHIP_TO_LOCATION
      ,HL_SHIP.CITY                                                               AS SHIP_TO_CITY
      ,EICV.ITEM_CLASS_NAME                                                       AS ITEM_CLASS_NAME
      ,DHE.ATTRIBUTE_CHAR1                                                        AS SALES_CHANNEL
      ,HCA_SHIP.ATTRIBUTE2                                                        AS CUSTOMER_CATEGORY
      ,FLV.MEANING                                                                AS ORDER_TYPE
      ,DelDet.SUBINVENTORY                                                        AS SUBINVENTORY
      ,INV.ORGANIZATION_NAME                                                      AS Warehouse
      ,DHE.ATTRIBUTE_CHAR2                                                        AS Order_region
      ,DFLA.UNIT_SELLING_PRICE                                                    AS UNIT_SELLING_PRICE
      ,(DFLA.ORDERED_QTY * DFLA.UNIT_SELLING_PRICE)                               AS Amount
      , cd_brand.category_name                                                    AS Item_Brand
      , CD_Prod.category_name                                                     AS Item_Type
      , HZ_FORMAT_PUB.FORMAT_ADDRESS(HL_SHIP.LOCATION_ID)                         AS Customer_Region
      , DHE.ATTRIBUTE_DATE1                                                       AS Po_Expiration_date
      , CD_Prod_Seg.category_name                                                 AS Item_Category
      , DelDet.SHIPPED_QUANTITY                                                   AS Shipment_Quantity--commented
      , wnd.ATTRIBUTE1                                                            AS Driver_Name
      , wnd.ATTRIBUTE2                                                            AS Truck_Number
      , wnd.ATTRIBUTE4                                                            AS Transport_Company
      , wnd.ATTRIBUTE6                                                            AS Primary_Pallet_Type
      , DFLA.fulfill_line_id                                                      AS fulfill_line_id
      , wnd.attribute_number2                                                     AS Primary_Pallets_shipped
      , wnd.attribute7                                                            AS Secondary_Pallet_Type
      , wnd.attribute_number4                                                     AS Secondary_Pallets_Shipped
      , wnd.delivery_name                                                         AS Shipment_number
      , wnd.ACTUAL_SHIP_DATE                                                      AS ACTUAL_SHIP_DATE
      , SHipping_status.meaning                                                   AS Shipping_Status
      , qp.NAME                                                                   AS Price_list
      , DFLA.UNIT_LIST_PRICE                                                       AS List_price
      ,(inv_convert.inv_um_convert_no_precision(ESIV.INVENTORY_ITEM_ID, DFLA.ORDERED_QTY, DFLA.ORDERED_UOM, 'MT', --Target UOM Code
      NULL, NULL)) AS Conversion
      ,(
        select
          Jrs.party_name
        from
          HZ_PARTIES JRS
        where
          DHA.salesperson_id =jrs.PARTY_ID) Sales_person
      ,dfld.BILLING_TRANSACTION_NUMBER Invoice_num
      ,dfld.BILLING_TRANSACTION_DATE Invoice_Date--Added
      -----
      ,CD_SKU.category_name SKU_Type --Added	
      ,(
        select
          HP.PARTY_NAME
        from
          HZ_PARTIES HP
        where
          DFLA.SHIP_TO_PARTY_ID=HP.PARTY_ID ) AS SHIP_CUSTOMER_NAME_Lines--Added
      ,(
        select
          HL.ADDRESS1||' '||HL.ADDRESS2
        from
          HZ_LOCATIONS HL
          ,HZ_PARTY_SITES HPS
        where
          HPS.PARTY_SITE_ID=DFLA.SHIP_TO_PARTY_SITE_ID
        and HPS.LOCATION_ID=HL.Location_id ) AS SHIP_TO_LOCATION_Lines--Added
      ,(
        select
          HL2.City
        from
          HZ_LOCATIONS HL2
          ,HZ_PARTY_SITES HPS2
        where
          HPS2.PARTY_SITE_ID=DFLA.SHIP_TO_PARTY_SITE_ID
        and HPS2.LOCATION_ID=HL2.Location_id ) AS SHIP_TO_CITY_Lines--Added
      ,
      Case
      when
        HL_SHIP.COUNTRY = 'SA'
      THEN
        'KSA'
      WHEN
        HL_SHIP.COUNTRY IN ('KW'
                           ,'BH'
                           ,'AE'
                           ,'OM'
                           ,'QA')
      THEN
        'GCC'
      WHEN
        HL_SHIP.COUNTRY IN ('JO'
                           ,'LB'
                           ,'SY'
                           ,'YE')
      THEN
        'Levant'
      ELSE
        'Export International'
      End Order_Group
      ,
      Case
      when
        CD_Brand.category_name in ('Afia'
                                  ,'AL-ARABI'
                                  ,'SHAMS'
                                  ,'Olite')
      then
        'Premium'
      else
        'Non Premium'
      end Pre_Non_Pre
	  , ESIV.INVENTORY_ITEM_ID
    FROM
      DOO_HEADERS_ALL DHA
      , DOO_LINES_ALL DLA
      , DOO_FULFILL_LINES_ALL DFLA
      , HZ_PARTIES HP_BILL
      , EGP_SYSTEM_ITEMS_VL ESIV
      , STATUS DSV
      , DOO_ORDER_ADDRESSES DOA_SHIP
      , HZ_PARTIES HP_SHIP
      , HZ_CUST_ACCOUNTS HCA_SHIP
      , HZ_CUST_ACCT_SITES_ALL HCASA_SHIP
      , HZ_LOCATIONS HL_SHIP
      , HZ_PARTY_SITES HPS_SHIP
      , EGP_ITEM_CLASSES_VL EICV
      , DOO_HEADERS_EFF_B DHE
      , FND_LOOKUP_VALUES_VL FLV
      , fun_all_business_units_v houft
      , wsh_delivery_details DelDet
      , wsh_delivery_assignments DelAssgn
      , wsh_new_deliveries wnd
      , INV_ORGANIZATION_DEFINITIONS_V INV
      , category_Details CD_Brand
      , category_Details CD_Prod
      , category_Details CD_Prod_Seg
      , category_Details CD_SKU
      , fnd_lookup_values_vl SHipping_status
      , DOO_FULFILL_LINE_DETAILS DFLD
      , QP_PRICE_LISTS_VL qp
    WHERE
      1                                                                                                                                                                                        =1
    AND DHA.SOLD_TO_PARTY_ID                                                                                                                                                                   = HP_BILL.PARTY_ID(+)
    AND DHA.HEADER_ID                                                                                                                                                                          =DLA.HEADER_ID
    AND DLA.LINE_ID                                                                                                                                                                            =DFLA.LINE_ID
    AND DLA.INVENTORY_ITEM_ID                                                                                                                                                                  = ESIV.INVENTORY_ITEM_ID
    AND DLA.INVENTORY_ORGANIZATION_ID                                                                                                                                                          = ESIV.ORGANIZATION_ID
    AND DSV.STATUS_CODE                                                                                                                                                                        =DFLA.STATUS_CODE
    AND DHA.HEADER_ID                                                                                                                                                                          = DOA_SHIP.HEADER_ID
    AND HCA_SHIP.PARTY_ID (+)                                                                                                                                                                  = HP_SHIP.PARTY_ID
    AND HPS_SHIP.PARTY_ID                                                                                                                                                                      = HP_SHIP.PARTY_ID
    AND HL_SHIP.LOCATION_ID (+)                                                                                                                                                                = HPS_SHIP.LOCATION_ID
    AND HCASA_SHIP.PARTY_SITE_ID                                                                                                                                                               = HPS_SHIP.PARTY_SITE_ID
    AND DOA_SHIP.PARTY_ID                                                                                                                                                                      = HP_SHIP.PARTY_ID(+)
    AND DOA_SHIP.PARTY_SITE_ID                                                                                                                                                                 = HPS_SHIP.PARTY_SITE_ID
    AND DOA_SHIP.ADDRESS_USE_TYPE (+)                                                                                                                                                          = 'SHIP_TO'
    AND ESIV.item_catalog_group_id                                                                                                                                                             = EICV.item_class_id
    AND DHE.HEADER_ID                                                                                                                                                                          =DHA.HEADER_ID
    AND DHE.CONTEXT_CODE                                                                                                                                                                       ='Additional Information'
    AND DHA.ORDER_TYPE_CODE                                                                                                                                                                    =FLV.LOOKUP_CODE(+)
    AND FLV.LOOKUP_TYPE(                               +)                                                                                                                                      ='ORA_DOO_ORDER_TYPES'
    AND dha.ORG_ID                                                                                                                                                                             = houft.BU_ID
    AND DFLA.FULFILL_ORG_ID                                                                                                                                                                    =INV.ORGANIZATION_ID(                                                                                                             +)
    AND DFLA.fulfill_line_id                                                                                                                                                                   = DelDet.source_shipment_id(                                                                                                      +)
    AND dha.order_number                                                                                                                                                                       = DelDet.source_header_number(                                                                                                    +)
    AND DelDet.delivery_detail_id                                                                                                                                                              = delassgn.delivery_detail_id(                                                                                                    +)
    AND DelAssgn.delivery_id                                                                                                                                                                   = wnd.delivery_id(                                                                                                                +)
    AND ESIV.INVENTORY_ITEM_ID                                                                                                                                                                 = CD_Brand.inventory_item_id(                                                                                                     +)
    AND ESIV.ORGANIZATION_ID                                                                                                                                                                   = CD_Brand.organization_id(                                                                                                       +)
    AND CD_Brand.category_set_name(                                                                                                                                                         +)                                                                                                    ='Brand'
    AND ESIV.INVENTORY_ITEM_ID                                                                                                                                                                 = CD_Prod.inventory_item_id(                                                                    +)
    AND ESIV.ORGANIZATION_ID                                                                                                                                                                   = CD_Prod.organization_id(                                                                      +)
    AND CD_Prod.category_set_name(                                                                                                                                                          +)                                                                    ='Product Type'
    AND ESIV.INVENTORY_ITEM_ID                                                                                                                                                                 = CD_Prod_Seg.inventory_item_id(                                +)
    AND ESIV.ORGANIZATION_ID                                                                                                                                                                   = CD_Prod_Seg.organization_id(                                  +)
    AND CD_Prod_Seg.category_set_name(                                                                                                                                                      +)                                ='Product Segment'
    AND ESIV.INVENTORY_ITEM_ID                                                                                                                                                                 = CD_SKU.inventory_item_id( +)
    AND ESIV.ORGANIZATION_ID                                                                                                                                                                   = CD_SKU.organization_id(   +)
    AND CD_SKU.category_set_name(                                                                                                                                                           +) ='SKU Type'
    AND SHipping_status.lookup_type                                                                                                                                                            = 'WSH_PICK_STATUS'
    AND SHipping_status.lookup_code                                                                                                                                                            = DelDet.released_status
    AND DHA.SUBMITTED_FLAG                                                                                                                                                                     ='Y'
    AND DFLD.TASK_TYPE(                                                                                                                                                                                              +)                                                                                                                                                                     ='Invoice'
    and dfla.FULFILL_LINE_ID                                                                                                                                                                   =dfld.FULFILL_LINE_ID(+)
    AND qp.price_list_id                                                                                                                                                                       =DFLA.APPLIED_PRICE_LIST_ID
    AND (
        houft.BU_NAME IN (:P_BUSINESS_UNIT)
      OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
    AND (
        HP_BILL.PARTY_NUMBER IN (:P_CUST_NUM )
      OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
    AND (
        HP_BILL.PARTY_NAME IN (:P_CUST_NAME )
      OR COALESCE(:P_CUST_NAME, NULL) IS NULL )
    AND (
        DSV.DISPLAY_NAME IN (:P_LINE_STATUS )
      OR COALESCE(:P_LINE_STATUS, NULL) IS NULL )
    AND (
        DHA.ORDER_NUMBER IN (:P_ORDER )
      OR COALESCE(:P_ORDER, NULL) IS NULL )
    AND (
        DHE.ATTRIBUTE_CHAR2 IN (:P_Order_Region )
      OR COALESCE(:P_Order_Region, NULL) IS NULL )
    AND (
        DHE.ATTRIBUTE_CHAR1 IN (:P_SALES_CHANNEL)
      OR COALESCE(:P_SALES_CHANNEL, NULL) IS NULL )
    AND (
        INV.ORGANIZATION_NAME IN (:P_WAREHOUSE)
      OR COALESCE(:P_WAREHOUSE, NULL) IS NULL )
    AND (
        trunc(wnd.ACTUAL_SHIP_DATE) between nvl(:Shipment_Date_From,trunc(wnd.ACTUAL_SHIP_DATE))
      and nvl(:Shipment_Date_To,trunc(wnd.ACTUAL_SHIP_DATE))
      or wnd.ACTUAL_SHIP_DATE is null)
    AND (
        trunc(dfla.SCHEDULE_SHIP_DATE) between nvl(:schedule_ship_date_from,trunc(dfla.SCHEDULE_SHIP_DATE))
      and nvl(:schedule_ship_date_to,trunc(dfla.SCHEDULE_SHIP_DATE))
      or dfla.SCHEDULE_SHIP_DATE is null)
    AND trunc(DHA.ORDERED_DATE) between nvl(:Order_Creation_from,trunc(DHA.ORDERED_DATE))
    and nvl(:Order_Creation_to,trunc(DHA.ORDERED_DATE))) SO
where
  1=1
and (
    SO.SKU_Type IN (:P_SKU_Type )
  OR COALESCE(:P_SKU_Type, NULL) IS NULL )
and (
    SO.Shipping_Status IN (:P_Shipping_Status )
  OR COALESCE(:P_Shipping_Status, NULL) IS NULL )
and (
    SO.Order_Group IN (:P_Order_Group )
  OR COALESCE(:P_Order_Group, NULL) IS NULL )
ORDER BY
  2,4
  , SO.FULFILL_LINE_NUMBER