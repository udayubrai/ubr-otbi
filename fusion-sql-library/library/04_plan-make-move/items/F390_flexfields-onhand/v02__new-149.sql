-- ============================================================
-- REPORT  : Flexfields Onhand (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_RELATIONSHIPS_B, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS
-- PARAMS  : :P_GTIN, :P_MASTER_CATEGORY, :P_PRIMARY_SOURCING_CATEGORY, :P_PRODUCT_CLASS, :P_PRODUCT_NAME, :P_PRODUCT_STATUS, :P_SUB_CATEGORY, :P_SUB_SUB_CATEGORY, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 149.sql (last saved 2025-07-28)
-- FAMILY  : F390 (variant)
-- TAGS    : flexfields, onhand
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
   , Style_Item AS
     (
            SELECT
                   e.inventory_item_id
                 , e.organization_id
                 , e.style_item_id
                 , e1.item_number style_item_number
                 , e.item_number  original_item_number
            FROM
                   egp_system_items_vl e
                 , egp_system_items_vl e1
            WHERE
                   1                     =1
                   AND e.STYLE_ITEM_ID   = e1.inventory_item_id
                   AND e.organization_id = e1.organization_id
                   AND e.organization_id = e.master_org_id
     )
   , Sourcing_item as
     (
            select *
            from
                   (
                                select
                                             eb.related_item_id related_item_id
                                           , flv.meaning        related_item_type
                                           , er.item_number     related_items
                                           , er.description     related_item_description
                                           , eb.organization_id
                                           , eb.inventory_item_id
                                           , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                                                               eb.creation_date DESC ) AS row_num
                                from
                                             EGP_ITEM_RELATIONSHIPS_B eb
                                           , egp_system_items_vl      er
                                           , fnd_lookup_values_vl     flv
                                where
                                             1                             = 1
                                             and eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
                                             AND er.inventory_item_id      = eb.related_item_id
                                             AND er.organization_id        = er.master_org_id
                                             and eb.acd_type               = 'PROD'
                                             AND flv.LOOKUP_CODE           = eb.sub_type
                                             AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
                                             AND flv.meaning               = 'SourcingID'
                   )
            where
                   row_num = 1
     )
   , MasterProduct_item as
     (
            select *
            from
                   (
                                select
                                             eb.related_item_id related_item_id
                                           , flv.meaning        related_item_type
                                           , er.item_number     related_items
                                           , er.description     related_item_description
                                           , eb.organization_id
                                           , eb.inventory_item_id
                                           , ROW_NUMBER() OVER(PARTITION BY eb.organization_id,eb.inventory_item_id,eb.ITEM_RELATIONSHIP_TYPE,eb.sub_type ORDER BY
                                                               eb.creation_date DESC ) AS row_num
                                from
                                             EGP_ITEM_RELATIONSHIPS_B eb
                                           , egp_system_items_vl      er
                                           , fnd_lookup_values_vl     flv
                                where
                                             1                             = 1
                                             and eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
                                             AND er.inventory_item_id      = eb.related_item_id
                                             AND er.organization_id        = er.master_org_id
                                             and eb.acd_type               = 'PROD'
                                             AND flv.LOOKUP_CODE           = eb.sub_type
                                             AND flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
                                             AND flv.meaning               = 'MasterProductID'
                   )
            where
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
                                           , e.ATTRIBUTE_CHAR2 MD_SAFTEYWARNINGS
                                           , e.ATTRIBUTE_CHAR3 MD_SHELF_LIFE
                                           , e.category_code
                                           , ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                                                               version_start_date DESC ) AS row_num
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
              FROM
                       INV_ONHAND_QUANTITIES_DETAIL ioqd
              WHERE
                       1=1
              GROUP BY
                       ioqd.inventory_item_id
                     , ioqd.organization_id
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
         -- Each	
       , gd.sl_no
       , gd.GTIN_No
       , gd.base_item
         -- , gd.cd_logic
         -- , gd.check_digit
       , gd.quantity
       , gd.height
       , gd.width
       , gd.Depth Length
       , gd.uom_for_dimension
       , gd.Unit_Volume
       , gd.Unit_Weight
       , gd.UOM_For_Volume
       , gd.UOM_For_Weight
         -- Inner pack  	
       , ipk.sl_no     ipk_sl_no
       , ipk.GTIN_No   ipk_gtin_no
       , ipk.pack_type ipk_pack_type
       , ipk.base_item ipk_base_item
         -- , ipk.cd_logic          ipk_cd_logic
         -- , ipk.check_digit       ipk_check_digit
       , ipk.quantity          ipk_quantity
       , ipk.height            ipk_height
       , ipk.width             ipk_width
       , ipk.Depth             ipk_length
       , ipk.uom_for_dimension ipk_uom_for_dim
       , ipk.Unit_Volume       ipk_unit_volume
       , ipk.Unit_Weight       ipk_unit_weight
       , gd.UOM_For_Volume     ipk_UOM_For_Volume
       , gd.UOM_For_Weight     ipk_UOM_For_Weight
         -- Case
       , cas.sl_no     cas_sl_no
       , cas.GTIN_No   cas_gtin_no
       , cas.pack_type cas_pack_type
       , cas.base_item cas_base_item
         -- , cas.cd_logic          cas_cd_logic
         -- , cas.check_digit       cas_check_digit
       , cas.quantity                 cas_quantity
       , cas.height                   cas_height
       , cas.width                    cas_width
       , cas.Depth                    cas_length
       , cas.uom_for_dimension        cas_uom_for_dim
       , cas.Unit_Volume              cas_unit_volume
       , cas.Unit_Weight              cas_unit_weight
       , gd.UOM_For_Volume            cas_UOM_For_Volume
       , gd.UOM_For_Weight            cas_UOM_For_Weight
       , SI.style_item_number         style_item
       , soi.related_item_description sourcing_description
       , soi.related_items            sourcing_items
       , mpi.related_item_description MasterProduct_description
       , mpi.related_items            MasterProduct_items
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
       , ca.MD_SHELF_LIFE
       , spa.MD_Metal_Detection_Required
       , spa.MD_Packaging_Method
       , spa.MD_Retail_Ready
FROM
         egp_system_items_vl           i
       , egp_item_classes_vl           icv
       , GTIN_N_Dim_dtls               gd  -- Each
       , GTIN_N_Dim_dtls               ipk -- inner pack
       , GTIN_N_Dim_dtls               cas -- case        	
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
         AND iop.organization_id(+)          = i.organization_id
         AND i.item_catalog_group_id      = icv.item_class_id(+)
         AND i.inventory_item_status_code = isv.inventory_item_status_code (+)
         AND i.inventory_item_id          = gd.inventory_item_id(+)
         AND i.master_org_id              = gd.organization_id(+)
         AND icv.item_class_code          = gd.category_code (+)
         AND gd.pack_type(+)              = 'Each'
         AND i.inventory_item_id          = ipk.inventory_item_id(+)
         AND i.master_org_id              = ipk.organization_id(+)
         AND icv.item_class_code          = ipk.category_code (+)
         AND ipk.pack_type (+)            = 'Inner Pack'
         AND i.inventory_item_id          = cas.inventory_item_id(+)
         AND i.master_org_id              = cas.organization_id(+)
         AND icv.item_class_code          = cas.category_code (+)
         AND cas.pack_type (+)            = 'Case'
         AND i.inventory_item_id          = si.inventory_item_id(+)
         AND i.master_org_id              = si.organization_id(+)
         -- Sourcing item
         -- AND i.inventory_item_id           = soi.related_item_id(+)
         AND i.inventory_item_id = soi.inventory_item_id(+)
         AND i.master_org_id     = soi.organization_id(+)
         -- AND i.inventory_item_id           = mpi.related_item_id(+)
         AND i.inventory_item_id           = mpi.inventory_item_id(+)
         AND i.master_org_id               = mpi.organization_id(+)
         AND i.inventory_item_id           = ct.inventory_item_id(+)
         AND i.master_org_id               = ct.organization_id(+)
         AND icv.item_class_code           = ct.category_code (+)
         AND i.inventory_item_id           = PA.inventory_item_id(+)
         AND i.master_org_id               = PA.organization_id(+)
         AND icv.item_class_code           = PA.category_code (+)
         AND i.inventory_item_id           = Pt.inventory_item_id(+)
         AND i.master_org_id               = Pt.organization_id(+)
         AND icv.item_class_code           = Pt.category_code (+)
         AND i.inventory_item_id           = la.inventory_item_id(+)
         AND i.master_org_id               = la.organization_id(+)
         AND icv.item_class_code           = la.category_code (+)
         AND i.inventory_item_id           = cc.inventory_item_id(+)
         AND i.master_org_id               = cc.organization_id(+)
         AND icv.item_class_code           = cc.category_code (+)
         AND i.inventory_item_id           = ca.inventory_item_id(+)
         AND i.master_org_id               = ca.organization_id(+)
         AND icv.item_class_code           = ca.category_code (+)
         AND i.inventory_item_id           = spa.inventory_item_id(+)
         AND i.master_org_id               = spa.organization_id(+)
         AND icv.item_class_code           = spa.category_code (+)
         AND i.inventory_item_id           = isc.inventory_item_id(+)
         AND i.master_org_id               = isc.organization_id(+)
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
                           UPPER( i.item_number) LIKE UPPER('%'
                                    || :P_PRODUCT_NAME
                                    || '%')
                  )
         )
         AND
         (
                  :P_PRIMARY_SOURCING_CATEGORY IS NULL
                  OR
                  (
                           UPPER(isc.Sourcing_Primary_Category ) LIKE UPPER('%'
                                    || :P_PRIMARY_SOURCING_CATEGORY
                                    || '%')
                  )
         )
         AND
         (
                  :P_GTIN IS NULL
                  OR
                  (
                           UPPER( gd.GTIN_No) LIKE UPPER('%'
                                    || :P_GTIN
                                    || '%')
                  )
         )
ORDER BY
         i.organization_code
       , i.item_number