-- ============================================================
-- REPORT  : Items Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, PER_PERSON_NAMES_F, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS
-- PARAMS  : :P_ITEM_NUMBER, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Aug 2024/new 12.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ROWNUM               AS Sl_No
  ,item.item_number    AS Item
  ,item.description    AS Item_Desc
  ,item.FULL_LEAD_TIME AS Lead_Time
  , (
    SELECT
      SUM(PRIMARY_TRANSACTION_QUANTITY) qty
    FROM
      INV_ONHAND_QUANTITIES_DETAIL ioqd
    WHERE
      1                       =1
    AND ioqd.inventory_item_id=item.inventory_item_id
    AND ioqd.organization_id  =item.organization_id )                                           AS Qty_On_Hand
  ,pos.segment1                                                                                   AS Vendor
  ,PHA.DOCUMENT_STATUS                                                                          AS Status
  ,PARTY.PARTY_NAME                                                                             AS Name
  ,pha.creation_date                                                                            AS PO_Date
  ,pha.segment1                                                                                 AS PO_num
  ,pla.line_num                                                                                 AS Line
  ,plla.SHIPMENT_NUM                                                                            AS Schd
  ,PLLA.NEED_BY_DATE                                                                            AS Due
  ,PLA.QUANTITY                                                                                 AS PO_Qty
  ,PLA.UOM_CODE                                                                                 AS UOM
  ,PLA.UNIT_PRICE                                                                               AS Price_Base
  ,nvl((nvl(PLA.QUANTITY,0) *PLA.UNIT_PRICE),NVL(PLLA.AMOUNT,0))                                AS Amount
  ,plla.QUANTITY_RECEIVED                                                                       AS Received_Qty
  ,NVL(pla.QUANTITY_COMMITTED,0)-nvl(PO_CORE_S.get_ga_line_quantity_released(pla.PO_LINE_ID),0) AS PO_Balance
  ,PPN.DISPLAY_NAME                                                                             AS Buyer
FROM
  po_headers_all pha
  , po_lines_all pla
  , po_line_locations_all plla
  , egp_system_items_vl item
  , poz_suppliers pos
  , hz_parties party
  , per_person_names_f ppn
  , inv_org_parameters iop
WHERE 1=1
AND pha.po_header_id            =pla.po_header_id
AND pha.vendor_id               =pos.vendor_id( +)
AND pla.po_line_id              =plla.po_line_id
AND pla.item_id                 =item.inventory_item_id( +)
AND PHA.AGENT_ID                =PPN.PERSON_ID
AND pos.party_id                =party.party_id( +)
AND PPN.NAME_TYPE               ='GLOBAL'
AND plla.ship_to_organization_id=item.organization_id( +)
AND UPPER(pha.type_lookup_code) ='STANDARD'
AND iop.organization_id         =item.organization_id
AND (
    item.item_number IN ( :P_Item_Number )
  OR COALESCE (:P_Item_Number,NULL) IS NULL )
AND (
    iop.organization_code IN (:P_WAREHOUSE)
  OR COALESCE(:P_WAREHOUSE, NULL) IS NULL)