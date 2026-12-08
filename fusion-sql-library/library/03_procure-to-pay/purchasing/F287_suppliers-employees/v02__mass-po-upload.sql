-- ============================================================
-- REPORT  : Suppliers Employees (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS, FND_LOOKUP_VALUES_VL, FUN_FIN_BUSINESS_UNITS_V, HR_LOCATIONS_ALL, HR_ORGANIZATION_UNITS_F_TL, INV_ORGANIZATION_DEFINITIONS_V, PER_PERSON_NAMES_F, PER_PERSON_NAMES_F_V, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_TYPES_VL, PO_LINES_ALL, PO_VERSIONS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_BUYER, :P_PO_CREATION_DATE_FROM, :P_PO_CREATION_DATE_TO, :P_PO_NUMBER, :P_PROCUREMENT, :P_PROCUREMENT_BU, :P_SUPPLIER_SITE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Mass po upload.sql (last saved 2025-07-28)
-- FAMILY  : F287 (variant)
-- TAGS    : suppliers, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  *
from
  (
    SELECT
      header.po_header_id
      , header.segment1 po_num
      , (
        SELECT
          MEANING
        FROM
          fnd_lookup_values_vl
        WHERE
          LOOKUP_TYPE   ='ORDER_STATUS'
        AND LOOKUP_CODE = header.document_status) po_status
      , supplier.SEGMENT1 sup_number
      , suppliersite.vendor_site_code
      , TO_CHAR(header.creation_date ,'DD-MM-YYYY') po_creation
      , lines.line_num
      , line_status.MEANING po_line_status
      , itm.item_number
      , loc.uom_code
      , loc.quantity
      , lines.unit_price
      , TO_CHAR(loc.need_by_date,'DD-MM-YYYY') Requested_ship_Date
      , iop.organization_code
      , invorgnamepeo.name Organization_Name
      , bu_Prc.bu_name Procurement_BU
      , bu_Req.bu_name Requisitioning_BU
      , (
        select
          co_num
        from
          po_versions Version
        WHERE
          Header.PO_HEADER_ID = Version.PO_HEADER_ID
        and Rownum            =1 ) Change_order
      , (
        SELECT
          display_name
        FROM
          per_person_names_f p
        WHERE
          p.person_id          = header.agent_id
        AND p.name_type        = 'GLOBAL'
        AND EFFECTIVE_END_DATE >= SYSDATE ) BUYER
      , (
        SELECT
          Version.CHANGE_ORDER_DESC
        FROM
          PO_VERSIONS Version
        WHERE
          header.CURRENT_VERSION_ID = Version.VERSION_ID
        AND header.PO_HEADER_ID     = Version.PO_HEADER_ID
        AND rownum                  = 1 ) CHANGE_ORDER_DESC
      , LineType.LINE_TYPE AS LineType1
      , LOC.PROMISED_SHIP_DATE
      , (
        select
          list_name
        from
          per_person_names_f_v per
          , PO_distributions_all PDA
        where
          Pda.deliver_to_person_id = per.person_id
        and pda.line_location_id   = loc.line_location_id
        and Rownum                 =1) requestor
      , NULL as email
      , (
        SELECT
          location_code
        FROM
          hr_locations_all hl
        WHERE
          hl.location_id = loc.ship_to_location_id ) SHIP_TO_LOCATION
      , lines.attribute8 Inspection_Required
      , lines.attribute3 Final_Customer_PO_No
      , lines.attribute5 Comments
      , NULL Shipping_Method
      , lines.attribute_number1 Shipment_Priority
      , lines.attribute10 Final_Customer_SKU_No
      , lines.attribute17 NPD_Legacy
      , lines.attribute_date1 Inspection_Date
      , lines.attribute_date2 SW_Start_Date
      , lines.attribute_date3 SW_End_Date
    FROM
      po_headers_all header
      , po_lines_all lines
      , po_line_locations_all loc
      , poz_suppliers supplier
      , poz_supplier_sites_all_m suppliersite
      , fnd_lookup_values_vl line_status
      , egp_system_items itm
      , inv_organization_definitions_v iop
      , hr_organization_units_f_tl invorgnamepeo
      , fun_fin_business_units_v bu_Prc
      , fun_fin_business_units_v bu_Req
      , PO_LINE_TYPES_VL LineType
    WHERE
      header.vendor_id                 = supplier.vendor_id
    AND header.vendor_site_id          = suppliersite.vendor_site_id
    AND header.po_header_id            = lines.po_header_id
    AND lines.line_status              = line_status.lookup_code
    AND upper(line_status.lookup_type) = 'ORDER_LINE_STATUS'
    AND lines.item_id                  = itm.inventory_item_id (+)
    AND lines.po_line_id               = loc.po_line_id
    AND loc.ship_to_organization_id    = itm.organization_id (+)
    AND loc.ship_to_organization_id    = iop.organization_id
    AND iop.organization_id            = invorgnamepeo.organization_id(+)
    AND invorgnamepeo.language         = 'US'
    AND LOC.prc_bu_id                  = bu_Prc.bu_id
    AND LOC.prc_bu_id                  = bu_Req.bu_id
    AND Lines.LINE_TYPE_ID             = LineType.LINE_TYPE_ID
    AND (
        bu_Prc.bu_name IN (:P_Procurement_BU )
      OR COALESCE(:P_Procurement BU, NULL) IS NULL )
    AND (
        header.segment1 IN (:P_PO_Number )
      OR COALESCE(:P_PO_Number, NULL) IS NULL )
    AND (
        (
          TRUNC(header.creation_date) ) BETWEEN NVL(:P_PO_Creation_Date_From, TRUNC(header.creation_date))
      AND NVL(:P_PO_Creation_Date_To, TRUNC(header.creation_date)) )
      -- AND (
      -- header.creation_date IN (:P_PO_Creation_Date_From )
      -- OR COALESCE(:P_PO_Creation_Date_From, NULL) IS NULL )
      -- AND (
      -- header.creation_date IN (:P_PO_Creation_Date_To )
      -- OR COALESCE(:P_PO_Creation_Date_To, NULL) IS NULL )
      -- AND (
      -- invorgnamepeo.name IN (:P_Supplier_Name )
      -- OR COALESCE(:P_Supplier_Name, NULL) IS NULL )
    AND (
        suppliersite.vendor_site_code IN (:P_Supplier_Site )
      OR COALESCE(:P_Supplier_Site, NULL) IS NULL ) ) A
where
  1=1
AND (
    a.BUYER IN (:P_BUYER )
  OR COALESCE(:P_BUYER, NULL) IS NULL )