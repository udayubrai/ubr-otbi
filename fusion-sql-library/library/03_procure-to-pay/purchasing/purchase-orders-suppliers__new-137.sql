-- ============================================================
-- REPORT  : Purchase Orders Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, HR_ORGANIZATION_UNITS, HZ_PARTIES, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_VERSIONS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 137.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- Melissa and Doug PO list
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
	, s.vendor_type_lookup_code
    FROM
      poz_suppliers            s
    , hz_parties               hp
    , poz_supplier_sites_all_m ss
    WHERE
      1                             =1
      AND s.party_id                = hp.party_id
      AND ss.vendor_id              = s.vendor_id
      AND s.vendor_type_lookup_code = 'INDIRECT'
  )
, Approval AS
  (
    select
      poh.segment1
    , poh.po_header_id
    , wf.Approvers    Approver
    , wf.ASSIGNEDDATE Approval_Date
    , pov.change_order_status
    from
      po_versions               pov
    , po_headers_all            poh
    , fa_fusion_soainfra.wftask wf
    where
      pov.po_header_id = poh.po_header_id
      -- and pov.change_order_status = 'PENDING APPROVAL'
      and pov.approval_instance_id=wf.compositeinstanceid
      -- <!-- and poh.segment1= < PO number> --- skip this if you need all pending PO's -->
      and state               ='ASSIGNED'
      and assignees is not null
      and workflowpattern not in ('AGGREGATION'
                                , 'FYI')
      and componentname='DocumentApproval'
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
      -- hb.name            PROC_BU
    -- , hb.organization_id org_id
	ph.segment1, pl.line_num
	

    FROM
      po_headers_all        PH
    , po_lines_all          PL
    , po_line_locations_all PLL
    , hr_organization_units hb
      -- , PO_DISTRIBUTIONS_ALL  PDA
    , transfer_order     TOH
    , inv_org_parameters sorg
      ------
    , egp_system_items_vl    mi
    , egp_item_classes_vl    micv
    , GTIN_Details           gd
    , Packaging_Attributes   pa
    , Category               ct
    , Style_Item             si
    , Sourcing_item          soi
    , MasterProduct_item     mpi
    , Item_Sourcing_Category isc
      -------
    , Approval         ap
    , Supplier_Details sd
    WHERE
      PH.po_header_id = PL.po_header_id
      -- AND
      -- (
        -- (
          -- INITCAP(ph.document_status)
        -- )
        -- in (:P_HStatus)
        -- or COALESCE (:P_HStatus,null) is null
      -- )
      AND pl.po_line_id    = pll.po_line_id
      AND pll.po_header_id = ph.po_header_id
      AND hb.organization_id(+)   = pll.prc_bu_id
      AND ph.type_lookup_code != 'BLANKET'
      -- AND pl.line_status not in ('CLOSED','CANCELED','FINALLY CLOSED')
      -- and
      -- (
        -- (
          -- INITCAP(Pl.line_status)
        -- )
        -- in (:P_LStatus)
        -- or COALESCE (:P_LStatus,null) is null
      -- )
      -- and
      -- (
        -- (
          -- INITCAP(pll.schedule_status)
        -- )
        -- in (:P_SStatus)
        -- or COALESCE (:P_SStatus,null) is null
      -- )
      ------------------------
      
      and ph.po_header_id             = toh.po_header_id (+)
      and pl.po_line_Id               = toh.po_line_Id (+)
      and pll.ship_to_organization_id = sorg.organization_id(+)
      -----------item joins
      -- AND sorg.organization_id     = mi.organization_id
      AND mi.item_catalog_group_id = micv.item_class_id(+)
      and mi.inventory_item_id (+) = pl.item_id
      AND mi.organization_id (+)   = pll.ship_to_organization_id

      AND mi.inventory_item_id = ct.inventory_item_id(+)
      AND mi.master_org_id     = ct.organization_id(+)
      AND micv.item_class_code = ct.category_code (+)

      AND mi.inventory_item_id = gd.inventory_item_id(+)
      AND mi.master_org_id     = gd.organization_id(+)
      AND micv.item_class_code = gd.category_code (+)
      AND gd.pack_type(+)      = 'Case'

      AND mi.inventory_item_id = PA.inventory_item_id(+)
      AND mi.master_org_id     = PA.organization_id(+)
      AND micv.item_class_code = PA.category_code (+)

      AND mi.inventory_item_id = si.inventory_item_id(+)
      AND mi.master_org_id     = si.organization_id(+)
  
      AND mi.inventory_item_id = soi.inventory_item_id(+)
      AND mi.master_org_id     = soi.organization_id(+)
 
      AND mi.inventory_item_id = mpi.inventory_item_id(+)
      AND mi.master_org_id     = mpi.organization_id(+)
    
      AND mi.inventory_item_id = isc.inventory_item_id(+)
      AND mi.master_org_id     = isc.organization_id(+)
      AND micv.item_class_code = isc.category_code (+)
      -----Approval_join
      AND ph.po_header_id = ap.po_header_id(+)
      --supplier_join
      -- AND ph.vendor_site_id = sd.vendor_site_id
      -- AND ph.vendor_id      = sd.vendor_id
	  and ph.segment1 = 'PO11010000001'
  )
  t
WHERE
  1=1
  -- and
  -- (
    -- t.org_id in (:P_Proc_BU)
    -- OR coalesce(:P_Proc_BU, NULL) IS NULL
  -- )

  -- and
  -- (
    -- (
      -- TRUNC(t.creation_date)
    -- )
    -- BETWEEN NVL(:P_CREATION_FROM_DATE, TRUNC(t.creation_date)) AND NVL(:P_CREATION_TO_DATE, TRUNC(t.creation_date))
  -- )
  -- AND
  -- (
    -- (
      -- t.SHIP_TO_ORG_ID
    -- )
    -- in (:P_WAREHOUSE)
    -- or COALESCE (:P_WAREHOUSE,null) is null
  -- )
  -- AND
  -- (
    -- (
      -- t.ship_to_location_id
    -- )
    -- in (:P_RECIEVING_LOCATION)
    -- or COALESCE (:P_RECIEVING_LOCATION,null) is null
  -- )
  -- AND
  -- (
    -- (
      -- t.SUPPLIER
    -- )
    -- in (:P_SUPPLIER)
    -- or COALESCE (:P_SUPPLIER,null) is null
  -- )
  -- AND
  -- (
    -- (
      -- t.SUPPLIER_SITE
    -- )
    -- in (:P_SUPPLIER_SITE)
    -- or COALESCE (:P_SUPPLIER_SITE,null) is null
  -- )
  -- and
  -- (
    -- (
      -- t.BUYER
    -- )
    -- in (:P_BUYER)
    -- or COALESCE (:P_BUYER,null) is null
  -- )
  -- AND
  -- (
    -- :P_PO_NUMBER IS NULL
    -- OR
    -- (
      -- UPPER(t.PO) LIKE UPPER('%' ||
        -- :P_PO_NUMBER             ||
      -- '%')
    -- )
  -- )
  -- AND
  -- (
    -- :P_AGREEMENT_NUMBER IS NULL
    -- OR
    -- (
      -- UPPER(AGREEMENT) LIKE UPPER('%' ||
        -- :P_AGREEMENT_NUMBER           ||
      -- '%')
    -- )
  -- )
  -- and ph.segment1 =  'PMY6279'
  -- and t.po = 'PO11010000001'
-- ORDER BY
  -- PO
-- , PO_LINE_NUM
-- , SHIP_NUM