-- ============================================================
-- REPORT  : Suppliers Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, FUN_FIN_BUSINESS_UNITS_V, HZ_LOCATIONS, HZ_PARTIES, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, PO_DOC_STYLE_LINES_TL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_LOOKUP_CODES, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_COMMITTED_SHIP_FROM_DATE, :P_COMMITTED_SHIP_TO_DATE, :P_HSTATUS, :P_ITEM, :P_ITEM_DESC, :P_LEGACY_CUSTOMER_NAME, :P_LSTATUS, :P_PO_NUMBER, :P_PROC_BU, :P_QAP_FROM_DATE, :P_QAP_TO_DATE, :P_SHIP_WINDOW_END_DATE, :P_SHIP_WINDOW_START_DATE, :P_SHIPMENT_NUMBER, :P_SUPPLIER, :P_SUPPLIER_SITE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 160.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Supplier_Details AS
  (
    SELECT
      hp.party_name
    , hp.party_id
    , ss.vendor_site_code
    , s.vendor_id
    , ss.vendor_site_id
		, PO_BIP_HELPER.get_formatted_supplier_address(SupplierLocation.LOCATION_ID) Supplier_Address
    FROM
      poz_suppliers            s
    , hz_parties               hp
    , poz_supplier_sites_all_m ss
	, HZ_LOCATIONS SupplierLocation
    WHERE
      1                =1
      AND s.party_id   = hp.party_id
      AND ss.vendor_id = s.vendor_id
	  and ss.LOCATION_ID = SupplierLocation.LOCATION_ID(+)
      --AND s.vendor_type_lookup_code != 'INDIRECT'
  )
, GTIN_Details AS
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
          UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS' )
          AND implementation_date IS NOT NULL
          AND acd_type                      = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
          -- AND organization_id               = :p_morg
      )
  )
SELECT
  t.*
FROM
  (
    SELECT
      ------------------------------------------------------PO Columns----------------------
      bu.bu_name PROC_BU
    , bu.BU_id   org_id
    , TO_CHAR(ph.creation_date,'dd-MON-yyyy','NLS_DATE_LANGUAGE=AMERICAN') creation_date
    , (
        SELECT
          sl.display_name
        FROM
          po_doc_style_lines_tl sl
        WHERE
          ph.style_id             = sl.style_id
          AND sl.document_subtype = 'STANDARD'
          AND sl.LANGUAGE         = 'US'
      )
                       PO_DOC_STYLE
    , ph.segment1      PO
    , pl.line_num      PO_LINE_NUM
    , pll.shipment_num SHIP_NUM
    , ( ph.segment1 ||
      '.'           ||
        pl.line_num ||
      '.'           ||
        pll.shipment_num ) schedule_line_number
    , (
        SELECT
          plc.DISPLAYED_FIELD
        FROM
          PO_LOOKUP_CODES PLC
        WHERE
          PLC.LOOKUP_TYPE        = 'ORDER_STATUS'
          AND PH.document_STATUS = PLC.LOOKUP_CODE(+)
      )
      PO_STATUS
    , (
        SELECT
          plc.DISPLAYED_FIELD
        FROM
          PO_LOOKUP_CODES PLC
        WHERE
          PLC.LOOKUP_TYPE    = 'ORDER_LINE_STATUS'
          AND PL.LINE_STATUS = PLC.LOOKUP_CODE(+)
      )
      PO_LINE_STATUS
    , (
        SELECT
          plc.DISPLAYED_FIELD
        FROM
          PO_LOOKUP_CODES PLC
        WHERE
          PLC.LOOKUP_TYPE         = 'ORDER_SCHEDULE_STATUS'
          AND PLL.SCHEDULE_STATUS = PLC.LOOKUP_CODE(+)
      )
                          SCHEDULE_STATUS
    , sd.party_name       SUPPLIER
    , sd.vendor_site_code SUPPLIER_SITE
	, sd.Supplier_Address
    , i.item_number       ITEM
    , TRANSLATE(pl.item_description,CHR(10) ||
        CHR(11)                             ||
        CHR(13),' ') ITEM_DESC
    , Pl.quantity   QTY
	, PL.UNIT_PRICE AS UnitPrice
	, Round(Nvl(Pl.quantity,0)*NVl(PL.UNIT_PRICE,0),2) Total_Line_Price
    , (
        SELECT
          SHIPPING_UOM.UNIT_OF_MEASURE
        FROM
          INV_UNITS_OF_MEASURE_VL SHIPPING_UOM
        WHERE
          1                =1
          AND pll.uom_code = SHIPPING_UOM.UOM_CODE
      )
                             UOM
    , sorg.organization_code Ship_TO_Org --Warehouse
    , sorg.organization_id   SHIP_TO_ORG_ID
    , TO_CHAR(pll.Promised_Date,'dd-MON-yyyy','NLS_DATE_LANGUAGE=AMERICAN') Promised_Date --Committed_Ship_Date
    , (
        SELECT
          plc.MEANING
        FROM
          FND_LOOKUPS PLC
        WHERE
          PLC.LOOKUP_TYPE        = 'FOB'
          AND PH.fob_lookup_code = PLC.LOOKUP_CODE(+)
      )
      FOB
    , ph.attribute1 "Legacy System PO Number"
    , ph.attribute2 "Legacy user PO Number"
    , ph.attribute3 "Legacy Customer Number"
    , ph.attribute4 Legacy_Customer_Name
    , ph.attribute5 "Legacy Customer PO"
    , ph.attribute6 "Import Source"
    , ph.attribute7 "Legacy Warehouse ID"
    , ph.attribute_date1  Ship_window_start_date
    , ph.attribute_date2 Ship_window_end_date
    , TO_CHAR(ph.attribute_date3,'dd-MON-yyyy','NLS_DATE_LANGUAGE=AMERICAN')  BlueRidge_Order_Date
    , TO_CHAR(pl.attribute_date1,'dd-MON-yyyy','NLS_DATE_LANGUAGE=AMERICAN')  Planned_Arrival_Date
    , TO_CHAR(pll.attribute_date1,'dd-MON-yyyy','NLS_DATE_LANGUAGE=AMERICAN') Material_ready_Date_at_Supplier
    , TO_CHAR(pll.attribute_date2,'dd-MON-yyyy','NLS_DATE_LANGUAGE=AMERICAN') Production_Start_Date
    , TO_CHAR(pll.attribute_date3,'dd-MON-yyyy','NLS_DATE_LANGUAGE=AMERICAN') Production_End_Date
    , TO_CHAR(pll.attribute_date4,'dd-MON-yyyy','NLS_DATE_LANGUAGE=AMERICAN') Actual_Cargo_Ready_Date
    , pll.attribute_date5 QAP_Date
    , pll.attribute1 "QAP Status Flag"
    , pll.attribute2 "Freight Forwarder"
    , pll.attribute3 "Container Number"
    , pll.attribute4 "Port Of Arrival"
    , pll.attribute5 "Port Of Shipment"
    , pll.attribute6 "PDC"
    , pll.attribute7 "Booking Number"
    , pll.attribute8 "Rate Shipment Type"
    , pll.attribute9 "Container Size"
    , pll.attribute10 "Vessel & Voyage Information"
      -----------------------------------------Item Columns------------------------------------------------
    , gd.Unit_Weight
    , cas.quantity          cas_quantity
    , cas.height            cas_height
    , cas.width             cas_width
    , cas.Length            cas_length
    , cas.uom_for_dimension cas_uom_for_dim
    , cas.Unit_Volume       cas_unit_volume

    FROM
      po_headers_all           PH
    , po_lines_all             PL
    , po_line_locations_all    PLL
    , fun_fin_business_units_v bu
    , Supplier_Details         sd
    , inv_org_parameters       sorg
    , GTIN_Details             gd
    , GTIN_Details             cas
    , egp_system_items_vl      i
    , egp_item_classes_vl      icv
    WHERE
      1                               =1
      AND PH.po_header_id             = PL.po_header_id
      AND pl.po_line_id               = pll.po_line_id
      AND pll.po_header_id            = ph.po_header_id
      AND bu.Bu_id                    = pll.prc_bu_id
      AND pll.ship_to_organization_id = sorg.organization_id(+)
      AND ph.type_lookup_code        <> 'BLANKET'
      --supplier_join
      AND ph.vendor_site_id = sd.vendor_site_id(+)
      AND ph.vendor_id      = sd.vendor_id(+)
      --item joins
      AND sorg.organization_id(+) = i.organization_id
      AND i.inventory_item_id(+)  = pl.item_id
      AND i.organization_id(+)    = pll.ship_to_organization_id
      AND i.item_catalog_group_id = icv.item_class_id(+)
      --each gtin
      AND i.inventory_item_id = gd.inventory_item_id(+)
      AND i.master_org_id     = gd.organization_id(+)
      AND icv.item_class_code = gd.category_code (+)
      AND gd.pack_type(+)     = 'Each'
      -- case
      AND i.inventory_item_id = cas.inventory_item_id(+)
      AND i.master_org_id     = cas.organization_id(+)
      AND icv.item_class_code = cas.category_code (+)
      AND cas.pack_type(+)    = 'Case'
      AND
      (
        (
          INITCAP(ph.document_status)
        )
        IN (:P_HStatus)
        OR COALESCE (:P_HStatus,NULL) IS NULL
      )
      AND
      (
        (
          INITCAP(Pl.line_status)
        )
        IN (:P_LStatus)
        OR COALESCE (:P_LStatus,NULL) IS NULL
      )
      AND
      (
        (
          sd.party_id
        )
        IN (:P_Supplier)
        OR COALESCE (:P_Supplier,NULL) IS NULL
      )
      AND
      (
        (
          sd.vendor_site_id
        )
        IN (:P_Supplier_Site)
        OR COALESCE (:P_Supplier_Site,NULL) IS NULL
      )
      AND
      (
        :P_Item_Desc IS NULL
        OR
        (
          UPPER(pl.item_description) LIKE UPPER('%' ||
            :P_Item_Desc                            ||
          '%')
        )
      )
	  AND
  (
    (
      TRUNC(pll.promised_date)
    )
    BETWEEN NVL(:P_COMMITTED_SHIP_FROM_DATE, TRUNC(pll.promised_date)) AND NVL(:P_COMMITTED_SHIP_TO_DATE, TRUNC(pll.promised_date))
    OR
    (
      :P_COMMITTED_SHIP_FROM_DATE   IS NULL
      AND :P_COMMITTED_SHIP_TO_DATE IS NULL
      AND pll.promised_date           IS NULL
    )
  )
	  -- and  pll.attribute7 is not null-----------please remove it
	  -- and gd.Unit_Weight is not null
  )
  t
WHERE
  1 =1
  AND
  (
    t.org_id IN (:P_Proc_BU)
    OR COALESCE(:P_Proc_BU, NULL) IS NULL
  )
  AND
  (
    TRUNC(t.Ship_window_start_date) >= NVL(:P_Ship_window_start_date,TRUNC(t.Ship_window_start_date))
    OR
    (
      :P_Ship_window_start_date    IS NULL
      AND t.Ship_window_start_date IS NULL
    )
  )
  --AND t.Ship_window_start_date is not null
  AND
  (
    TRUNC(t.Ship_window_end_date) <= NVL(:P_Ship_window_end_date,TRUNC(t.Ship_window_end_date))
    OR
    (
      :P_Ship_window_end_date    IS NULL
      AND t.Ship_window_end_date IS NULL
    )
  )
  
  AND
  (
    (
      TRUNC(t.QAP_DATE)
    )
    BETWEEN NVL(:P_QAP_FROM_DATE, TRUNC(t.QAP_DATE)) AND NVL(:P_QAP_TO_DATE, TRUNC(t.QAP_DATE))
    OR
    (
      :P_QAP_FROM_DATE   IS NULL
      AND :P_QAP_TO_DATE IS NULL
      AND t.QAP_DATE     IS NULL
    )
  )
  AND
  (
    :P_PO_Number IS NULL
    OR
    (
      UPPER(t.PO) LIKE UPPER('%' ||
        :P_PO_Number             ||
      '%')
    )
  )
  AND
  (
    :P_Item IS NULL
    OR
    (
      UPPER(t.ITEM) LIKE UPPER('%' ||
        :P_Item                    ||
      '%')
    )
  )
  AND
  (
    :P_Shipment_Number IS NULL
    OR
    (
      UPPER(t.SHIP_NUM) LIKE UPPER('%' ||
        :P_Shipment_Number             ||
      '%')
    )
  )
  AND
  (
    :P_Legacy_Customer_Name IS NULL
    OR
    (
      UPPER(t.Legacy_Customer_Name) LIKE UPPER('%' ||
        :P_Legacy_Customer_Name                    ||
      '%')
    )
  )
ORDER BY
  PO
, PO_LINE_NUM
, SHIP_NUM