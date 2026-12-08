-- ============================================================
-- REPORT  : Purchase Orders Items (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, HR_ALL_ORGANIZATION_UNITS_VL, HR_LOCATIONS, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINE_LOCATIONS, PO_LINES_ALL
-- PARAMS  : :P_DESTINATION_COUNTRY, :P_SOURCE_COUNTRY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 154.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--
-- Below code derives customs code defined at an ITEM
-- Requirement is to pass Country code to get single record.
-- Country code is based on   Ship to organization in case Purchase Orders (at schedule line level )
-- Country code is base on destionation org in case of  Transfer Orders
--
with orgmap as
  (
    --
    -- Purpose. Certain warehouses are virtual and this mapping picks up actual warehouse and  related country tied to virtual warehouse.
    --
    select
      iop.organization_id
    , iop.organization_code
    , mappedorgs.organization_code mappedorg
    , hou.location_id
    , hl.location_code
    , hl.location_name
    , hl.country
    from
      inv_org_parameters           mappedorgs
    , hr_all_organization_units_vl hou
    , hr_locations                 hl
    , inv_org_parameters           iop
    where
      1 =1
      -- attribute_category  = 'ORG ASSOCIATION'  -- attribute1
      --  and iop.attribute_category (+) = 'ORG ASSOCIATION'
      and iop.attribute2             = mappedorgs.organization_code(+)
      and mappedorgs.organization_id = hou.organization_id(+)
      and hou.location_id            = hl.location_id(+)
  )
, custom_codes AS
  (
    SELECT
      cc.*
    , (
        select
          item_number
        from
          egp_system_items_vl i
        where
          1                       =1
          and i.inventory_item_id = cc.inventory_item_id
          and i.organization_id   = cc.organization_id
      )
      Item_number
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1   source_country_code      --p
        , e.attribute_char2   destination_country_code --p
        , e.attribute_char3   customs_code_type
        , e.attribute_char4   customs_code
        , e.attribute_char5   duty
        , e.attribute_number1 additional_tariff
        , e.attribute_number2 total
        , e.attribute_number3 VAT
        , e.category_code
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          1=1
          and UPPER(e.context_code) IN ( 'MD_CUSTOMS_CODE' )
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
      cc
    WHERE
      1=1
  )
---
---
---
select
  pha.segment1
, cc.Item_number
, cc.source_country_code
, cc.destination_country_code
, cc.customs_code_type
, cc.customs_code
, Decode(cc.customs_code_type
         ,'Import', cc.customs_code
         , NULL) "I- HTS Code"
, Decode(cc.customs_code_type
         ,'Export', cc.customs_code
         , NULL) "E- Schedule B"
, cc.duty
, cc.additional_tariff
, cc.total
, cc.VAT
from
  custom_codes      cc
, orgmap            om
, po_headers_all    pha
, po_lines_all      pla
, po_line_locations pll
where
  1 =1
  --and pha.segment1                = 'PO110001671' -- Sample PO
  and pha.po_header_id            = pla.po_header_id
  and pla.po_header_id            = pll.po_header_id(+)
  and pla.po_line_id              = pll.po_line_id(+)
  and pll.SHIP_TO_ORGANIZATION_ID = om.organization_id(+)
  and om.country                  = cc.source_country_code(+)
  and pla.item_id                 = cc.inventory_item_id(+)
  --and cc.customs_code   is not null
  AND
  (
    (
      cc.source_country_code
    )
    in (:P_Source_Country)
    or COALESCE (:P_Source_Country,null) is null
  )
  AND
  (
    (
      cc.destination_country_code
    )
    in (:P_Destination_Country)
    or COALESCE (:P_Destination_Country,null) is null
  )