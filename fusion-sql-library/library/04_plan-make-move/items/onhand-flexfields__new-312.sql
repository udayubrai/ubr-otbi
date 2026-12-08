-- ============================================================
-- REPORT  : Onhand Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS
-- PARAMS  : :P_GTIN, :P_PRODUCT_CLASS, :P_PRODUCT_NAME, :P_PRODUCT_STATUS, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 312.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- Melissa and Doug specific Item EFF attributes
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
    WHERE
      1                    =1
      AND e.category_code != 'MD_Finished_Goods'
      AND UPPER(e.context_code) IN ( 'MD_DIMENSIONS' )
      AND implementation_date IS NOT NULL
      -- AND organization_id               = :p_morg
      AND acd_type = 'PROD'
      AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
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
, gd.uom_for_dimension_old
, gd.uom_for_volume_old
, gd.uom_for_weight_old
, gd.Volume_old
, gd.Weight_old
, gd.category_code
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
  1 =1
  -- and i.inventory_item_id = 100000006807120
  -- and i.organization_id = 300000005035866
  -- and iop.organization_id = iop.master_organization_id
  -- and i.master_org_id = i.organization_id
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
ORDER BY
  i.organization_code
, i.item_number