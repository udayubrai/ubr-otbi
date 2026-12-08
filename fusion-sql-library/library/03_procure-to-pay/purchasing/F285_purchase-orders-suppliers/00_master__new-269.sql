-- ============================================================
-- REPORT  : Purchase Orders Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_BV, INV_UNITS_OF_MEASURE_VL, PO_DOC_STYLE_LINES_VL, PO_HAZARD_CLASSES_VL, PO_HEADERS_DRAFT_ALL, PO_LINE_TYPES_VL, PO_LINES_DRAFT_ALL, PO_LOOKUP_CODES, PO_SYSTEM_PARAMETERS_ALL, PO_UN_NUMBERS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 269.sql (last saved 2025-07-28)
-- FAMILY  : F285 (master)
-- TAGS    : purchase-orders, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH GTIN_Details AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_number1 sl_no
        , e.attribute_char1   GTIN_No
        , e.attribute_char2   pack_type
        , e.attribute_char3   base_item
        , e.attribute_number2 packaging_level
        , e.attribute_char4   cd_logic
        , e.attribute_number3 check_digit
        , e.attribute_number4 quantity
        , e.attribute_number5 height
        , e.attribute_number6 width
        , e.attribute_number7 LENGTH
        , e.attribute_char5   uom_for_dimension
        , e.attribute_number8 Unit_Volume
        , e.attribute_number9 Unit_Weight
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN UPPER( 'MD_GTIN_Dimensions' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Packaging_Attributes AS
  (
    SELECT *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1 FSC_Indicator
          -- , e.attribute_char2 Regional_Package_Type
          -- , e.attribute_char3 Consumer_Package_Type
        , e.attribute_char2 FSC_Claims
        , e.attribute_char7 MD_Piece_Count
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_PACKAGING_ATTRIBUTES' )
          AND implementation_date IS NOT NULL
          -- AND organization_id = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
SELECT
  PoLinesAll.PO_HEADER_ID                                                                                                                                     AS PoHeaderId
, PoLinesAll.LINE_NUM                                                                                                                                         AS LineNum
, ItemPEO.ITEM_NUMBER                                                                                                                                         AS ItemNumber
, PoLinesAll.ITEM_REVISION                                                                                                                                    AS ItemRevision
, PoLinesAll.ITEM_DESCRIPTION                                                                                                                                 AS ItemDescription
, PoLinesAll.VENDOR_PRODUCT_NUM                                                                                                                               AS VendorProductNum
, PoLineTypesVl.LINE_TYPE                                                                                                                                     AS LineType
, SourceHdr.SEGMENT1                                                                                                                                          AS Segment12
, PoLinesAll.SUPPLIER_PART_AUXID                                                                                                                              AS SupplierPartAuxid
, PoLinesAll.UOM_CODE                                                                                                                                         AS UomCode
, UnitOfMeasurePEO.UNIT_OF_MEASURE                                                                                                                            AS UnitOfMeasure
, PoLinesAll.QUANTITY_COMMITTED                                                                                                                               AS QuantityCommitted
, PoLinesAll.UNIT_PRICE                                                                                                                                       AS UnitPrice
, PoLinesAll.NOT_TO_EXCEED_PRICE                                                                                                                              AS NotToExceedPrice
, PoLinesAll.MIN_RELEASE_AMOUNT                                                                                                                               AS MinReleaseAmount
, PoLinesAll.COMMITTED_AMOUNT                                                                                                                                 AS CommittedAmount
, PoLinesAll.CANCEL_FLAG                                                                                                                                      AS CancelFlag
, PoLinesAll.ALLOW_PRICE_OVERRIDE_FLAG                                                                                                                        AS AllowPriceOverrideFlag
, PoLinesAll.PRICE_BREAK_LOOKUP_CODE                                                                                                                          AS PriceBreakLookupCode
, PurchasingUnNumberPEO.UN_NUMBER                                                                                                                             AS UnNumber
, PurchasingUnNumberPEO.DESCRIPTION                                                                                                                           AS Description
, PurchasingHazardClassPEO.HAZARD_CLASS                                                                                                                       AS HazardClass
, PoLinesAll.PURCHASE_BASIS                                                                                                                                   AS PurchaseBasis
, PoLinesAll.CANCEL_DATE                                                                                                                                      AS CancelDate
, TO_CHAR(PoLinesAll.EXPIRATION_DATE,'DD-MON-YYYY','nls_date_language=english')                                                                               AS ExpirationDate
, PoLinesAll.CANCEL_REASON                                                                                                                                    AS CancelReason
, PoLinesAll.NOTE_TO_VENDOR                                                                                                                                   AS NoteToVendor
, PoLinesAll.ATTRIBUTE_CATEGORY                                                                                                                               AS AttributeCategory
, PoLinesAll.ATTRIBUTE1                                                                                                                                       AS Attribute1
, PoLinesAll.ATTRIBUTE2                                                                                                                                       AS Attribute2
, PoLinesAll.ATTRIBUTE3                                                                                                                                       AS Attribute3
, PoLinesAll.ATTRIBUTE4                                                                                                                                       AS Attribute4
, PoLinesAll.ATTRIBUTE5                                                                                                                                       AS Attribute5
, PoLinesAll.ATTRIBUTE6                                                                                                                                       AS Attribute6
, PoLinesAll.ATTRIBUTE7                                                                                                                                       AS Attribute7
, PoLinesAll.ATTRIBUTE8                                                                                                                                       AS Attribute8
, PoLinesAll.ATTRIBUTE9                                                                                                                                       AS Attribute9
, PoLinesAll.ATTRIBUTE10                                                                                                                                      AS Attribute10
, PoLinesAll.ATTRIBUTE11                                                                                                                                      AS Attribute11
, PoLinesAll.ATTRIBUTE12                                                                                                                                      AS Attribute12
, PoLinesAll.ATTRIBUTE13                                                                                                                                      AS Attribute13
, PoLinesAll.ATTRIBUTE14                                                                                                                                      AS Attribute14
, PoLinesAll.ATTRIBUTE15                                                                                                                                      AS Attribute15
, PoLinesAll.ATTRIBUTE16                                                                                                                                      AS Attribute16
, PoLinesAll.ATTRIBUTE17                                                                                                                                      AS Attribute17
, PoLinesAll.ATTRIBUTE18                                                                                                                                      AS Attribute18
, PoLinesAll.ATTRIBUTE19                                                                                                                                      AS Attribute19
, PoLinesAll.ATTRIBUTE20                                                                                                                                      AS Attribute20
, PoLinesAll.ATTRIBUTE_DATE1                                                                                                                                  AS AttributeDate1
, PoLinesAll.ATTRIBUTE_DATE2                                                                                                                                  AS AttributeDate2
, PoLinesAll.ATTRIBUTE_DATE3                                                                                                                                  AS AttributeDate3
, PoLinesAll.ATTRIBUTE_DATE4                                                                                                                                  AS AttributeDate4
, PoLinesAll.ATTRIBUTE_DATE5                                                                                                                                  AS AttributeDate5
, PoLinesAll.ATTRIBUTE_DATE6                                                                                                                                  AS AttributeDate6
, PoLinesAll.ATTRIBUTE_DATE7                                                                                                                                  AS AttributeDate7
, PoLinesAll.ATTRIBUTE_DATE8                                                                                                                                  AS AttributeDate8
, PoLinesAll.ATTRIBUTE_DATE9                                                                                                                                  AS AttributeDate9
, PoLinesAll.ATTRIBUTE_DATE10                                                                                                                                 AS AttributeDate10
, PoLinesAll.ATTRIBUTE_TIMESTAMP1                                                                                                                             AS AttributeTimestamp1
, PoLinesAll.ATTRIBUTE_TIMESTAMP2                                                                                                                             AS AttributeTimestamp2
, PoLinesAll.ATTRIBUTE_TIMESTAMP3                                                                                                                             AS AttributeTimestamp3
, PoLinesAll.ATTRIBUTE_TIMESTAMP4                                                                                                                             AS AttributeTimestamp4
, PoLinesAll.ATTRIBUTE_TIMESTAMP5                                                                                                                             AS AttributeTimestamp5
, PoLinesAll.ATTRIBUTE_TIMESTAMP6                                                                                                                             AS AttributeTimestamp6
, PoLinesAll.ATTRIBUTE_TIMESTAMP7                                                                                                                             AS AttributeTimestamp7
, PoLinesAll.ATTRIBUTE_TIMESTAMP8                                                                                                                             AS AttributeTimestamp8
, PoLinesAll.ATTRIBUTE_TIMESTAMP9                                                                                                                             AS AttributeTimestamp9
, PoLinesAll.ATTRIBUTE_TIMESTAMP10                                                                                                                            AS AttributeTimestamp10
, PoLinesAll.ATTRIBUTE_NUMBER1                                                                                                                                AS AttributeNumber1
, PoLinesAll.ATTRIBUTE_NUMBER2                                                                                                                                AS AttributeNumber2
, PoLinesAll.ATTRIBUTE_NUMBER3                                                                                                                                AS AttributeNumber3
, PoLinesAll.ATTRIBUTE_NUMBER4                                                                                                                                AS AttributeNumber4
, PoLinesAll.ATTRIBUTE_NUMBER5                                                                                                                                AS AttributeNumber5
, PoLinesAll.ATTRIBUTE_NUMBER6                                                                                                                                AS AttributeNumber6
, PoLinesAll.ATTRIBUTE_NUMBER7                                                                                                                                AS AttributeNumber7
, PoLinesAll.ATTRIBUTE_NUMBER8                                                                                                                                AS AttributeNumber8
, PoLinesAll.ATTRIBUTE_NUMBER9                                                                                                                                AS AttributeNumber9
, PoLinesAll.ATTRIBUTE_NUMBER10                                                                                                                               AS AttributeNumber10
, PoLinesAll.GLOBAL_ATTRIBUTE_CATEGORY                                                                                                                        AS GlobalAttributeCategory
, PoLinesAll.GLOBAL_ATTRIBUTE1                                                                                                                                AS GlobalAttribute1
, PoLinesAll.GLOBAL_ATTRIBUTE2                                                                                                                                AS GlobalAttribute2
, PoLinesAll.GLOBAL_ATTRIBUTE3                                                                                                                                AS GlobalAttribute3
, PoLinesAll.GLOBAL_ATTRIBUTE4                                                                                                                                AS GlobalAttribute4
, PoLinesAll.GLOBAL_ATTRIBUTE5                                                                                                                                AS GlobalAttribute5
, PoLinesAll.GLOBAL_ATTRIBUTE6                                                                                                                                AS GlobalAttribute6
, PoLinesAll.GLOBAL_ATTRIBUTE7                                                                                                                                AS GlobalAttribute7
, PoLinesAll.GLOBAL_ATTRIBUTE8                                                                                                                                AS GlobalAttribute8
, PoLinesAll.GLOBAL_ATTRIBUTE9                                                                                                                                AS GlobalAttribute9
, PoLinesAll.GLOBAL_ATTRIBUTE10                                                                                                                               AS GlobalAttribute10
, PoLinesAll.GLOBAL_ATTRIBUTE11                                                                                                                               AS GlobalAttribute11
, PoLinesAll.GLOBAL_ATTRIBUTE12                                                                                                                               AS GlobalAttribute12
, PoLinesAll.GLOBAL_ATTRIBUTE13                                                                                                                               AS GlobalAttribute13
, PoLinesAll.GLOBAL_ATTRIBUTE14                                                                                                                               AS GlobalAttribute14
, PoLinesAll.GLOBAL_ATTRIBUTE15                                                                                                                               AS GlobalAttribute15
, PoLinesAll.GLOBAL_ATTRIBUTE16                                                                                                                               AS GlobalAttribute16
, PoLinesAll.GLOBAL_ATTRIBUTE17                                                                                                                               AS GlobalAttribute17
, PoLinesAll.GLOBAL_ATTRIBUTE18                                                                                                                               AS GlobalAttribute18
, PoLinesAll.GLOBAL_ATTRIBUTE19                                                                                                                               AS GlobalAttribute19
, PoLinesAll.GLOBAL_ATTRIBUTE20                                                                                                                               AS GlobalAttribute20
, SourceHdr.CREATED_LANGUAGE                                                                                                                                  AS CreatedLanguage
, PoLinesAll.PO_LINE_ID                                                                                                                                       AS PoLineId
, PoLinesAll.ORDER_TYPE_LOOKUP_CODE                                                                                                                           AS OrderTypeLookupCode
, PoLinesAll.SUPPLIER_PARENT_ITEM                                                                                                                             AS SupplierParentItem
, PoLinesAll.SUPPLIER_TOP_MODEL                                                                                                                               AS SupplierTopModel
, PoLinesAll.SUPPLIER_REF_NUMBER                                                                                                                              AS SupplierRefNumber
, PoLinesAll.CONSIGNMENT_LINE_FLAG                                                                                                                            AS IsLineConsigned
, PoLinesAll.AGING_PERIOD_DAYS                                                                                                                                AS AgingPeriodDays
, PO_BIP_HELPER.get_config_item_num(PoLinesAll.PARENT_ITEM_ID,ItemPEO.ORGANIZATION_ID)                                                                        AS ParentItemNumber
, PO_BIP_HELPER.get_config_item_num(PoLinesAll.TOP_MODEL_ID,ItemPEO.ORGANIZATION_ID)                                                                          AS TopModelItemNumber
, PO_BIP_HELPER.get_agr_amount_display(PoLinesAll.ORDER_TYPE_LOOKUP_CODE,PoLinesAll.QUANTITY,PoLinesAll.UNIT_PRICE,PoLinesAll.AMOUNT,SourceHdr.CURRENCY_CODE) AS AmountDisplay
, PO_BIP_HELPER.format_price(PoLinesAll.NOT_TO_EXCEED_PRICE)                                                                                                  AS FormattedNotToExceedPrice
, PO_BIP_HELPER.format_price(PoLinesAll.LIST_PRICE_PER_UNIT)                                                                                                  AS FormattedListPricePerUnit
, PO_BIP_HELPER.format_price(PoLinesAll.UNIT_PRICE)                                                                                                           AS getFormattedUnitPrice
, PO_BIP_HELPER.format_price(PoLinesAll.MARKET_PRICE)                                                                                                         AS FormattedMarketPrice
, PO_BIP_HELPER.format_price(PoLinesAll.BASE_UNIT_PRICE)                                                                                                      AS FormattedBaseUnitPrice
, PO_BIP_HELPER.is_aging_period_days_mod(PoLinesAll.AGING_PERIOD_DAYS)                                                                                        AS IsAgingPeriodDaysModified
, PO_BIP_HELPER.is_aging_period_days_mod(PoLinesAll.AGING_PERIOD_DAYS)                                                                                        AS IsConsignmentTermsModified
, PO_BIP_HELPER.get_agr_attachments_lines(PoLinesAll.PO_HEADER_ID,PoLinesAll.PO_LINE_ID,ItemPEO.INVENTORY_ITEM_ID,ItemPEO.ORGANIZATION_ID)                    AS Attachments
, NVL(ItemPEO.ORGANIZATION_ID,PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID)                                                                         AS OrgId
, PO_BIP_HELPER.get_text_attachment_data(PoLinesAll.PO_LINE_ID,'PA','LINE')                                                                                   AS TextAttachmentsContent
  --------------ADDED Item_id ON 03-MAR-22 GTIN on 7 Mar-22 style_item on 8-Mar-22----------
, PoLinesAll.ITEM_ID
, GTIN_Details.GTIN_No GTIN
, (
    SELECT
      esibs.item_number
    FROM
      egp_system_items_b esibs
    WHERE
      ItemPEO.style_item_id       = esibs.inventory_item_id
      AND ItemPEO.organization_id = esibs.organization_id
      --FETCH FIRST 1 rows only  	
  )
  Style_item
, Packaging_Attributes.FSC_Indicator
, Packaging_Attributes.FSC_Claims
, SourceHdr.segment1||
  '.'               ||
    PoLinesAll.LINE_NUM                                          AS UNIQUE_Id
, PO_CORE_S.get_ga_line_quantity_released(PoLinesAll.PO_LINE_ID)    Agr_Line_Qty_Released
FROM
  PO_LINES_DRAFT_ALL       PoLinesAll
, PO_LINE_TYPES_VL         PoLineTypesVl
, PO_UN_NUMBERS_VL         PurchasingUnNumberPEO
, PO_HAZARD_CLASSES_VL     PurchasingHazardClassPEO
, PO_HEADERS_DRAFT_ALL     SourceHdr
, PO_HEADERS_DRAFT_ALL     BlanketHdr
, PO_HEADERS_DRAFT_ALL     ContractHdr
, PO_DOC_STYLE_LINES_VL    DocStyle
, PO_LOOKUP_CODES          PriceBreakTypePoLookupPEO
, INV_UNITS_OF_MEASURE_VL  UnitOfMeasurePEO
, INV_UNITS_OF_MEASURE_VL  SecondaryUnitOfMeasurePEO
, EGP_SYSTEM_ITEMS_BV      ItemPEO
, PO_SYSTEM_PARAMETERS_ALL PurchasingSystemParameterPEO
  --------
, GTIN_Details
, Packaging_Attributes
WHERE
  PoLinesAll.po_header_id                      = SourceHdr.po_header_id
  AND PoLinesAll.Line_Type_Id                  = PoLineTypesVl.Line_Type_id
  AND PoLinesAll.Price_Break_Lookup_Code       = PriceBreakTypePoLookupPEO.lookup_code(+)
  AND PriceBreakTypePoLookupPEO.lookup_type(+) = 'PRICE BREAK TYPE'
  AND PoLinesAll.Un_Number_Id                  = PurchasingUnNumberPEO.Un_Number_Id(+)
  AND PoLinesAll.Hazard_class_id               = PurchasingHazardClassPEO.Hazard_class_id(+)
  AND PoLinesAll.uom_code                      = UnitOfMeasurePEO.uom_code(+)
  AND PoLinesAll.secondary_uom_code            =SecondaryUnitOfMeasurePEO.uom_code(+)
  AND SourceHdr.STYLE_ID                       = DocStyle.style_id(+)
  AND SourceHdr.type_lookup_code               = DocStyle.document_subtype
  AND PoLinesAll.Item_Id                       = ItemPeo.inventory_item_id(+)
  AND PoLinesAll.FROM_HEADER_ID                = BlanketHdr.PO_HEADER_ID(+)
  AND PoLinesAll.CONTRACT_ID                   = ContractHdr.PO_HEADER_ID(+)
  AND PoLinesAll.PRC_BU_ID                     = PurchasingSystemParameterPEO.PRC_BU_ID
  ---
  AND PoLinesAll.item_id      = GTIN_Details.inventory_item_id(+)
  AND ItemPEO.organization_id = GTIN_Details.organization_id(+)
  AND PoLinesAll.item_id      = Packaging_Attributes.inventory_item_id(+)
  AND ItemPEO.organization_id = Packaging_Attributes.organization_id(+)
ORDER BY
  PoLinesAll.LINE_NUM