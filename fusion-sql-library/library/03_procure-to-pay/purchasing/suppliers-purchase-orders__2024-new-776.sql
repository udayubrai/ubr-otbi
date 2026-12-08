-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_B, FND_LOOKUP_VALUES_VL, FUN_FIN_BUSINESS_UNITS_V, INV_ORGANIZATION_DEFINITIONS_V, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_VERSIONS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V
-- PARAMS  : :P_PROCUREMENT_BU
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 776.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Header
****************************************************************************************
Report Name: MASS PO UPDATE
Changes:
__________________________________________________________________
Ver.   Date                  DESCRIPTION                           by                      Ticket#       Requester
_________________________________________________________________
1.0   08-01-2024          MASS PO UPDATE                          VIJAY SAMEER
1.1   22-01-2024          PO_LINE_ID                              SANDEEP SRI
1.2   23-01-2024          header.CURRENCY_CODE,line_location_id   SANDEEP SRI
1.3   25-01-2024          REIGHT_TERMS                            SANDEEP SRI
1.4   30-01-2024          Change Order                            VIJAY SAMEER
1.5   16-02-2024          Added Item_Description                  VIJAY SAMEER
__________________________________________________________________    ****************************************************************************************
*/
WITH    MASTER_ITEM_PRODUCT_FAMILY AS
  (
    SELECT
      *
    FROM
      (
        SELECT
          e.inventory_item_id
          , e.organization_id
          , e.ATTRIBUTE_CHAR5 MASTER_ITEM_PRODUCT_FAMILY
          , e.category_code
          , ROW_NUMBER() OVER
                              (
                                PARTITION BY organization_id
                                  , inventory_item_id
                                ORDER BY version_start_date DESC
                              )
          AS row_num
          , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'PRODUCT DEVELOPMENT' )
        AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
        AND acd_type = 'PROD'
        AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
    WHERE
      row_num = 1)
  ,Agreement AS
  (
    SELECT
      header.po_header_id
      , lines.UNIT_PRICE AGREED_PRICE
      , lines.PO_LINE_ID
      , Header.SEGMENT1 AGREEMENT
      -- , loc.QUANTITY_RECEIVED RECEIVED_QUANTITY
      , (PO_CORE_S.get_ga_line_quantity_released(lines.PO_LINE_ID)) AS RECEIVED_QUANTITY
    FROM
      PO_LINES_ALL lines
      , PO_HEADERS_ALL Header
      -- , PO_LINE_LOCATIONS_ALL loc
    WHERE
      lines.PO_HEADER_ID = Header.PO_HEADER_ID
      -- AND lines.po_line_id = loc.po_line_id
    AND Header.type_lookup_code IN ('BLANKET'
                                   , 'CONTRACT'))
SELECT
  *
from
  (
    SELECT
      header.po_header_id
      /* , header.segment1 Order_Number
      , (
        SELECT
          MEANING
        FROM
          fnd_lookup_values_vl
        WHERE
          LOOKUP_TYPE   ='ORDER_STATUS'
        AND LOOKUP_CODE = header.document_status) Status
      , supplier.vendor_name Supplier
      , suppliersite.vendor_site_code Supplier_Site
      , TO_CHAR(header.creation_date ,'MM/DD/YYYY') PO_Creation_Date
      , lines.line_num Line_Number
      , line_status.MEANING Line_Status
      , itm.item_number SKU
      -- , itm.DESCRIPTION Item_Description
      , loc.uom_code UOM
      , loc.quantity Quantity
      , loc.QUANTITY_RECEIVED RECEIVED_QUANTITY
      , lines.unit_price Unit_Price
      , TO_CHAR(loc.need_by_date,'MM/DD/YYYY') Requested_delivery_Date
      , iop.organization_code Inventory
      , bu_Prc.bu_name Procurement_BU
      , bu_Req.bu_name Requisitioning_BU
      -- ,version.change_order_status org
      ,
      case
      when
        version.change_order_status IN ('PENDING APPROVAL'
                                       , 'INCOMPLETE'
                                       ,'PENDING ACKNOWLEDGMENT')
      then
        VERSION.CO_NUM
      else
        null
      end Change_order
      , (
        SELECT
          full_name
        FROM
          per_person_names_f p
        WHERE
          p.person_id          = header.agent_id
        AND p.name_type        = 'GLOBAL'
        AND EFFECTIVE_END_DATE >= SYSDATE ) BUYER
      ,
      CASE
      WHEN
        Version.CHANGE_ORDER_STATUS IN ('INCOMPLETE'
                                       , 'PENDING APPROVAL')
      THEN
        Version.CHANGE_ORDER_DESC
      ELSE
        NULL
      END CHANGE_ORDER_DESC
      -- , LineType.LINE_TYPE AS Line_Type
      -- , SUBSTR(LOC.PROMISED_SHIP_DATE,1,10) PROMISED_SHIP_DATE
      , TO_CHAR(LOC.PROMISED_DATE,'MM/DD/YYYY') PROMISED_DELIVERY_DATE
      , TO_CHAR(LOC.REQUESTED_SHIP_DATE,'MM/DD/YYYY') REQUESTED_SHIP_DATE
      , TO_CHAR(LOC.PROMISED_SHIP_DATE,'MM/DD/YYYY') PROMISED_SHIP_DATE
       , (
        select
          list_name
        from
          per_person_names_f_v per
          , PO_distributions_all PDA
        where
          Pda.deliver_to_person_id = per.person_id
        and pda.line_location_id   = loc.line_location_id
        and Rownum                 =1) Requestor 
      , PO_BIP_HELPER.get_supplier_contact_info(Header.VENDOR_CONTACT_ID,'EMAIL',null) Email
      , (
        SELECT
          location_code
        FROM
          HR_LOCATIONS_ALL_F_VL hl
        WHERE
          hl.location_id = loc.ship_to_location_id
AND  trunc(sysdate) BETWEEN hl.EFFECTIVE_START_DATE(+) AND hl.EFFECTIVE_END_DATE(+)		  ) SHIP_TO_LOCATION
      , lines.attribute8 Inspection_Required
      , lines.attribute3 Final_Customer_PO_No
      , lines.attribute5 Comments
      , PO_BIP_HELPER.get_shipping_method(CarrierPartyName.PARTY_NAME,ModeOfTransportLookupPEO.MEANING,ServiceLevelLookupPEO.MEANING) AS ShippingMethod
      -- , (
        -- SELECT DISTINCT
          -- PRHA.CREATED_BY
        -- FROM
          -- POR_REQUISITION_HEADERS_ALL PRHA
          -- , POR_REQUISITION_LINES_ALL PRLA
        -- WHERE
          -- 1                            =1
        -- AND PRHA.REQUISITION_HEADER_ID = PRLA.REQUISITION_HEADER_ID
        -- AND LINES.PO_LINE_ID           = PRLA.PO_LINE_ID
        -- AND ROWNUM                     = 1 ) PR_User_Name
      , lines.attribute_number1 Shipment_Priority
      , lines.attribute10 Final_Customer_SKU_No
      , lines.attribute17 NPD_Legacy
      , TO_CHAR(lines.attribute_date1,'MM/DD/YYYY') Inspection_Date
      , TO_CHAR(lines.attribute_date2,'MM/DD/YYYY') SW_Start_Date
      , TO_CHAR(lines.attribute_date3,'MM/DD/YYYY') SW_End_Date
      , lines.PO_LINE_ID
      ,header.BUYER_MANAGED_TRANSPORT_FLAG BUYER_MANAGED_TRANSPORT
      , header.CURRENCY_CODE
      , loc.line_location_id line_location_id
      -- , ag.AGREEMENT
      -- , ag.AGREED_PRICE
      , header.FREIGHT_TERMS_LOOKUP_CODE FREIGHT_TERMS
      -- , itm.ATTRIBUTE2 Product_Family
      -- , MIPF.MASTER_ITEM_PRODUCT_FAMILY Product_Family
      ,
      case
      when
        version.change_order_status IN ('PENDING APPROVAL'
                                       , 'INCOMPLETE'
                                       ,'PENDING ACKNOWLEDGMENT')
      then
        DECODE(header.document_status
          ,'OPEN', version.change_order_status
            ,DECODE (Version.CHANGE_ORDER_STATUS
                ,'INCOMPLETE',''
                  ,Version.CHANGE_ORDER_STATUS))
        -- Version.CHANGE_ORDER_STATUS
      else
        null
      end CHANGE_ORDER_STATUS
      -- , header.document_status */
    FROM
      po_headers_all header
      , po_lines_all lines
      , po_line_locations_all loc
      , poz_suppliers_v supplier
      , poz_supplier_sites_all_m suppliersite
      , fnd_lookup_values_vl line_status
      , egp_system_items_b itm
      , inv_organization_definitions_v iop
      , fun_fin_business_units_v bu_Prc
      , fun_fin_business_units_v bu_Req
      -- , PO_LINE_TYPES_VL LineType
      , po_versions Version
/*       , HZ_PARTIES CarrierPartyName
      , WSH_CARRIERS Carrier
      , FND_LOOKUPS ModeOfTransportLookupPEO
      , FND_LOOKUPS ServiceLevelLookupPEO */
      -- , MASTER_ITEM_PRODUCT_FAMILY MIPF
      -- , Agreement Ag
    WHERE
      header.vendor_id                                                                         = supplier.vendor_id
     AND  suppliersite.vendor_id                                                                         = supplier.vendor_id
    AND header.vendor_site_id                                                                  = suppliersite.vendor_site_id
    -- and Ag.PO_LINE_ID(+)                                                                       = lines.from_line_id
    AND header.po_header_id                                                                    = lines.po_header_id
    -- AND lines.line_status                                                                      = line_status.lookup_code(                             +)
    -- AND line_status.lookup_type(                                                     +)                                    = 'ORDER_LINE_STATUS'
    AND lines.item_id                                                                          = itm.inventory_item_id (+)
    AND lines.po_line_id                                                                       = loc.po_line_id
    AND loc.ship_to_organization_id                                                            = itm.organization_id (+)
    AND loc.ship_to_organization_id                                                            = iop.organization_id
    AND LOC.prc_bu_id                                                                          = bu_Prc.bu_id
    AND LOC.REQ_BU_ID                                                                          = bu_Req.bu_id
    -- AND Lines.LINE_TYPE_ID                                                                     = LineType.LINE_TYPE_ID
    AND header.TYPE_LOOKUP_CODE                                                                = 'STANDARD'
      -- AND     header.TYPE_LOOKUP_CODE    IN('BLANKET', 'CONTRACT','STANDARD')
      -- AND     UPPER(line_status.MEANING)     = 'OPEN'
    -- AND itm.INVENTORY_ITEM_ID = MIPF.INVENTORY_ITEM_ID(+)
      -- AND header.SEGMENT1                ='SN-003-100027'
    AND HEADER.PO_HEADER_ID = VERSION.PO_HEADER_ID
      -- AND HEADER.CURRENT_VERSION_ID      = VERSION.VERSION_ID
      -- AND     Version.CHANGE_ORDER_STATUS IN ('INCOMPLETE','PENDING APPROVAL')
    AND VERSION.CO_SEQUENCE =
      (
        SELECT
          MAX(CO_SEQUENCE) CO_SEQUENCE
        FROM
          PO_VERSIONS POV
        WHERE
          POV.PO_HEADER_ID = VERSION.PO_HEADER_ID)
    -- AND (
        -- Header.CARRIER_ID    = Carrier.CARRIER_ID(       +)
      -- AND Carrier.CARRIER_ID = CarrierPartyName.PARTY_ID(+))
/*     AND (
        Header.MODE_OF_TRANSPORT                                           = ModeOftransportLookupPEO.lookup_code(+)
      AND ModeOftransportLookupPEO.lookup_type(                         +) = 'WSH_MODE_OF_TRANSPORT')
    AND (
        Header.SERVICE_LEVEL                                        = ServiceLevelLookupPEO.lookup_code(+)
      AND ServiceLevelLookupPEO.lookup_type(                     +) = 'WSH_SERVICE_LEVELS') */
    AND (
        bu_Prc.bu_name IN (:P_Procurement_BU )
      OR COALESCE(:P_Procurement_BU, NULL) IS NULL )
  /*   AND (
        header.segment1 IN (:P_PO_Number )
      OR COALESCE(:P_PO_Number, NULL) IS NULL )
    AND (
        (
          TRUNC(header.creation_date) ) BETWEEN NVL(:P_PO_Creation_Date_From, TRUNC(header.creation_date))
      AND NVL(:P_PO_Creation_Date_To, TRUNC(header.creation_date)) )
    AND (
        itm.item_number IN (:P_SKU )
      OR COALESCE(:P_SKU, NULL) IS NULL )
    AND (
        supplier.vendor_name IN (:P_Supplier_Name )
      OR COALESCE(:P_Supplier_Name, NULL) IS NULL )
    AND (
        suppliersite.vendor_site_code IN (:P_Supplier_Site )
      OR COALESCE(:P_Supplier_Site, NULL) IS NULL ) 
	   */
	  
	  
	  ) A
where
  1=1
/* AND (
    a.BUYER IN (:P_BUYER_NAME )
  OR COALESCE(:P_BUYER_NAME, NULL) IS NULL )
AND (
    a.requestor IN (:P_REQUESTOR_NAME )
  OR COALESCE(:P_REQUESTOR_NAME, NULL) IS NULL )
-- AND (
    -- a.Product_Family IN (:P_Product_Family )
  -- OR COALESCE(:P_Product_Family, NULL) IS NULL )
AND (
    a.Status IN (:P_PO_Status )
  OR COALESCE(:P_PO_Status, NULL) IS NULL ) */
-- AND UPPER(A.Status) IN ('OPEN'
                       -- ,'INCOMPLETE')
  -- AND UPPER(A.MEANING)            = 'OPEN'