-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 165.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH GTIN_N_Dim_dtls AS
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
                 , e.attribute_number5 height
                 , e.attribute_number6 width
                 , e.attribute_number7 Depth
                 , e.attribute_char5   uom_for_dimension
                 , e.attribute_char6   uom_for_volume
                 , e.attribute_char7   uom_for_weight
                 , e.attribute_number8 Unit_Volume
                 , e.attribute_number9 Unit_Weight
                 , e.category_code
                   -- , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                   -- version_start_date DESC ) AS row_num
            FROM
                   EGO_ITEM_EFF_B e
            WHERE
                   1                   =1
                   and e.category_code = 'MD_Finished_Goods'
                   and UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS' )
                   AND implementation_date IS NOT NULL
                   -- AND organization_id               = :p_morg
                   AND acd_type = 'PROD'
                   AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
            UNION
            SELECT -- Union for other than Finished Goods  item class
                   e.inventory_item_id
                 , e.organization_id
                 , e.attribute_number1 sl_no
                 , to_char(Null)       GTIN_No
                 , e.attribute_char1   pack_type
                 , to_char(Null)       base_item
                   -- , e.attribute_char4   cd_logic
                   -- , e.attribute_number3 check_digit
                 , e.attribute_number2 quantity
                 , e.attribute_number3 height
                 , e.attribute_number4 width
                 , e.attribute_number5 Depth
                 , e.attribute_char2   uom_for_dimension
                 , e.attribute_char3   uom_for_volume
                 , e.attribute_char4   uom_for_weight
                 , e.attribute_number6 Unit_Volume
                 , e.attribute_number7 Unit_Weight
                 , e.category_code
                   -- , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                   -- version_start_date DESC ) AS row_num
            FROM
                   EGO_ITEM_EFF_B e
            WHERE
                   1                    =1
                   and e.category_code != 'MD_Finished_Goods'
                   and UPPER(e.context_code) IN ( 'MD_DIMENSIONS' )
                   AND implementation_date IS NOT NULL
                   -- AND organization_id               = :p_morg
                   AND acd_type = 'PROD'
                   AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
     )
	 select * from GTIN_N_Dim_dtls where uom_for_dimension is not null-- 300000006011031