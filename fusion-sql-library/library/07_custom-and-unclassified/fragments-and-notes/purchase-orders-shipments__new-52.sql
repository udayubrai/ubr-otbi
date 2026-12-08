-- ============================================================
-- REPORT  : Purchase Orders Shipments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 52.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select 

null as Organization
, null as Location
, null as SelectedBusinessUnit
, null as AsnId
, null as AsnLine
, null as AsnOriginTypeId
, null as BusinessUnitId
, null as Canceled
, null as CarrierId
, null as DestinationFacilityId
, null as DestinationFacilityAliasId
, null as EstimatedDeliveryDate
, null as OriginFacilityId
, null as OriginFacilityAliasId
, null as RrnId
, null as ShippedDate
, null as TrailerId
, null as VendorId
, null as BusinessUnitId_Requested
, null as ProvidedServiceId
, null as Sequence
, null as ServiceUomId --AsnRequestedService (Asn:AsnRequestedService) - min 0 , max N
, null as Actions
, null as AsnId_ASN_LINE
, null as AsnLineId
, null as AsnLineAttribute
, null as BatchNumber
, null as BusinessUnitId_ASN_LINE
, null as Canceled_ASN_LINE
, null as CountryOfOrigin
, null as ExpiryDate
, null as InventoryAttribute1
, null as InventoryAttribute2
, null as InventoryAttribute3
, null as InventoryAttribute4
, null as InventoryAttribute5
, null as InventoryTypeId
, null as ItemId
, null as ManufacturingDate
, null as ManufacturingFacilityId
, null as ProductStatusId
, null as PurchaseOrderId
, null as PurchaseOrderLineId
, null as QuantityUomId
, null as RetailPrice
, null as Sequence_ASN_LINE
, null as ShippedQuantity
, null as StandardLpnQuantity
, null as StandardPackQuantity
, null as VendorId_ASN_LINE
, null as asnLineAttributeList
, null as AsnId_ASN_LINE_Attribute
, null as AttributeId_Attribute
, null as AttributeName_Attribute
, null as AttributeValue_Attribute
, null as BusinessUnitId_ASN_LINE_Attribute
, null as AttributeUom_ASN_LINE_Attribute
, null as UnitAttributeId_ASN_LINE_Attribute
, null as BusinessUnitId_ASN_LINE_Service--AsnLineRequestedService (AsnLine:AsnLineRequestedService) min 0 , max N
, null as ProvidedServiceId_ASN_LINE_Service
, null as Sequence_ASN_LINE_Service
, null as ServiceUomId_ASN_LINE_Service --AsnLineRequestedService (AsnLine:AsnLineRequestedService) min 0 , max N
from dual