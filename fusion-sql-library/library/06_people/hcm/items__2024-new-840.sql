-- ============================================================
-- REPORT  : Items (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : EGP_SYSTEM_ITEMS_VL, HR_ALL_ORGANIZATION_UNITS_F, HR_LOCATIONS, INV_ORG_PARAMETERS, INV_TXN_REQUEST_HEADERS, INV_TXN_REQUEST_LINES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 840.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    IRH.REQUEST_NUMBER Movement_Request_Number
  -- ,IMT.PICK_SLIP_NUMBER Pick_Slip_Number
  ,IOP.ORGANIZATION_CODE Movement_Request_Inventory_Organization_Code
  ,IOP.ORGANIZATION_ID Movement_Request_Inventory_Organization_ID
  ,NULL Legal_Entity
  ,HL.ADDRESS_LINE_1 Movement_Request_Inventory_Organization_Address_Line1
  ,NULL Movement_Request_Inventory_Organization_Address_Line2
  ,NULL Movement_Request_Inventory_Organization_City
  ,NULL Movement_Request_Inventory_Organization_State
  ,NULL Movement_Request_Inventory_Organization_Postal_Code
  ,NULL Movement_Request_Inventory_Organization_Country
  -- ,IMT.CREATION_DATE Pick_Creation_Date
  -- ,IMT.PICK_SLIP_LINE_NUMBER Pick_Slip_Line_Number
  ,NULL Requested_Quantity
  ,ESI.ITEM_NUMBER Item_Number
  ,NULL Item_ID
  ,ESI.DESCRIPTION Item_Description
  ,NULL UOM_Code
  ,NULL UPC
  ,IRL.FROM_SUBINVENTORY_CODE Source_Subinventory_Code
  ,IRL.TO_SUBINVENTORY_CODE Destination_Subinventory_Code
  ,NULL Units 
   
  
  
FROM
  INV_TXN_REQUEST_HEADERS IRH
  ,INV_TXN_REQUEST_LINES IRL
  -- ,INV_MATERIAL_TXNS_TEMP  IMT
  ,INV_ORG_PARAMETERs IOP
  , HR_ALL_ORGANIZATION_UNITS_F HAOF
  , HR_LOCATIONS HL
  ,EGP_SYSTEM_ITEMS_VL ESI
WHERE
  IRH.HEADER_ID = IRL.HEADER_ID
  -- AND  IRH.ORGANIZATION_ID   =  IMT.ORGANIZATION_ID
AND IRH.ORGANIZATION_ID   = IOP.ORGANIZATION_ID
AND IOP.BUSINESS_UNIT_ID  = HAOF.ORGANIZATION_ID
and HAOF.LOCATION_ID      = HL.LOCATION_ID
AND IRL.ORGANIZATION_ID   = ESI.ORGANIZATION_ID
AND IRL.INVENTORY_ITEM_ID = ESI.INVENTORY_ITEM_ID