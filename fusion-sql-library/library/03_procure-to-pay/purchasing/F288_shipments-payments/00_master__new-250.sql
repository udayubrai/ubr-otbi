-- ============================================================
-- REPORT  : Shipments Payments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, HR_LOCATIONS_ALL_F_VL, HZ_LOCATIONS, HZ_PARTIES, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, PER_ADDRESSES_F, PO_HEADERS_DRAFT_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINE_LOCATIONS_DRAFT_ALL, PO_LINES_DRAFT_ALL, PO_ORIG_LINE_LOCATIONS, PO_ORIG_LINE_LOCATIONS_ALL_V, PO_SYSTEM_PARAMETERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 250.sql (last saved 2025-07-28)
-- FAMILY  : F288 (master)
-- TAGS    : shipments, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PO_ORIG_LINE_LOCATIONS AS
  (
    SELECT
      PO_HEADER_ID
    , LINE_LOCATION_ID
    , (
        SELECT
          MIN(PROMISED_DATE)
        FROM
          PO_LINE_LOCATIONS_ARCHIVE_ALL pllaa
        WHERE
          pllaa.ENTITY_CO_DISPOSITION = 'ACCEPTED'
          AND POLLV.LINE_LOCATION_ID  = pllaa.LINE_LOCATION_ID
          AND pllaa.FROM_CO_SEQ       =
          (
            SELECT
              MIN(FROM_CO_SEQ)
            FROM
              PO_LINE_LOCATIONS_ARCHIVE_ALL plla
            WHERE
              plla.LINE_LOCATION_ID            = pllaa.LINE_LOCATION_ID
              AND plla.ENTITY_CO_DISPOSITION   = 'ACCEPTED'
             -- AND plla.PROMISED_DATE IS NOT NULL
          )
      )
                          PROMISED_DATE
    , POLLV.promised_date xx_promised_date
    FROM
      PO_ORIG_LINE_LOCATIONS_ALL_V POLLV
  )
SELECT
  LineLocation.PO_LINE_ID                                                                                                                                              AS PoLineId
, LineLocation.LINE_LOCATION_ID                                                                                                                                        AS LineLocationId
, Item.ORGANIZATION_ID                                                                                                                                                 AS OrganizationId
, NVL(Item.ORGANIZATION_ID,PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID)                                                                                     AS OrgId
, LineLocation.SHIPMENT_NUM                                                                                                                                            AS ShipmentNum
, LineLocation.SUPPLIER_ORDER_LINE_NUMBER                                                                                                                              AS SupplierOrderLineNumber
, Line.PURCHASE_BASIS                                                                                                                                                  AS PurchaseBasis
, LineLocation.SHIPPING_UOM_CODE                                                                                                                                       AS UomCode
, SHIPPING_UOM.UNIT_OF_MEASURE                                                                                                                                         AS UnitOfMeasure
, LineLocation.UOM_CODE                                                                                                                                                AS PricingUomCode
, PRICING_UOM.UNIT_OF_MEASURE                                                                                                                                          AS PricingUnitOfMeasure
, LineLocation.SECONDARY_QUANTITY                                                                                                                                      AS SecondaryQuantity
, LineLocation.SECONDARY_UOM_CODE                                                                                                                                      AS SecondaryUomCode
, SecondaryUOM.UNIT_OF_MEASURE                                                                                                                                         AS SecondaryUnitOfMeasure
, PO_BIP_HELPER.format_price(LineLocation.PRICE_OVERRIDE)                                                                                                              AS PriceOverride
, LineLocation.DAYS_EARLY_RECEIPT_ALLOWED                                                                                                                              AS DaysEarlyReceiptAllowed
, LineLocation.DAYS_LATE_RECEIPT_ALLOWED                                                                                                                               AS DaysLateReceiptAllowed
, LineLocation.CO_SHIPPING_QUANTITY_CANCELLED                                                                                                                          AS QuantityCancelled
, ShipToLocation.LOCATION_NAME                                                                                                                                         AS LineLocShipToLocationName
, ShipToLocation.BUILDING                                                                                                                                              AS ShipToLocBuilding
, ShipToLocation.FLOOR_NUMBER                                                                                                                                          AS ShipToLocFloorNumber
, NVL(NonInternalLocation.CITY,ShipToLocation.TOWN_OR_CITY)                                                                                                            AS ShipToLocTownOrCity
, ShipToLocation.REGION_1                                                                                                                                              AS ShipToLocRegion1
, ShipToLocation.REGION_2                                                                                                                                              AS ShipToLocRegion2
, ShipToLocation.REGION_3                                                                                                                                              AS ShipToLocRegion3
, NVL(NonInternalLocation.COUNTRY,ShipToLocation.COUNTRY)                                                                                                              AS ShipToLocCountry
, NVL(NonInternalLocation.POSTAL_CODE,ShipToLocation.POSTAL_CODE)                                                                                                      AS ShipToLocPostalCode
, ShipToLocation.LONG_POSTAL_CODE                                                                                                                                      AS ShipToLocLongPostalCode
, NVL(NonInternalLocation.ADDRESS1,ShipToLocation.ADDRESS_LINE_1)                                                                                                      AS "AddressLine1"
, NVL(NonInternalLocation.ADDRESS2,ShipToLocation.ADDRESS_LINE_2)                                                                                                      AS "AddressLine2"
, NVL(NonInternalLocation.ADDRESS3,ShipToLocation.ADDRESS_LINE_3)                                                                                                      AS "AddressLine3"
, NVL(NonInternalLocation.ADDRESS4,ShipToLocation.ADDRESS_LINE_4)                                                                                                      AS "AddressLine4"
, Address.ADDL_ADDRESS_ATTRIBUTE1                                                                                                                                      AS ShipToLocAddlAddressAttribute1
, Address.ADDL_ADDRESS_ATTRIBUTE2                                                                                                                                      AS ShipToLocAddlAddressAttribute2
, Address.ADDL_ADDRESS_ATTRIBUTE3                                                                                                                                      AS ShipToLocAddlAddressAttribute3
, Address.ADDL_ADDRESS_ATTRIBUTE4                                                                                                                                      AS ShipToLocAddlAddressAttribute4
, Address.ADDL_ADDRESS_ATTRIBUTE5                                                                                                                                      AS ShipToLocAddlAddressAttribute5
, LineLocation.CANCEL_FLAG                                                                                                                                             AS CancelFlag
, LineLocation.TAXABLE_FLAG                                                                                                                                            AS TaxableFlag
, LineLocation.COUNTRY_OF_ORIGIN_CODE                                                                                                                                  AS CountryOfOriginCode
, TO_CHAR(LineLocation.NEED_BY_DATE,'dd-MON-YYYY','nls_date_language=english')                                                                                         AS NeedByDate
, LineLocation.PROMISED_DATE                                                                                                                                           AS PromisedDate
, LineLocation.CANCEL_DATE                                                                                                                                             AS CancelDate
, LineLocation.CANCEL_REASON                                                                                                                                           AS CancelReason
, LineLocation.NOTE_TO_RECEIVER                                                                                                                                        AS NoteToReceiver
, LineLocation.ATTRIBUTE_CATEGORY                                                                                                                                      AS AttributeCategory
, LineLocation.ATTRIBUTE1                                                                                                                                              AS Attribute1
, LineLocation.ATTRIBUTE2                                                                                                                                              AS Attribute2
, LineLocation.ATTRIBUTE3                                                                                                                                              AS Attribute3
, LineLocation.ATTRIBUTE4                                                                                                                                              AS Attribute4
, LineLocation.ATTRIBUTE5                                                                                                                                              AS Attribute5
, LineLocation.ATTRIBUTE6                                                                                                                                              AS Attribute6
, LineLocation.ATTRIBUTE7                                                                                                                                              AS Attribute7
, LineLocation.ATTRIBUTE8                                                                                                                                              AS Attribute8
, LineLocation.ATTRIBUTE9                                                                                                                                              AS Attribute9
, LineLocation.ATTRIBUTE10                                                                                                                                             AS Attribute10
, LineLocation.ATTRIBUTE11                                                                                                                                             AS Attribute11
, LineLocation.ATTRIBUTE12                                                                                                                                             AS Attribute12
, LineLocation.ATTRIBUTE13                                                                                                                                             AS Attribute13
, LineLocation.ATTRIBUTE14                                                                                                                                             AS Attribute14
, LineLocation.ATTRIBUTE15                                                                                                                                             AS Attribute15
, LineLocation.ATTRIBUTE16                                                                                                                                             AS Attribute16
, LineLocation.ATTRIBUTE17                                                                                                                                             AS Attribute17
, LineLocation.ATTRIBUTE18                                                                                                                                             AS Attribute18
, LineLocation.ATTRIBUTE19                                                                                                                                             AS Attribute19
, LineLocation.ATTRIBUTE20                                                                                                                                             AS Attribute20
, LineLocation.ATTRIBUTE_DATE1                                                                                                                                         AS AttributeDate1
, LineLocation.ATTRIBUTE_DATE2                                                                                                                                         AS AttributeDate2
, LineLocation.ATTRIBUTE_DATE3                                                                                                                                         AS AttributeDate3
, TO_CHAR(LineLocation.ATTRIBUTE_DATE4,'DD-MON-YYYY','nls_date_language=english')                                                                                      AS AttributeDate4
, LineLocation.ATTRIBUTE_DATE5                                                                                                                                         AS AttributeDate5
, LineLocation.ATTRIBUTE_DATE6                                                                                                                                         AS AttributeDate6
, LineLocation.ATTRIBUTE_DATE7                                                                                                                                         AS AttributeDate7
, LineLocation.ATTRIBUTE_DATE8                                                                                                                                         AS AttributeDate8
, LineLocation.ATTRIBUTE_DATE9                                                                                                                                         AS AttributeDate9
, LineLocation.ATTRIBUTE_DATE10                                                                                                                                        AS AttributeDate10
, LineLocation.ATTRIBUTE_TIMESTAMP1                                                                                                                                    AS AttributeTimestamp1
, LineLocation.ATTRIBUTE_TIMESTAMP2                                                                                                                                    AS AttributeTimestamp2
, LineLocation.ATTRIBUTE_TIMESTAMP3                                                                                                                                    AS AttributeTimestamp3
, LineLocation.ATTRIBUTE_TIMESTAMP4                                                                                                                                    AS AttributeTimestamp4
, LineLocation.ATTRIBUTE_TIMESTAMP5                                                                                                                                    AS AttributeTimestamp5
, LineLocation.ATTRIBUTE_TIMESTAMP6                                                                                                                                    AS AttributeTimestamp6
, LineLocation.ATTRIBUTE_TIMESTAMP7                                                                                                                                    AS AttributeTimestamp7
, LineLocation.ATTRIBUTE_TIMESTAMP8                                                                                                                                    AS AttributeTimestamp8
, LineLocation.ATTRIBUTE_TIMESTAMP9                                                                                                                                    AS AttributeTimestamp9
, LineLocation.ATTRIBUTE_TIMESTAMP10                                                                                                                                   AS AttributeTimestamp10
, LineLocation.ATTRIBUTE_NUMBER1                                                                                                                                       AS AttributeNumber1
, LineLocation.ATTRIBUTE_NUMBER2                                                                                                                                       AS AttributeNumber2
, LineLocation.ATTRIBUTE_NUMBER3                                                                                                                                       AS AttributeNumber3
, LineLocation.ATTRIBUTE_NUMBER4                                                                                                                                       AS AttributeNumber4
, LineLocation.ATTRIBUTE_NUMBER5                                                                                                                                       AS AttributeNumber5
, LineLocation.ATTRIBUTE_NUMBER6                                                                                                                                       AS AttributeNumber6
, LineLocation.ATTRIBUTE_NUMBER7                                                                                                                                       AS AttributeNumber7
, LineLocation.ATTRIBUTE_NUMBER8                                                                                                                                       AS AttributeNumber8
, LineLocation.ATTRIBUTE_NUMBER9                                                                                                                                       AS AttributeNumber9
, LineLocation.ATTRIBUTE_NUMBER10                                                                                                                                      AS AttributeNumber10
, LineLocation.GLOBAL_ATTRIBUTE_CATEGORY                                                                                                                               AS GlobalAttributeCategory
, LineLocation.GLOBAL_ATTRIBUTE1                                                                                                                                       AS GlobalAttribute1
, LineLocation.GLOBAL_ATTRIBUTE2                                                                                                                                       AS GlobalAttribute2
, LineLocation.GLOBAL_ATTRIBUTE3                                                                                                                                       AS GlobalAttribute3
, LineLocation.GLOBAL_ATTRIBUTE4                                                                                                                                       AS GlobalAttribute4
, LineLocation.GLOBAL_ATTRIBUTE5                                                                                                                                       AS GlobalAttribute5
, LineLocation.GLOBAL_ATTRIBUTE6                                                                                                                                       AS GlobalAttribute6
, LineLocation.GLOBAL_ATTRIBUTE7                                                                                                                                       AS GlobalAttribute7
, LineLocation.GLOBAL_ATTRIBUTE8                                                                                                                                       AS GlobalAttribute8
, LineLocation.GLOBAL_ATTRIBUTE9                                                                                                                                       AS GlobalAttribute9
, LineLocation.GLOBAL_ATTRIBUTE10                                                                                                                                      AS GlobalAttribute10
, LineLocation.GLOBAL_ATTRIBUTE11                                                                                                                                      AS GlobalAttribute11
, LineLocation.GLOBAL_ATTRIBUTE12                                                                                                                                      AS GlobalAttribute12
, LineLocation.GLOBAL_ATTRIBUTE13                                                                                                                                      AS GlobalAttribute13
, LineLocation.GLOBAL_ATTRIBUTE14                                                                                                                                      AS GlobalAttribute14
, LineLocation.GLOBAL_ATTRIBUTE15                                                                                                                                      AS GlobalAttribute15
, LineLocation.GLOBAL_ATTRIBUTE16                                                                                                                                      AS GlobalAttribute16
, LineLocation.GLOBAL_ATTRIBUTE17                                                                                                                                      AS GlobalAttribute17
, LineLocation.GLOBAL_ATTRIBUTE18                                                                                                                                      AS GlobalAttribute18
, LineLocation.GLOBAL_ATTRIBUTE19                                                                                                                                      AS GlobalAttribute19
, LineLocation.GLOBAL_ATTRIBUTE20                                                                                                                                      AS GlobalAttribute20
, Line.ORDER_TYPE_LOOKUP_CODE                                                                                                                                          AS OrderTypeLookupCode
, LineLocation.WORK_ORDER_NUMBER                                                                                                                                       AS workOrderNumber
, LineLocation.REQUESTED_SHIP_DATE                                                                                                                                     AS RequestedShipDate
, LineLocation.PROMISED_SHIP_DATE                                                                                                                                      AS PromisedShipDate
, LineLocation.RETAINAGE_RATE                                                                                                                                          AS RetainageRate
, PO_BIP_HELPER.get_org_amount_display(LineLocation.VALUE_BASIS,LineLocation.QUANTITY,LineLocation.PRICE_OVERRIDE,LineLocation.AMOUNT,Header.CURRENCY_CODE)            AS OrgAmountBeforeCanDisplay
, PO_BIP_HELPER.get_cancelled_amount_display(LineLocation.VALUE_BASIS,LineLocation.CO_QUANTITY_CANCELLED,LineLocation.PRICE_OVERRIDE,LineLocation.CO_AMOUNT_CANCELLED) AS CancelledAmountDisplay
, PO_BIP_HELPER.get_global_attr('AMOUNT_CALC')                                                                                                                         AS AmountCalc
, (NVL(LineLocation.SHIPPING_UOM_QUANTITY, 0)- NVL(LineLocation.CO_SHIPPING_QUANTITY_CANCELLED,0))                                                                     AS QuantityDisplay
, PO_BIP_HELPER.get_amount_display                                                                                                                                     AS AmountDisplay
, PO_BIP_HELPER.get_total_tax(LineLocation.LINE_LOCATION_ID,'LINELOCATIONS')                                                                                           AS TotalTaxDisplay
, PO_BIP_HELPER.get_global_attr('RECOVERABLETAX_DISPLAY')                                                                                                              AS RecoverableTaxDisplay
, PO_BIP_HELPER.get_global_attr('NONRECOVERABLETAX_DISPLAY')                                                                                                           AS NonRecoverableTaxDisplay
, PO_BIP_HELPER.get_global_attr('RECOVERABLEINCLUSIVETAX_DISPLAY')                                                                                                     AS RecoverableInclusiveTaxDisplay
, PO_BIP_HELPER.get_global_attr('NONRECOVERABLEINCLUSIVETAX_DISPLAY')                                                                                                  AS NonRecoverableInclTaxDisplay
, PO_BIP_HELPER.get_shipping_method(PartyPEO.PARTY_NAME,ModeOfTransportLookupPEO.MEANING,ServiceLevelLookupPEO.MEANING)                                                AS ShippingMethod
, DECODE(LineLocation.CANCEL_FLAG
         ,'Y','CANCELLED'
         , DECODE(LineLocation.ENTITY_CHANGE_TYPE_CODE
                  ,'I','NEW'
                  ,'U','CHANGED'
                  ,'C','CHANGED'
                  , NULL))                                                                                                                                                                                                                                                                                                                                                                                                                AS ScheduleStatus
, PO_BIP_HELPER.get_change_order_status                                                                                                                                                                                                                                                                                                                                                                                                                AS ChangeOrderStatus
, PO_BIP_HELPER.get_customer_item_num(LineLocation.LINE_LOCATION_ID,'DRAFT')                                                                                                                                                                                                                                                                                                                                                                                                                AS CustomerItem
, PO_BIP_HELPER.get_global_attr('CUSTOMERITEMDESC')                                                                                                                                                                                                                                                                                                                                                                                                                AS CustomerItemDesc
, PO_BIP_HELPER.get_global_attr('CUSTOMERPONUMBER')                                                                                                                                                                                                                                                                                                                                                                                                                AS CustomerPONumber
, PO_BIP_HELPER.get_global_attr('CUSTOMERPOLINENUMBER')                                                                                                                                                                                                                                                                                                                                                                                                                AS CustomerPOLineNumber
, PO_BIP_HELPER.get_global_attr('CUSTOMERPOSCHEDULENUMBER')                                                                                                                                                                                                                                                                                                                                                                                                                AS CustomerPOScheduleNumber
, PO_BIP_HELPER.get_global_attr('SALESORDERNUMBER')                                                                                                                                                                                                                                                                                                                                                                                                                AS SalesOrderNumber
, PO_BIP_HELPER.get_global_attr('SALESORDERLINENUMBER')                                                                                                                                                                                                                                                                                                                                                                                                                AS SalesOrderLineNumber
, PO_BIP_HELPER.get_global_attr('SALESORDERSCHEDULENUMBER')                                                                                                                                                                                                                                                                                                                                                                                                                AS SalesOrderSchedule
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTOMERNAME')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustomerName
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTCONTACTNAME')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShiptoCustContactName
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTCONTACTEMAILADDRESS')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustConEmailAddress
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTCONTACTPHONENUMBER')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustConPhoneNumber
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTCONTACTPHONETYPE')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustContactPhoneType
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTCONTACTPREFERREDCONTACTMETHOD')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShiptoCustPrefMethod
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRESS')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShiptoCustAddress
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTFLOORNUMBER')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustFloorNumber
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTBUILDING')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustBuilding
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTCITY')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustCity
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTPROVINCE')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustProvince
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTCOUNTY')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustCounty
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTSTATE')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustState
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTCOUNTRY')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustCountry
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTPOSTALCODE')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustPostalCode
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTPOSTALPLUS4CODE')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustPostalPlus4Code
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRESS1')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustAddress1
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRESS2')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustAddress2
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRESS3')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustAddress3
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRESS4')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustAddress4
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRELEMENTATTRIBUTE1')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustAddrElementAtt1
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRELEMENTATTRIBUTE2')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustAddrElementAtt2
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRELEMENTATTRIBUTE3')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustAddrElementAtt3
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRELEMENTATTRIBUTE4')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustAddrElementAtt4
, PO_BIP_HELPER.get_global_attr('SHIPTOCUSTADDRELEMENTATTRIBUTE5')                                                                                                                                                                                                                                                                                                                                                                                                                AS ShipToCustAddrElementAtt5
, PO_BIP_HELPER.get_global_attr('DELIVERTOCUSTCONTACTPHONENUMBER')                                                                                                                                                                                                                                                                                                                                                                                                                AS DeliverToCustPhoneNumber
, PO_BIP_HELPER.get_global_attr('DELIVERTOCUSTCONTACTPHONETYPE')                                                                                                                                                                                                                                                                                                                                                                                                                AS DeliverToCustPhoneType
, PO_BIP_HELPER.get_global_attr('DELIVERTOCUSTCONTACTPREFERREDCONTACTMETHOD')                                                                                                                                                                                                                                                                                                                                                                                                                AS DelivertoCustPrefMethod
, PO_BIP_HELPER.get_global_attr('DELIVERTOCUSTCONTACTNAME')                                                                                                                                                                                                                                                                                                                                                                                                                AS DeliveToCustContactName
, PO_BIP_HELPER.get_global_attr('DESTINATIONTYPECODE')                                                                                                                                                                                                                                                                                                                                                                                                                AS DestinationTypeCode
, PO_BIP_HELPER.get_formatted_address(ShipToLocation.ADDRESS_LINE_1,ShipToLocation.ADDRESS_LINE_2,ShipToLocation.ADDRESS_LINE_3,ShipToLocation.ADDRESS_LINE_4,ShipToLocation.TOWN_OR_CITY,ShipToLocation.POSTAL_CODE, ShipToLocation.REGION_1,ShipToLocation.REGION_2,ShipToLocation.REGION_3,ShipToLocation.FLOOR_NUMBER,ShipToLocation.BUILDING,ShipToLocation.COUNTRY,Address.ADDL_ADDRESS_ATTRIBUTE1, Address.ADDL_ADDRESS_ATTRIBUTE2,Address.ADDL_ADDRESS_ATTRIBUTE3,Address.ADDL_ADDRESS_ATTRIBUTE4,Address.ADDL_ADDRESS_ATTRIBUTE5,'N') AS LineLocShipToAddress
, PO_BIP_HELPER.get_attachments_data_line_loc(LineLocation.LINE_LOCATION_ID,LineLocation.PO_HEADER_ID)                                                                                                                                                                                                                                                                                                                                                                                                                AS Attachments
, Header.BUYER_MANAGED_TRANSPORT_FLAG                                                                                                                                                                                                                                                                                                                                                                                                                AS BuyerManagedTransportation
, LineLocation.WORK_ORDER_OPERATION_SEQ                                                                                                                                                                                                                                                                                                                                                                                                                AS WorkOrderOperationSeq
, PO_BIP_HELPER.is_attr_same_as_header('SHIPTOCUSTOMERNAME')                                                                                                                                                                                                                                                                                                                                                                                                                AS IsShiptoNameSameAsHeader
, PO_BIP_HELPER.is_attr_same_as_header('SHIPTOCUSTCONTACTNAME')                                                                                                                                                                                                                                                                                                                                                                                                                AS IsShiptoContactSameAsHeader
, PO_BIP_HELPER.is_attr_same_as_header('SHIPTOCUSTADDRESS')                                                                                                                                                                                                                                                                                                                                                                                                                AS IsShiptoAddressSameAsHeader
, PO_BIP_HELPER.is_attr_same_as_header('DELIVERTOCUSTCONTACTNAME')                                                                                                                                                                                                                                                                                                                                                                                                                AS IsDelivertoConSameAsHeader
, po_bip_helper.get_text_attachment_data(LineLocation.LINE_LOCATION_ID,'PO','LINELOCATION')                                                                                                                                                                                                                                                                                                                                                                                                                AS TextAttachmentsContent
, PaymentTypeLookupPEO.MEANING                                                                                                                                                                                                                                                                                                                                                                                                                AS PaymentType
, LineLocation.DESCRIPTION                                                                                                                                                                                                                                                                                                                                                                                                                AS ScheduleDescription
, Header.segment1||
  '.'            ||
    Line.LINE_NUM||
  '.'            ||
    LineLocation.SHIPMENT_NUM AS UNIQUE_Id
, (
    SELECT
      inv.ORGANIZATION_CODE
    FROM
      inv_org_parameters inv
    WHERE
      inv.organization_id = LineLocation.SHIP_TO_ORGANIZATION_ID
  )
                                                                          WH
, TO_CHAR(ORIG.PROMISED_DATE-7,'DD-MON-YYYY','nls_date_language=english') XX_PROMISED_DATE
FROM
  PO_LINE_LOCATIONS_DRAFT_ALL LineLocation
, PO_LINES_DRAFT_ALL          Line
, INV_UNITS_OF_MEASURE_VL     SHIPPING_UOM
, INV_UNITS_OF_MEASURE_VL     PRICING_UOM
, INV_UNITS_OF_MEASURE_VL     SecondaryUOM
, EGP_SYSTEM_ITEMS_VL         Item
, HR_LOCATIONS_ALL_F_VL       ShipToLocation
, PER_ADDRESSES_F             Address
, PO_HEADERS_DRAFT_ALL        Header
, HZ_PARTIES                  PartyPEO
, FND_LOOKUPS                 ModeOfTransportLookupPEO
, FND_LOOKUPS                 ServiceLevelLookupPEO
, FND_LOOKUPS                 PaymentTypeLookupPEO
, PO_SYSTEM_PARAMETERS_ALL    PurchasingSystemParameterPEO
, HZ_LOCATIONS                NonInternalLocation
, PO_ORIG_LINE_LOCATIONS      ORIG
WHERE
  LineLocation.SHIP_TO_LOCATION_ID = ShipToLocation.LOCATION_ID(+)
  AND TRUNC(SYSDATE) BETWEEN ShipToLocation.EFFECTIVE_START_DATE(+) AND ShipToLocation.EFFECTIVE_END_DATE(+)
  AND LineLocation.SHIPPING_UOM_CODE  = SHIPPING_UOM.UOM_CODE(+)
  AND LineLocation.UOM_CODE           = PRICING_UOM.UOM_CODE(+)
  AND LineLocation.SECONDARY_UOM_CODE = SecondaryUOM.UOM_CODE(+)
  AND LineLocation.PO_LINE_ID         = Line.PO_LINE_ID
  AND Line.PRC_BU_ID                  = PurchasingSystemParameterPEO.PRC_BU_ID
  AND Line.ITEM_ID                    = Item.INVENTORY_ITEM_ID(+)
  AND ShipToLocation.ADDRESS_ID       = Address.ADDRESS_ID(+)
  AND TRUNC(SYSDATE) BETWEEN Address.EFFECTIVE_START_DATE(+) AND Address.EFFECTIVE_END_DATE(+)
  AND LineLocation.PO_HEADER_ID = Header.PO_HEADER_ID
  AND LineLocation.CARRIER_ID   = PartyPEO.PARTY_ID (+)
  AND
  (
    LineLocation.MODE_OF_TRANSPORT              = ModeOftransportLookupPEO.lookup_code(+)
    AND ModeOftransportLookupPEO.lookup_type(+) = 'WSH_MODE_OF_TRANSPORT'
  )
  AND
  (
    LineLocation.SERVICE_LEVEL               = ServiceLevelLookupPEO.lookup_code(+)
    AND ServiceLevelLookupPEO.lookup_type(+) = 'WSH_SERVICE_LEVELS'
  )
  AND
  (
    LineLocation.PAYMENT_TYPE               = PaymentTypeLookupPEO.lookup_code(+)
    AND PaymentTypeLookupPEO.lookup_type(+) = 'ORA_PO_PAYMENT_TYPE'
  )
  AND
  (
    LineLocation.SHIP_TO_CUST_LOCATION_ID = NonInternalLocation.LOCATION_ID(+)
  )
  AND ORIG.LINE_LOCATION_ID(+) = LineLocation.LINE_LOCATION_ID
ORDER BY
  Line.LINE_NUM
, LineLocation.SHIPMENT_NUM