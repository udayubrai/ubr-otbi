-- ============================================================
-- REPORT  : Suppliers Items (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_TERMS_VL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES, INV_UNITS_OF_MEASURE_VL, PO_BUYERS_VAL_V, PO_DOC_STYLE_LINES_VL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_TYPES_VL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_AGR_STATUS, :P_AGREEMENT_NUMBER, :P_FROM_AGR_CR_DATE, :P_FROM_EXPIRE_DATE, :P_ITEM_DESCRIPTION, :P_ITEM_NUMBER, :P_PROC_BU, :P_SUPPLIER, :P_SUPPLIER_SITE, :P_SUPPLIER_TYPE, :P_TO_AGR_CR_DATE, :P_TO_EXPIRE_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 293.sql (last saved 2025-07-28)
-- FAMILY  : F268 (variant)
-- TAGS    : suppliers, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--
WITH supplier AS
  (
    SELECT
      site.VENDOR_SITE_CODE     sup_site_code
    , site.VENDOR_SITE_ID       sup_site_id
    , s.VENDOR_ID               sup_id
    , s.segment1                sup_no
    , party.party_name          sup_name
    , s.vendor_type_lookup_code sup_type
      --   , s.enabled_flag            sup_enabled
    , site.prc_bu_id site_bu_id
    FROM
      POZ_SUPPLIER_SITES_ALL_M site
    , POZ_SUPPLIERS            s
    , hz_parties               party
    WHERE
      1                  =1
      AND site.VENDOR_ID = s.VENDOR_ID(+)
      AND s.party_id     = party.party_id(+)
  )
, GTIN_dtls AS
  (
    SELECT -- Union for Finished Goods  item class
      e.inventory_item_id
    , e.organization_id
    , e.attribute_number1 sl_no
    , e.attribute_char1   GTIN_No
    , e.attribute_char2   pack_type
    , e.attribute_char3   base_item
    , e.category_code
    FROM
      EGO_ITEM_EFF_B e
    WHERE
      1                   =1
      AND e.category_code = 'MD_Finished_Goods'
      AND UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
      AND implementation_date IS NOT NULL
      -- AND organization_id               = :p_morg
      AND acd_type = 'PROD'
      AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
  )
-- 	
-- Main query
--	
SELECT
  -- Header
  --    pha.po_header_id
  pha.segment1      Agr_no      -- Agreement Number
, pha.creation_date agr_cr_date -- Agreement Date
, prc_bu.bu_name    prc_bu      -- Procurement Business Unit
  -- , docstyle.display_name style_name
, pha.document_status Agr_status -- Agreement Status
, s.sup_name          sup_name   -- Supplier
, s.sup_no            sup_no     -- Supplier_Number
, buyer.display_name  Buyer
, terms.name          Terms -- Terms
  -- freight terms
, pha.BLANKET_TOTAL_AMOUNT agr_amount -- Agreement_Amount
  AMOUNT_RELEASED agr_released_amt    -- Released Amount
  --  , pha.amount_limit         agr_limit
  -- Lines
, pla.line_num line_num -- Agreeement Line No.
, item.item_number
, pla.item_description
  -- Category
, pla.line_status     Line_status                                                                                                                                                 -- Line Status
, typ.LINE_TYPE_CODE  Agr_line_type                                                                                                                                               -- Line Type
, uom.UNIT_OF_MEASURE uom                                                                                                                                                         -- UOM
, pla.unit_price                                                                                                                                                                  -- Line_Price
, pla.ALLOW_PRICE_OVERRIDE_FLAG Allow_Price_override                                                                                                                              -- Allow_Price_override
, pla.QUANTITY_COMMITTED        Agr_line_qty_commited                                                                                                                             -- Agreement Line Qty
, (NVL(pla.unit_price,0)*NVL(pla.QUANTITY_COMMITTED,0) Agr_line_amt_commited                                                                                                      -- Agreement Line Amount
  , pla.AMOUNT_RELEASED Agr_line_amt_released                                                                                                                                     -- Line Released Amount
  , PO_CORE_S.get_ga_line_quantity_released(pla.PO_LINE_ID) agr_line_qty_released                                                                                                 -- Line Release Qty
  , NVL(pla.QUANTITY_COMMITTED,0)-NVL(PO_CORE_S.GET_GA_LINE_QUANTITY_RELEASED(pla.PO_LINE_ID),0) Remaining_Qty , pla.expiration_date , pla.PRICE_BREAK_LOOKUP_CODE Price_brk_type -- Lookup type  'PRICE BREAK TYPE'
  -- Price Breaks
  , pll.quantity Price_brk_qty         -- Price Break Qty
  , pll.price_override Price_brk_price -- Price Break Price
  , pll.PRICE_DISCOUNT Price_brk_Disc  -- Price Break Discount
  , s.sup_type , s.sup_site_code , ( pha.segment1 ||
  '.'                                             ||
    pla.line_num ) unique_id , CAS.GTIN_No , pha.start_date , pha.end_date FROM po_headers_all pha , FUN_ALL_BUSINESS_UNITS_V prc_bu , PO_DOC_STYLE_LINES_VL docstyle , supplier s , po_lines_all pla , egp_system_items_vl item , PO_SYSTEM_PARAMETERS_ALL param , INV_UNITS_OF_MEASURE_vl uom , PO_LINE_TYPES_vl typ , po_line_locations_all pll , PO_BUYERS_VAL_V buyer , ap_terms_vl terms , GTIN_dtls CAS WHERE 1 =1
  -- and pla.quantity is not null
  --     and pha.segment1 in ('PA110000161'
  --                      ,'xPA110000152'
  --                    , 'xPA110000086') -- Samples  PA110000086 -- PA110000161  PA110000152
  AND pha.type_lookup_code            = 'BLANKET'
  AND pha.prc_bu_id                   = prc_bu.bu_id
  AND pha.style_id                    = docstyle.style_id
  AND DocStyle.DOCUMENT_SUBTYPE       = 'BLANKET'
  AND pha.vendor_id                   = s.sup_id
  AND pha.vendor_site_id              = s.sup_site_id
  AND pha.agent_id                    = buyer.person_id(+)
  AND pha.terms_id                    = terms.term_id(+)
  AND pha.po_header_id                = pla.po_header_id
  AND pla.item_id                     = item.inventory_item_id(+)
  AND pha.prc_bu_id                   = param.prc_bu_id
  AND param.inventory_organization_id = item.organization_id(+)
  AND pla.uom_code                    = uom.uom_code(+)
  AND pla.LINE_TYPE_ID                = typ.LINE_TYPE_ID(+)
  AND pla.po_header_id                = pll.po_header_id(+)
  AND pla.po_line_id                  = pll.po_line_id(+)
  AND item.inventory_item_id          = cas.inventory_item_id(+)
  AND item.organization_id            = cas.organization_id(+)
  AND cas.pack_type (+)               = 'Case'
  -- and pla.expiration_date is not null
  AND
  (
    prc_bu.bu_id IN (:P_Proc_BU)
    OR COALESCE(:P_Proc_BU, NULL) IS NULL
  )
  AND
  (
    (
      S.Sup_Name
    )
    IN (:P_Supplier)
    OR COALESCE (:P_Supplier,NULL) IS NULL
  )
  AND
  (
    (
      S.Sup_Site_Code
    )
    IN (:P_Supplier_Site)
    OR COALESCE (:P_Supplier_Site,NULL) IS NULL
  )
  AND
  (
    (
      INITCAP(pha.document_status)
    )
    IN (:P_Agr_Status)
    OR COALESCE (:P_Agr_Status,NULL) IS NULL
  )
  AND
  (
    (
      S.Sup_Type
    )
    IN (:P_Supplier_Type)
    OR COALESCE (:P_Supplier_Type,NULL) IS NULL
  )
  AND
  (
    (
      UPPER(pha.segment1) LIKE UPPER('%'||
        :P_Agreement_Number             ||
      '%')
    )
    OR COALESCE (:P_Agreement_Number,NULL) IS NULL
  )
  AND
  (
    (
      UPPER(item.item_number) LIKE UPPER('%'||
        :P_Item_Number                      ||
      '%')
    )
    OR COALESCE (:P_Item_Number,NULL) IS NULL
  )
  AND
  (
    (
      UPPER(Pla.Item_Description) LIKE UPPER('%'||
        :P_Item_description                     ||
      '%')
    )
    OR COALESCE (:P_Item_description,NULL) IS NULL
  )
  AND
  (
    (
      TRUNC(Pha.creation_date)
    )
    BETWEEN NVL(:P_From_Agr_Cr_Date, TRUNC(Pha.creation_date)) AND NVL(:P_To_Agr_Cr_Date, TRUNC(Pha.creation_date))
  )
  AND
  (
    (
      TRUNC(Pla.Expiration_Date) BETWEEN NVL(:P_From_Expire_Date,Pla.Expiration_Date) AND NVL(:P_To_Expire_Date,Pla.Expiration_Date)
    )
    OR
    (
      :P_From_Expire_Date     IS NULL
      AND :P_To_Expire_Date   IS NULL
      AND Pla.Expiration_Date IS NULL
      -- or Pla.Expiration_Date is not null
    )
  )