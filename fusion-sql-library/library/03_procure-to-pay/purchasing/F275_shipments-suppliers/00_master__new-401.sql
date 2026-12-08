-- ============================================================
-- REPORT  : Shipments Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, FUN_FIN_BUSINESS_UNITS_V, HZ_PARTIES, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, INV_UOM_CLASSES_B, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINES_ALL, PO_LOOKUP_CODES, PO_ORIG_LINE_LOCATIONS, PO_ORIG_LINE_LOCATIONS_ALL_V, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_COMMITTED_SHIP_FROM_DATE, :P_COMMITTED_SHIP_TO_DATE, :P_CONVERSION, :P_HSTATUS, :P_ITEM, :P_ITEM_DESC, :P_LEGACY_CUSTOMER_NAME, :P_LSTATUS, :P_ORG, :P_PO_NUMBER, :P_PROC_BU, :P_QAP_FROM_DATE, :P_QAP_TO_DATE, :P_SHIP_WINDOW_END_DATE, :P_SHIP_WINDOW_START_DATE, :P_SHIPMENT_NUMBER, :P_SUPPLIER, :P_SUPPLIER_SITE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 401.sql (last saved 2025-07-28)
-- FAMILY  : F275 (master)
-- TAGS    : shipments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--  Change Log
--  **********************************************************************
--  Date            Author              Issue#/Ticket                      Change                	
--  26-05-2022      Ramesh T            ERP-ITSM-0371                      added attribute14 from po_line_locations
--  30-05-2022      Varun Kumar         added UOM Conversion
--  13-06-2022  Uday    ERP-ITSM-0494      Added 'Carton','CBM','Gross Weight','ETD'	
-- **********************************************************************
WITH Supplier_Details AS
  (
    SELECT
      hp.party_name
    , hp.party_id
    , ss.vendor_site_code
    , s.vendor_id
    , ss.vendor_site_id
    FROM
      poz_suppliers            s
    , hz_parties               hp
    , poz_supplier_sites_all_m ss
    WHERE
      1                              =1
      AND s.party_id                 = hp.party_id
      AND ss.vendor_id               = s.vendor_id
      AND s.vendor_type_lookup_code != 'INDIRECT'
  )
,
   -------------------   Added for UOM Conversion -------------------
  base_uom AS
  (
    SELECT
      (
        SELECT
          uom.unit_of_measure
          --uom.last_update_date
        FROM
          INV_UNITS_OF_MEASURE_vl uom
        , INV_UOM_CLASSES_B       cls
        WHERE
          1                             =1
          AND cls.uom_class             = uom.uom_class
          AND UPPER(cls.uom_class_code) = 'DIMENSION'
          AND uom.base_uom_flag         = 'Y'
      )
      base_uom_dim
    , (
        SELECT
          uom.unit_of_measure
          -- ,uom.last_update_date
        FROM
          INV_UNITS_OF_MEASURE_vl uom
        , INV_UOM_CLASSES_B       cls
        WHERE
          1                             =1
          AND cls.uom_class             = uom.uom_class
          AND UPPER(cls.uom_class_code) = 'VOLUME'
          AND uom.base_uom_flag         = 'Y'
      )
      base_uom_vol
    , (
        SELECT
          uom.unit_of_measure
          -- ,uom.last_update_date
        FROM
          INV_UNITS_OF_MEASURE_vl uom
        , INV_UOM_CLASSES_B       cls
        WHERE
          1                             =1
          AND cls.uom_class             = uom.uom_class
          AND UPPER(cls.uom_class_code) = 'WEIGHT'
          AND uom.base_uom_flag         = 'Y'
      )
      base_uom_weight
    , (
        SELECT
          uom.unit_of_measure
        FROM
          INV_UNITS_OF_MEASURE_vl uom
        , INV_UOM_CLASSES_B       cls
        WHERE
          1                             =1
          AND cls.uom_class             = uom.uom_class
          AND UPPER(cls.uom_class_code) = 'QUANTITY'
          AND uom.base_uom_flag         = 'Y'
      )
      base_uom_qty
    FROM
      dual
    WHERE
      1=1
  )
, non_base_uom AS
  (
    SELECT
      (
        SELECT
          'Centimeter'
        FROM
          dual
      )
      base_uom_dim_cm
    , (
        SELECT
          'Cubic Centimeter'
        FROM
          dual
      )
      base_uom_vol_cc
    , (
        SELECT
          'Grams'
        FROM
          dual
      )
      base_uom_weight_gm
    , (
        SELECT
          'Case'
        FROM
          dual
      )
      base_uom_Quantity_CS
    , (
        SELECT
          'Cubic Meter'
        FROM
          dual
      )
      base_uom_vol_CBM
    , (
        SELECT
          'Kilogram'
        FROM
          dual
      )
      base_uom_weight_kg
    FROM
      dual
    WHERE
      1=1
  )
, GTIN_Details AS
  (
    SELECT
      A.*
    , CASE
        WHEN :P_Conversion ='Metric'
          THEN height_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension,base_uom_dim_cm),4)
          ELSE height_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension,base_uom_dim),4)
      END height_1
    , CASE
        WHEN :P_Conversion ='Metric'
          THEN width_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension,base_uom_dim_cm),4)
          ELSE width_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension,base_uom_dim),4)
      END width_1
    , CASE
        WHEN :P_Conversion ='Metric'
          THEN Depth_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension,base_uom_dim_cm),4)
          ELSE Depth_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension,base_uom_dim),4)
      END LENGTH_1
    , CASE
        WHEN :P_Conversion ='Metric'
          THEN Volume_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_volume,base_uom_vol_cc),4)
          ELSE Volume_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_volume,base_uom_vol),4)
      END Unit_Volume_1
    , CASE
        WHEN :P_Conversion ='Metric'
          THEN Volume_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_volume,base_uom_vol_CBM),4)
          ELSE Volume_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_volume,base_uom_vol),4)
      END Unit_Volume_CBM_1
    , CASE
        WHEN :P_Conversion ='Metric'
          THEN Weight_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_weight,base_uom_weight_gm),4)
          ELSE Weight_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_weight,base_uom_weight),4)
      END Unit_Weight_1
    , CASE
        WHEN :P_Conversion ='Metric'
          THEN quantity * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,pack_type,base_uom_Quantity_CS),4)
          ELSE quantity * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,pack_type,base_uom_qty),4)
      END Unit_Quantity_1
    , CASE
        WHEN :P_Conversion ='Metric'
          THEN Weight_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_weight,base_uom_weight_kg),4)
          ELSE Weight_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_weight,base_uom_weight),4)
      END Unit_Weight_KG_1
    FROM
      (
        SELECT -- Union for Finished Goods  item class
          e.inventory_item_id
        , e.organization_id
        , e.attribute_number1 sl_no
        , e.attribute_char1   GTIN_No
        , e.attribute_char2   pack_type
        , e.attribute_char3   base_item
        , e.attribute_number4 quantity
        , e.attribute_number5 height_old
        , e.attribute_number6 width_old
        , e.attribute_number7 Depth_old
        , e.attribute_char5   uom_for_dimension
        , e.attribute_char6   uom_for_volume
        , e.attribute_char7   uom_for_weight
        , e.attribute_number8 Volume_old
        , e.attribute_number9 Weight_old
        , e.category_code
        , base_uom_dim
        , base_uom_vol
        , base_uom_weight
        , BASE_UOM_WEIGHT_KG
        , base_uom_dim_cm
        , base_uom_vol_cc
        , base_uom_weight_gm
        , base_uom_qty
        , base_uom_Quantity_CS
        , base_uom_vol_CBM
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        , base_uom
        , non_base_uom
        WHERE
          1                   =1
          AND e.category_code = 'MD_Finished_Goods'
          AND UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
        UNION
        SELECT -- Union for other than Finished Goods  item class
          e.inventory_item_id
        , e.organization_id
        , e.attribute_number1 sl_no
        , TO_CHAR(NULL)       GTIN_No
        , e.attribute_char1   pack_type
        , TO_CHAR(NULL)       base_item
        , e.attribute_number2 quantity_old
        , e.attribute_number3 height_old
        , e.attribute_number4 width_old
        , e.attribute_number5 Depth_old
        , e.attribute_char2   uom_for_dimension
        , e.attribute_char3   uom_for_volume
        , e.attribute_char4   uom_for_weight
        , e.attribute_number6 Volume_old
        , e.attribute_number7 Weight_old
        , e.category_code
        , base_uom_dim
        , base_uom_vol
        , base_uom_weight
        , BASE_UOM_WEIGHT_KG
        , base_uom_dim_cm
        , base_uom_vol_cc
        , base_uom_weight_gm
        , base_uom_qty
        , base_uom_Quantity_CS
        , base_uom_vol_CBM
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        , base_uom
        , non_base_uom
        WHERE
          1                    =1
          AND e.category_code != 'MD_Finished_Goods'
          AND UPPER(e.context_code) IN ( 'MD_DIMENSIONS' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
      A
  )
, PO_ORIG_LINE_LOCATIONS AS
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
              AND plla.PROMISED_DATE IS NOT NULL
          )
      )
                          PROMISED_DATE
    , POLLV.promised_date xx_promised_date
    FROM
      PO_ORIG_LINE_LOCATIONS_ALL_V POLLV
  )
SELECT
  t.*
FROM
  (
    SELECT
      ------------------------------------------------------PO Columns----------------------
      bu.bu_name PROC_BU
    , bu.BU_id   org_id
    , ph.creation_date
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
    , i.item_number       ITEM
    , TRANSLATE(pl.item_description,CHR(10) ||
        CHR(11)                             ||
        CHR(13),' ') ITEM_DESC
    , Pll.quantity   QTY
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
    , pll.Promised_Date --Committed_Ship_Date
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
    , ph.attribute_date2  Ship_window_end_date
    , ph.attribute_date3  BlueRidge_Order_Date
    , pl.attribute_date1  Planned_Arrival_Date
    , pll.attribute_date1 Material_ready_Date_at_Supplier
    , pll.attribute_date2 Production_Start_Date
    , pll.attribute_date3 Production_End_Date
    , pll.attribute_date4 Actual_Cargo_Ready_Date
      -- , pll.attribute_date4-7 Signed_Actual_Cargo_Ready_Date
    , pll.attribute_date5 QAP_Date
    , pll.attribute1 "QAP Status Flag"
    , pll.attribute2 "Freight Forwarder"
    , pll.attribute3 "Container Number"
    , pll.attribute4 "Port Of Arrival"
    , pll.attribute5 "Port Of Shipment"
    , pll.attribute6 "PDC"
    , pll.attribute7 "Booking Number"
    , pll.attribute8 "Rate Shipment Type"
    , pll.attribute9 "ContainerSize"
    , pll.attribute10 "Vessel & Voyage Information"
      -----------------------------------------Item Columns------------------------------------------------
    , CAS.Weight_old        Unit_Weight
    , cas.quantity          cas_quantity
    , cas.height_old        cas_height
    , cas.width_old         cas_width
    , cas.Depth_old         cas_length
    , cas.uom_for_dimension cas_uom_for_dim
    , cas.Volume_old        cas_unit_volume
    , ORIG.PROMISED_DATE-7  Signed_Actual_Cargo_Ready_Date
    , pll.attribute14       delay_reason
      ------------------------------------------- UOM Conversion --------------------------------------------
    , cas.height_1          height_1
    , cas.width_1           width_1
    , cas.Length_1          Length_1
    , cas.Unit_Volume_1     Volume_1
    , cas.Unit_Weight_1     weight_1
    , cas.Unit_Quantity_1   quantity_1
    , cas.Unit_Volume_CBM_1 Volume_CBM_1
    , cas.Unit_Weight_KG_1  Weight_KG_1
    , CASE
        WHEN :P_Conversion ='Imperial'
          THEN cas.base_uom_weight
          ELSE cas.base_uom_weight_gm
      END AS uom_for_weight_1
    , CASE
        WHEN :P_Conversion ='Imperial'
          THEN cas.base_uom_vol
          ELSE cas.base_uom_vol_cc
      END AS uom_for_volume_1
    , CASE
        WHEN :P_Conversion ='Imperial'
          THEN cas.base_uom_dim
          ELSE cas.base_uom_dim_cm
      END AS uom_for_dimension_1
    , CASE
        WHEN :P_Conversion ='Imperial'
          THEN cas.base_uom_qty
          ELSE cas.base_uom_Quantity_CS
      END AS uom_for_Quantity_1
    , CASE
        WHEN :P_Conversion ='Imperial'
          THEN cas.base_uom_vol
          ELSE cas.base_uom_vol_CBM
      END AS uom_for_volume_CBM_1
    , CASE
        WHEN :P_Conversion ='Imperial'
          THEN cas.base_uom_weight
          ELSE cas.base_uom_weight_kg
      END           AS uom_for_weight_KG_1
    , to_date(Null) as ETD
    FROM
      po_headers_all           PH
    , po_lines_all             PL
    , po_line_locations_all    PLL
    , fun_fin_business_units_v bu
    , Supplier_Details         sd
    , inv_org_parameters       sorg
      -- , GTIN_Details             gd
    , GTIN_Details           cas
    , egp_system_items_vl    i
    , egp_item_classes_vl    icv
    , PO_ORIG_LINE_LOCATIONS ORIG
    WHERE
      1                               =1
      AND PH.po_header_id             = PL.po_header_id
      AND pl.po_line_id               = pll.po_line_id
      AND pll.po_header_id            = ph.po_header_id
      AND bu.Bu_id                    = pll.prc_bu_id
      AND pll.ship_to_organization_id = sorg.organization_id(+)
      AND ph.type_lookup_code        <> 'BLANKET'
      --supplier_join
      AND ph.vendor_site_id = sd.vendor_site_id
      AND ph.vendor_id      = sd.vendor_id
      --item joins
      AND sorg.organization_id(+) = i.organization_id
      AND i.inventory_item_id(+)  = pl.item_id
      AND i.organization_id(+)    = pll.ship_to_organization_id
      AND i.item_catalog_group_id = icv.item_class_id(+)
      -- each gtin
      -- AND i.inventory_item_id = gd.inventory_item_id(+)
      -- AND i.master_org_id     = gd.organization_id(+)
      -- AND icv.item_class_code = gd.category_code (+)
      -- AND gd.pack_type(+)     = 'Each'
      -- case
      AND i.inventory_item_id      = cas.inventory_item_id(+)
      AND i.master_org_id          = cas.organization_id(+)
      AND icv.item_class_code      = cas.category_code (+)
      AND cas.pack_type(+)         = 'Case'
      AND ORIG.LINE_LOCATION_ID(+) = pll.LINE_LOCATION_ID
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
      )and (
         (
          pll.ship_to_organization_id
        )
        IN (:P_Org)
        OR COALESCE (:P_Org,NULL) IS NULL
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
      TRUNC(t.promised_date)
    )
    BETWEEN NVL(:P_COMMITTED_SHIP_FROM_DATE, TRUNC(t.promised_date)) AND NVL(:P_COMMITTED_SHIP_TO_DATE, TRUNC(t.promised_date))
    OR
    (
      :P_COMMITTED_SHIP_FROM_DATE   IS NULL
      AND :P_COMMITTED_SHIP_TO_DATE IS NULL
      AND t.promised_date           IS NULL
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