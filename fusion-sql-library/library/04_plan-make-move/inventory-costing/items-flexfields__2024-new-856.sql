-- ============================================================
-- REPORT  : Items Flexfields (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, HR_ALL_ORGANIZATION_UNITS_F, HR_LOCATIONS, INV_ORG_PARAMETERS, INV_PICK_SLIP_LINES_V, INV_TXN_REQUEST_HEADERS, INV_TXN_REQUEST_LINES, INV_UNITS_OF_MEASURE_VL, XLE_ENTITY_PROFILES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 856.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select Count(*) from (WITH ITEM_UPC AS
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.ATTRIBUTE_CHAR8 AS UPC_of_Item
      , e.category_code
      , e.context_code
    FROM
      EGO_ITEM_EFF_B e
    WHERE
      UPPER(e.context_code) IN UPPER('Product Development')
    AND e.implementation_date IS NOT NULL
    AND e.acd_type = 'PROD')
  ,UNITS_PER_CARTON AS
  (
    select
      *
    from
      (
        SELECT
          e.inventory_item_id
          , e.organization_id
          , e.ATTRIBUTE_NUMBER1 UNITS_PER_CARTON
          , e.category_code
          ,e.context_code
          , ROW_NUMBER () OVER
                               (
                                 PARTITION by e.inventory_item_id
                                 order by e.creation_date
                               )
          rownumber
        FROM
          EGO_ITEM_EFF_B e
          -- , base_uom
        WHERE
          1 =1
        AND UPPER(e.context_code) IN UPPER('Transfer Order Load Management')
        AND implementation_date IS NOT NULL
        AND acd_type = 'PROD' )
    where
      rownumber=1 )
SELECT
  IRH.REQUEST_NUMBER            AS Movement_Request_Number
  ,IRL.LINE_NUMBER              AS Movement_Request_Line_Number
  ,IRH.DESCRIPTION              AS Movement_Request_Description
  ,IOP.ORGANIZATION_CODE        AS Movement_Request_Inventory_Organization_Code
  ,IOP.ORGANIZATION_ID          AS Movement_Request_Inventory_Organization_ID
  ,HL.ADDRESS_LINE_1            AS Movement_Request_Inventory_Organization_Address_Line1
  ,HL.ADDRESS_LINE_2            AS Movement_Request_Inventory_Organization_Address_Line2
  ,HL.TOWN_OR_CITY              AS Movement_Request_Inventory_Organization_City
  ,HL.REGION_1                  AS Movement_Request_Inventory_Organization_State
  ,HL.POSTAL_CODE               AS Movement_Request_Inventory_Organization_Postal_Code
  ,HL.COUNTRY                   AS Movement_Request_Inventory_Organization_Country
  ,IRL.QUANTITY                 AS Requested_Quantity
  ,ESI.ITEM_NUMBER              AS Item_Number
  ,IRL.INVENTORY_ITEM_ID        AS Item_ID
  ,ESI.DESCRIPTION              AS Item_Description
  ,IUM.UNIT_OF_MEASURE          AS UOM_Code
  ,ITM.UPC_of_Item              AS UPC_OF_ITEM
  ,IRL.FROM_SUBINVENTORY_CODE   AS Source_Subinventory_Code
  ,IRL.TO_SUBINVENTORY_CODE     AS Destination_Subinventory_Code
  ,UPC.UNITS_PER_CARTON         AS Units_Per_Carton
  ,ESI.UNIT_WEIGHT*IRL.QUANTITY AS Weight
  ,IPSL.PICK_SLIP_DATE          AS Pick_Creation_Date
  ,IPSL.PICK_SLIP_LINE          AS Pick_Slip_Line_Number
  ,IPSL.PICK_SLIP_NUMBER        AS Pick_Slip_Number
  , XEP.NAME                    AS Legal_Entity_of_Inventory_Organization
  -- ,NULL                         AS Pick_Creation_Date
  -- ,NULL                         AS Pick_Slip_Line_Number
  -- ,NULL                         AS Pick_Slip_Number
FROM
  INV_TXN_REQUEST_HEADERS IRH
  ,INV_TXN_REQUEST_LINES IRL
  ,INV_PICK_SLIP_LINES_V IPSL
  ,INV_ORG_PARAMETERs IOP
  ,HR_ALL_ORGANIZATION_UNITS_F HAOF
  ,HR_LOCATIONS HL
  ,EGP_SYSTEM_ITEMS_VL ESI
  ,INV_UNITS_OF_MEASURE_VL IUM
  ,ITEM_UPC ITM
  ,UNITS_PER_CARTON UPC
  ,XLE_ENTITY_PROFILES XEP
WHERE
  IRH.HEADER_ID           = IRL.HEADER_ID
AND IRL.LINE_ID           = IPSL.MOVE_ORDER_LINE_ID
AND IRH.HEADER_ID         = IPSL.TRANSACTION_SOURCE_ID
AND IRH.ORGANIZATION_ID   = IOP.ORGANIZATION_ID
AND IOP.BUSINESS_UNIT_ID  = HAOF.ORGANIZATION_ID
and HAOF.LOCATION_ID      = HL.LOCATION_ID
AND IRL.ORGANIZATION_ID   = ESI.ORGANIZATION_ID
AND IRL.INVENTORY_ITEM_ID = ESI.INVENTORY_ITEM_ID
AND IRL.INVENTORY_ITEM_ID = ITM.INVENTORY_ITEM_ID(+)
AND IRL.INVENTORY_ITEM_ID = UPC.INVENTORY_ITEM_ID(+)
-- and IRH.REQUEST_NUMBER    = '16759679'
AND IRL.UOM_CODE          = IUM.UOM_CODE
AND IOP.LEGAL_ENTITY_ID   = XEP.LEGAL_ENTITY_ID
  -- AND IRH.TXN_SOURCE_LINE_DETAIL_ID= IRL.TXN_SOURCE_LINE_DETAIL_ID
-- order by
  -- IRH.REQUEST_NUMBER
  -- ,IRL.LINE_NUMBER
  -- , IPSL.PICK_SLIP_LINE, IPSL.PICK_SLIP_NUMBER
  )