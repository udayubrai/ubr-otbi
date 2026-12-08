-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 325.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With GTIN_N_Dim_dtls AS
(
  SELECT
    A.*
  FROM
    (
      SELECT -- Union for Finished Goods  item class
        e.inventory_item_id
      , e.organization_id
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
      , e.LAST_UPDATE_DATE
      FROM
        EGO_ITEM_EFF_B e
      -- , base_uom
      WHERE
        1                   =1
        AND e.category_code = 'MD_Finished_Goods'
        AND UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
        AND implementation_date IS NOT NULL
        -- AND organization_id               = :p_morg
        AND acd_type = 'PROD'
		and inventory_item_id= 100000010876640
        AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      UNION
      SELECT -- Union for other than Finished Goods  item class
        e.inventory_item_id
      , e.organization_id
      , e.attribute_number1 sl_no
      , TO_CHAR(NULL)       GTIN_No
      , e.attribute_char1   pack_type
      , TO_CHAR(NULL)       base_item
        -- , e.attribute_char4   cd_logic
        -- , e.attribute_number3 check_digit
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
      , e.LAST_UPDATE_DATE
      FROM
        EGO_ITEM_EFF_B e
      -- , base_uom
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
select * from GTIN_N_Dim_dtls where inventory_item_id= 100000010876640