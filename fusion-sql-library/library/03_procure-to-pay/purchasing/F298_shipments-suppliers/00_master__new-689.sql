-- ============================================================
-- REPORT  : Shipments Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_CATEGORIES_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, FUN_FIN_BUSINESS_UNITS_V, HR_LOCATIONS_ALL, HZ_PARTIES, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_UNITS_OF_MEASURE_VL, PER_PERSON_NAMES_F, PO_ACTION_HISTORY, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATIONS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINES_ALL, PO_LOOKUP_CODES, PO_ORIG_LINE_LOCATIONS, PO_ORIG_LINE_LOCATIONS_ALL_V, PO_VERSIONS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_AGREEMENT_NUMBER, :P_BUYER, :P_COMMITTED_DAYS, :P_COMMITTED_SHIP_FROM_DATE, :P_COMMITTED_SHIP_TO_DATE, :P_CREATION_FROM_DATE, :P_CREATION_TO_DATE, :P_HSTATUS, :P_IMPORT_SOURCE, :P_ITEM_NUMBER, :P_LSTATUS, :P_PO_NUMBER, :P_PROC_BU, :P_RECIEVING_LOCATION, :P_SSTATUS, :P_SUPPLIER, :P_SUPPLIER_SITE, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 689.sql (last saved 2025-07-28)
-- FAMILY  : F298 (master)
-- TAGS    : shipments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--  Change Log UAT
--  **********************************************************************
--  Date         Author  Issue#/Ticket                 Change
--  10May22      Uday    1B-UAT-215       New columns as per user requirement.communication date,edit comments,reject comments, notes to supplier
--  12May22      Uday                     NVL(OCSD)
--  19May        Uday    1B-UAT-296       Add 'Import Source' to reporting selection search criteria
--  19May        Uday    1B-UAT-215       communication date, edit comments, reject comments, notes to supplier added to the query
--  20May        Uday    ERP-ITSM-0364    Add Legacy PO Line to PO Direct list report
--  24-05-2022   Varun   ERP-ITSM-0371    added attribute14 from po_line_locations
--  31-05-2022   Uday    ERP-ITSM-0417    Incorrect Acknowledgement Date(Added MIN) 	
-- 01-06-2022   Uday   ERP-ITSM-0445    Original_Committed_Ship_Date
-- 10-06-2022   Rakesh   ERP-ITSM-0531       modifications on Original_Committed_Ship_Date
-- **********************************************************************
WITH transfer_order AS
  (
    SELECT
      ph.po_header_id
    , pl.PO_LINE_ID
    , pll.LINE_LOCATION_ID
    , Listagg(itoh.header_number,', ') within group (order by itol.line_number) header_number
      --, itol.line_number
    , itol.attribute_char1 po_num
    , itol.attribute_char2 po_line_num
      -- , itol.attribute_char3 po_sch_num
    , Listagg(to_char(itol.creation_date, 'DD-MM-YYYY'),', ') within group (order by itol.line_number) STO_line_creation_date
      --  , itol.creation_date   STO_line_creation_date
    FROM
      po_headers_all             PH
    , po_lines_all               pl
    , po_line_locations_all      pll
    , INV_TRANSFER_ORDER_HEADERS itoh
    , INV_TRANSFER_ORDER_LINES   itol
    WHERE
      1                        =1
      AND ph.po_header_id      = pl.po_header_id
      AND pl.po_line_id        = pll.po_line_Id
      AND itoh.HEADER_ID       = itol.HEADER_ID
      AND itol.attribute_char2 = pl.LINE_NUM
      AND itol.attribute_char1 = ph.SEGMENT1
      AND itol.attribute_char3 = pll.shipment_num
      and ITOL.STATUS_LOOKUP  != 'CANCELED'
      -- and ph.segment1='EE-1539-T'
      -- and pl.line_num= '1'
    group by
      ph.po_header_id
    , pl.PO_LINE_ID
    , pll.LINE_LOCATION_ID
      -- , itol.line_number
    , itol.attribute_char1
    , itol.attribute_char2
      -- , itol.attribute_char3
      -- , itol.creation_date
  )
, Supplier_Details AS
  (
    SELECT
      hp.party_name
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
, Style_Item AS
  (
    SELECT
      e.inventory_item_id
    , e.organization_id
    , e.style_item_id
    , e1.item_number style_item_number
    , e.item_number  original_item_number
    FROM
      egp_system_items_vl e
    , egp_system_items_vl e1
    WHERE
      1                     =1
      AND e.STYLE_ITEM_ID   = e1.inventory_item_id
      AND e.organization_id = e1.organization_id
      AND e.organization_id = e.master_org_id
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
, Item_Sourcing_Category AS
  (
    SELECT *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.ATTRIBUTE_CHAR1 Sourcing_Primary_Category
        , e.ATTRIBUTE_CHAR2 Sourcing_Sub_Category
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_ITEM_SOURCING_CATEGORY' )
          AND implementation_date IS NOT NULL
          -- AND organization_id = :p_morg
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
, Packaging_Attributes AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1 FSC_Indicator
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
          UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS'
                                  ,'MD_POD')
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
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
, Reject_notes AS
  (
    SELECT
      note
    , ACTION_CODE
    , ACTION_DATE
    , OBJECT_ID     -- pha.po_header_id
    , po_version_id -- pha.CURRENT_VERSION_ID
    FROM
      po_action_history pah_final
    WHERE
      1                =1
      AND sequence_num =
      (
        SELECT
          CASE
            WHEN pah1.action_code IN ('REJECT')
              THEN sequence_num
              ELSE sequence_num+1
          END new_sequence_num
        FROM
          po_action_history pah1
        WHERE
          pah1.sequence_num =
          (
            SELECT
              MAX(sequence_num)
            FROM
              po_action_history pah2
            WHERE
              pah1.object_id       = pah2.object_id
              AND action_code      = 'REJECT'
              AND object_type_code = 'PO'
          )
          AND pah1.action_code IN ('REJECT')
          AND pah1.object_type_code = 'PO'
          AND pah1.object_id        = pah_final.object_id
      )
      -- and pah_final.object_id        = 300000009334801 -- PO_HEADER_ID
      -- and pah_final.po_version_id    = 300000009334856-- CURRENT_VERSION_ID
      AND pah_final.object_type_code = 'PO'
  )
, BPA_DETAILS AS
  (
    SELECT *
    FROM
      (
        SELECT
          pha_bpa.segment1      BPA_NUMBER
        , pla_bpa.line_num      BPA_LINE_NUMBER
        , flv.meaning           BPA_STATUS
        , pha_bpa.creation_date BPA_CREATION_DATE
        , pla_bpa.QUANTITY_COMMITTED
        , NULL AVAILABLE
        , pha_bpa.po_header_id
        , pla_bpa.po_line_id
        FROM
          po_headers_all       pha_bpa
        , po_lines_all         pla_bpa
        , fnd_lookup_values_vl flv
        WHERE
          1                            = 1
          AND pha_bpa.po_header_id     = pla_bpa.po_header_id
          AND flv.lookup_code          = pla_bpa.line_status
          AND pha_bpa.type_lookup_code = 'BLANKET'
          AND flv.LOOKUP_TYPE          = 'AGREEMENT_LINE_STATUS'
      )
  )
, sub_rct AS
  (
    SELECT DISTINCT
      /*+ MATERIALIZE FULL PARALLEL(35) */
      -- rsh.RECEIPT_NUM           RECEIPT_NUM
      -- , rsh.shipment_num          shipment_num
      -- , rsh.EXPECTED_RECEIPT_DATE EXPECTED_RECEIPT_DATE
      -- , rsh.COMMENTS              COMMENTS
      -- , rsh.SPECIAL_HANDLING_CODE SPECIAL_HANDLING_CODE
      --, MIN(rt.transaction_date)  receipt_date
      -- , rsh.SHIPMENT_HEADER_ID    SHIPMENT_HEADER_ID
      -- , rt.TRANSFER_ORDER_LINE_ID TRANSFER_ORDER_LINE_ID
      --(rt.transaction_date) receipt_date
      -- , SUM(rt.quantity)          quantity
      -- , SUM(DECODE(transaction_type
      -- ,'RECEIVE', rt.quantity
      -- , 0)) receive_qty
      -- , SUM(DECODE(transaction_type
      -- ,'ACCEPT', rt.quantity
      -- , 0)) Accept_qty
      -- , SUM(DECODE(transaction_type
      -- ,'DELIVER', rt.quantity
      -- , 0))                deliver_qty
      -- , COUNT(DISTINCT rsh.RECEIPT_NUM) CountReceipts
      --Listagg(to_char(rt.transaction_date, 'dd-mm-yy'),', ') within group (order by rt.PO_LINE_ID ) receipt_date
      -- rt.PO_HEADER_ID
      -- , rt.PO_LINE_ID
      rt.PO_LINE_LOCATION_ID
      --,Listagg( rsl.QUANTITY_RECEIVED,', ') within group (order by rt.PO_LINE_ID ) QUANTITY_RECEIVED
      --,listagg(rsl.QUANTITY_RECEIVED,',' ON OVERFLOW TRUNCATE '~~~') within GROUP (ORDER BY rt.PO_LINE_ID) OVER (PARTITION BY rt.PO_LINE_ID) QUANTITY_RECEIVED
    , Max(listagg(rt.transaction_date,',' ON OVERFLOW TRUNCATE '~~~') within GROUP (ORDER BY rt.PO_LINE_LOCATION_ID)) OVER (PARTITION BY rt.PO_LINE_LOCATION_ID) receipt_date
      --, rsl.QUANTITY_RECEIVED
    FROM
      RCV_SHIPMENT_HEADERS rsh
    , RCV_SHIPMENT_LINES   rsl
    , RCV_TRANSACTIONS     rt
    WHERE
      1 = 1
      -- and rsl.QUANTITY_RECEIVED<>0
      AND rsh.SHIPMENT_HEADER_ID = rsl.SHIPMENT_HEADER_ID
      AND rsl.SHIPMENT_HEADER_ID = rt.SHIPMENT_HEADER_ID
      AND rsl.SHIPMENT_LINE_ID   = rt.SHIPMENT_LINE_ID
      and TRANSACTION_TYPE       = 'RECEIVE'
      --And rsl.po_Header_id=2473
      -- and rt.PO_LINE_LOCATION_ID= 1711
    GROUP BY
      -- rsh.RECEIPT_NUM
      -- , rsh.shipment_num
      -- , rsh.EXPECTED_RECEIPT_DATE
      -- , rsh.SHIPMENT_HEADER_ID
      -- , rsh.COMMENTS
      -- , rsh.SPECIAL_HANDLING_CODE
      -- , rt.TRANSFER_ORDER_LINE_ID
      rt.transaction_date
      -- ,rt.PO_HEADER_ID
      -- , rt.PO_LINE_ID
    , rt.PO_LINE_LOCATION_ID
      --, rsl.QUANTITY_RECEIVED
  )
SELECT                   *
FROM
  (
    SELECT
      bu.bu_name PROC_BU
    , bu.bu_id   org_id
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
    , sd.party_name       SUPPLIER
    , sd.vendor_site_code SUPPLIER_SITE
    , ph.segment1         PO
    , pl.line_num         PO_LINE_NUM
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
          item_number
        FROM
          egp_system_items_b esi
        WHERE
          esi.inventory_item_id   = pl.item_id
          AND esi.organization_id = pll.ship_to_organization_id
      )
      ITEM
    , TRANSLATE(pl.item_description,CHR(10) ||
        CHR(11)                             ||
        CHR(13),' ')          ITEM_DESC
    , TO_NUMBER(Pll.quantity) QTY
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
    , NVL(pll.quantity_shipped,0)   QTY_SHIPPED
    , NVL(pll.quantity_received,0)  QTY_RCVD
    , NVL(pll.quantity_accepted,0)  QTY_ACCEPTED
    , NVL(pll.quantity_rejected,0)  QTY_REJECT
    , NVL(pll.quantity_billed,0)    QTY_BILLED
    , NVL(pll.quantity_cancelled,0) QTY_CANCELLED
      -- , (sum(NVL(pda.quantity_delivered,0)) over (partition by pll.line_location_id)) QTY_DELIVERED
    , (
        SELECT
          SUM(NVL(rt.quantity,0))
        FROM
          rcv_transactions rt
        WHERE
          rt.po_line_id              = pl.po_line_id
          AND rt.transaction_type    = 'RETURN TO VENDOR'
          AND rt.po_header_id        = ph.po_header_id
          AND rt.po_line_location_id = pll.line_location_id
        GROUP BY
          rt.po_header_id
        , rt.po_line_id
        , rt.po_line_location_id
      )
                                                                                                                       QTY_RET_TO_VENDOR
    , Pll.quantity - ( NVL(pll.quantity_shipped, 0) + NVL(pll.quantity_received, 0) + NVL(pll.quantity_cancelled, 0) ) BALANCE_SHIP_QTY
    , Pll.quantity - ( NVL(pll.quantity_received, 0) + NVL(pll.quantity_cancelled, 0) )                                BALANCE_TO_RCV
    , ( NVL(pll.quantity_received, 0) - NVL(pll.quantity_billed, 0) )                                                  BALANCE_TO_INV
    , pll.Need_By_Date                                                                                                 Planned_Ship_Date
    , (
        SELECT
          MIN(pah.ACTION_DATE)
        FROM
          po_action_history pah
        WHERE
          pah.action_code   = 'ACCEPT'
          AND pah.OBJECT_ID = ph.po_header_id
      )
      AS ACKNOWLEDEGMENT_DATE
    , pll.Promised_Date
    , NVL(pll.attribute_date6, ORIG.PROMISED_DATE
      /* SELECT
      pollav.promised_date
      FROM
      po_orig_line_locations_all_v pollav
      WHERE
      pollav.line_location_id = pll.line_location_id */
      ) Original_Committed_Ship_Date
    , (
        SELECT
          display_name
        FROM
          per_person_names_f p
        WHERE
          p.person_id     = ph.agent_id
          AND p.name_type = 'GLOBAL'
          -- AND ROWNUM      = 1
          AND EFFECTIVE_END_DATE >= SYSDATE
      )
                             BUYER
    , sorg.organization_code SHIP_TO_ORG
    , sorg.organization_id   SHIP_TO_ORG_ID
    , pll.ship_to_location_id
    , (
        SELECT
          location_code
        FROM
          hr_locations_all hl
        WHERE
          hl.location_id = pll.ship_to_location_id
      )
      LOCATION
    , (
        SELECT
          c.category_code
        FROM
          egp_categories_b c
        WHERE
          c.category_id = pl.category_id
      )
                               CATEGORY
    , to_number(pl.unit_price) UNIT_PRICE
    , ph.currency_code         CURR_CODE
    , pll.shipment_num         SHIP_NUM
    , ( ph.segment1 ||
      '.'           ||
        pl.line_num ||
      '.'           ||
        pll.shipment_num ) schedule_line_number
    , (
        SELECT
          pha.segment1
        FROM
          po_headers_all pha
        WHERE
          pha.po_header_id = pl.from_header_id
      )
      AGREEMENT
    , (
        SELECT
          pla.line_num
        FROM
          po_lines_all pla
        WHERE
          1                  =1
          AND pla.po_line_id = pl.FROM_LINE_ID
      )
      AGREEMENT_LINE_NUM
    , DECODE(PLL.MATCHING_BASIS
             , 'QUANTITY', NVL(Pll.quantity ,0)*NVL(pl.unit_price,0)
             , PLL.AMOUNT) value
      --, pll.amount amount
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
      --, pll.schedule_status
    , (
        SELECT
          plc.displayed_field
        FROM
          po_lookup_codes plc
        WHERE
          lookup_type                   = 'DESTINATION TYPE'
          AND enabled_flag              = 'Y'
          AND PLL.destination_type_code = plc.lookup_code(+)
      )
      destination_type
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
    , pll.last_update_date
    , pll.last_updated_by
      ----------------------------------------------------------
    , pl.attribute1 legacy_Line_id
    , ph.attribute1 "Legacy System PO Number"
    , ph.attribute2 "Legacy user PO Number"
    , ph.attribute3 "Legacy Customer Number"
    , ph.attribute4 "Legacy Customer Name"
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
    , pll.attribute9 "Container Size"
    , pll.attribute10 "Vessel & Voyage Information"
    , pll.attribute11 "Container Grouping Number"
    , pll.attribute_date6         QAP_Accept_Date
    , pll.attribute_date7         QAP_Reject_or_Hold_Date
    , SYSDATE + :P_Committed_days new_promised_date
    , DECODE(PLL.SCHEDULE_STATUS
             , 'OPEN', NULL
             , toh.header_number) Transfer_order_number
      -- , toh.header_number           Transfer_order_number
    , gd.GTIN_No
    , gd.quantity Units_per_case
    , ct.MD_Master_Category
    , isc.Sourcing_Primary_Category
    , isc.Sourcing_Sub_Category
    , pa.FSC_Indicator
      --, to_char(null) Sourcing_Primary_Category
      --, to_char(null) Sourcing_Sub_Category
      --, to_char(null) Master_Category
    , ct.Licensor Licensor
      --, to_char(null) FSC_Indicator
    , SI.style_item_number style_item
      --SourcingID
    , soi.related_item_description sourcing_description
    , soi.related_items            sourcing_items
      --MasterProductID
    , mpi.related_item_description                    MasterProduct_description
    , mpi.related_items                               MasterProduct_items
    , NVL(pll.attribute_date6-7,ORIG.PROMISED_DATE-7) Signed_Actual_Cargo_Ready_Date
    , (
        select
          max(pah.ACTION_DATE)
        from
          po_action_history pah
        WHERE
          1                            =1
          and pah.object_id            = ph.po_header_id
          and pah.object_type_code     = 'PO'
          and pah.OBJECT_SUB_TYPE_CODE = 'STANDARD'
          and pah.ACTION_CODE          ='COMMUNICATION'
      )
      communication_date
    , (
        SELECT
          REPLACE(REPLACE(Version.CHANGE_ORDER_DESC,CHR(10),''), CHR(13), '') CHANGE_ORDER_DESC
        FROM
          PO_VERSIONS Version
        WHERE
          PH.CURRENT_VERSION_ID = Version.VERSION_ID
          AND PH.PO_HEADER_ID   = Version.PO_HEADER_ID
          AND rownum            = 1
      )
              edit_comments
    , RN.note reject_comments
      --, replace(PH.NOTE_TO_VENDOR, CHAR(13),'') notes_to_supplier
    , REPLACE(replace(PH.NOTE_TO_VENDOR,CHR(10),''), CHR(13), '') notes_to_supplier
    , ph.attribute6                                               import_source
      -- BPA Details
    , bpa.BPA_NUMBER
    , bpa.BPA_LINE_NUMBER
    , CASE
        WHEN bpa.BPA_NUMBER IS NOT NULL
          THEN bpa.BPA_NUMBER||
          '.'                ||
            bpa.BPA_LINE_NUMBER
          ELSE NULL
      END BPA_UNIQUE_ID
    , bpa.BPA_STATUS
    , bpa.BPA_CREATION_DATE
    , bpa.QUANTITY_COMMITTED bpa_qty
      --, bpa.QUANTITY_COMMITTED - TO_NUMBER(Pll.quantity) BPA_AVAILABILITY
      /*, bpa.QUANTITY_COMMITTED - ( SUM(Pll.quantity) OVER( PARTITION BY bpa.BPA_NUMBER ORDER BY
      bpa.BPA_NUMBER, ph.creation_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW ) ) BPA_AVAILABILITY*/
    , bpa.QUANTITY_COMMITTED - ( sum(Pll.quantity) OVER( PARTITION BY bpa.BPA_NUMBER,bpa.BPA_LINE_NUMBER ORDER BY
                                                        ph.creation_date,ph.segment1,pl.line_num,pll.shipment_num ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW ) ) BPA_AVAILABILITY
    , ph.po_header_id
    , pl.po_line_Id
    , pll.line_location_id
    , PLL.attribute14 delay_reason
      --, rct.receipt_date           reporting_Actual_ship_date
      --,DECODE(PLL.SCHEDULE_STATUS, 'OPEN', NULL, to_char(to_date(rct.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')) reporting_Actual_ship_date
    , DECODE(PLL.SCHEDULE_STATUS
             , 'OPEN', NULL
             , substr((to_char(to_date(rct.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')), 1, 3)||
                 decode(substr((to_char(to_date(rct.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')), 4, 2)
                        , 1,'Jan', 2,'Feb', 3,'Mar', 4,'Apr', 5,'May', 6,'Jun', 7,'Jul', 8,'Aug', 9,'Sep', 10,'Oct', 11,'Nov', 12,'Dec')||
                 substr((to_char(to_date(rct.receipt_date,'YYYY-MM-DD'),'DD-MM-YYYY')), 6, 5)) reporting_Actual_ship_date
    , DECODE(PLL.SCHEDULE_STATUS
             , 'OPEN', NULL
             , substr(toh.STO_line_creation_date, 1, 3)||
                 decode(substr(toh.STO_line_creation_date, 4, 2)
                        , 1,'Jan', 2,'Feb', 3,'Mar', 4,'Apr', 5,'May', 6,'Jun', 7,'Jul', 8,'Aug', 9,'Sep', 10,'Oct', 11,'Nov', 12,'Dec') ||
                 substr(toh.STO_line_creation_date, 6, 5)                                                                                ||
                 substr(toh.STO_line_creation_date, 11, 5)                                                                               ||
                 decode(substr(toh.STO_line_creation_date, 16, 2)
                        , 1,'Jan', 2,'Feb', 3,'Mar', 4,'Apr', 5,'May', 6,'Jun', 7,'Jul', 8,'Aug', 9,'Sep', 10,'Oct', 11,'Nov', 12,'Dec') ||
                 substr(toh.STO_line_creation_date, 18, 5)) reporting_sto_creation_date
      --, toh.STO_line_creation_date reporting_sto_creation_date
    , pll.attribute13 As Ocean_carrier
    FROM
      po_headers_all           PH
    , po_lines_all             PL
    , po_line_locations_all    PLL
    , fun_fin_business_units_v bu
      -- , PO_DISTRIBUTIONS_ALL  PDA
    , transfer_order     TOH
    , inv_org_parameters sorg
      ------
    , egp_system_items_vl    mi
    , egp_item_classes_vl    micv
    , GTIN_Details           gd
    , Packaging_Attributes   pa
    , Category               ct
    , Supplier_Details       sd
    , Style_Item             si
    , Sourcing_item          soi
    , MasterProduct_item     mpi
    , Item_Sourcing_Category isc
    , PO_ORIG_LINE_LOCATIONS ORIG
    , Reject_notes           RN
    , bpa_details            bpa
    , sub_rct                rct
    WHERE
      1=1
      ------------------------
      --and rct.QUANTITY_RECEIVED<>0
      AND PH.po_header_id      = PL.po_header_id
      AND pl.po_line_id        = pll.po_line_id
      AND pll.po_header_id     = ph.po_header_id
      AND bu.bu_id             = pll.prc_bu_id
      AND ph.type_lookup_code <> 'BLANKET'
      AND NVL (pll.PROMISED_DATE,SYSDATE) BETWEEN SYSDATE - 1000 AND SYSDATE + NVL(:P_Committed_days,1000)
      AND ph.po_header_id             = toh.po_header_id (+)
      AND pl.po_line_Id               = toh.po_line_Id (+)
      AND pll.line_location_id        = toh.line_location_id(+)
      AND pll.ship_to_organization_id = sorg.organization_id(+)
      -----------item joins
      AND sorg.organization_id(+)  = mi.organization_id
      AND mi.inventory_item_id(+)  = pl.item_id
      AND mi.organization_id(+)    = pll.ship_to_organization_id
      AND mi.item_catalog_group_id = micv.item_class_id(+)
      --category
      AND mi.inventory_item_id = ct.inventory_item_id(+)
      AND mi.master_org_id     = ct.organization_id(+)
      AND micv.item_class_code = ct.category_code (+)
      --gtin
      AND mi.inventory_item_id = gd.inventory_item_id(+)
      AND mi.master_org_id     = gd.organization_id(+)
      AND micv.item_class_code = gd.category_code (+)
      AND gd.pack_type(+)      = 'Case'
      --packaging attributes (fsc indicator)
      AND mi.inventory_item_id = PA.inventory_item_id(+)
      AND mi.master_org_id     = PA.organization_id(+)
      AND micv.item_class_code = PA.category_code (+)
      --style_item
      AND mi.inventory_item_id = si.inventory_item_id(+)
      AND mi.master_org_id     = si.organization_id(+)
      -- Sourcing item
      AND mi.inventory_item_id = soi.inventory_item_id(+)
      AND mi.master_org_id     = soi.organization_id(+)
      --Master Product ID
      AND mi.inventory_item_id = mpi.inventory_item_id(+)
      AND mi.master_org_id     = mpi.organization_id(+)
      --item_sourcing_join
      AND mi.inventory_item_id = isc.inventory_item_id(+)
      AND mi.master_org_id     = isc.organization_id(+)
      AND micv.item_class_code = isc.category_code (+)
      --BPA Joins
      AND bpa.po_header_id(+) = pl.from_header_id
      AND bpa.po_line_id(+)   = pl.FROM_LINE_ID
      --supplier_join
      AND ph.vendor_site_id     = sd.vendor_site_id
      AND ph.vendor_id          = sd.vendor_id
      AND pll.LINE_LOCATION_ID  = ORIG.LINE_LOCATION_ID(+)
      AND ph.po_header_id       = RN.OBJECT_id(+)
      AND ph.CURRENT_VERSION_ID = RN.po_version_id(+)
      AND pll.line_location_id  = rct.PO_LINE_LOCATION_ID(+)
      -- AND pll.PO_line_id        = rct.PO_line_id(+)
      -- AND pll.PO_Header_id      = rct.PO_Header_id(+)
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
          INITCAP(pll.schedule_status)
        )
        IN (:P_SStatus)
        OR COALESCE (:P_SStatus,NULL) IS NULL
      )
      AND
      (
        (
          INITCAP(ph.document_status)
        )
        IN (:P_HStatus)
        OR COALESCE (:P_HStatus,NULL) IS NULL
      )
  )
  t
WHERE
  1            =1
  AND category ='Purchasing'
  AND
  (
    t.org_id IN (:P_Proc_BU)
    OR COALESCE(:P_Proc_BU, NULL) IS NULL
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
      TRUNC(t.creation_date)
    )
    BETWEEN NVL(:P_CREATION_FROM_DATE, TRUNC(t.creation_date)) AND NVL(:P_CREATION_TO_DATE, TRUNC(t.creation_date))
    OR
    (
      :P_CREATION_FROM_DATE   IS NULL
      AND :P_CREATION_TO_DATE IS NULL
      AND t.creation_date     IS NULL
    )
  )
  AND
  (
    (
      t.SHIP_TO_ORG_ID
    )
    IN (:P_WAREHOUSE)
    OR COALESCE (:P_WAREHOUSE,NULL) IS NULL
  )
  AND
  (
    (
      t.ship_to_location_id
    )
    IN (:P_RECIEVING_LOCATION)
    OR COALESCE (:P_RECIEVING_LOCATION,NULL) IS NULL
  )
  AND
  (
    (
      t.SUPPLIER
    )
    IN (:P_SUPPLIER)
    OR COALESCE (:P_SUPPLIER,NULL) IS NULL
  )
  AND
  (
    (
      t.SUPPLIER_SITE
    )
    IN (:P_SUPPLIER_SITE)
    OR COALESCE (:P_SUPPLIER_SITE,NULL) IS NULL
  )
  AND
  (
    (
      t.BUYER
    )
    IN (:P_BUYER)
    OR COALESCE (:P_BUYER,NULL) IS NULL
  )
  AND
  (
    :P_PO_NUMBER IS NULL
    OR
    (
      UPPER(t.PO) LIKE UPPER('%' ||
        :P_PO_NUMBER             ||
      '%')
    )
  )
  AND
  (
    :P_AGREEMENT_NUMBER IS NULL
    OR
    (
      UPPER(AGREEMENT) LIKE UPPER('%' ||
        :P_AGREEMENT_NUMBER           ||
      '%')
    )
  )
  AND
  (
    :P_IMPORT_SOURCE is null
    OR
    (
      UPPER(t.import_source) LIKE UPPER('%' ||
        :P_IMPORT_SOURCE                    ||
      '%')
    )
  )
  AND
  (
    :P_item_number IS NULL
    OR
    (
      UPPER(t.item) LIKE UPPER('%' ||
        :P_item_number             ||
      '%')
    )
  )
  --AND t.import_source = NVL(:P_IMPORT_SOURCE,t.import_source)
  --and ph.segment1 ='PO110000611'
  --and t.po in( 'PO110000611','PO11010001846')
ORDER BY
  PO
, PO_LINE_NUM
, SHIP_NUM
  -- )