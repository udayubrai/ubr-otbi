-- ============================================================
-- REPORT  : Flexfields Onhand (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_RELATIONSHIPS_B, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, INV_UOM_CLASSES_B
-- PARAMS  : :P_FROM_DATE, :P_MASTER_CATEGORY, :P_PRIMARY_SOURCING_CATEGORY, :P_PRODUCT_CLASS, :P_PRODUCT_NAME, :P_PRODUCT_STATUS, :P_SUB_CATEGORY, :P_SUB_SUB_CATEGORY, :P_TO_DATE, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 324.sql (last saved 2025-07-28)
-- FAMILY  : F385 (variant)
-- TAGS    : flexfields, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- Melissa and Doug specific Item EFF attributes
WITH base_uom AS
  (
    SELECT
      (
        SELECT
          uom.unit_of_measure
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
, GTIN_N_Dim_dtls AS
  (
    SELECT
      A.*
      -- , CASE
      -- WHEN :P_Conversion ='Y'
      -- THEN
      -- CASE
      -- WHEN uom_for_dimension_old = base_uom_dim
      -- THEN height_old
      -- ELSE height_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_old,base_uom_dim),4)
      -- END
      -- ELSE height_old
      -- END AS height
      -- , CASE
      -- WHEN :P_Conversion ='Y'
      -- THEN
      -- CASE
      -- WHEN uom_for_dimension_old = base_uom_dim
      -- THEN width_old
      -- ELSE width_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_old,base_uom_dim),4)
      -- END
      -- ELSE width_old
      -- END AS width
      -- , CASE
      -- WHEN :P_Conversion ='Y'
      -- THEN
      -- CASE
      -- WHEN uom_for_dimension_old = base_uom_dim
      -- THEN Depth_old
      -- ELSE Depth_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_old,base_uom_dim),4)
      -- END
      -- ELSE Depth_old
      -- END AS Depth
      -- , CASE
      -- WHEN :P_Conversion ='Y'
      -- THEN
      -- CASE
      -- WHEN uom_for_volume_old = base_uom_vol
      -- THEN Volume_old
      -- ELSE Volume_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_volume_old,base_uom_vol),4)
      -- END
      -- ELSE Volume_old
      -- END AS Unit_Volume
      -- , CASE
      -- WHEN :P_Conversion ='Y'
      -- THEN
      -- CASE
      -- WHEN uom_for_weight_old = base_uom_weight
      -- THEN Weight_old
      -- ELSE Weight_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_weight_old,base_uom_weight),4)
      -- END
      -- ELSE Weight_old
      -- END AS Unit_Weight
      -- , CASE
      -- WHEN :P_Conversion ='Y'
      -- THEN
      -- CASE
      -- WHEN uom_for_weight_old = base_uom_weight
      -- THEN uom_for_weight_old
      -- ELSE base_uom_weight
      -- END
      -- ELSE uom_for_weight_old
      -- END AS uom_for_weight
      -- , CASE
      -- WHEN :P_Conversion ='Y'
      -- THEN
      -- CASE
      -- WHEN uom_for_volume_old = base_uom_vol
      -- THEN uom_for_volume_old
      -- ELSE base_uom_vol
      -- END
      -- ELSE uom_for_volume_old
      -- END AS uom_for_volume
      -- , CASE
      -- WHEN :P_Conversion ='Y'
      -- THEN
      -- CASE
      -- WHEN uom_for_dimension_old = base_uom_dim
      -- THEN uom_for_dimension_old
      -- ELSE base_uom_dim
      -- END
      -- ELSE uom_for_dimension_old
      -- END AS uom_for_dimension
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
        , base_uom_dim
        , base_uom_vol
        , base_uom_weight
        , inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,attribute_char5,base_uom_dim)             dim_rate
        , ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,attribute_char6,base_uom_vol),4)    vol_rate
        , ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,attribute_char7,base_uom_weight),4) wt_rate
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        , base_uom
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
        , base_uom_dim
        , base_uom_vol
        , base_uom_weight
        , inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,attribute_char2,base_uom_dim)             AS dim_rate
        , ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,attribute_char3,base_uom_vol),4)    AS vol_rate
        , ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,attribute_char4,base_uom_weight),4) AS wt_rate
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        , base_uom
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
, Style_Item AS
  (
    SELECT
      e.inventory_item_id
    , e.organization_id
    , e.style_item_id
    , e1.item_number style_item_number
    , e.item_number  original_item_number
    , e.LAST_UPDATE_DATE
    FROM
      egp_system_items_vl e
    , egp_system_items_vl e1
    WHERE
      1                     =1
      AND e.STYLE_ITEM_ID   = e1.inventory_item_id
      AND e.organization_id = e1.organization_id
      AND e.organization_id = e.master_org_id
  )
, Sourcing_item AS
  (
    SELECT *
    FROM
      (
        SELECT
          eb.related_item_id related_item_id
        , flv.meaning        related_item_type
        , er.item_number     related_items
        , er.description     related_item_description
        , eb.organization_id
        , eb.inventory_item_id
        , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                            eb.creation_date DESC ) AS row_num
        , eb.LAST_UPDATE_DATE
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
        , egp_system_items_vl      er
        , fnd_lookup_values_vl     flv
        WHERE
          1                             = 1
          AND eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
          AND er.inventory_item_id      = eb.related_item_id
          AND er.organization_id        = er.master_org_id
          AND eb.acd_type               = 'PROD'
          AND flv.LOOKUP_CODE           = eb.sub_type
          AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
          AND flv.meaning               = 'SourcingID'
      )
    WHERE
      row_num = 1
  )
, MasterProduct_item AS
  (
    SELECT *
    FROM
      (
        SELECT
          eb.related_item_id related_item_id
        , flv.meaning        related_item_type
        , er.item_number     related_items
        , er.description     related_item_description
        , eb.organization_id
        , eb.inventory_item_id
        , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                            eb.creation_date DESC ) AS row_num
        , eb.LAST_UPDATE_DATE
        FROM
          EGP_ITEM_RELATIONSHIPS_B eb
        , egp_system_items_vl      er
        , fnd_lookup_values_vl     flv
        WHERE
          1                             = 1
          AND eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
          AND er.inventory_item_id      = eb.related_item_id
          AND er.organization_id        = er.master_org_id
          AND eb.acd_type               = 'PROD'
          AND flv.LOOKUP_CODE           = eb.sub_type
          AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
          AND flv.meaning               = 'MasterProductID'
      )
    WHERE
      row_num = 1
  )
, Sourcing_Packaging_Attributes AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.ATTRIBUTE_CHAR1 MD_Metal_Detection_Required
        , e.ATTRIBUTE_CHAR2 MD_Packaging_Method
        , e.ATTRIBUTE_CHAR3 MD_Retail_Ready
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_SOURCING_PACKAGING_ATTRIBUTES' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Compliance_Attributes AS
  (
    SELECT *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.ATTRIBUTE_CHAR1 MD_AGE_GROUP
        , e.ATTRIBUTE_CHAR2 MD_SHELF_LIFE
        , e.ATTRIBUTE_CHAR3 MD_SAFTEYWARNINGS
        , e.ATTRIBUTE_CHAR4 MD_SAFTEYWARNINGS2
        , e.ATTRIBUTE_CHAR5 MD_SAFTEYWARNINGS3
        , e.ATTRIBUTE_CHAR6 MD_SAFTEYWARNINGS4
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_COMPLIANCE_ATTRIBUTES' )
          AND implementation_date IS NOT NULL
          -- AND organization_id = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Category AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1 MD_Master_Category
        , e.attribute_char2 MD_Sub_Category
        , e.attribute_char3 MD_Sub_Sub_Category
        , e.attribute_char4 MD_ABC_Framework
        , e.attribute_char5 Licensor
        , e.attribute_char6 Brand
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_CATEGORY' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Item_Sourcing_Category AS
  (
    SELECT *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.ATTRIBUTE_CHAR1 Sourcing_Primary_Category
        , e.ATTRIBUTE_CHAR2 Sourcing_Sub_Category
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_ITEM_SOURCING_CATEGORY' )
          AND implementation_date IS NOT NULL
          -- AND organization_id = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Packaging_Attributes AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1 FSC_Indicator
        , e.attribute_char2 FSC_Claims
        , e.attribute_char3 Language
        , e.attribute_char4 Consumer_Package_Type
        , e.attribute_char7 MD_Piece_Count
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_PACKAGING_ATTRIBUTES' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Packaging_Types AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1 MD_Packaging_Types
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_PACKAGING_TYPES' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Legacy_Attributes AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1 Forecast_Def_UOM
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_LEGACY_ATTRIBUTES' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
  )
, Customs_Code AS
  (
    SELECT        *
    FROM
      (
        SELECT
          e.inventory_item_id
        , e.organization_id
        , e.attribute_char1   source_country_code
        , e.attribute_char2   destination_country_code
        , e.attribute_char3   customs_code_type
        , e.attribute_char4   Custom_Code
        , e.attribute_char5   duty
        , e.attribute_number1 additional_tariff
        , e.attribute_number2 total
        , e.attribute_number3 VAT
        , e.category_code
        , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                            version_start_date DESC ) AS row_num
        , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_CUSTOMS_INFO' )
          AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
          AND acd_type = 'PROD'
          AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
      )
    WHERE
      row_num = 1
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
, fl.meaning Pack_Type
, icv.item_class_id
, icv.item_class_name            product_group
, icv.item_class_code            product_class
, isv.inventory_item_status_name product_status
, usr_item_type.meaning          user_item_type
, ohq.prim_qty                   oh_qty
, TO_NUMBER(gd.GTIN_No)          GTIN_No
, TO_NUMBER(ipk.GTIN_No)         ipk_gtin_no
, TO_NUMBER(cas.GTIN_No)         cas_gtin_no
, TO_NUMBER(ECas.GTIN_No)       ECase_gtin_no
, TO_NUMBER(wcas.GTIN_No)        wcas_gtin_no
, TO_NUMBER(POD.GTIN_No)         POD_gtin_no
, TO_NUMBER(Pal.GTIN_No)         Pal_gtin_no
, TO_NUMBER(PDQ.GTIN_No)         PDQ_gtin_no
, TO_NUMBER(Soft.GTIN_No)        Soft_gtin_no
, TO_NUMBER(Alt1.GTIN_No)        Alt1_gtin_no
-- , TO_NUMBER(.GTIN_No)         cas_gtin_no
-- , TO_NUMBER(.GTIN_No)         cas_gtin_no
, SI.style_item_number           style_item
, soi.related_item_description   sourcing_description
, soi.related_items              sourcing_items
, mpi.related_item_description   MasterProduct_description
, mpi.related_items              MasterProduct_items
, ct.MD_Master_Category
, ct.MD_Sub_Category
, ct.MD_Sub_Sub_Category
, ct.Brand
, ct.MD_ABC_Framework
, ct.Licensor
, pa.FSC_Indicator
, pa.Language
, pa.Consumer_Package_Type
, isc.Sourcing_Primary_Category
, isc.Sourcing_Sub_Category
, pa.FSC_Claims
, pt.MD_Packaging_Types
, la.Forecast_Def_UOM
, cc.Custom_Code
, ca.MD_AGE_GROUP
, ca.MD_SAFTEYWARNINGS
, ca.MD_SAFTEYWARNINGS2
, ca.MD_SAFTEYWARNINGS3
, ca.MD_SAFTEYWARNINGS4
, ca.MD_SHELF_LIFE
, spa.MD_Metal_Detection_Required
, spa.MD_Packaging_Method
, spa.MD_Retail_Ready
, i.LAST_UPDATE_DATE   item_LAST_UPDATE_DATE
, gd.LAST_UPDATE_DATE  gd_LAST_UPDATE_DATE
, ipk.LAST_UPDATE_DATE ipk_LAST_UPDATE_DATE
, cas.LAST_UPDATE_DATE cas_LAST_UPDATE_DATE
, ECas.LAST_UPDATE_DATE ECas_LAST_UPDATE_DATE
, wcas.LAST_UPDATE_DATE wcas_LAST_UPDATE_DATE
, POD.LAST_UPDATE_DATE POD_LAST_UPDATE_DATE
, Pal.LAST_UPDATE_DATE Pal_LAST_UPDATE_DATE
, PDQ.LAST_UPDATE_DATE PDQ_LAST_UPDATE_DATE
, Soft.LAST_UPDATE_DATE Soft_LAST_UPDATE_DATE
, Alt1.LAST_UPDATE_DATE Alt1_LAST_UPDATE_DATE
, si.LAST_UPDATE_DATE  si_LAST_UPDATE_DATE
, soi.LAST_UPDATE_DATE soi_LAST_UPDATE_DATE
, mpi.LAST_UPDATE_DATE mpi_LAST_UPDATE_DATE
, ct.LAST_UPDATE_DATE  ct_LAST_UPDATE_DATE
, pa.LAST_UPDATE_DATE  pa_LAST_UPDATE_DATE
, pt.LAST_UPDATE_DATE  pt_LAST_UPDATE_DATE
, la.LAST_UPDATE_DATE  la_LAST_UPDATE_DATE
, cc.LAST_UPDATE_DATE  cc_LAST_UPDATE_DATE
, ca.LAST_UPDATE_DATE  ca_LAST_UPDATE_DATE
, spa.LAST_UPDATE_DATE spa_LAST_UPDATE_DATE
, isc.LAST_UPDATE_DATE isc_LAST_UPDATE_DATE
FROM
  egp_system_items_vl           i
, egp_item_classes_vl           icv
, GTIN_N_Dim_dtls               gd    -- Each
, GTIN_N_Dim_dtls               ipk   -- inner pack
, GTIN_N_Dim_dtls               cas   -- case        	
, GTIN_N_Dim_dtls               ECas --   ECase       	
, GTIN_N_Dim_dtls               wcas  --   wcas        	
, GTIN_N_Dim_dtls               POD   --   POD         	
, GTIN_N_Dim_dtls               Pal   --   Pal         	
, GTIN_N_Dim_dtls               PDQ   --   PDQ         	
, GTIN_N_Dim_dtls               Soft   --   PDQ         	
, GTIN_N_Dim_dtls               Alt1   --   PDQ         	
, Style_Item                    si
, Sourcing_item                 soi
, MasterProduct_item            mpi
, Category                      ct
, Packaging_Attributes          pa
, Packaging_Types               pt
, Legacy_Attributes             la
, Customs_Code                  cc
, Compliance_Attributes         ca
, sourcing_packaging_attributes spa
, fnd_lookup_values_vl          usr_item_type
, ohq
, egp_item_status_vl     isv
, inv_org_parameters     iop
, Item_Sourcing_Category isc
, fnd_lookups            fl
WHERE
  1 =1
  -- and i.inventory_item_id = 100000006807120
  -- and i.organization_id = 300000005035866
  -- and iop.organization_id = iop.master_organization_id
  -- and i.master_org_id = i.organization_id
  AND i.trade_item_descriptor      = fl.lookup_code(+)
  AND fl.LOOKUP_TYPE(+)            = 'EGP_PACK_TYPE'
  AND iop.organization_id          = i.organization_id
  AND i.item_catalog_group_id      = icv.item_class_id
  AND i.inventory_item_status_code = isv.inventory_item_status_code (+)
  AND i.inventory_item_id          = gd.inventory_item_id(+)
  AND i.organization_id            = gd.organization_id(+)
  AND icv.item_class_code          = gd.category_code (+)
  AND gd.pack_type(+)              = 'Each'
  AND i.inventory_item_id          = ipk.inventory_item_id(+)
  AND i.organization_id            = ipk.organization_id(+)
  AND icv.item_class_code          = ipk.category_code (+)
  AND ipk.pack_type (+)            = 'Inner Pack'
  AND i.inventory_item_id          = cas.inventory_item_id(+)
  AND i.organization_id            = cas.organization_id(+)
  AND icv.item_class_code          = cas.category_code (+)
  AND cas.pack_type (+)            = 'Case'
  AND i.inventory_item_id          = ecas.inventory_item_id(+)
  AND i.organization_id            = ecas.organization_id(+)
  AND icv.item_class_code          = ecas.category_code (+)
  AND ecas.pack_type (+)           = 'Ecomm Case'
  AND i.inventory_item_id          = wcas.inventory_item_id(+)
  AND i.organization_id            = wcas.organization_id(+)
  AND icv.item_class_code          = wcas.category_code (+)
  AND wcas.pack_type (+)           = 'Walmart Case'
  AND i.inventory_item_id          = POD.inventory_item_id(+)
  AND i.organization_id            = POD.organization_id(+)
  AND icv.item_class_code          = POD.category_code (+)
  AND POD.pack_type (+)            = 'POD'
  AND i.inventory_item_id          = Pal.inventory_item_id(+)
  AND i.organization_id            = Pal.organization_id(+)
  AND icv.item_class_code          = Pal.category_code (+)
  AND Pal.pack_type (+)            = 'Pallet'  
  AND i.inventory_item_id          = PDQ.inventory_item_id(+)
  AND i.organization_id            = PDQ.organization_id(+)
  AND icv.item_class_code          = PDQ.category_code (+)
  AND PDQ.pack_type (+)            = 'PDQ/Display Tray'  
  AND i.inventory_item_id          = Soft.inventory_item_id(+)
  AND i.organization_id            = Soft.organization_id(+)
  AND icv.item_class_code          = Soft.category_code (+)
  AND Soft.pack_type (+)            = 'Soft Transition'  
  AND i.inventory_item_id          = Alt1.inventory_item_id(+)
  AND i.organization_id            = Alt1.organization_id(+)
  AND icv.item_class_code          = Alt1.category_code (+)
  AND Alt1.pack_type (+)            = 'Inner Pack Alt1'
  AND i.inventory_item_id          = si.inventory_item_id(+)
  AND i.organization_id            = si.organization_id(+)
  -- Sourcing item
  -- AND i.inventory_item_id           = soi.related_item_id(+)
  AND i.inventory_item_id = soi.inventory_item_id(+)
  AND i.organization_id   = soi.organization_id(+)
  -- AND i.inventory_item_id           = mpi.related_item_id(+)
  AND i.inventory_item_id           = mpi.inventory_item_id(+)
  AND i.organization_id             = mpi.organization_id(+)
  AND i.inventory_item_id           = ct.inventory_item_id(+)
  AND i.organization_id             = ct.organization_id(+)
  AND icv.item_class_code           = ct.category_code (+)
  AND i.inventory_item_id           = PA.inventory_item_id(+)
  AND i.organization_id             = PA.organization_id(+)
  AND icv.item_class_code           = PA.category_code (+)
  AND i.inventory_item_id           = Pt.inventory_item_id(+)
  AND i.organization_id             = Pt.organization_id(+)
  AND icv.item_class_code           = Pt.category_code (+)
  AND i.inventory_item_id           = la.inventory_item_id(+)
  AND i.organization_id             = la.organization_id(+)
  AND icv.item_class_code           = la.category_code (+)
  AND i.inventory_item_id           = cc.inventory_item_id(+)
  AND i.organization_id             = cc.organization_id(+)
  AND icv.item_class_code           = cc.category_code (+)
  AND i.inventory_item_id           = ca.inventory_item_id(+)
  AND i.organization_id             = ca.organization_id(+)
  AND icv.item_class_code           = ca.category_code (+)
  AND i.inventory_item_id           = spa.inventory_item_id(+)
  AND i.organization_id             = spa.organization_id(+)
  AND icv.item_class_code           = spa.category_code (+)
  AND i.inventory_item_id           = isc.inventory_item_id(+)
  AND i.organization_id             = isc.organization_id(+)
  AND icv.item_class_code           = isc.category_code (+)
  AND i.item_type                   = usr_item_type.lookup_code (+)
  AND usr_item_type.lookup_type (+) = 'EGP_ITEM_TYPE'
  AND i.inventory_item_id           = ohq.inventory_item_id(+)
  AND i.master_org_id               = ohq.organization_id (+)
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
    ct.MD_Master_Category IN (:P_MASTER_CATEGORY )
    OR COALESCE(:P_MASTER_CATEGORY, NULL) IS NULL
  )
  AND
  (
    ct.MD_Sub_Category IN (:P_SUB_CATEGORY )
    OR COALESCE(:P_SUB_CATEGORY, NULL) IS NULL
  )
  AND
  (
    ct.MD_Sub_Sub_Category IN (:P_SUB_SUB_CATEGORY )
    OR COALESCE(:P_SUB_SUB_CATEGORY, NULL) IS NULL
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
    :P_PRIMARY_SOURCING_CATEGORY IS NULL
    OR
    (
      UPPER(isc.Sourcing_Primary_Category ) LIKE UPPER('%' ||
        :P_PRIMARY_SOURCING_CATEGORY                       ||
      '%')
    )
  )
  -- AND
  -- (
  -- :P_GTIN IS NULL
  -- OR
  -- (
  -- UPPER( gd.GTIN_No) LIKE UPPER('%' ||
  -- :P_GTIN                         ||
  -- '%')
  -- )
  -- )
  AND
  (
    (
      (
        TRUNC(i.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        i.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      or
      (
      TRUNC(gd.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      gd.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      or
      (
      TRUNC(ipk.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      ipk.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      TRUNC(cas.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      cas.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
	  or
      (
      TRUNC(ECas.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      ECas.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      or
      (
      TRUNC(wCas.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      wCas.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      TRUNC(POD.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      POD.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )     
	  or
      (
      TRUNC(pal.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      pal.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      TRUNC(PDQ.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      PDQ.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )	  
	  or
      (
      TRUNC(Soft.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      Soft.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      TRUNC(ALT1.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
      ALT1.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(si.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        si.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(soi.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        soi.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(mpi.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        mpi.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(ca.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        ca.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(pa.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        pa.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(pt.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        pt.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(la.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        la.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(cc.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        cc.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(ca.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        ca.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(spa.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        spa.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        TRUNC(isc.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        isc.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
      )
      OR
      (
        :P_FROM_DATE   IS NULL
        AND :P_TO_DATE IS NULL
      )
    )
  )
ORDER BY
  i.organization_code
, i.item_number