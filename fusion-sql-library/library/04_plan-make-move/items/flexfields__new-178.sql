-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_CONVERSION
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 178.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with base_uom as
  (
    select
      (
        select
          unit_of_measure
        from
          INV_UNITS_OF_MEASURE_vl
        where
          1                 =1
          and uom_class     = 1
          and base_uom_flag = 'Y'
      )
      base_uom_dim
    , (
        select
          unit_of_measure
        from
          INV_UNITS_OF_MEASURE_vl
        where
          1                 =1
          and uom_class     = 4
          and base_uom_flag = 'Y'
      )
      base_uom_vol
    , (
        select
          unit_of_measure
        from
          INV_UNITS_OF_MEASURE_vl
        where
          1                 =1
          and uom_class     = 5
          and base_uom_flag = 'Y'
      )
      base_uom_weight
    from
      dual
    where
      1=1
  )
, GTIN_N_Dim_dtls AS
  (
    select
      A.*
    , case
        when :P_Conversion ='Y'
          then
          case
            when uom_for_dimension = base_uom_dim
              then height
              else height * round(inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,uom_for_dimension,base_uom_dim),4)
          end
          else height
      end as height_Conversion
    , case
        when :P_Conversion ='Y'
          then
          case
            when uom_for_dimension = base_uom_dim
              then width
              else width * round(inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,uom_for_dimension,base_uom_dim),4)
          end
          else width
      end as width_Conversion
    , case
        when :P_Conversion ='Y'
          then
          case
            when uom_for_dimension = base_uom_dim
              then Depth
              else Depth * round(inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,uom_for_dimension,base_uom_dim),4)
          end
          else Depth
      end as Depth_Conversion
    , case
        when :P_Conversion ='Y'
          then
          case
            when uom_for_volume = base_uom_vol
              then Unit_Volume
              else Unit_Volume * round(inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,uom_for_volume,base_uom_vol),4)
          end
          else Depth
      end as Volume_Conversion
    , case
        when :P_Conversion ='Y'
          then
          case
            when uom_for_weight = base_uom_weight
              then Unit_Weight
              else Unit_Weight * round(inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,uom_for_weight,base_uom_weight),4)
          end
          else Depth
      end as wt_Conversion
    from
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
          --------------------------------
        , e.attribute_number4 quantity
        , e.attribute_number5 height
        , e.attribute_number6 width
        , e.attribute_number7 Depth
        , e.attribute_char5   uom_for_dimension
        , e.attribute_char6   uom_for_volume -- base_uom_vol
        , e.attribute_char7   uom_for_weight -- base_uom_weight
        , e.attribute_number8 Unit_Volume
        , e.attribute_number9 Unit_Weight
        , e.category_code
        , base_uom_dim
        , base_uom_vol
        , base_uom_weight
        , inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,attribute_char5,base_uom_dim)             dim_rate
        , round(inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,attribute_char6,base_uom_vol),4)    vol_rate
        , round(inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,attribute_char7,base_uom_weight),4) wt_rate
        FROM
          EGO_ITEM_EFF_B e
        , base_uom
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
        , base_uom_dim
        , base_uom_vol
        , base_uom_weight
        , inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,attribute_char2,base_uom_dim)             as dim_rate
        , round(inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,attribute_char3,base_uom_vol),4)     as   vol_rate
        , round(inv_convert.Inv_um_convert(inventory_item_id,4, 1,null,null,attribute_char4,base_uom_weight),4)  as   wt_rate
          -- , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
          -- version_start_date DESC ) AS row_num
        FROM
          EGO_ITEM_EFF_B e
        , base_uom
        WHERE
          1                    =1
          and e.category_code != 'MD_Finished_Goods'
          and UPPER(e.context_code) IN ( 'MD_DIMENSIONS' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
      A
  )
select *
from
  GTIN_N_Dim_dtls
where
  1                     =1
  and inventory_item_id = 100000010121097
  and organization_id  in (300000005080137,300000005769113)