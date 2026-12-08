-- ============================================================
-- REPORT  : Shipments Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B, FUN_ALL_BUSINESS_UNITS_V, HR_LOCATIONS, INV_ONHAND_QUANTITIES_DETAIL, INV_UNITS_OF_MEASURE_VL, PER_PERSON_NAMES_F, PO_APPROVED_SUPPLIER_LIST, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_BU_ID, :P_CATEGORY, :P_FROM_DUE_DATE, :P_ITEM_NUMBER, :P_STATUS, :P_SUPPLIER_ID, :P_TO_DUE_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 324@2025-02-13_135214 (last saved 2025-07-28)
-- FAMILY  : F310 (master)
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
** 1   04/07/24      K Shivani           INITIAL VERSION 1.0
** 2   18/07/24      K Shivani           Added Due date as Parameter
** 3   13/02/25      K Shivani           Category from Item master, Lead time from ASL
***************************************************************************/
WITH SUPPLIERS AS
  (
    SELECT
      --PSV.VENDOR_NAME
      ASL.ATTRIBUTE_NUMBER5 L_TIME
      , ASL.ITEM_ID
      , ASL.PRC_BU_ID
      , ASL.VENDOR_ID
    FROM
      PO_APPROVED_SUPPLIER_LIST ASL
      --   POZ_SUPPLIERS_V           PSV
    WHERE
      1 =1
      --AND     PSV.VENDOR_ID = ASL.VENDOR_ID
      -- AND psv.VENDOR_NAME='CCL PUERTO RICO INC'
    AND ASL.ATTRIBUTE_CATEGORY='ASL'
    -- AND asl.item_id=100000003209910
  )
  , Item_category AS
  (
    SELECT
      ECT.DESCRIPTION
      , EIC.INVENTORY_ITEM_ID
      , EIC.ORGANIZATION_ID
      , ECT.CATEGORY_NAME
    FROM
      EGP_CATEGORIES_TL ECT
      , EGP_CATEGORY_SETS_TL ECS
      , EGP_ITEM_CATEGORIES EIC
    WHERE
      1                       =1
    AND ECT.CATEGORY_ID       = EIC.CATEGORY_ID
    AND EIC.CATEGORY_SET_ID   = ECS.CATEGORY_SET_ID
    AND ECS.CATEGORY_SET_NAME = 'Inventory Catalog'
    AND ECT.LANGUAGE          = 'US'
    AND ECS.LANGUAGE          = 'US')
SELECT
  *
FROM
  (
    SELECT
      PHA.Segment1                                AS PO_No
      , PHA.Creation_date                         AS PO_Date
      , PLA.Line_num                              AS Line_No
      , PLLA.SHIPMENT_NUM                         AS Schd
      , ESI.ITEM_NUMBER                           AS Item
      , PLA.Item_Description                      AS Item_Description
      , SUP.L_TIME                                AS LEAD_TIME
      , PLA.QUANTITY                              AS QUANTITY
      , PLA.UNIT_PRICE                            AS UNIT_PRICE
      , INV_UOM.UNIT_OF_MEASURE                   AS UOM_CODE
      , NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE) AS Requested_Delivery_Date
      -- ,NVL(PLLA.NEED_BY_DATE,PLLA.PROMISED_DATE)                        AS DUE_DATE
      , plla.QUANTITY_RECEIVED                             AS QUANTITY_RECEIVED
      , FABUV.bu_name                                      AS Business_Unit
      , PHA.Vendor_id                                      AS Vendor_id
      , PSV.vendor_name                                    AS vendor_name
      , PLA.LINE_STATUS                                    AS LINE_STATUS
      , NVL(PLA.QUANTITY,0) *PLA.UNIT_PRICE                AS LINE_AMT
      , NVL(PLA.QUANTITY,0) -NVL(plla.QUANTITY_RECEIVED,0) AS PO_BALANCE
      , IC.DESCRIPTION                                    AS CATEGORY_NAME
      , nvl(
      (
        select
          sum(TRANSACTION_QUANTITY)
        from
          inv_onhand_quantities_detail
        where
          INVENTORY_ITEM_ID =ESI.INVENTORY_ITEM_ID
        AND Organization_id =ESI.Organization_id),0) On_HAND
      , (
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
      , (
        select
          min(rt.transaction_date) transaction_date
        from
          rcv_shipment_headers RSH
          , RCV_SHIPMENT_LINES rsl
          , RCV_TRANSACTIONS rt
        WHERE
          1                        = 1
        AND rsh.SHIPMENT_HEADER_ID = rsl.SHIPMENT_HEADER_ID
        AND rsl.SHIPMENT_HEADER_ID = rt.SHIPMENT_HEADER_ID
        AND rsl.SHIPMENT_LINE_ID   = rt.SHIPMENT_LINE_ID
        AND TRANSACTION_TYPE       = 'RECEIVE'
        AND rt.PO_LINE_LOCATION_ID = PLLA.LINE_LOCATION_ID ) Receipt_Date
      , ESI.INVENTORY_ITEM_ID
      , FABUV.BU_ID
    FROM
      PO_HEADERS_ALL PHA
      , PO_LINES_ALL PLA
      , PO_LINE_LOCATIONS_ALL PLLA
      , EGP_SYSTEM_ITEMS_B ESI
      , POZ_SUPPLIERS_V PSV
      , FUN_ALL_BUSINESS_UNITS_V FABUV
      , INV_UNITS_OF_MEASURE_VL INV_UOM
      -- , EGP_CATEGORIES_TL ECT
      -- , EGP_ITEM_CATEGORIES EIC
      -- , EGP_CATEGORY_SETS_TL ECS
      , SUPPLIERS SUP
      , Item_category IC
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
    AND ESI.INVENTORY_ITEM_ID      = IC.INVENTORY_ITEM_ID(+)
    AND ESI.ORGANIZATION_ID        = IC.ORGANIZATION_ID(  +)
      -- AND ECT.CATEGORY_ID             = EIC.CATEGORY_ID
      -- AND EIC.CATEGORY_SET_ID         = ECS.CATEGORY_SET_ID
      -- AND ECS.CATEGORY_SET_NAME       = 'Inventory Catalog'
      -- AND ESI.INVENTORY_ITEM_ID       = EIC.INVENTORY_ITEM_ID
      -- AND ESI.ORGANIZATION_ID         = EIC.ORGANIZATION_ID
    AND ESI.INVENTORY_ITEM_ID =SUP.ITEM_ID(  +)
    AND PHA.VENDOR_ID         =SUP.VENDOR_ID(+)
    AND FABUV.BU_ID           =SUP.PRC_BU_ID(+)
      --AND     ESI.ORGANIZATION_ID         =ASL.OWNING_ORGANIZATION_ID
      -- AND pha.segment1 ='0001013388'      --
      -- AND ECT.LANGUAGE = 'US'
      -- AND ECS.LANGUAGE = 'US'
      -- AND     PLA.CATEGORY_ID             = Category.CATEGORY_ID(+)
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
    AND (
        IC.CATEGORY_NAME IN (:P_Category)
      OR 'ALL'            IN ('ALL' || :P_Category))
    order by
      PHA.Segment1
      , PLA.Line_num
      , PLLA.SHIPMENT_NUM)
where
  1=1
AND (
    (
      TRUNC(Requested_Delivery_Date) ) BETWEEN NVL(:P_FROM_DUE_DATE, TRUNC(Requested_Delivery_Date))
  AND NVL(:P_TO_DUE_DATE, TRUNC(Requested_Delivery_Date))
  OR Requested_Delivery_Date IS NULL )