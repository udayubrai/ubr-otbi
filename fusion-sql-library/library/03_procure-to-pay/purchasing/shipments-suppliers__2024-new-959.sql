-- ============================================================
-- REPORT  : Shipments Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, FUN_ALL_BUSINESS_UNITS_V, HR_LOCATIONS, INV_ONHAND_QUANTITIES_DETAIL, INV_UNITS_OF_MEASURE_VL, PER_PERSON_NAMES_F, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_BU_ID, :P_ITEM_NUMBER, :P_STATUS, :P_SUPPLIER_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 959.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
REPORTNAME/DATAMODELNAME : PO Enquire by Item Report
MODULE : PO
PURPOSE:
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR
DESCRIPTION
** --   --------       -------
-------------------------------
** 1   04/07/24      UDAY BHASKAR           INITIAL VERSION 1.0
***************************************************************************/
SELECT
  PHA.Segment1                                                      AS PO_No
  , PHA.Creation_date                                               AS PO_Date
  , PLA.Line_num                                                    AS Line_No
  , PLLA.SHIPMENT_NUM                                               AS Schd
  , ESI.ITEM_NUMBER                                                 AS Item
  , PLA.Item_Description                                            AS Item_Description
  , (NVL(ESI.PREPROCESSING_LEAD_TIME,0) +NVL(ESI.FULL_LEAD_TIME,0)) AS LEAD_TIME
  , PLA.QUANTITY                                                    AS QUANTITY
  , PLA.UNIT_PRICE                                                  AS UNIT_PRICE
  , INV_UOM.UNIT_OF_MEASURE                                         AS UOM_CODE
  , PLLA.NEED_BY_DATE                                               AS Requested_Delivery_Date
  , plla.QUANTITY_RECEIVED                                          AS QUANTITY_RECEIVED
  , FABUV.bu_name                                                   AS Business_Unit
  , PHA.Vendor_id                                                   AS Vendor_id
  ,PSV.vendor_name                                                  AS vendor_name
  ,PLA.LINE_STATUS                                                  AS LINE_STATUS
  , NVL(PLA.QUANTITY,0)*PLA.UNIT_PRICE                              AS LINE_AMT
  ,NVL(PLA.QUANTITY,0) -NVL(plla.QUANTITY_RECEIVED,0)               AS PO_BALANCE
  , nvl(
  (
    select
      sum(TRANSACTION_QUANTITY)
    from
      inv_onhand_quantities_detail
    where
      INVENTORY_ITEM_ID=ESI.INVENTORY_ITEM_ID
    AND Organization_id=ESI.Organization_id),0) On_HAND
  ,(
    select
      ppf.full_name
    from
      per_person_names_f ppf
    where
      ppf.PERSON_ID = PHA.agent_id
    and TRUNC(SYSDATE) BETWEEN trunc(ppf.effective_start_date)
    AND trunc(ppf.effective_end_date)
    and NAME_TYPE='GLOBAL') Buyer
  , (
    select
      LOCATION_CODE
    from
      HR_LOCATIONS
    where
      location_id=PHA.SHIP_TO_LOCATION_ID) Ship_To
FROM
  PO_HEADERS_ALL PHA
  , PO_LINES_ALL PLA
  , PO_LINE_LOCATIONS_ALL PLLA
  , EGP_SYSTEM_ITEMS_B ESI
  , POZ_SUPPLIERS_V PSV
  , FUN_ALL_BUSINESS_UNITS_V FABUV
  , INV_UNITS_OF_MEASURE_VL INV_UOM
WHERE
  1                             =1
AND PHA.PO_HEADER_ID            =PLA.PO_HEADER_ID
AND PLA.PO_LINE_ID              =PLLA.PO_LINE_ID
AND PHA.type_lookup_code        ='STANDARD'
AND PLA.ITEM_ID                 =ESI.INVENTORY_ITEM_ID(+)
AND PLLA.SHIP_TO_ORGANIZATION_ID=ESI.ORGANIZATION_ID(  +)
AND PHA.VENDOR_ID               =PSV.VENDOR_ID
AND PHA.prc_bu_id               =FABUV.bu_id
AND PLA.UOM_CODE                = INV_UOM.UOM_CODE(+)
AND PLA.LINE_STATUS             !='CANCELED'
AND PHA.document_status         ='OPEN'
AND ESI.INVENTORY_ITEM_FLAG     ='Y'
AND ESI.STOCK_ENABLED_FLAG      ='Y'
AND (
    ESI.ITEM_NUMBER IN (:P_ITEM_NUMBER)
  OR 'ALL'          IN ('ALL' || :P_ITEM_NUMBER))
AND (
    PHA.PRC_BU_ID IN (:P_BU_ID)
  OR 'ALL'        IN ('ALL' || :P_BU_ID))
AND (
    PSV.vendor_name IN (:P_SUPPLIER_ID)
  OR 'ALL'          IN ('ALL' || :P_SUPPLIER_ID))
AND (
    PLA.LINE_STATUS IN (:P_STATUS)
  OR 'ALL'          IN ('ALL' || :P_STATUS))
order by
  PHA.Segment1
  ,PLA.Line_num
  ,PLLA.SHIPMENT_NUM