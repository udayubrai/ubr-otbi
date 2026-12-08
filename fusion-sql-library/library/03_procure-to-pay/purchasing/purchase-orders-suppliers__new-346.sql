-- ============================================================
-- REPORT  : Purchase Orders Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_TERMS_VL, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES, INV_UNITS_OF_MEASURE_VL, PO_BUYERS_VAL_V, PO_DOC_STYLE_LINES_VL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_TYPES_VL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_AGR_STATUS, :P_AGREEMENT_NUMBER, :P_FROM_AGR_CR_DATE, :P_FROM_EXPIRE_DATE, :P_ITEM_DESCRIPTION, :P_ITEM_NUMBER, :P_PROC_BU, :P_SUPPLIER, :P_SUPPLIER_SITE, :P_SUPPLIER_TYPE, :P_TO_AGR_CR_DATE, :P_TO_EXPIRE_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 346.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- Agreements and prices
--
--  Change Log
--  **********************************************************************
--  Date  Author        Issue#/Ticket   Change
--  10May22  Sudhakar   ERP-ITSM-0229   New columns as per user requirement. Approved by Rebecca W
-- 17May22  Uday  ERP-ITSM-0236  Agreement Line Amount Committed
-- **********************************************************************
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
    , e.attribute_number4 quantity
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
, Packaging_Attributes AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1 FSC_Indicator
        , e.attribute_char2 FSC_Claims
        , e.attribute_char3 Language
        , e.attribute_char4 Consumer_Package_Type
        , e.attribute_char7 MD_Piece_Count
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_PACKAGING_ATTRIBUTES' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Category AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1 MD_Master_Category
        , e.attribute_char2 MD_Sub_Category
        , e.attribute_char3 MD_Sub_Sub_Category
        , e.attribute_char4 MD_ABC_Framework
        , e.attribute_char5 Licensor
        , e.attribute_char6 Brand
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_CATEGORY' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Sourcing_item AS
  (
    SELECT *
    FROM
      (
        SELECT
          eb.related_item_id related_item_id
        , flv.meaning        related_item_type
        , er.item_number     related_items
        , er.description     related_item_description
        , eb.organization_id
        , eb.inventory_item_id
        , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                            eb.creation_date DESC ) AS row_num
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
        , egp_system_items_vl      er
        , fnd_lookup_values_vl     flv
        WHERE
          1                             = 1
          AND eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
          AND er.inventory_item_id      = eb.related_item_id
          AND er.organization_id        = er.master_org_id
          AND eb.acd_type               = 'PROD'
          AND flv.LOOKUP_CODE           = eb.sub_type
          AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
          AND flv.meaning               = 'SourcingID'
      )
    WHERE
      row_num = 1
  )
, MasterProduct_item AS
  (
    SELECT *
    FROM
      (
        SELECT
          eb.related_item_id related_item_id
        , flv.meaning        related_item_type
        , er.item_number     related_items
        , er.description     related_item_description
        , eb.organization_id
        , eb.inventory_item_id
        , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                            eb.creation_date DESC ) AS row_num
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
        , egp_system_items_vl      er
        , fnd_lookup_values_vl     flv
        WHERE
          1                             = 1
          AND eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
          AND er.inventory_item_id      = eb.related_item_id
          AND er.organization_id        = er.master_org_id
          AND eb.acd_type               = 'PROD'
          AND flv.LOOKUP_CODE           = eb.sub_type
          AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
          AND flv.meaning               = 'MasterProductID'
      )
    WHERE
      row_num = 1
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
, pha.BLANKET_TOTAL_AMOUNT agr_amount       -- Agreement_Amount
, pha.AMOUNT_RELEASED      agr_released_amt -- Released Amount
  --  , pha.amount_limit         agr_limit
  -- Lines
, pla.line_num line_num -- Agreeement Line No.
, item.item_number
, pla.item_description
  -- Category
, pla.line_status     Line_status                     -- Line Status
, typ.LINE_TYPE_CODE  Agr_line_type                   -- Line Type
, uom.UNIT_OF_MEASURE uom                             -- UOM
, pla.unit_price                                      -- Line_Price
, pla.ALLOW_PRICE_OVERRIDE_FLAG Allow_Price_override  -- Allow_Price_override
, pla.QUANTITY_COMMITTED        Agr_line_qty_commited -- Agreement Line Qty
, CASE
    WHEN pla.purchase_basis = 'GOODS'
      THEN NVL(pla.QUANTITY_COMMITTED,0) * NVL(pla.unit_price,0)
      ELSE pla.COMMITTED_AMOUNT
  END Agr_line_amt_commited
  -- Agreement Line Amount
, pla.AMOUNT_RELEASED                                                                            Agr_line_amt_released -- Line Released Amount
, PO_CORE_S.get_ga_line_quantity_released(pla.PO_LINE_ID)                                        agr_line_qty_released -- Line Release Qty
, NVL(pla.QUANTITY_COMMITTED,0) - NVL(PO_CORE_S.get_ga_line_quantity_released(pla.PO_LINE_ID),0) Remaining_Qty         -- ERP-ITSM-0229
, NVL
    (
      CASE
        WHEN pla.purchase_basis = 'GOODS'
          THEN NVL(pla.QUANTITY_COMMITTED,0) * NVL(pla.unit_price,0)
          ELSE pla.COMMITTED_AMOUNT
      END ,0
    )
  - NVL(pla.AMOUNT_RELEASED,0) Agr_line_amt_remaining
, pla.expiration_date
, pla.PRICE_BREAK_LOOKUP_CODE Price_brk_type -- Lookup type  'PRICE BREAK TYPE'
  -- Price Breaks
, pll.quantity       Price_brk_qty   -- Price Break Qty
, pll.price_override Price_brk_price -- Price Break Price
, pll.PRICE_DISCOUNT Price_brk_Disc  -- Price Break Discount
, s.sup_type
, s.sup_site_code
, ( pha.segment1 ||
  '.'            ||
    pla.line_num ) unique_id
, CAS.GTIN_No
, pha.start_date
, pha.end_date
, pa.FSC_Indicator                     -- ERP-ITSM-0229
, ct.MD_Master_Category                -- ERP-ITSM-0229
, cas.quantity      Units_per_Case     -- ERP-ITSM-0229
, soi.related_items sourcing_item      -- ERP-ITSM-0229
, mpi.related_items MasterProduct_item -- ERP-ITSM-0229
, SUBSTR(
          (
            SELECT
              listagg(DISTINCT pha1.segment1,', ') within GROUP (ORDER BY pha1.creation_date) polist
            FROM
              po_lines_all   pla1
            , po_headers_all pha1
            WHERE
              1                               =1
              AND pla1.from_header_id         = pla.po_header_id
              AND pla1.from_line_id           = pla.po_line_id
              AND pha1.po_header_id           = pla1.po_header_id
              AND pla1.from_line_id IS NOT NULL
              -- and pla1.from_line_id = 24195
              AND pha1.type_lookup_code = 'STANDARD'
              AND pla1.line_status NOT IN ('CANCELED'
                                         ,'REJECTED'
                                         ,'WITHDRAWN' )
            GROUP BY
              pla1.from_line_id
         )
         ,1,4000) polist -- ERP-ITSM-0229
, NVL(pla.QUANTITY_COMMITTED,0) - NVL(
                                       (
                                         SELECT
                                           SUM(pla1.quantity) po_tot_qty
                                         FROM
                                           po_lines_all   pla1
                                         , po_headers_all pha1
                                         WHERE
                                           1                               =1
                                           AND pla1.from_header_id         = pla.po_header_id
                                           AND pla1.from_line_id           = pla.po_line_id
                                           AND pha1.po_header_id           = pla1.po_header_id
                                           AND pla1.from_line_id IS NOT NULL
                                           -- and pla1.from_line_id = 24195
                                           AND pha1.type_lookup_code = 'STANDARD'
                                           AND pla1.line_status NOT IN ('CANCELED'
                                                                      ,'REJECTED'
                                                                      ,'WITHDRAWN' )
                                         GROUP BY
                                           pla1.from_line_id
                                      )
                                      ,0) agr_po_bal -- ERP-ITSM-0229 	
, SUBSTR(
          (
            SELECT
              listagg(DISTINCT buyer1.display_name,', ') within GROUP (ORDER BY pha1.creation_date) buyerlist
            FROM
              po_lines_all    pla1
            , po_headers_all  pha1
            , PO_BUYERS_VAL_V buyer1
            WHERE
              1                               =1
              AND pla1.from_header_id         = pla.po_header_id
              AND pla1.from_line_id           = pla.po_line_id
              AND pha1.po_header_id           = pla1.po_header_id
              AND pha1.agent_id               = buyer1.person_id(+)
              AND pla1.from_line_id IS NOT NULL
              -- and pla1.from_line_id = 24195
              AND pha1.type_lookup_code = 'STANDARD'
              AND pla1.line_status NOT IN ('CANCELED'
                                         ,'REJECTED'
                                         ,'WITHDRAWN' )
            GROUP BY
              pla1.from_line_id
         )
         ,1,4000) buyerlist -- ERP-ITSM-0229
, pha.CURRENCY_CODE         -- ERP-ITSM-0229 	
FROM
  po_headers_all           pha
, FUN_ALL_BUSINESS_UNITS_V prc_bu
, PO_DOC_STYLE_LINES_VL    docstyle
, supplier                 s
, po_lines_all             pla
, egp_system_items_vl      item
, egp_item_classes_vl      icv
, PO_SYSTEM_PARAMETERS_ALL param
, INV_UNITS_OF_MEASURE_vl  uom
, PO_LINE_TYPES_vl         typ
, po_line_locations_all    pll
, PO_BUYERS_VAL_V          buyer
, ap_terms_vl              terms
, GTIN_dtls                CAS
, Packaging_Attributes     PA  -- ERP-ITSM-0229
, Category                 ct  -- ERP-ITSM-0229
, Sourcing_item            soi -- ERP-ITSM-0229
, MasterProduct_item       mpi -- ERP-ITSM-0229
WHERE
  1 =1
  -- and pla.quantity is not null
  -- and pha.segment1 in ('PA11010000249'
  -- ,'PA11010000236'
  -- , 'xPA110000086') -- Samples  PA110000086 -- PA110000161  PA110000152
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
  AND item.item_catalog_group_id      = icv.item_class_id -- ERP-ITSM-0229  start
  AND item.inventory_item_id          = PA.inventory_item_id(+)
  AND item.organization_id            = PA.organization_id(+)
  AND icv.item_class_code             = PA.category_code (+)
  AND item.inventory_item_id          = ct.inventory_item_id(+)
  AND item.organization_id            = ct.organization_id(+)
  AND icv.item_class_code             = ct.category_code (+)
  AND item.inventory_item_id          = soi.inventory_item_id(+)
  AND item.organization_id            = soi.organization_id(+)
  AND item.inventory_item_id          = mpi.inventory_item_id(+)
  AND item.organization_id            = mpi.organization_id(+) -- ERP-ITSM-0229  end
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
      UPPER(pha.segment1) LIKE UPPER('%' ||
        :P_Agreement_Number              ||
      '%')
    )
    OR COALESCE (:P_Agreement_Number,NULL) IS NULL
  )
  AND
  (
    (
      UPPER(item.item_number) LIKE UPPER('%' ||
        :P_Item_Number                       ||
      '%')
    )
    OR COALESCE (:P_Item_Number,NULL) IS NULL
  )
  AND
  (
    (
      UPPER(Pla.Item_Description) LIKE UPPER('%' ||
        :P_Item_description                      ||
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