-- ============================================================
-- REPORT  : Suppliers Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_TERMS_VL, EXM_CARDS, FND_CURRENCIES_VL, FND_LOOKUPS, FUN_ALL_BUSINESS_UNITS_V, HR_LOCATIONS_ALL_F_VL, HR_ORGANIZATION_V, HZ_ADDTNL_PARTY_NAMES, HZ_CONTACT_POINTS, HZ_LOCATIONS, HZ_PARTIES, IBY_CREDITCARD, PER_ADDRESSES_F, PER_DISPLAY_PHONES_V, PER_EMAIL_ADDRESSES, PER_ENTERPRISES, PER_PERSON_NAMES_F_V, PO_DOC_STYLE_HEADERS, PO_DOC_STYLE_LINES_VL, PO_HEADERS_ARCHIVE_ALL, PO_LOOKUP_CODES, PO_SYSTEM_PARAMETERS_ALL, PO_VERSIONS, PON_BIDDING_TERMS_VL, POZ_SUPPLIER_CONTACTS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, WSH_CARRIERS, XLE_ENTITY_PROFILES
-- PARAMS  : :PARAM_TEXT_ATTACHMENT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 112.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  Header.PO_HEADER_ID AS PoHeaderId
, Version.VERSION_ID  AS VersionId
, Header.SEGMENT1
, PO_BIP_HELPER.get_doc_revision_number(Version.CHANGE_ORDER_TYPE, Version.co_sequence, Header.po_header_id, Version.REVISION_NUM) AS RevisionNum
, Header.SIGNATURE_REQUIRED_FLAG                                                                                                   AS SignatureRequiredFlag
, PozSupplierSite.CUSTOMER_NUM
, Header.VENDOR_ORDER_NUM         AS VendorOrderNum
, Supplier.SEGMENT1               AS Segment11
, DocStyle.DISPLAY_NAME           AS DocumentStyle
, NVL(Version.CO_NUM,0)           AS CoNum
, Version.CHANGE_ORDER_DESC       AS ChangeOrderDesc
, Header.ACCEPTANCE_REQUIRED_FLAG AS AcceptanceRequiredFlag
, Header.ACCEPTANCE_DUE_DATE      AS AcceptanceDueDate
, CarrierPartyName.PARTY_NAME     AS PARTY_NAME1
, FobPoLookupPEO.MEANING
, FreightTermsPoLookupPEO.MEANING                                                                                                                                                                                                                                                                                                                                                                                                                AS DisplayedField3
, PaymentTermsHeader.NAME                                                                                                                                                                                                                                                                                                                                                                                                                AS Name3
, Header.PAY_ON_CODE                                                                                                                                                                                                                                                                                                                                                                                                                AS PayOnCode
, Terms.BODY                                                                                                                                                                                                                                                                                                                                                                                                                AS Body
, Terms.ENABLED_FLAG                                                                                                                                                                                                                                                                                                                                                                                                                AS TermsAndConditionsEnabledFlag
, Header.AMOUNT_LIMIT                                                                                                                                                                                                                                                                                                                                                                                                                AS AmountLimit
, Header.MIN_RELEASE_AMOUNT                                                                                                                                                                                                                                                                                                                                                                                                                AS MinReleaseAmount
, Header.PRICE_UPDATE_TOLERANCE                                                                                                                                                                                                                                                                                                                                                                                                                AS PriceUpdateTolerance
, PersonName.DISPLAY_NAME                                                                                                                                                                                                                                                                                                                                                                                                                AS DisplayName1
, PersonEmailAddress.EMAIL_ADDRESS                                                                                                                                                                                                                                                                                                                                                                                                                AS EmailAddress1
, PersonPhone.DISPLAY_PHONE_NUMBER                                                                                                                                                                                                                                                                                                                                                                                                                AS DisplayPhoneNumber
, PersonFaxPhone.DISPLAY_PHONE_NUMBER                                                                                                                                                                                                                                                                                                                                                                                                                AS DisplayPhoneNumber1
, SupplierContactPartyName.PARTY_NAME                                                                                                                                                                                                                                                                                                                                                                                                                AS PARTY_NAME2
, PO_BIP_HELPER.get_supplier_contact_info(Header.VENDOR_CONTACT_ID,'EMAIL',NULL)                                                                                                                                                                                                                                                                                                                                                                                                                AS EMAIL_ADDRESS6
, ProcurementBu.BU_NAME                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcurementBuName
, ProcBuAddress.ADDRESS_LINE_1                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuAddressLine1
, ProcBuAddress.ADDRESS_LINE_2                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuAddressLine2
, ProcBuAddress.ADDRESS_LINE_3                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuAddressLine3
, ProcBuAddress.ADDRESS_LINE_4                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuAddressLine4
, ProcBuAddress.BUILDING                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuBuilding
, ProcBuAddress.FLOOR_NUMBER                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuFloorNumber
, ProcBuAddress.TOWN_OR_CITY                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuTownOrCity
, ProcBuAddress.REGION_1                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuRegion1
, ProcBuAddress.REGION_2                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuRegion2
, ProcBuAddress.REGION_3                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuRegion3
, ProcBuAddress.COUNTRY                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuCountry
, ProcBuAddress.POSTAL_CODE                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuPostalCode
, ProcBuAddress.LONG_POSTAL_CODE                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuLongPostalCode
, ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE1                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuAddlAddressAttribute1
, ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE2                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuAddlAddressAttribute2
, ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE3                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuAddlAddressAttribute3
, ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE4                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuAddlAddressAttribute4
, ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE5                                                                                                                                                                                                                                                                                                                                                                                                                AS ProcBuAddlAddressAttribute5
, SupplierPartyName.PARTY_NAME                                                                                                                                                                                                                                                                                                                                                                                                                AS PartyName2
, SupplierLocation.ADDRESS1                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteAddress1
, SupplierLocation.ADDRESS2                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteAddress2
, SupplierLocation.ADDRESS3                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteAddress3
, SupplierLocation.ADDRESS4                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteAddress4
, SupplierLocation.BUILDING                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteBuilding
, SupplierLocation.FLOOR_NUMBER                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteFloorNumber
, SupplierLocation.CITY                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteCity
, SupplierLocation.COUNTY                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteCounty
, SupplierLocation.PROVINCE                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteProvince
, SupplierLocation.STATE                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteState
, SupplierLocation.COUNTRY                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSiteCountry
, SupplierLocation.POSTAL_CODE                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSitePostalCode
, SupplierLocation.POSTAL_PLUS4_CODE                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierSitePostalPlus4Code
, SupplierLocation.ADDR_ELEMENT_ATTRIBUTE1                                                                                                                                                                                                                                                                                                                                                                                                                AS SuppSiteAddrElementAttribute1
, SupplierLocation.ADDR_ELEMENT_ATTRIBUTE2                                                                                                                                                                                                                                                                                                                                                                                                                AS SuppSiteAddrElementAttribute2
, SupplierLocation.ADDR_ELEMENT_ATTRIBUTE3                                                                                                                                                                                                                                                                                                                                                                                                                AS SuppSiteAddrElementAttribute3
, SupplierLocation.ADDR_ELEMENT_ATTRIBUTE4                                                                                                                                                                                                                                                                                                                                                                                                                AS SuppSiteAddrElementAttribute4
, SupplierLocation.ADDR_ELEMENT_ATTRIBUTE5                                                                                                                                                                                                                                                                                                                                                                                                                AS SuppSiteAddrElementAttribute5
, Header.TYPE_LOOKUP_CODE                                                                                                                                                                                                                                                                                                                                                                                                                AS TypeLookupCode
, Version.CHANGE_ORDER_STATUS                                                                                                                                                                                                                                                                                                                                                                                                                AS ChangeOrderStatus
, Header.CURRENCY_CODE                                                                                                                                                                                                                                                                                                                                                                                                                AS CurrencyCode
, Currency.NAME                                                                                                                                                                                                                                                                                                                                                                                                                AS Name4
, Header.CANCEL_FLAG                                                                                                                                                                                                                                                                                                                                                                                                                AS CancelFlag
, Version.CO_CANCELED_FLAG                                                                                                                                                                                                                                                                                                                                                                                                                AS CoCanceledFlag
, Header.CONFIRMING_ORDER_FLAG                                                                                                                                                                                                                                                                                                                                                                                                                AS ConfirmingOrderFlag
, Header.CONTERMS_EXIST_FLAG                                                                                                                                                                                                                                                                                                                                                                                                                AS ContermsExistFlag
, Header.DOCUMENT_CREATION_METHOD                                                                                                                                                                                                                                                                                                                                                                                                                AS DocumentCreationMethod
, Header.CREATION_DATE                                                                                                                                                                                                                                                                                                                                                                                                                AS CreationDate
, Header.START_DATE                                                                                                                                                                                                                                                                                                                                                                                                                AS StartDate
, Header.END_DATE                                                                                                                                                                                                                                                                                                                                                                                                                AS EndDate
, Header.COMMENTS                                                                                                                                                                                                                                                                                                                                                                                                                AS Comments
, Header.NOTE_TO_AUTHORIZER                                                                                                                                                                                                                                                                                                                                                                                                                AS NoteToAuthorizer
, Header.NOTE_TO_VENDOR                                                                                                                                                                                                                                                                                                                                                                                                                AS NoteToVendor
, Header.NOTE_TO_RECEIVER                                                                                                                                                                                                                                                                                                                                                                                                                AS NoteToReceiver
, Header.ATTRIBUTE_CATEGORY                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeCategory
, Header.ATTRIBUTE1                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute1
, Header.ATTRIBUTE2                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute2
, Header.ATTRIBUTE3                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute3
, Header.ATTRIBUTE4                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute4
, Header.ATTRIBUTE5                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute5
, Header.ATTRIBUTE6                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute6
, Header.ATTRIBUTE7                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute7
, Header.ATTRIBUTE8                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute8
, Header.ATTRIBUTE9                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute9
, Header.ATTRIBUTE10                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute10
, Header.ATTRIBUTE11                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute11
, Header.ATTRIBUTE12                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute12
, Header.ATTRIBUTE13                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute13
, Header.ATTRIBUTE14                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute14
, Header.ATTRIBUTE15                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute15
, Header.ATTRIBUTE16                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute16
, Header.ATTRIBUTE17                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute17
, Header.ATTRIBUTE18                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute18
, Header.ATTRIBUTE19                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute19
, Header.ATTRIBUTE20                                                                                                                                                                                                                                                                                                                                                                                                                AS Attribute20
, Header.ATTRIBUTE_DATE1                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate1
, Header.ATTRIBUTE_DATE2                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate2
, Header.ATTRIBUTE_DATE3                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate3
, Header.ATTRIBUTE_DATE4                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate4
, Header.ATTRIBUTE_DATE5                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate5
, Header.ATTRIBUTE_DATE6                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate6
, Header.ATTRIBUTE_DATE7                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate7
, Header.ATTRIBUTE_DATE8                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate8
, Header.ATTRIBUTE_DATE9                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate9
, Header.ATTRIBUTE_DATE10                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeDate10
, Header.ATTRIBUTE_TIMESTAMP1                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp1
, Header.ATTRIBUTE_TIMESTAMP2                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp2
, Header.ATTRIBUTE_TIMESTAMP3                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp3
, Header.ATTRIBUTE_TIMESTAMP4                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp4
, Header.ATTRIBUTE_TIMESTAMP5                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp5
, Header.ATTRIBUTE_TIMESTAMP6                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp6
, Header.ATTRIBUTE_TIMESTAMP7                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp7
, Header.ATTRIBUTE_TIMESTAMP8                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp8
, Header.ATTRIBUTE_TIMESTAMP9                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp9
, Header.ATTRIBUTE_TIMESTAMP10                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeTimestamp10
, Header.ATTRIBUTE_NUMBER1                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber1
, Header.ATTRIBUTE_NUMBER2                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber2
, Header.ATTRIBUTE_NUMBER3                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber3
, Header.ATTRIBUTE_NUMBER4                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber4
, Header.ATTRIBUTE_NUMBER5                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber5
, Header.ATTRIBUTE_NUMBER6                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber6
, Header.ATTRIBUTE_NUMBER7                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber7
, Header.ATTRIBUTE_NUMBER8                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber8
, Header.ATTRIBUTE_NUMBER9                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber9
, Header.ATTRIBUTE_NUMBER10                                                                                                                                                                                                                                                                                                                                                                                                                AS AttributeNumber10
, Header.GLOBAL_ATTRIBUTE_CATEGORY                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttributeCategory
, Header.GLOBAL_ATTRIBUTE1                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute1
, Header.GLOBAL_ATTRIBUTE2                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute2
, Header.GLOBAL_ATTRIBUTE3                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute3
, Header.GLOBAL_ATTRIBUTE4                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute4
, Header.GLOBAL_ATTRIBUTE5                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute5
, Header.GLOBAL_ATTRIBUTE6                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute6
, Header.GLOBAL_ATTRIBUTE7                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute7
, Header.GLOBAL_ATTRIBUTE8                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute8
, Header.GLOBAL_ATTRIBUTE9                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute9
, Header.GLOBAL_ATTRIBUTE10                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute10
, Header.GLOBAL_ATTRIBUTE11                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute11
, Header.GLOBAL_ATTRIBUTE12                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute12
, Header.GLOBAL_ATTRIBUTE13                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute13
, Header.GLOBAL_ATTRIBUTE14                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute14
, Header.GLOBAL_ATTRIBUTE15                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute15
, Header.GLOBAL_ATTRIBUTE16                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute16
, Header.GLOBAL_ATTRIBUTE17                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute17
, Header.GLOBAL_ATTRIBUTE18                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute18
, Header.GLOBAL_ATTRIBUTE19                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute19
, Header.GLOBAL_ATTRIBUTE20                                                                                                                                                                                                                                                                                                                                                                                                                AS GlobalAttribute20
, Header.BLANKET_TOTAL_AMOUNT                                                                                                                                                                                                                                                                                                                                                                                                                AS BlanketTotalAmount
, Version.CO_SEQUENCE                                                                                                                                                                                                                                                                                                                                                                                                                AS HeaderCoSequence
, PurchasingDocumentStyleHeade1.CONSIGNED_ITEMS_FLAG                                                                                                                                                                                                                                                                                                                                                                                                                AS IsAgreementConsigned
, Header.AGING_ONSET_POINT                                                                                                                                                                                                                                                                                                                                                                                                                AS AgingOnsetPoint
, Header.AGING_PERIOD_DAYS                                                                                                                                                                                                                                                                                                                                                                                                                AS AgingPeriodDays
, AgingOnsetLookupPEO.MEANING                                                                                                                                                                                                                                                                                                                                                                                                                AS AgingOnsetPointValue
, ConsumpAdvFrqLookupPEO.MEANING                                                                                                                                                                                                                                                                                                                                                                                                                AS ConsumptionAdviceFreqValue
, ConsumpAdvSumLookupPEO.MEANING                                                                                                                                                                                                                                                                                                                                                                                                                AS ConsumptionAdviceSummValue
, Header.PAY_ON_USE_FLAG                                                                                                                                                                                                                                                                                                                                                                                                                AS PayOnUseCode
, PayOnUseLookup.DISPLAYED_FIELD                                                                                                                                                                                                                                                                                                                                                                                                                AS PayOnUseValue
, AdditionalPartyNamePEO.PARTY_NAME                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierAlternateName
, Version.PO_HEADER_ID                                                                                                                                                                                                                                                                                                                                                                                                                AS PoHeaderId1
, Header.BUYER_MANAGED_TRANSPORT_FLAG                                                                                                                                                                                                                                                                                                                                                                                                                AS BuyerManagedTransportation
, PO_BIP_HELPER.get_blanket_amount_display(Header.BLANKET_TOTAL_AMOUNT,Header.CURRENCY_CODE,Header.AGING_PERIOD_DAYS)                                                                                                                                                                                                                                                                                                                                                                                                                AS BlanketTotalAmountDisplay
, PO_BIP_HELPER.get_formatted_display(Header.MIN_RELEASE_AMOUNT)                                                                                                                                                                                                                                                                                                                                                                                                                AS MinReleaseAmountDisplay
, PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID                                                                                                                                                                                                                                                                                                                                                                                                                AS DefaultInvOrgId
, PO_BIP_HELPER.get_supplier_contact_info(Header.VENDOR_CONTACT_ID,'PHONE','GEN')                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierContactPhone
, PO_BIP_HELPER.get_supplier_contact_info(Header.VENDOR_CONTACT_ID,'PHONE','FAX')                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierContactFax
, TO_CHAR(FirstVersion.DOCUMENT_DATE,'DD-MON-YYYY')                                                                                                                                                                                                                                                                                                                                                                                                                AS OrderDateDisplay
, TO_CHAR(Version.DOCUMENT_DATE,'DD-MON-YYYY')                                                                                                                                                                                                                                                                                                                                                                                                                AS ChangeOrderDateDisplay
, TO_CHAR(Version.CREATION_DATE,'DD-MON-YYYY')                                                                                                                                                                                                                                                                                                                                                                                                                AS VersionDateDisplay
, PO_BIP_HELPER.get_shipping_method(CarrierPartyName.PARTY_NAME,ModeOfTransportLookupPEO.MEANING,ServiceLevelLookupPEO.MEANING)                                                                                                                                                                                                                                                                                                                                                                                                                AS ShippingMethod
, PurchasingSystemParameterPEO.MAX_LINES_ON_PDF                                                                                                                                                                                                                                                                                                                                                                                                                AS MaxLinesInPdf
, PO_BIP_HELPER.get_no_of_lines(Version.CHANGE_ORDER_STATUS,Header.PO_HEADER_ID,Version.CO_SEQUENCE)                                                                                                                                                                                                                                                                                                                                                                                                                AS NoOfLines
, PO_BIP_HELPER.get_formatted_address(ProcBuAddress.ADDRESS_LINE_1,ProcBuAddress.ADDRESS_LINE_2,ProcBuAddress.ADDRESS_LINE_3,ProcBuAddress.ADDRESS_LINE_4,ProcBuAddress.TOWN_OR_CITY,ProcBuAddress.POSTAL_CODE, ProcBuAddress.REGION_1,ProcBuAddress.REGION_2,ProcBuAddress.REGION_3,ProcBuAddress.FLOOR_NUMBER,ProcBuAddress.BUILDING,ProcBuAddress.COUNTRY,ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE1, ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE2,ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE3,ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE4,ProcBuAddress.ADDL_ADDRESS_ATTRIBUTE5,'N') AS ProcBuAddress
, PO_BIP_HELPER.get_formatted_address(ShipToAddress.ADDRESS_LINE_1,ShipToAddress.ADDRESS_LINE_2,ShipToAddress.ADDRESS_LINE_3,ShipToAddress.ADDRESS_LINE_4,ShipToAddress.TOWN_OR_CITY,ShipToAddress.POSTAL_CODE, ShipToAddress.REGION_1,ShipToAddress.REGION_2,ShipToAddress.REGION_3,ShipToAddress.FLOOR_NUMBER,ShipToAddress.BUILDING,ShipToAddress.COUNTRY,ShipToAddress.ADDL_ADDRESS_ATTRIBUTE1, ShipToAddress.ADDL_ADDRESS_ATTRIBUTE2,ShipToAddress.ADDL_ADDRESS_ATTRIBUTE3,ShipToAddress.ADDL_ADDRESS_ATTRIBUTE4,ShipToAddress.ADDL_ADDRESS_ATTRIBUTE5,'N') AS ShipToAddress
, PO_BIP_HELPER.get_formatted_supplier_address(SupplierLocation.LOCATION_ID)                                                                                                                                                                                                                                                                                                                                                                                                                AS SupplierAddress
, PO_BIP_HELPER.get_agr_attachments_header(Header.PO_HEADER_ID,Version.VERSION_ID,PozSupplierSite.VENDOR_SITE_ID)                                                                                                                                                                                                                                                                                                                                                                                                                AS Attachments
, PO_BIP_HELPER.set_attachment_content(:param_text_attachment)                                                                                                                                                                                                                                                                                                                                                                                                                AS AttachmentData
, PO_BIP_HELPER.get_text_attachment_data(Header.PO_HEADER_ID,'PA','HEADER')                                                                                                                                                                                                                                                                                                                                                                                                                AS TextAttachmentsContent
, PerEnterprise.NAME                                                                                                                                                                                                                                                                                                                                                                                                                AS EnterpriseName
, NVL(ProcBuLegalEntity.NAME,InventoryOrgLegalEntity.NAME)                                                                                                                                                                                                                                                                                                                                                                                                                AS PrimaryLegalEntity
, PozSupplierSite.VENDOR_SITE_CODE                                                                                                                                                                                                                                                                                                                                                                                                                AS VendorSiteCode
  ----------
, Supplier.VENDOR_TYPE_LOOKUP_CODE as Supplier_Type
FROM
  PO_HEADERS_ARCHIVE_ALL   Header
, PO_LOOKUP_CODES          CommunicationPoLookupPEO
, PO_LOOKUP_CODES          AcceptanceReqPoLookupPEO
, FND_LOOKUPS              FobPoLookupPEO
, FND_LOOKUPS              FreightTermsPoLookupPEO
, POZ_SUPPLIERS            Supplier
, POZ_SUPPLIER_SITES_ALL_M PozSupplierSite
, POZ_SUPPLIER_CONTACTS    SupplierContact
, WSH_CARRIERS             Carrier
, HR_LOCATIONS_ALL_F_VL    BillToLoc
, HR_LOCATIONS_ALL_F_VL    ShipToLoc
, AP_TERMS_VL              PaymentTermsHeader
, FUN_ALL_BUSINESS_UNITS_V ProcurementBu
, FUN_ALL_BUSINESS_UNITS_V RequisitionBu
, HZ_PARTIES               SupplierContactPartyName
, HZ_PARTIES               CarrierPartyName
, HZ_PARTIES               SupplierPartyName
, PO_DOC_STYLE_LINES_VL    DocStyle
, PER_PERSON_NAMES_F_V     PersonName
, PO_VERSIONS              Version
, PER_EMAIL_ADDRESSES      PersonEmailAddress
, PER_DISPLAY_PHONES_V     PersonPhone
, PER_DISPLAY_PHONES_V     PersonFaxPhone
, HR_LOCATIONS_ALL_F_VL    ProcBuLocation
, PER_ADDRESSES_F          BillToAddress
, PER_ADDRESSES_F          ShipToAddress
, PER_ADDRESSES_F          ProcBuAddress
, PO_VERSIONS              FirstVersion
, PON_BIDDING_TERMS_VL     Terms
, FND_CURRENCIES_VL        Currency
, EXM_CARDS                CardPEO
, IBY_CREDITCARD           IbyCreditcard
, HZ_LOCATIONS             SupplierLocation
, HZ_CONTACT_POINTS        SupplierEmail
, HZ_CONTACT_POINTS        SupplierPhone
, HZ_CONTACT_POINTS        SupplierFax
, FND_LOOKUPS              AgingOnsetLookupPEO
, FND_LOOKUPS              ConsumpAdvSumLookupPEO
, FND_LOOKUPS              ConsumpAdvFrqLookupPEO
, PO_DOC_STYLE_HEADERS     PurchasingDocumentStyleHeade1
, PO_LOOKUP_CODES          PayOnUseLookup
, FND_LOOKUPS              ModeOfTransportLookupPEO
, FND_LOOKUPS              ServiceLevelLookupPEO
, PO_SYSTEM_PARAMETERS_ALL PurchasingSystemParameterPEO
, HZ_ADDTNL_PARTY_NAMES    AdditionalPartyNamePEO
, PER_ENTERPRISES          PerEnterprise
, HR_ORGANIZATION_V        InventoryOrg
, XLE_ENTITY_PROFILES      ProcBuLegalEntity
, XLE_ENTITY_PROFILES      InventoryOrgLegalEntity
WHERE
  Header.PRC_BU_ID = ProcurementBu.BU_ID
  AND
  (
    Header.REQ_BU_ID = RequisitionBu.BU_ID(+)
  )
  AND
  (
    PurchasingSystemParameterPEO.PRC_BU_ID = ProcurementBu.BU_ID
  )
  AND
  (
    Header.AGENT_ID = PersonName.PERSON_ID(+)
    AND TRUNC(SYSDATE) BETWEEN PersonName.EFFECTIVE_START_DATE(+) AND PersonName.EFFECTIVE_END_DATE(+)
  )
  AND
  (
    Header.SHIP_TO_LOCATION_ID = ShipToLoc.LOCATION_ID(+)
    AND TRUNC(SYSDATE) BETWEEN ShipToLoc.EFFECTIVE_START_DATE(+) AND ShipToLoc.EFFECTIVE_END_DATE(+)
  )
  AND
  (
    Header.BILL_TO_LOCATION_ID = BillToLoc.LOCATION_ID(+)
    AND TRUNC(SYSDATE) BETWEEN BillToLoc.EFFECTIVE_START_DATE(+) AND BillToLoc.EFFECTIVE_END_DATE(+)
  )
  AND
  (
    Header.TERMS_ID        = PaymentTermsHeader.TERM_ID(+)
    AND Header.CARRIER_ID  = Carrier.CARRIER_ID(+)
    AND Carrier.CARRIER_ID = CarrierPartyName.PARTY_ID(+)
  )
  AND
  (
    Header.MODE_OF_TRANSPORT                    = ModeOftransportLookupPEO.lookup_code(+)
    AND ModeOftransportLookupPEO.lookup_type(+) = 'WSH_MODE_OF_TRANSPORT'
  )
  AND
  (
    Header.SERVICE_LEVEL                     = ServiceLevelLookupPEO.lookup_code(+)
    AND ServiceLevelLookupPEO.lookup_type(+) = 'WSH_SERVICE_LEVELS'
  )
  AND
  (
    Header.supplier_notif_method                = CommunicationPoLookupPEO.lookup_code(+)
    AND CommunicationPoLookupPEO.lookup_type(+) = 'DOCUMENT_COMMUNICATION_METHOD'
  )
  AND
  (
    Header.Acceptance_Required_Flag             = AcceptanceReqPoLookupPEO.lookup_code(+)
    AND AcceptanceReqPoLookupPEO.lookup_type(+) = 'ACCEPTANCE_REQUIRED'
  )
  AND
  (
    Header.freight_terms_lookup_code           = FreightTermsPoLookupPEO.lookup_code(+)
    AND FreightTermsPoLookupPEO.lookup_type(+) = 'FREIGHT TERMS'
  )
  AND
  (
    Header.fob_lookup_code            = FobPoLookupPEO.lookup_code(+)
    AND FobPoLookupPEO.lookup_type(+) = 'FOB'
  )
  AND
  (
    Header.style_id             = DocStyle.STYLE_ID
    AND Header.TYPE_LOOKUP_CODE = DocStyle.DOCUMENT_SUBTYPE
  )
  AND
  (
    Header.TYPE_LOOKUP_CODE    = 'BLANKET'
    OR Header.TYPE_LOOKUP_CODE = 'CONTRACT'
  )
  AND
  (
    Header.AGENT_ID                      = PersonEmailAddress.PERSON_ID(+)
    AND PersonEmailAddress.EMAIL_TYPE(+) ='W1'
    AND Header.AGENT_ID                  = PersonPhone.PERSON_ID(+)
    AND PersonPhone.PHONE_TYPE(+)        ='W1'
    AND Header.AGENT_ID                  = PersonFaxPhone.PERSON_ID(+)
    AND PersonFaxPhone.PHONE_TYPE(+)     ='WF'
  )
  AND
  (
    ProcurementBu.LOCATION_ID = ProcBuLocation.LOCATION_ID(+)
    AND TRUNC(SYSDATE) BETWEEN ProcBuLocation.EFFECTIVE_START_DATE(+) AND ProcBuLocation.EFFECTIVE_END_DATE(+)
  )
  AND
  (
    BillToLoc.ADDRESS_ID = BillToAddress.ADDRESS_ID(+)
    AND TRUNC(SYSDATE) BETWEEN BillToAddress.EFFECTIVE_START_DATE(+) AND BillToAddress.EFFECTIVE_END_DATE(+)
  )
  AND
  (
    ShipToLoc.ADDRESS_ID = ShipToAddress.ADDRESS_ID(+)
    AND TRUNC(SYSDATE) BETWEEN ShipToAddress.EFFECTIVE_START_DATE(+) AND ShipToAddress.EFFECTIVE_END_DATE(+)
  )
  AND
  (
    ProcBuLocation.ADDRESS_ID = ProcBuAddress.ADDRESS_ID(+)
    AND TRUNC(SYSDATE) BETWEEN ProcBuAddress.EFFECTIVE_START_DATE(+) AND ProcBuAddress.EFFECTIVE_END_DATE(+)
  )
  AND
  (
    ProcurementBu.BUSINESS_GROUP_ID = PerEnterprise.ORGANIZATION_ID(+)
    AND TRUNC(SYSDATE) BETWEEN PerEnterprise.EFFECTIVE_START_DATE(+) AND PerEnterprise.EFFECTIVE_END_DATE(+)
  )
  AND
  (
    InventoryOrg.ORGANIZATION_ID = PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID(+)
    AND TRUNC(SYSDATE) BETWEEN InventoryOrg.EFFECTIVE_START_DATE(+) AND InventoryOrg.EFFECTIVE_END_DATE(+)
  )
  AND
  (
    ProcurementBu.LEGAL_ENTITY_ID = ProcBuLegalEntity.LEGAL_ENTITY_ID(+)
  )
  AND
  (
    InventoryOrg.LEGAL_ENTITY_ID = InventoryOrgLegalEntity.LEGAL_ENTITY_ID(+)
  )
  AND
  (
    Header.FROM_CO_SEQ  <= Version.CO_SEQUENCE
    AND Header.TO_CO_SEQ > Version.CO_SEQUENCE
  )
  AND
  (
    Header.PO_HEADER_ID          = FirstVersion.PO_HEADER_ID
    AND FirstVersion.CO_SEQUENCE = 0
  )
  AND
  (
    Header.PRC_BU_ID            = Terms.PRC_BU_ID(+)
    AND Terms.APPLICATION_ID(+) = 201
  )
  AND
  (
    Header.CURRENCY_CODE = Currency.CURRENCY_CODE(+)
  )
  AND
  (
    Header.PCARD_ID               = CardPEO.CARD_ID(+)
    AND CardPEO.CARD_REFERENCE_ID = IbyCreditCard.INSTRID(+)
  )
  AND
  (
    Header.VENDOR_ID          = Supplier.VENDOR_ID(+)
    AND Supplier.PARTY_ID     = SupplierPartyName.PARTY_ID(+)
    AND Header.VENDOR_SITE_ID = PozSupplierSite.VENDOR_SITE_ID(+)
  )
  AND
  (
    Header.VENDOR_CONTACT_ID         = SupplierContact.VENDOR_CONTACT_ID(+)
    AND SupplierContact.PER_PARTY_ID = SupplierContactPartyName.PARTY_ID(+)
  )
  AND PozSupplierSite.LOCATION_ID         = SupplierLocation.LOCATION_ID(+)
  AND SupplierPhone.OWNER_TABLE_ID(+)     = PozSupplierSite.PARTY_SITE_ID
  AND SupplierPhone.OWNER_TABLE_NAME(+)   = 'HZ_PARTY_SITES'
  AND SupplierPhone.STATUS(+)             = 'A'
  AND SupplierPhone.CONTACT_POINT_TYPE(+) = 'PHONE'
  AND SupplierPhone.PHONE_LINE_TYPE (+)   = 'GEN'
  AND SupplierFax.OWNER_TABLE_ID(+)       = PozSupplierSite.PARTY_SITE_ID
  AND SupplierFax.OWNER_TABLE_NAME(+)     = 'HZ_PARTY_SITES'
  AND SupplierFax.STATUS(+)               = 'A'
  AND SupplierFax.CONTACT_POINT_TYPE(+)   = 'PHONE'
  AND SupplierFax.PHONE_LINE_TYPE (+)     = 'FAX'
  AND SupplierEmail.OWNER_TABLE_ID(+)     = PozSupplierSite.PARTY_SITE_ID
  AND SupplierEmail.OWNER_TABLE_NAME(+)   = 'HZ_PARTY_SITES'
  AND SupplierEmail.STATUS(+)             = 'A'
  AND SupplierEmail.CONTACT_POINT_TYPE(+) = 'EMAIL'
  AND SupplierEmail.PRIMARY_FLAG(+)       = 'Y'
  AND
  (
    PurchasingDocumentStyleHeade1.STYLE_ID(+) = Header.STYLE_ID
  )
  AND
  (
    Header.AGING_ONSET_POINT               = AgingOnsetLookupPEO.lookup_code(+)
    AND AgingOnsetLookupPEO.lookup_type(+) = 'AGING_ONSET_POINT'
  )
  AND
  (
    Header.CONSUMPTION_ADVICE_SUMMARY         = ConsumpAdvSumLookupPEO.lookup_code(+)
    AND ConsumpAdvSumLookupPEO.lookup_type(+) = 'CONSUMPTION_ADVICE_SUMMARY'
  )
  AND
  (
    Header.CONSUMPTION_ADVICE_FREQUENCY       = ConsumpAdvFrqLookupPEO.lookup_code(+)
    AND ConsumpAdvFrqLookupPEO.lookup_type(+) = 'CONSUMPTION_ADVICE_FREQUENCY'
  )
  AND
  (
    Header.PAY_ON_USE_FLAG            = PayOnUseLookup.lookup_code(+)
    AND PayOnUseLookup.lookup_type(+) = 'YES_NO'
  )
  AND AdditionalPartyNamePEO.PARTY_NAME_TYPE(+) = 'PHONETIC'
  AND AdditionalPartyNamePEO.status_flag(+)     = 'A'
  AND AdditionalPartyNamePEO.PARTY_ID(+)        = Supplier.PARTY_ID
  AND rownum                                    = 1
ORDER BY
  Terms.VERSION_NUM DESC