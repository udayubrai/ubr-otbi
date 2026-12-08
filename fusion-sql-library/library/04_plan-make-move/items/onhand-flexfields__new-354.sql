-- ============================================================
-- REPORT  : Onhand Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, INV_UOM_CLASSES_B
-- PARAMS  : :P_CONVERSION, :P_FROM_DATE, :P_GTIN, :P_PRODUCT_CLASS, :P_PRODUCT_NAME, :P_PRODUCT_STATUS, :P_TO_DATE, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 354.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--  Change History
--  **********************************************************************
--  Date                         Author             Issue#/Ticket                      Change
--  20May22                     Varun               1B-CUTOVER-329                     UOM COnversion/ New report spin off from Master Item details report
-- **********************************************************************
--
-- Melissa and Doug specific Item EFF attributes
WITH base_uom AS
  (
    SELECT
      (
        SELECT
          uom.unit_of_measure
          --uom.last_update_date
        FROM
          INV_UNITS_OF_MEASURE_vl uom
        , INV_UOM_CLASSES_B       cls
        WHERE
          1                             =1
          and cls.uom_class             = uom.uom_class
          AND upper(cls.uom_class_code) = 'DIMENSION'
          AND uom.base_uom_flag         = 'Y'
      )
      base_uom_dim
    , (
        SELECT
          uom.unit_of_measure
          -- ,uom.last_update_date
        FROM
          INV_UNITS_OF_MEASURE_vl uom
        , INV_UOM_CLASSES_B       cls
        WHERE
          1                             =1
          and cls.uom_class             = uom.uom_class
          AND upper(cls.uom_class_code) = 'VOLUME'
          AND uom.base_uom_flag         = 'Y'
      )
      base_uom_vol
    , (
        SELECT
          uom.unit_of_measure
          -- ,uom.last_update_date
        FROM
          INV_UNITS_OF_MEASURE_vl uom
        , INV_UOM_CLASSES_B       cls
        WHERE
          1                             =1
          and cls.uom_class             = uom.uom_class
          AND upper(cls.uom_class_code) = 'WEIGHT'
          AND uom.base_uom_flag         = 'Y'
      )
      base_uom_weight
    FROM
      dual
    WHERE
      1=1
  )
, non_base_uom AS
  (
    SELECT
      (
        SELECT
          'Centimeter'
        FROM
          dual
      )
      base_uom_dim_cm
    , (
        SELECT
          'Cubic Centimeter'
        FROM
          dual
      )
      base_uom_vol_cc
    , (
        SELECT
          'Grams'
        FROM
          dual
      )
      base_uom_weight_gm
    FROM
      dual
    WHERE
      1=1
  )
, GTIN_N_Dim_dtls AS
  (
    select
      A.*
    , CASE
        WHEN :P_Conversion ='Metric'
          then height_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_input,base_uom_dim_cm),4)
          else height_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_input,base_uom_dim),4)
      end height
    , CASE
        WHEN :P_Conversion ='Metric'
          then width_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_input,base_uom_dim_cm),4)
          else width_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_input,base_uom_dim),4)
      end width
    , CASE
        WHEN :P_Conversion ='Metric'
          then Depth_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_input,base_uom_dim_cm),4)
          else Depth_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_input,base_uom_dim),4)
      end Depth
    , CASE
        WHEN :P_Conversion ='Metric'
          then Volume_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_volume_input,base_uom_vol_cc),4)
          else Volume_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_volume_input,base_uom_vol),4)
      end Unit_Volume
    , CASE
        WHEN :P_Conversion ='Metric'
          then Weight_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_weight_input,base_uom_weight_gm),4)
          else Weight_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_weight_input,base_uom_weight),4)
      end Unit_Weight
    from
      (
        SELECT -- Union for Finished Goods  item class
          e.inventory_item_id
        , e.organization_id
        , e.attribute_number1 sl_no
        , e.attribute_char1   GTIN_No
        , e.attribute_char2   pack_type
        , e.attribute_char3   base_item
        , e.attribute_number4 quantity
        , e.attribute_number5 height_old
        , e.attribute_number6 width_old
        , e.attribute_number7 Depth_old
        , e.attribute_char5   uom_for_dimension_input
        , e.attribute_char6   uom_for_volume_input
        , e.attribute_char7   uom_for_weight_input
        , e.attribute_number8 Volume_old
        , e.attribute_number9 Weight_old
        , e.category_code
        , base_uom_dim
        , base_uom_vol
        , base_uom_weight
        , base_uom_dim_cm
        , base_uom_vol_cc
        , base_uom_weight_gm
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        , base_uom
        , non_base_uom
        WHERE
          1                   =1
          AND e.category_code = 'MD_Finished_Goods'
          AND UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
        UNION
        SELECT -- Union for other than Finished Goods  item class
          e.inventory_item_id
        , e.organization_id
        , e.attribute_number1 sl_no
        , TO_CHAR(NULL)       GTIN_No
        , e.attribute_char1   pack_type
        , TO_CHAR(NULL)       base_item
        , e.attribute_number2 quantity_old
        , e.attribute_number3 height_old
        , e.attribute_number4 width_old
        , e.attribute_number5 Depth_old
        , e.attribute_char2   uom_for_dimension_input
        , e.attribute_char3   uom_for_volume_input
        , e.attribute_char4   uom_for_weight_input
        , e.attribute_number6 Volume_old
        , e.attribute_number7 Weight_old
        , e.category_code
        , base_uom_dim
        , base_uom_vol
        , base_uom_weight
        , base_uom_dim_cm
        , base_uom_vol_cc
        , base_uom_weight_gm
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        , base_uom
        , non_base_uom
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
, ohq AS
  (
    SELECT
      ioqd.inventory_item_id
    , ioqd.organization_id
    , SUM(ioqd.primary_transaction_quantity) prim_qty
    , SUM(ioqd.transaction_Quantity)         qty
    , ioqd.LAST_UPDATE_DATE
    FROM
      INV_ONHAND_QUANTITIES_DETAIL ioqd
    WHERE
      1=1
    GROUP BY
      ioqd.inventory_item_id
    , ioqd.organization_id
    , ioqd.LAST_UPDATE_DATE
  )
--	
-- Main query
--	
--select * from gtin_details
SELECT
  i.item_number       product_name
, i.description       product_description
, i.organization_code organization_code
, i.inventory_item_id
, i.organization_id
, i.item_catalog_group_id
, fl.meaning Pack_Type_Meaning
, icv.item_class_id
, icv.item_class_name            product_group
, icv.item_class_code            product_class
, isv.inventory_item_status_name product_status
, usr_item_type.meaning          user_item_type
, ohq.prim_qty                   oh_qty
, gd.sl_no
, gd.GTIN_No
, gd.pack_type
, gd.base_item
, gd.quantity
, gd.height_old
, gd.width_old
, gd.Depth_old
, gd.uom_for_dimension_input
, gd.uom_for_volume_input
, gd.uom_for_weight_input
, gd.height
, gd.width
, gd.Depth
, gd.Unit_Volume
, gd.Unit_Weight
, CASE
    WHEN :P_Conversion ='Imperial'
      THEN gd.base_uom_weight
      else gd.base_uom_weight_gm
  END AS uom_for_weight
, CASE
    WHEN :P_Conversion ='Imperial'
      THEN gd.base_uom_vol
      else gd.base_uom_vol_cc
  END AS uom_for_volume
, CASE
    WHEN :P_Conversion ='Imperial'
      THEN gd.base_uom_dim
      else gd.base_uom_dim_cm
  END AS uom_for_dimension
FROM
  egp_system_items_vl  i
, egp_item_classes_vl  icv
, GTIN_N_Dim_dtls      gd
, fnd_lookup_values_vl usr_item_type
, ohq
, egp_item_status_vl isv
, inv_org_parameters iop
, fnd_lookups        fl
WHERE
  1                                 =1
  AND i.trade_item_descriptor       = fl.lookup_code(+)
  AND fl.LOOKUP_TYPE(+)             = 'EGP_PACK_TYPE'
  AND iop.organization_id           = i.organization_id
  AND i.item_catalog_group_id       = icv.item_class_id
  AND i.inventory_item_status_code  = isv.inventory_item_status_code (+)
  AND i.item_type                   = usr_item_type.lookup_code (+)
  AND usr_item_type.lookup_type (+) = 'EGP_ITEM_TYPE'
  AND i.inventory_item_id           = ohq.inventory_item_id(+)
  AND i.master_org_id               = ohq.organization_id (+)
  AND i.inventory_item_id           = gd.inventory_item_id(+)
  AND i.organization_id             = gd.organization_id(+)
  AND icv.item_class_code           = gd.category_code (+)
  AND
  (
    iop.organization_code IN (:P_WAREHOUSE )
    OR COALESCE(:P_WAREHOUSE, NULL) IS NULL
  )
  AND
  (
    icv.item_class_id IN (:P_PRODUCT_CLASS )
    OR COALESCE(:P_PRODUCT_CLASS, NULL) IS NULL
  )
  AND
  (
    isv.inventory_item_status_name IN (:P_PRODUCT_STATUS )
    OR COALESCE(:P_PRODUCT_STATUS, NULL) IS NULL
  )
  AND
  (
    :P_PRODUCT_NAME IS NULL
    OR
    (
      UPPER( i.item_number) LIKE UPPER('%' ||
        :P_PRODUCT_NAME                    ||
      '%')
    )
  )
  AND
  (
    :P_GTIN IS NULL
    OR
    (
      UPPER( gd.GTIN_No) LIKE UPPER('%' ||
        :P_GTIN                         ||
      '%')
    )
  )
  ------------------
  AND
  (
    (
      TRUNC(GD.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      GD.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      TRUNC(ohq.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      ohq.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      TRUNC(i.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      i.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      :P_FROM_DATE   IS NULL
      AND :P_TO_DATE IS NULL
    )
  )
  ------------------
ORDER BY
  i.organization_code
, i.item_number