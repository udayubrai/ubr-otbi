-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : :P_CUSTOMS_CODE_TYPE, :P_DESTINATION_COUNTRY, :P_ITEM, :P_ITEM_DESC, :P_SOURCE_COUNTRY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 323.sql (last saved 2025-07-28)
-- FAMILY  : F388 (variant)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--
-- Query to list out customs code defined for each Item
--
--
with custom_codes AS
  (
    SELECT
      e.inventory_item_id
    , e.organization_id
    , e.attribute_char1   source_country_code
    , e.attribute_char2   destination_country_code
    , e.attribute_char3   customs_code_type
    , e.attribute_char4   customs_code
    , e.attribute_char5   duty
    , e.attribute_number1 additional_tariff
    , e.attribute_number2 total
    , e.attribute_number3 VAT
    , e.category_code
    FROM
      EGO_ITEM_EFF_B     e
    , inv_org_parameters iop
    WHERE
      1                       =1
      and iop.organization_id = e.organization_id
      and iop.organization_id = iop.master_organization_id
      and UPPER(e.context_code) IN ( 'MD_CUSTOMS_INFO' )
      AND acd_type = 'PROD'
      AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
  )
---
---
---
select
  i.Item_number
, i.description item_desc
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
  custom_codes        cc
, egp_system_items_vl i
, egp_item_classes_vl icv
where
  1                           =1
  and i.organization_id       = i.master_org_id -- Limit to  master org
  and i.inventory_item_id     = cc.inventory_item_id
  and i.master_org_id         = cc.organization_id
  AND i.item_catalog_group_id = icv.item_class_id
  AND icv.item_class_code     = cc.category_code
  AND
  (
    :P_Item IS NULL
    OR
    (
      UPPER(i.item_number) LIKE UPPER('%' ||
        :P_Item                           ||
      '%')
    )
  )
  AND
  (
    :P_Item_Desc IS NULL
    OR
    (
      UPPER(i.description) LIKE UPPER('%' ||
        :P_Item_Desc                      ||
      '%')
    )
  )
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
  AND
  (
    (
      cc.customs_code_type
    )
    in (:P_customs_code_type)
    or COALESCE (:P_customs_code_type,null) is null
  )