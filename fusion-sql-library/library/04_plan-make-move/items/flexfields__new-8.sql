-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 8.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With MD_wms_attributes as
(
        SELECT
                e.inventory_item_id
              , e.organization_id
              , e.attribute_char1 plush_indicator
              , e.attribute_char2 conveyable_flag
              , e.attribute_char3 fragile_indicator
              , e.attribute_number1 product_expiration_date
              , e.category_code
              , e.context_code
			  , i.item_number
        FROM
                EGO_ITEM_EFF_B e, egp_system_items_vl i
        WHERE
                1 =1
        AND     UPPER(e.context_code) IN ('MD_ADDITIONAL_WMS_ATTRIBUTES'
                                       ,'WMS_ATTRIBUTES')
        AND     e.implementation_date IS NOT NULL
        and     i.inventory_item_id = e.inventory_item_id(+) --new added
        and     i.MASTER_ORG_ID = e.ORGANIZATION_ID(+) -- added MASTER_ORG_ID
        AND     e.acd_type        = 'PROD' )
select
        *
from
        MD_wms_attributes
where
        item_number='7213948'