-- ============================================================
-- REPORT  : Suppliers Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_CATEGORIES_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, FUN_FIN_BUSINESS_UNITS_V, HR_LOCATIONS_ALL, HZ_PARTIES, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_UNITS_OF_MEASURE_VL, PER_PERSON_NAMES_F, PO_ACTION_HISTORY, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_LOOKUP_CODES, PO_ORIG_LINE_LOCATIONS_ALL_V, POZ_SUPPLIER_CONTACTS_V, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIER_USERS_V, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_AGREEMENT_NUMBER, :P_BUYER, :P_COMMITTED_DAYS, :P_COMMITTED_SHIP_FROM_DATE, :P_COMMITTED_SHIP_TO_DATE, :P_CREATION_FROM_DATE, :P_CREATION_TO_DATE, :P_HSTATUS, :P_LSTATUS, :P_PO_NUMBER, :P_PROC_BU, :P_RECIEVING_LOCATION, :P_SSTATUS, :P_SUPPLIER, :P_SUPPLIER_SITE, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 247.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--select Count(*) from (
-- Melissa and Doug PO Direct list
WITH transfer_order as
  (
    select *
    from
      (
        select
          ph.po_header_id
        , pl.PO_LINE_ID
        , itoh.header_number
        , itol.line_number
        , itol.attribute_char1 po_num
        , itol.attribute_char1 po_line_num
        , itol.attribute_char1 po_sch_num
        , ROW_NUMBER() OVER(PARTITION BY ph.po_header_id ORDER BY
                            itol.creation_date DESC ) AS row_num
        from
          po_headers_all             PH
        , po_lines_all               pl
        , INV_TRANSFER_ORDER_HEADERS itoh
        , INV_TRANSFER_ORDER_LINES   itol
        where
          1                        =1
          and ph.po_header_id      = pl.po_header_id
          AND itol.attribute_char2 = pl.LINE_NUM(+)
          AND itol.attribute_char1 = ph.SEGMENT1(+)
      )
    where
      row_num = 1
  )
, Supplier_Details as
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
, Sourcing_item as
  (
    select *
    from
      (
        select
          eb.related_item_id related_item_id
        , flv.meaning        related_item_type
        , er.item_number     related_items
        , er.description     related_item_description
        , eb.organization_id
        , eb.inventory_item_id
        , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                            eb.creation_date DESC ) AS row_num
        from
          EGP_ITEM_RELATIONSHIPS_B eb
        , egp_system_items_vl      er
        , fnd_lookup_values_vl     flv
        where
          1                             = 1
          and eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
          AND er.inventory_item_id      = eb.related_item_id
          AND er.organization_id        = er.master_org_id
          and eb.acd_type               = 'PROD'
          AND flv.LOOKUP_CODE           = eb.sub_type
          AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
          AND flv.meaning               = 'SourcingID'
      )
    where
      row_num = 1
  )
, MasterProduct_item as
  (
    select *
    from
      (
        select
          eb.related_item_id related_item_id
        , flv.meaning        related_item_type
        , er.item_number     related_items
        , er.description     related_item_description
        , eb.organization_id
        , eb.inventory_item_id
        , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                            eb.creation_date DESC ) AS row_num
        from
          EGP_ITEM_RELATIONSHIPS_B eb
        , egp_system_items_vl      er
        , fnd_lookup_values_vl     flv
        where
          1                             = 1
          and eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
          AND er.inventory_item_id      = eb.related_item_id
          AND er.organization_id        = er.master_org_id
          and eb.acd_type               = 'PROD'
          AND flv.LOOKUP_CODE           = eb.sub_type
          AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
          AND flv.meaning               = 'MasterProductID'
      )
    where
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
          UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
  )
select                   *
from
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
    , Nvl(
           (
             SELECT
               'Y'
             FROM
               dual
             WHERE
               EXISTS
               (
                 SELECT
                   1
                 FROM
                   pos_user_access_values av
                 WHERE
                   av.access_code      = 'SUPPLIER'
                   AND av.access_value = ph.vendor_id
                   and exists
                   (
                     select
                       1
                     from
                       POZ_SUPPLIER_USERS_V u
                     where
                       u.vendor_id = av.access_value
                   )
               )
          )
          , NVL(
                 (
                   SELECT
                     'Y'
                   FROM
                     dual
                   WHERE
                     EXISTS
                     (
                       SELECT
                         1
                       FROM
                         pos_user_access_values av
                       WHERE
                         av.access_code      = 'SUPPLIER_SITE'
                         AND av.access_value = ph.vendor_site_id
                     )
                )
                , 'N' ))  SUPPLIER_PORTAL
    , sd.party_name       SUPPLIER
    , sd.vendor_site_code SUPPLIER_SITE
      -- , (
      -- SELECT
      -- hp.party_name
      -- FROM
      -- poz_suppliers s
      -- , hz_parties    hp
      -- WHERE
      -- s.vendor_id    = ph.vendor_id
      -- AND s.party_id = hp.party_id
      -- )
      -- SUPPLIER
      -- , (
      -- SELECT
      -- vendor_site_code
      -- FROM
      -- poz_supplier_sites_all_m ss
      -- WHERE
      -- ss.vendor_site_id = ph.vendor_site_id
      -- )
      -- SUPPLIER_SITE
    , ph.segment1 PO
    , pl.line_num PO_LINE_NUM
    , (
        select
          plc.DISPLAYED_FIELD
        from
          PO_LOOKUP_CODES PLC
        where
          PLC.LOOKUP_TYPE        = 'ORDER_STATUS'
          AND PH.document_STATUS = PLC.LOOKUP_CODE(+)
      )
      PO_STATUS
    , (
        select
          plc.DISPLAYED_FIELD
        from
          PO_LOOKUP_CODES PLC
        where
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
    , translate(pl.item_description,chr(10) ||
        chr(11)                             ||
        chr(13),' ') ITEM_DESC
    , Pll.quantity   QTY
    , (
        select
          SHIPPING_UOM.UNIT_OF_MEASURE
        from
          INV_UNITS_OF_MEASURE_VL SHIPPING_UOM
        where
          1                =1
          and pll.uom_code = SHIPPING_UOM.UOM_CODE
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
    , Pll.quantity - ( Nvl(pll.quantity_shipped, 0) + Nvl(pll.quantity_received, 0) + Nvl(pll.quantity_cancelled, 0) ) BALANCE_SHIP_QTY
    , Pll.quantity - ( Nvl(pll.quantity_received, 0) + Nvl(pll.quantity_cancelled, 0) )                                BALANCE_TO_RCV
    , ( Nvl(pll.quantity_received, 0) - Nvl(pll.quantity_billed, 0) )                                                  BALANCE_TO_INV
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
    , (
        select
          pll.promised_date
        from
          po_orig_line_locations_all_v pollav
        where
          pollav.line_location_id = pll.line_location_id
      )
      Original_Committed_Ship_Date
    , (
        SELECT
          display_name
        FROM
          per_person_names_f p
        WHERE
          p.person_id     = ph.agent_id
          AND p.name_type = 'GLOBAL'
          -- AND ROWNUM      = 1
          and EFFECTIVE_END_DATE >= sysdate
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
    , pl.unit_price    UNIT_PRICE
    , ph.currency_code CURR_CODE
    , pll.shipment_num SHIP_NUM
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
          and pla.po_line_id = pl.FROM_LINE_ID
      )
      AGREEMENT_LINE_NUM
    , Decode(pll.receiving_routing_id
             , 3, 'Direct Delivery'
             , 2, 'Inspection Required') Receipt_Routing
    , Decode(ph.document_status
             , 'PENDING ACKNOWLEDGMENT', ph.acceptance_due_date
             , NULL) ACCEPTANCE_DUE_DATE
    , Decode(ph.document_status
             , 'PENDING ACKNOWLEDGMENT', (
                 SELECT
                   Count(*)
                 FROM
                   (
                     SELECT
                       To_char(Trunc(ph.acceptance_due_date) + ROWNUM, 'DAY') dy
                     FROM
                       per_person_names_f
                     WHERE
                       ROWNUM <= Trunc(SYSDATE) - Trunc(ph.acceptance_due_date) + 1
                   )
                   xd
                 WHERE
                   xd.dy NOT IN ( 6
                               , 7 )
               )
             , NULL) LATE_TO_ACK
    , DECODE(PLL.MATCHING_BASIS
             , 'QUANTITY', nvl(Pll.quantity ,0)*nvl(pl.unit_price,0)
             , PLL.AMOUNT) value
      --, pll.amount amount
    , (
        select
          plc.DISPLAYED_FIELD
        from
          PO_LOOKUP_CODES PLC
        where
          PLC.LOOKUP_TYPE         = 'ORDER_SCHEDULE_STATUS'
          AND PLL.SCHEDULE_STATUS = PLC.LOOKUP_CODE(+)
      )
      SCHEDULE_STATUS
      --, pll.schedule_status
    , (
        select
          plc.displayed_field
        from
          po_lookup_codes plc
        where
          lookup_type                   = 'DESTINATION TYPE'
          and enabled_flag              = 'Y'
          and PLL.destination_type_code = plc.lookup_code(+)
      )
      destination_type
    ,
      (
        Case
          when pll.RECEIPT_REQUIRED_FLAG     = 'N'
            and pll.INSPECTION_REQUIRED_FLAG = 'N'
            then '2-Way'
          when pll.RECEIPT_REQUIRED_FLAG     = 'Y'
            and pll.INSPECTION_REQUIRED_FLAG = 'N'
            then '3-Way'
          when pll.RECEIPT_REQUIRED_FLAG     = 'Y'
            and pll.INSPECTION_REQUIRED_FLAG = 'Y'
            then '4-Way'
        end
      )
      Match_Approval_level
    , (
        select
          listagg(RSH.WAYBILL_AIRBILL_NUM,',') within group (order by RSH.WAYBILL_AIRBILL_NUM DESC )
        from
          RCV_SHIPMENT_HEADERS RSH
        , RCV_SHIPMENT_LINES   RSL
          -- ,PO_HEADERS_ALL PO
        where
          1                          =1
          AND PH.PO_HEADER_ID        = RSL.PO_HEADER_ID
          AND RSH.SHIPMENT_HEADER_ID = RSL.SHIPMENT_HEADER_ID
          -- AND PDA.PO_DISTRIBUTION_ID = RSL.PO_DISTRIBUTION_ID
          AND PL.PO_LINE_ID        = RSL.PO_LINE_ID
          AND PLL.LINE_LOCATION_ID = RSL.PO_LINE_LOCATION_ID
          AND RSH.ASN_TYPE         = 'ASN'
      )
      AIRBILL
    , (
        select
          plc.MEANING
        from
          FND_LOOKUPS PLC
        where
          PLC.LOOKUP_TYPE        = 'FOB'
          AND PH.fob_lookup_code = PLC.LOOKUP_CODE(+)
      )
      FOB
    , (
        SELECT
          planner_code
        FROM
          egp_system_items_b esi
        WHERE
          esi.inventory_item_id   = pl.item_id
          AND esi.organization_id = pll.ship_to_organization_id
      )
      planner_code
    , pll.last_update_date
    , pll.last_updated_by
    , NVL(
           (
             select
               Case
                 when UPPER(pll.last_updated_by) like '%@person%'
                   then
                   Case
                     when UPPER(pll.last_updated_by) like '%SUPPLIER@person%'
                       then 'Y'
                       else 'N'
                   end
                   else 'Y'
               end
             from
               POZ_SUPPLIER_CONTACTS_v cont
             where
               UPPER(cont.email_address) = UPPER(PLL.LAST_UPDATED_BY)
               and ph.vendor_id          = cont.vendor_id
               and ph.vendor_site_id     = cont.vendor_site_id
          )
          ,'N') Supplier_Updated
    , (
        select
          note
        from
          po_action_history pah_final
        where
          1                =1
          and sequence_num =
          (
            select
              case
                when pah1.action_code in ('ACCEPT'
                                        ,'REJECT')
                  then sequence_num
                  else sequence_num+1
              end new_sequence_num
            from
              po_action_history pah1
            where
              pah1.sequence_num =
              (
                select
                  max(sequence_num)+1
                from
                  po_action_history pah2
                where
                  pah1.object_id       = pah2.object_id
                  and action_code      = 'REQUEST ACKNOWLEDGEMENT'
                  and object_type_code = 'PO'
              )
              and pah1.action_code in ('COMMUNICATION'
                                     ,'ACCEPT'
                                     ,'REJECT')
              and pah1.object_type_code = 'PO'
              and pah1.object_id        = pah_final.object_id
          )
          and pah_final.object_id        = ph.po_header_id
          and pah_final.po_version_id    = ph.current_version_id
          and pah_final.object_type_code = 'PO'
      )
      ACK_NOTES
      ----------------------------------------------------------
    , PLL.LINE_LOCATION_ID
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
    , pll.attribute_date5 QAP_Date
    , pll.attribute1 "QAP Status Flag"
    , pll.attribute2 "Freight Forwarder"
    , pll.attribute3 "Container Number"
    , pll.attribute4 "Port Of Arrival"
    , pll.attribute5 "Port Of Shipment"
    , pll.attribute6 "PDC"
    , pll.attribute7 "Booking Number"
    , pll.attribute8 "Rate Shipment Type"
    , pll.attribute9 "Vessel & Voyage Information"
    , pll.attribute_date6         QAP_Accept_Date
    , pll.attribute_date7         QAP_Reject_or_Hold_Date
    , sysdate + :P_Committed_days new_promised_date
    , toh.header_number           Transfer_order_number
    , gd.GTIN_No
    , ct.MD_Master_Category
    , isc.Sourcing_Primary_Category
    , isc.Sourcing_Sub_Category
    , pa.FSC_Indicator
      --, to_char(null) Sourcing_Primary_Category
      --, to_char(null) Sourcing_Sub_Category
      --, to_char(null) Master_Category
    , ct.Licensor Licensor
      --, to_char(null) FSC_Indicator
    , gd.quantity          Units_per_case
    , SI.style_item_number style_item
      --SourcingID
    , soi.related_item_description sourcing_description
    , soi.related_items            sourcing_items
      --MasterProductID
    , mpi.related_item_description MasterProduct_description
    , mpi.related_items            MasterProduct_items
	, to_date(NULL) communication_date
	, null edit_comments
	, null reject_comments
	, null notes_to_supplier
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
    WHERE
      1=1
      ------------------------
      and PH.po_header_id      = PL.po_header_id
      AND pl.po_line_id        = pll.po_line_id
      AND pll.po_header_id     = ph.po_header_id
      AND bu.bu_id             = pll.prc_bu_id
      AND ph.type_lookup_code <> 'BLANKET'
      and NVL (pll.PROMISED_DATE,sysdate) between sysdate - 1000 and sysdate + nvl(:P_Committed_days,1000)
      and ph.po_header_id             = toh.po_header_id (+)
      and pl.po_line_Id               = toh.po_line_Id (+)
      and pll.ship_to_organization_id = sorg.organization_id(+)
      -----------item joins
      AND sorg.organization_id(+)  = mi.organization_id
      and mi.inventory_item_id(+)  = pl.item_id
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
      --supplier_join
      AND ph.vendor_site_id = sd.vendor_site_id
      AND ph.vendor_id      = sd.vendor_id
      and
      (
        (
          INITCAP(Pl.line_status)
        )
        in (:P_LStatus)
        or COALESCE (:P_LStatus,null) is null
      )
      and
      (
        (
          INITCAP(pll.schedule_status)
        )
        in (:P_SStatus)
        or COALESCE (:P_SStatus,null) is null
      )
      AND
      (
        (
          INITCAP(ph.document_status)
        )
        in (:P_HStatus)
        or COALESCE (:P_HStatus,null) is null
      )
  )
  t
WHERE
  1=1
  and
  (
    t.org_id in (:P_Proc_BU)
    OR coalesce(:P_Proc_BU, NULL) IS NULL
  )
  and
  (
    (
      TRUNC(t.promised_date)
    )
    BETWEEN NVL(:P_COMMITTED_SHIP_FROM_DATE, TRUNC(t.promised_date)) AND NVL(:P_COMMITTED_SHIP_TO_DATE, TRUNC(t.promised_date))
    OR
    (
      :P_COMMITTED_SHIP_FROM_DATE   is NULL
      AND :P_COMMITTED_SHIP_TO_DATE is NULL
      AND t.promised_date           is NULL
    )
  )
  and
  (
    (
      TRUNC(t.creation_date)
    )
    BETWEEN NVL(:P_CREATION_FROM_DATE, TRUNC(t.creation_date)) AND NVL(:P_CREATION_TO_DATE, TRUNC(t.creation_date))
    OR
    (
      :P_CREATION_FROM_DATE   is NULL
      AND :P_CREATION_TO_DATE is NULL
      AND t.creation_date     is NULL
    )
  )
  AND
  (
    (
      t.SHIP_TO_ORG_ID
    )
    in (:P_WAREHOUSE)
    or COALESCE (:P_WAREHOUSE,null) is null
  )
  AND
  (
    (
      t.ship_to_location_id
    )
    in (:P_RECIEVING_LOCATION)
    or COALESCE (:P_RECIEVING_LOCATION,null) is null
  )
  AND
  (
    (
      t.SUPPLIER
    )
    in (:P_SUPPLIER)
    or COALESCE (:P_SUPPLIER,null) is null
  )
  AND
  (
    (
      t.SUPPLIER_SITE
    )
    in (:P_SUPPLIER_SITE)
    or COALESCE (:P_SUPPLIER_SITE,null) is null
  )
  and
  (
    (
      t.BUYER
    )
    in (:P_BUYER)
    or COALESCE (:P_BUYER,null) is null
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
  -- and ph.segment1 =  'PMY6279'
  -- and t.po = 'PMY6865'
ORDER BY
  PO
, PO_LINE_NUM
, SHIP_NUM
  --)