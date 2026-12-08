-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : HR_LOCATIONS_ALL_F_VL, INV_UNITS_OF_MEASURE_VL, PER_ADDRESSES_F, PO_HEADERS_DRAFT_ALL, PO_LINE_LOCATIONS_DRAFT_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 104.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
 LineLocation.PO_LINE_ID
, LineLocation.SHIPMENT_NUM
, LineLocation.QUANTITY
, LineLocation.UOM_CODE
, UnitOfMeasurePEO.UNIT_OF_MEASURE
, LineLocation.PRICE_OVERRIDE
, LineLocation.PRICE_DISCOUNT
, LocationDPEO.LOCATION_NAME
, AddressDPEO.ADDRESS_LINE_1
, AddressDPEO.ADDRESS_LINE_2
, AddressDPEO.ADDRESS_LINE_3
, AddressDPEO.ADDRESS_LINE_4
, AddressDPEO.BUILDING
, AddressDPEO.FLOOR_NUMBER
, AddressDPEO.TOWN_OR_CITY
, AddressDPEO.REGION_1
, AddressDPEO.REGION_2
, AddressDPEO.REGION_3
, AddressDPEO.COUNTRY
, AddressDPEO.POSTAL_CODE
, AddressDPEO.LONG_POSTAL_CODE
, AddressDPEO.ADDL_ADDRESS_ATTRIBUTE1
, AddressDPEO.ADDL_ADDRESS_ATTRIBUTE2
, AddressDPEO.ADDL_ADDRESS_ATTRIBUTE3
, AddressDPEO.ADDL_ADDRESS_ATTRIBUTE4
, AddressDPEO.ADDL_ADDRESS_ATTRIBUTE5
, LineLocation.START_DATE
, LineLocation.END_DATE
, LineLocation.ATTRIBUTE_CATEGORY
, LineLocation.ATTRIBUTE1
, LineLocation.ATTRIBUTE2
, LineLocation.ATTRIBUTE3
, LineLocation.ATTRIBUTE4
, LineLocation.ATTRIBUTE5
, LineLocation.ATTRIBUTE6
, LineLocation.ATTRIBUTE7
, LineLocation.ATTRIBUTE8
, LineLocation.ATTRIBUTE9
, LineLocation.ATTRIBUTE10
, LineLocation.ATTRIBUTE11
, LineLocation.ATTRIBUTE12
, LineLocation.ATTRIBUTE13
, LineLocation.ATTRIBUTE14
, LineLocation.ATTRIBUTE15
, LineLocation.ATTRIBUTE16
, LineLocation.ATTRIBUTE17
, LineLocation.ATTRIBUTE18
, LineLocation.ATTRIBUTE19
, LineLocation.ATTRIBUTE20
, LineLocation.ATTRIBUTE_DATE1
, LineLocation.ATTRIBUTE_DATE2
, LineLocation.ATTRIBUTE_DATE3
, LineLocation.ATTRIBUTE_DATE4
, LineLocation.ATTRIBUTE_DATE5
, LineLocation.ATTRIBUTE_DATE6
, LineLocation.ATTRIBUTE_DATE7
, LineLocation.ATTRIBUTE_DATE8
, LineLocation.ATTRIBUTE_DATE9
, LineLocation.ATTRIBUTE_DATE10
, LineLocation.ATTRIBUTE_TIMESTAMP1
, LineLocation.ATTRIBUTE_TIMESTAMP2
, LineLocation.ATTRIBUTE_TIMESTAMP3
, LineLocation.ATTRIBUTE_TIMESTAMP4
, LineLocation.ATTRIBUTE_TIMESTAMP5
, LineLocation.ATTRIBUTE_TIMESTAMP6
, LineLocation.ATTRIBUTE_TIMESTAMP7
, LineLocation.ATTRIBUTE_TIMESTAMP8
, LineLocation.ATTRIBUTE_TIMESTAMP9
, LineLocation.ATTRIBUTE_TIMESTAMP10
, LineLocation.ATTRIBUTE_NUMBER1
, LineLocation.ATTRIBUTE_NUMBER2
, LineLocation.ATTRIBUTE_NUMBER3
, LineLocation.ATTRIBUTE_NUMBER4
, LineLocation.ATTRIBUTE_NUMBER5
, LineLocation.ATTRIBUTE_NUMBER6
, LineLocation.ATTRIBUTE_NUMBER7
, LineLocation.ATTRIBUTE_NUMBER8
, LineLocation.ATTRIBUTE_NUMBER9
, LineLocation.ATTRIBUTE_NUMBER10
, LineLocation.GLOBAL_ATTRIBUTE_CATEGORY
, LineLocation.GLOBAL_ATTRIBUTE1
, LineLocation.GLOBAL_ATTRIBUTE2
, LineLocation.GLOBAL_ATTRIBUTE3
, LineLocation.GLOBAL_ATTRIBUTE4
, LineLocation.GLOBAL_ATTRIBUTE5
, LineLocation.GLOBAL_ATTRIBUTE6
, LineLocation.GLOBAL_ATTRIBUTE7
, LineLocation.GLOBAL_ATTRIBUTE8
, LineLocation.GLOBAL_ATTRIBUTE9
, LineLocation.GLOBAL_ATTRIBUTE10
, LineLocation.GLOBAL_ATTRIBUTE11
, LineLocation.GLOBAL_ATTRIBUTE12
, LineLocation.GLOBAL_ATTRIBUTE13
, LineLocation.GLOBAL_ATTRIBUTE14
, LineLocation.GLOBAL_ATTRIBUTE15
, LineLocation.GLOBAL_ATTRIBUTE16
, LineLocation.GLOBAL_ATTRIBUTE17
, LineLocation.GLOBAL_ATTRIBUTE18
, LineLocation.GLOBAL_ATTRIBUTE19
, LineLocation.GLOBAL_ATTRIBUTE20
, PO_BIP_HELPER.format_price(LineLocation.PRICE_OVERRIDE)                                                                                                                                                                                                                                                                                                                                                                                                                AS FormattedPriceOverride
, PO_BIP_HELPER.get_agr_attachments_line_loc(LineLocation.LINE_LOCATION_ID,LineLocation.PO_HEADER_ID)                                                                                                                                                                                                                                                                                                                                                                                                                AS Attachments
, PO_BIP_HELPER.get_formatted_address(AddressDPEO.ADDRESS_LINE_1,AddressDPEO.ADDRESS_LINE_2,AddressDPEO.ADDRESS_LINE_3,AddressDPEO.ADDRESS_LINE_4,AddressDPEO.TOWN_OR_CITY,AddressDPEO.POSTAL_CODE, AddressDPEO.REGION_1,AddressDPEO.REGION_2,AddressDPEO.REGION_3,AddressDPEO.FLOOR_NUMBER,AddressDPEO.BUILDING,AddressDPEO.COUNTRY,AddressDPEO.ADDL_ADDRESS_ATTRIBUTE1, AddressDPEO.ADDL_ADDRESS_ATTRIBUTE2,AddressDPEO.ADDL_ADDRESS_ATTRIBUTE3,AddressDPEO.ADDL_ADDRESS_ATTRIBUTE4,AddressDPEO.ADDL_ADDRESS_ATTRIBUTE5,'N') AS ShipToAddress
, po_bip_helper.get_text_attachment_data(LineLocation.LINE_LOCATION_ID,'PA','LINELOCATION')                                                                                                                                                                                                                                                                                                                                                                                                                AS TextAttachmentsContent
, Header.segment1
FROM
 PO_LINE_LOCATIONS_DRAFT_ALL LineLocation
, INV_UNITS_OF_MEASURE_VL    UnitOfMeasurePEO
, HR_LOCATIONS_ALL_F_VL      LocationDPEO
, PER_ADDRESSES_F            AddressDPEO
, PO_HEADERS_DRAFT_ALL       Header
WHERE
 LineLocation.ship_to_location_id = locationDPEO.location_id(+)
 AND TRUNC(SYSDATE) BETWEEN locationDPEO.effective_start_date(+) AND locationDPEO.effective_end_date(+)
 AND LineLocation.uom_code   = UnitOfMeasurePEO.uom_code(+)
 AND LocationDPEO.ADDRESS_ID = AddressDPEO.ADDRESS_ID(+)
 AND TRUNC(SYSDATE) BETWEEN AddressDPEO.EFFECTIVE_START_DATE(+) AND AddressDPEO.EFFECTIVE_END_DATE(+)
 AND LineLocation.PO_HEADER_ID = Header.PO_HEADER_ID
 -- and LineLocation.PO_LINE_ID=4737
ORDER BY
 LineLocation.SHIPMENT_NUM