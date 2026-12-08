-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 816.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  IOP.organization_code                             as Organization
, null                                              as Location
, BUS.BU_NAME                                       as SelectedBusinessUnit
, RSH.shipment_num                                  as AsnId
, RSL.LINE_NUM                                      as AsnLine
, 'P'                                               as AsnOriginTypeId
, null                                              as BusinessUnitId
, 'false'                                           as Canceled
, null                                              as CarrierId
, ITOL.DESTINATION_ORGANIZATION_ID                  as DestinationFacilityId
, null                                              as DestinationFacilityAliasId
, null                                              as EstimatedDeliveryDate
, null                                              as OriginFacilityId
, null                                              as OriginFacilityAliasId
, null                                              as RrnId
, To_Char(RSH.SHIPPED_DATE,'yyyy-mm-dd hh24:mi:ss') as ShippedDate
, null                                              as TrailerId
, ITOL.attribute_char4                              as VendorId
, null                                              as BusinessUnitId_Requested
, null                                              as ProvidedServiceId
, null                                              as Sequence
, null                                              as ServiceUomId --AsnRequestedService (Asn:AsnRequestedService) - min 0 , max N
, RSH.shipment_num                                  as Actions
, RSH.shipment_num                                  as AsnId_ASN_LINE
, RSL.LINE_NUM                                      as AsnLineId
, null                                              as AsnLineAttribute
, ITOL.attribute_char6                              as BatchNumber
, null                                              as BusinessUnitId_ASN_LINE
, 'false'                                           as Canceled_ASN_LINE
, RSL.COUNTRY_OF_ORIGIN_CODE                        as CountryOfOrigin
, null                                              as ExpiryDate
, null                                              as InventoryAttribute1
, null                                              as InventoryAttribute2
, null                                              as InventoryAttribute3
, null                                              as InventoryAttribute4
, null                                              as InventoryAttribute5
, null                                              as InventoryTypeId
, (
    SELECT
      Item.ITEM_NUMBER
    FROM
      EGP_SYSTEM_ITEMS_B Item
    , inv_org_parameters inv_org
    WHERE
      1 =1
      -- and inv_org.organization_code = 'GIM'
      and ITOL.INVENTORY_ITEM_ID  = Item.INVENTORY_ITEM_ID
      and inv_org.organization_id = Item.organization_id
      and rownum                  =1
  )
                       as ItemId
, null                 as ManufacturingDate
, null                 as ManufacturingFacilityId
, null                 as ProductStatusId
, ITOL.attribute_char1 as PurchaseOrderId
, ITOL.attribute_char2 as PurchaseOrderLineId
, ITOL.QTY_UOM_CODE    as QuantityUomId
, null                 as RetailPrice
, null                 as Sequence_ASN_LINE
, RSL.QUANTITY_SHIPPED as ShippedQuantity
, null                 as StandardLpnQuantity
, null                 as StandardPackQuantity
, ITOL.attribute_char4 as VendorId_ASN_LINE
, null                 as asnLineAttributeList
, null                 as AsnId_ASN_LINE_Attribute
, null                 as AttributeId_Attribute
, null                 as AttributeName_Attribute
, null                 as AttributeValue_Attribute
, null                 as BusinessUnitId_ASN_LINE_Attribute
, null                 as AttributeUom_ASN_LINE_Attribute
, null                 as UnitAttributeId_ASN_LINE_Attribute
, null                 as BusinessUnitId_ASN_LINE_Service--AsnLineRequestedService (AsnLine:AsnLineRequestedService) min 0 , max N
, null                 as ProvidedServiceId_ASN_LINE_Service
, null                 as Sequence_ASN_LINE_Service
, null                 as ServiceUomId_ASN_LINE_Service --AsnLineRequestedService (AsnLine:AsnLineRequestedService) min 0 , max N
  --------------------
, RSL.ROUTING_HEADER_ID
FROM
  RCV_SHIPMENT_HEADERS       RSH
, RCV_SHIPMENT_LINES         RSL
, INV_TRANSFER_ORDER_HEADERS ITOH
, INV_TRANSFER_ORDER_LINES   ITOL
, FUN_ALL_BUSINESS_UNITS_V   BUS
, inv_org_parameters         iop
where
  1                             =1
  and rsh.ORGANIZATION_ID       = iop.ORGANIZATION_ID
  AND RSH.SHIPMENT_HEADER_ID    = RSL.SHIPMENT_HEADER_ID
  AND ITOH.REQ_BU_ID            = BUS.BU_ID
  AND ITOH.HEADER_ID            =RSL.TRANSFER_ORDER_HEADER_ID
  AND ITOL.LINE_ID              = RSL.TRANSFER_ORDER_LINE_ID
  AND ITOH.HEADER_ID            =ITOL.HEADER_ID
  AND RSH.RECEIPT_NUM IS NOT NULL
  and rownum                    <10
  -- and RSH.shipment_num='9049'
  ---AND RSH.RECEIPT_NUM in ('1394','1272')
  ---AND ITOH.HEADER_NUMBER = '222008'
  AND
  (
    (
      rsh.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      rsl.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      :P_FROM_DATE   IS NULL
      AND :P_TO_DATE IS NULL
    )
  )