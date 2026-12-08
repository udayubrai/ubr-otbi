-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 223.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT -- Union for Finished Goods  item class
          e.inventory_item_id
        , e.organization_id
		, iop.organization_code
        , e.attribute_number1 sl_no
        , e.attribute_char1   GTIN_No
        , e.attribute_char2   pack_type
        , e.attribute_char3   base_item
          -- , e.attribute_char4   cd_logic
          -- , e.attribute_number3 check_digit
        , e.attribute_number4 quantity
        , e.attribute_number5 height_old
        , e.attribute_number6 width_old
        , e.attribute_number7 Depth_old
        , e.attribute_char5   uom_for_dimension_old
        , e.attribute_char6   uom_for_volume_old
        , e.attribute_char7   uom_for_weight_old
        , e.attribute_number8 Volume_old
        , e.attribute_number9 Weight_old
        , e.category_code
        -- , base_uom_dim
        -- , base_uom_vol
        -- , base_uom_weight
        -- , inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,attribute_char5,base_uom_dim)             dim_rate
        -- , ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,attribute_char6,base_uom_vol),4)    vol_rate
        -- , ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,attribute_char7,base_uom_weight),4) wt_rate
        FROM
          EGO_ITEM_EFF_B e
		  ,inv_org_parameters iop
        -- , base_uom
        WHERE
          1                   =1
          AND e.category_code = 'MD_Finished_Goods'
          AND UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
		  and iop.organization_id = e.ORGANIZATION_ID
		  and iop.organization_code ='HED'