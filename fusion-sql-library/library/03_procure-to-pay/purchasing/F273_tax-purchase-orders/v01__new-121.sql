-- ============================================================
-- REPORT  : Tax Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_UNITS_OF_MEASURE_VL, PO_ATTR_VALUES_ARCHIVE, PO_DISTRIBUTIONS_ARCHIVE_ALL, PO_DOC_STYLE_LINES_VL, PO_HAZARD_CLASSES_VL, PO_HEADERS_ARCHIVE_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINE_TYPES_VL, PO_LINES_ARCHIVE_ALL, PO_LOOKUP_CODES, PO_SYSTEM_PARAMETERS_ALL, PO_UN_NUMBERS_VL, PO_VERSIONS
-- PARAMS  : :PARAM_PDF_MODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 121.sql (last saved 2025-07-28)
-- FAMILY  : F273 (variant)
-- TAGS    : tax, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH GTIN_Details AS
 (
  SELECT        *
  FROM
   (
    SELECT
     E.Inventory_Item_Id
    , E.Organization_Id
    , E.Attribute_Number1 Sl_No
    , E.Attribute_Char1   GTIN_No
    , E.Attribute_Char2   Pack_Type
    , E.Attribute_Char3   Base_Item
    , E.Attribute_Number2 Packaging_Level
    , E.Attribute_Char4   Cd_Logic
    , E.Attribute_Number3 Check_Digit
    , E.Attribute_Number4 Quantity
    , E.Attribute_Number5 Height
    , E.Attribute_Number6 Width
    , E.Attribute_Number7 Length
    , E.Attribute_Char5   Uom_For_Dimension
    , E.Attribute_Number8 Unit_Volume
    , E.Attribute_Number9 Unit_Weight
    , E.Category_Code
    , ROW_NUMBER() OVER(PARTITION BY Organization_Id,Inventory_Item_Id ORDER BY
                        Version_Start_Date DESC ) AS Row_Num
    FROM
     Ego_Item_Eff_B E
    WHERE
     upper(E.Context_Code) IN ( 'GTIN DETAILS' )
     AND Implementation_Date IS NOT NULL
     -- AND organization_id               = :p_morg
     AND Acd_Type = 'PROD'
     AND Upper(E.Attribute_Char2) in ('CASE')
     AND sysdate BETWEEN Version_Start_Date AND nvl(Version_End_Date, sysdate + 1)
   )
  WHERE
   Row_Num = 1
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
    , e.attribute_char2 Regional_Package_Type
    , e.attribute_char3 Consumer_Package_Type
    , e.attribute_char4 FSC_Claims
    , e.attribute_char5 MD_Piece_Count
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
 Line.PO_LINE_ID                                                                           AS PoLineId
, Version.VERSION_ID                                                                       AS VersionId
, Item.ORGANIZATION_ID                                                                     AS OrganizationId1
, NVL(Item.ORGANIZATION_ID,PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID)         AS OrgId
, NVL(BaseModelPEO.ORGANIZATION_ID,PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID) AS BaseModelOrgId
, Line.PO_HEADER_ID                                                                        AS PoHeaderId
, Line.LINE_NUM                                                                            AS LineNum
, Item.ITEM_NUMBER                                                                         AS ItemNumber
, Line.ITEM_REVISION                                                                       AS ItemRevision
, Line.ITEM_DESCRIPTION                                                                    AS ItemDescription
, Item.DESCRIPTION                                                                         AS ItemOriginalDescription
, Line.VENDOR_PRODUCT_NUM                                                                  AS VendorProductNum
, LineType.LINE_TYPE                                                                       AS LineType1
, PoHdr.PO_HEADER_ID                                                                       AS PoHeaderId1
, BlanketHdr.SEGMENT1                                                                      AS Segment1
, ContractHdr.SEGMENT1                                                                     AS Segment11
, Line.SUPPLIER_REF_NUMBER                                                                 AS SupplierRefNumber
, BlanketLine.SUPPLIER_PART_AUXID                                                          AS SupplierPartAuxid
, Line.SHIPPING_UOM_QUANTITY                                                               AS Quantity
, SHIPPING_UOM.UOM_CODE                                                                    AS UomCode
, SHIPPING_UOM.UNIT_OF_MEASURE                                                             AS UnitOfMeasure
, Line.UOM_CODE                                                                            AS PricingUomCode
, PRICING_UOM.UNIT_OF_MEASURE                                                              AS PricingUnitOfMeasure
, Line.BASE_QTY                                                                            AS BaseQty
, Line.BASE_UOM                                                                            AS BaseUom
, Line.UNIT_PRICE                                                                          AS UnitPrice
, Line.CANCEL_FLAG                                                                         AS CancelFlag
, UnNumber.UN_NUMBER                                                                       AS UnNumber1
, UnNumber.DESCRIPTION                                                                     AS Description1
, HazardClass.HAZARD_CLASS                                                                 AS HazardClass1
, Line.PURCHASE_BASIS                                                                      AS PurchaseBasis
, Line.CANCEL_DATE                                                                         AS CancelDate
, Line.CANCEL_REASON                                                                       AS CancelReason
, Line.NOTE_TO_VENDOR                                                                      AS NoteToVendor
, Line.ATTRIBUTE_CATEGORY                                                                  AS AttributeCategory
, Line.ATTRIBUTE1                                                                          AS Attribute1
, Line.ATTRIBUTE2                                                                          AS Attribute2
, Line.ATTRIBUTE3                                                                          AS Attribute3
, Line.ATTRIBUTE4                                                                          AS Attribute4
, Line.ATTRIBUTE5                                                                          AS Attribute5
, Line.ATTRIBUTE6                                                                          AS Attribute6
, Line.ATTRIBUTE7                                                                          AS Attribute7
, Line.ATTRIBUTE8                                                                          AS Attribute8
, Line.ATTRIBUTE9                                                                          AS Attribute9
, Line.ATTRIBUTE10                                                                         AS Attribute10
, Line.ATTRIBUTE11                                                                         AS Attribute11
, Line.ATTRIBUTE12                                                                         AS Attribute12
, Line.ATTRIBUTE13                                                                         AS Attribute13
, Line.ATTRIBUTE14                                                                         AS Attribute14
, Line.ATTRIBUTE15                                                                         AS Attribute15
, Line.ATTRIBUTE16                                                                         AS Attribute16
, Line.ATTRIBUTE17                                                                         AS Attribute17
, Line.ATTRIBUTE18                                                                         AS Attribute18
, Line.ATTRIBUTE19                                                                         AS Attribute19
, Line.ATTRIBUTE20                                                                         AS Attribute20
, Line.ATTRIBUTE_DATE1                                                                     AS AttributeDate1
, Line.ATTRIBUTE_DATE2                                                                     AS AttributeDate2
, Line.ATTRIBUTE_DATE3                                                                     AS AttributeDate3
, Line.ATTRIBUTE_DATE4                                                                     AS AttributeDate4
, Line.ATTRIBUTE_DATE5                                                                     AS AttributeDate5
, Line.ATTRIBUTE_DATE6                                                                     AS AttributeDate6
, Line.ATTRIBUTE_DATE7                                                                     AS AttributeDate7
, Line.ATTRIBUTE_DATE8                                                                     AS AttributeDate8
, Line.ATTRIBUTE_DATE9                                                                     AS AttributeDate9
, Line.ATTRIBUTE_DATE10                                                                    AS AttributeDate10
, Line.ATTRIBUTE_TIMESTAMP1                                                                AS AttributeTimestamp1
, Line.ATTRIBUTE_TIMESTAMP2                                                                AS AttributeTimestamp2
, Line.ATTRIBUTE_TIMESTAMP3                                                                AS AttributeTimestamp3
, Line.ATTRIBUTE_TIMESTAMP4                                                                AS AttributeTimestamp4
, Line.ATTRIBUTE_TIMESTAMP5                                                                AS AttributeTimestamp5
, Line.ATTRIBUTE_TIMESTAMP6                                                                AS AttributeTimestamp6
, Line.ATTRIBUTE_TIMESTAMP7                                                                AS AttributeTimestamp7
, Line.ATTRIBUTE_TIMESTAMP8                                                                AS AttributeTimestamp8
, Line.ATTRIBUTE_TIMESTAMP9                                                                AS AttributeTimestamp9
, Line.ATTRIBUTE_TIMESTAMP10                                                               AS AttributeTimestamp10
, Line.ATTRIBUTE_NUMBER1                                                                   AS AttributeNumber1
, Line.ATTRIBUTE_NUMBER2                                                                   AS AttributeNumber2
, Line.ATTRIBUTE_NUMBER3                                                                   AS AttributeNumber3
, Line.ATTRIBUTE_NUMBER4                                                                   AS AttributeNumber4
, Line.ATTRIBUTE_NUMBER5                                                                   AS AttributeNumber5
, Line.ATTRIBUTE_NUMBER6                                                                   AS AttributeNumber6
, Line.ATTRIBUTE_NUMBER7                                                                   AS AttributeNumber7
, Line.ATTRIBUTE_NUMBER8                                                                   AS AttributeNumber8
, Line.ATTRIBUTE_NUMBER9                                                                   AS AttributeNumber9
, Line.ATTRIBUTE_NUMBER10                                                                  AS AttributeNumber10
, Line.GLOBAL_ATTRIBUTE_CATEGORY                                                           AS GlobalAttributeCategory
, Line.GLOBAL_ATTRIBUTE1                                                                   AS GlobalAttribute1
, Line.GLOBAL_ATTRIBUTE2                                                                   AS GlobalAttribute2
, Line.GLOBAL_ATTRIBUTE3                                                                   AS GlobalAttribute3
, Line.GLOBAL_ATTRIBUTE4                                                                   AS GlobalAttribute4
, Line.GLOBAL_ATTRIBUTE5                                                                   AS GlobalAttribute5
, Line.GLOBAL_ATTRIBUTE6                                                                   AS GlobalAttribute6
, Line.GLOBAL_ATTRIBUTE7                                                                   AS GlobalAttribute7
, Line.GLOBAL_ATTRIBUTE8                                                                   AS GlobalAttribute8
, Line.GLOBAL_ATTRIBUTE9                                                                   AS GlobalAttribute9
, Line.GLOBAL_ATTRIBUTE10                                                                  AS GlobalAttribute10
, Line.GLOBAL_ATTRIBUTE11                                                                  AS GlobalAttribute11
, Line.GLOBAL_ATTRIBUTE12                                                                  AS GlobalAttribute12
, Line.GLOBAL_ATTRIBUTE13                                                                  AS GlobalAttribute13
, Line.GLOBAL_ATTRIBUTE14                                                                  AS GlobalAttribute14
, Line.GLOBAL_ATTRIBUTE15                                                                  AS GlobalAttribute15
, Line.GLOBAL_ATTRIBUTE16                                                                  AS GlobalAttribute16
, Line.GLOBAL_ATTRIBUTE17                                                                  AS GlobalAttribute17
, Line.GLOBAL_ATTRIBUTE18                                                                  AS GlobalAttribute18
, Line.GLOBAL_ATTRIBUTE19                                                                  AS GlobalAttribute19
, Line.GLOBAL_ATTRIBUTE20                                                                  AS GlobalAttribute20
, Line.FROM_HEADER_ID                                                                      AS FromHeaderId
, Line.CONTRACT_ID                                                                         AS ContractId
, Line.ORDER_TYPE_LOOKUP_CODE                                                              AS OrderTypeLookupCode
, Line.CONSIGNMENT_LINE_FLAG                                                               AS IsLineConsigned
, Line.WORK_ORDER_PRODUCT                                                                  AS WorkOrderProduct
, PO_BIP_HELPER.get_formatted_display(NVL(Line.MAX_RETAINAGE_AMOUNT,0))                    AS MaxRetainageAmount
, Line.CONFIGURED_ITEM_FLAG                                                                AS ConfiguredItemFlag
, Line.CATEGORY_ID                                                                         AS CategoryId
, CategoryPEO.CATEGORY_NAME                                                                AS CategoryName
, BaseModelPEO.ITEM_NUMBER                                                                 AS BaseModelItemNumber
, BaseModelPEO.DESCRIPTION                                                                 AS BaseModelDescription
, BlanketDocStyle.DISPLAY_NAME                                                             AS BlanketStyleDisplayName
, ContractDocStyle.DISPLAY_NAME                                                            AS ContractStyleDisplayName
, PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID
, DECODE(COALESCE(Line.MANUFACTURER,Line.MANUFACTURER_PART_NUM)
         , NULL, DECODE(BlanketLine.PO_LINE_ID
                        , NULL, PO_BIP_HELPER.get_manufacturer_part_num(Line.PO_LINE_ID,'ARCHIVE')
                        , ArchivedAttributePEO.MANUFACTURER_PART_NUM)
         , Line.MANUFACTURER_PART_NUM)                                                                                                                                      AS ManufacturerPartNumber
, PO_BIP_HELPER.get_order_amount_display('ARCHIVE',Line.ORDER_TYPE_LOOKUP_CODE,Version.VERSION_ID,Line.PO_LINE_ID,PoHdr.CURRENCY_CODE)                                      AS OrgAmountBeforeCanDisplay
, PO_BIP_HELPER.get_cancelled_amount_archive(Line.PO_LINE_ID,Version.VERSION_ID)                                                                                            AS CancelledAmountDisplay
, PO_BIP_HELPER.get_global_attr('AMOUNT_CALC')                                                                                                                              AS AmountCalc
, PO_BIP_HELPER.get_org_amount_display(Line.ORDER_TYPE_LOOKUP_CODE, Line.QUANTITY, Line.UNIT_PRICE, Line.AMOUNT, PoHdr.CURRENCY_CODE)                                       AS AmountDisplay
, PO_BIP_HELPER.get_total_tax_arch(Line.PO_LINE_ID,'LINES',Version.CO_SEQUENCE)                                                                                             AS TotalTaxDisplay
, PO_BIP_HELPER.get_global_attr('RECOVERABLETAX_DISPLAY')                                                                                                                   AS RecoverableTaxDisplay
, PO_BIP_HELPER.get_global_attr('NONRECOVERABLETAX_DISPLAY')                                                                                                                AS NonRecoverableTaxDisplay
, PO_BIP_HELPER.get_formatted_display(NVL(Line.BASE_MODEL_PRICE,0))                                                                                                         AS BaseModelPriceDisplay
, PO_BIP_HELPER.get_requester_name(NULL,Line.PO_LINE_ID,'ARCHIVE','0')                                                                                                      AS Requester
, PO_BIP_HELPER.format_price(Line.UNIT_PRICE)                                                                                                                               AS FormattedUnitPrice
, PO_BIP_HELPER.get_attachments_data_lines(Line.PO_HEADER_ID,Line.PO_LINE_ID,Line.ITEM_ID,Item.ORGANIZATION_ID,NVL(Line.FROM_HEADER_ID,Line.CONTRACT_ID),Line.FROM_LINE_ID) AS Attachments
, PO_BIP_HELPER.get_arch_config_component_xml(Line.PO_LINE_ID,PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID,Version.VERSION_ID)                                    AS ctodata
, po_bip_helper.get_text_attachment_data(Line.PO_LINE_ID,'PO','LINE')                                                                                                       AS TextAttachmentsContent
,
 /* Start of CMK DataModel Changes */
 Line.AMOUNT              AS Amount
, Line.BASE_MODEL_PRICE   AS BaseModelPrice
, Line.BID_NUMBER         AS BidNumber
, Line.LINE_REFERENCE_NUM AS LineReferenceNum
, DECODE( NVL(:param_pdf_mode, 'Y')
         , 'N' , DECODE(Line.FROM_CO_SEQ
                        , Version.CO_SEQUENCE, Line.ENTITY_CHANGE_TYPE_CODE
                        ,'C')
         , DECODE(Line.FROM_CO_SEQ
                  , Version.CO_SEQUENCE, Line.ENTITY_CHANGE_TYPE_CODE
                  , NULL) ) AS EntityChangeTypeCode
, DECODE( NVL(:param_pdf_mode, 'Y')
         , 'N' , DECODE(Line.FROM_CO_SEQ
                        , Version.CO_SEQUENCE, DECODE(Line.CANCEL_FLAG
                                                      ,'Y','CANCELLED'
                                                      , DECODE(Line.ENTITY_CHANGE_TYPE_CODE
                                                               ,'I','NEW'
                                                               ,'U','CHANGED'
                                                               ,'C','CHANGED'
                                                               , NULL))
                        ,'CHANGED')
         , DECODE(Line.FROM_CO_SEQ
                  , Version.CO_SEQUENCE, DECODE(Line.CANCEL_FLAG
                                                ,'Y','CANCELLED'
                                                , DECODE(Line.ENTITY_CHANGE_TYPE_CODE
                                                         ,'I','NEW'
                                                         ,'U','CHANGED'
                                                         ,'C','CHANGED'
                                                         , NULL))
                  , NULL) ) AS LineStatus
, DECODE(COALESCE(Line.MANUFACTURER,Line.MANUFACTURER_PART_NUM)
         , NULL, PO_BIP_HELPER.get_manufacturer_name(Line.PO_LINE_ID,BlanketLine.PO_LINE_ID,'ARCHIVE')
         , Line.MANUFACTURER)                                                                           AS ManufacturerName
, Line.OPTIONS_PRICE                                                                                    AS OptionsPrice
, Line.REFERENCE_NUM                                                                                    AS ReferenceNum
, BlanketLine.LINE_NUM                                                                                  AS SourceLineNum
, Line.TAX_CODE_ID                                                                                      AS TaxCodeId
, Line.TAX_NAME                                                                                         AS TaxName
, PO_BIP_HELPER.get_global_attr('TOTALTAX')                                                             AS TotalTax
, PO_BIP_HELPER.get_uom_base_language(Line.SHIPPING_UOM_CODE)                                           AS UomBaseLanguage
, Line.TAXABLE_FLAG                                                                                     AS TaxableFlag
, Line.LIST_PRICE                                                                                       AS BasePrice
, PoDiscountTypeLookup.DISPLAYED_FIELD                                                                  AS DiscountType
, Line.DISCOUNT                                                                                         AS Discount
, Line.DISCOUNT_REASON                                                                                  AS DiscountReason
, PO_BIP_HELPER.format_price(Line.LIST_PRICE)                                                           AS BasePriceDisplay
, PO_BIP_HELPER.get_formatted_po_discount(Line.ORDER_TYPE_LOOKUP_CODE,Line.DISCOUNT_TYPE,Line.DISCOUNT) AS DiscountDisplay
, PO_BIP_HELPER.get_retainage_rate(Line.PO_LINE_ID)                                                     AS "RetainageRate"
, PO_BIP_HELPER.get_global_attr('ISRETAINAGERATEMULTIPLE')                                              AS "IsRetainageRateMultiple"
 /* End of CMK DataModel Changes */
 ----------------ADDED ON 03-MAR-22, GTIN on 7 Mar-22, style_item on 8-Mar-22----------
, Line.ITEM_ID
, GTIN_Details.GTIN_No GTIN
, (
  SELECT
   esibs.item_number
  FROM
   egp_system_items_b esibs
  WHERE
   item.style_item_id       = esibs.inventory_item_id
   AND item.organization_id = esibs.organization_id
  FETCH FIRST 1 rows only
 )
 Style_item
 , Packaging_Attributes.FSC_Indicator
 , Packaging_Attributes.FSC_Claims
FROM
 PO_LINES_ARCHIVE_ALL      Line
, PO_HEADERS_ARCHIVE_ALL   PoHdr
, PO_UN_NUMBERS_VL         UnNumber
, PO_HAZARD_CLASSES_VL     HazardClass
, PO_LINE_TYPES_VL         LineType
, EGP_SYSTEM_ITEMS_VL      Item
, EGP_CATEGORIES_VL        CategoryPEO
, INV_UNITS_OF_MEASURE_VL  SHIPPING_UOM
, INV_UNITS_OF_MEASURE_VL  PRICING_UOM
, PO_VERSIONS              Version
, PO_HEADERS_ARCHIVE_ALL   BlanketHdr
, PO_HEADERS_ARCHIVE_ALL   ContractHdr
, EGP_SYSTEM_ITEMS_VL      BaseModelPEO
, PO_SYSTEM_PARAMETERS_ALL PurchasingSystemParameterPEO
, PO_DOC_STYLE_LINES_VL    BlanketDocStyle
, PO_DOC_STYLE_LINES_VL    ContractDocStyle
, PO_LINES_ARCHIVE_ALL     BlanketLine
, PO_ATTR_VALUES_ARCHIVE   ArchivedAttributePEO
, PO_LOOKUP_CODES          PoDiscountTypeLookup
 --
, GTIN_Details
 , Packaging_Attributes
WHERE
 Line.LINE_TYPE_ID          = LineType.LINE_TYPE_ID
 AND Line.SHIPPING_UOM_CODE = SHIPPING_UOM.UOM_CODE(+)
 AND Line.UOM_CODE          = PRICING_UOM.UOM_CODE(+)
 AND Line.ITEM_ID           = Item.INVENTORY_ITEM_ID(+)
 AND Line.HAZARD_CLASS_ID   = HazardClass.HAZARD_CLASS_ID(+)
 AND Line.UN_NUMBER_ID      = UnNumber.UN_NUMBER_ID(+)
 AND Line.PO_HEADER_ID      = PoHdr.PO_HEADER_ID(+)
 AND Line.CATEGORY_ID       = CategoryPEO.CATEGORY_ID(+)
 AND Line.FROM_HEADER_ID    = BlanketHdr.PO_HEADER_ID(+)
 AND 9999999                = BlanketHdr.TO_CO_SEQ(+)
 AND Line.BASE_MODEL_ID     = BaseModelPEO.INVENTORY_ITEM_ID(+)
 AND Line.PRC_BU_ID         = PurchasingSystemParameterPEO.PRC_BU_ID
 AND Line.CONTRACT_ID       = ContractHdr.PO_HEADER_ID(+)
 AND 9999999                = ContractHdr.TO_CO_SEQ(+)
 AND PoHdr.FROM_CO_SEQ     <= Version.CO_SEQUENCE
 AND PoHdr.TO_CO_SEQ        > Version.CO_SEQUENCE
 AND
 (
  (
   NVL(:param_pdf_mode, 'Y') = 'Y'
   AND Line.FROM_CO_SEQ     <= Version.CO_SEQUENCE
   AND Line.TO_CO_SEQ        > Version.CO_SEQUENCE
  )
  OR
  (
   NVL(:param_pdf_mode, 'Y') = 'N'
   AND
   (
    Line.FROM_CO_SEQ = Version.CO_SEQUENCE
    OR EXISTS
    (
     SELECT
      'x'
     FROM
      po_line_locations_archive_all sa1
     WHERE
      sa1.po_line_id      = Line.po_line_id
      AND sa1.FROM_CO_SEQ = Version.CO_SEQUENCE
      AND sa1.TO_CO_SEQ   = 9999999
      AND Line.TO_CO_SEQ  = 9999999
    )
    OR EXISTS
    (
     SELECT
      'x'
     FROM
      po_distributions_archive_all da1
     WHERE
      da1.po_line_id      = Line.po_line_id
      AND da1.FROM_CO_SEQ = Version.CO_SEQUENCE
      AND da1.TO_CO_SEQ   = 9999999
      AND Line.TO_CO_SEQ  = 9999999
    )
   )
  )
 )
 AND BlanketHdr.style_id                 = BlanketDocStyle.STYLE_ID(+)
 AND BlanketHdr.TYPE_LOOKUP_CODE         = BlanketDocStyle.DOCUMENT_SUBTYPE(+)
 AND ContractHdr.style_id                = ContractDocStyle.STYLE_ID(+)
 AND ContractHdr.TYPE_LOOKUP_CODE        = ContractDocStyle.DOCUMENT_SUBTYPE(+)
 AND Line.FROM_LINE_ID                   = BlanketLine.PO_LINE_ID(+)
 AND 9999999                             = BlanketLine.TO_CO_SEQ(+)
 AND BlanketLine.PO_LINE_ID              = ArchivedAttributePEO.PO_LINE_ID(+)
 AND 9999999                             = ArchivedAttributePEO.TO_CO_SEQ(+)
 AND Line.discount_type                  = PoDiscountTypeLookup.lookup_code(+)
 AND PoDiscountTypeLookup.lookup_type(+) = 'ORA_PO_DISCOUNT_TYPE'
 ---
 and Line.item_id = GTIN_Details.inventory_item_id(+)
 AND Line.item_id = Packaging_Attributes.inventory_item_id(+)
 and item.ORGANIZATION_ID= Packaging_Attributes.ORGANIZATION_ID(+)
 -- AND GTIN_Details.Pack_Type(+) = 'Case'
ORDER BY
 Line.LINE_NUM