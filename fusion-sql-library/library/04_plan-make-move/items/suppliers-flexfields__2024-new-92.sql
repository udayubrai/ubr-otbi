-- ============================================================
-- REPORT  : Suppliers Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_ASSOCIATIONS, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 92.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--26-Apr-2023        Amol     O2C-phase3 enhancement  (new Party site name,Item status)
WITH GTIN_N_Dim_dtls AS
        (
                SELECT -- Union for Finished Goods  item class
                        e.inventory_item_id
                      , e.organization_id
                      , e.attribute_number1 sl_no
                      , e.attribute_char1 GTIN_No
                      , e.attribute_char2 pack_type
                      , e.attribute_char3 base_item
                      , e.attribute_number4 quantity
                      , e.attribute_number5 height_old
                      , e.attribute_number6 width_old
                      , e.attribute_number7 Depth_old
                      , e.attribute_char5 uom_for_dimension_old
                      , e.attribute_char6 uom_for_volume_old
                      , e.attribute_char7 uom_for_weight_old
                      , e.attribute_number8 Volume_old
                      , e.attribute_number9 Weight_old
                      , e.category_code
                      , e.LAST_UPDATE_DATE
                FROM
                        EGO_ITEM_EFF_B e
                WHERE
                        1 =1
                        --AND e.category_code in ('MD_Finished_Goods','MD_POD')
                AND     UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
                AND     implementation_date IS NOT NULL
                AND     acd_type = 'PROD'
                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                -- UNION
                -- SELECT -- Union for other than Finished Goods  item class
                -- e.inventory_item_id
                -- , e.organization_id
                -- , e.attribute_number1 sl_no
                -- , TO_CHAR(NULL)       GTIN_No
                -- , e.attribute_char1   pack_type
                -- , TO_CHAR(NULL)       base_item
                -- , e.attribute_number2 quantity_old
                -- , e.attribute_number3 height_old
                -- , e.attribute_number4 width_old
                -- , e.attribute_number5 Depth_old
                -- , e.attribute_char2   uom_for_dimension
                -- , e.attribute_char3   uom_for_volume
                -- , e.attribute_char4   uom_for_weight
                -- , e.attribute_number6 Volume_old
                -- , e.attribute_number7 Weight_old
                -- , e.category_code
                -- , e.LAST_UPDATE_DATE
                -- FROM
                -- EGO_ITEM_EFF_B e
                -- WHERE
                -- 1 =1
                -- AND e.category_code not   in ('MD_Finished_Goods','MD_POD')
                -- AND UPPER(e.context_code) IN ( 'MD_DIMENSIONS')
                -- AND implementation_date IS NOT NULL
                -- AND acd_type = 'PROD'
                -- AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
        )
select
        *
from
        (
                SELECT
                        1 AS common
                      , item_b.item_number Transaction_item_number
                      , item_b.DESCRIPTION item_description
                      ,
                        -- item_b.PRIMARY_UOM_CODE      Primary_uom,
                        invuom.UNIT_OF_MEASURE Primary_uom
                      , item_b.MINIMUM_ORDER_QUANTITY
                      , item_b.MAXIMUM_ORDER_QUANTITY
                      , item_b.CREATION_DATE
                      ,
                        --TO_CHAR(item_b.CREATION_DATE, 'DD-Mon-YYYY', 'nls_date_language=english') CREATION_DATE ,
                        item_b.CREATED_BY
                      , item_atr.quantity case_pack
                      , item_atr.pack_type
                      , item_atr.uom_for_dimension_old
                      , item_atr.height_old height
                      , item_atr.width_old width
                      , item_atr.Depth_old Depth
                      , item_atr.UOM_FOR_VOLUME_OLD UOM_FOR_VOLUME
                      , item_atr.UOM_FOR_WEIGHT_OLD UOM_FOR_WEIGHT
                      , item_atr.VOLUME_OLD VOLUME
                      , item_atr.WEIGHT_OLD WEIGHT
                      , TO_CHAR(:P_From_Date,'DD-MM-YYYY') AS FromDate
                      , TO_CHAR(:P_To_Date,'DD-MM-YYYY')   AS ToDate
                      , (
                                select
                                        iop.organization_code
                                FROM
                                        inv_org_parameters iop
                                WHERE
                                        iop.organization_id=item_b.organization_id ) AS warehouse
                      , hp.party_name Primary_supliers
                      , hps.PARTY_SITE_NAME PARTY_SITE_NAME
                      ,
                        -- (select hp.party_name from  EGO_ITEM_ASSOCIATIONS item_sup,
                        -- hz_parties hp
                        -- where 1=1
                        -- and item_sup.inventory_item_id=item_b.inventory_item_id
                        -- and item_sup.organization_id=item_b.organization_id
                        -- and item_sup.supplier_id=hp.party_id
                        -- and  item_sup.primary_flag='Y'
                        -- ) Primary_supliers,
                        -- (select hps.PARTY_SITE_NAME from
                        -- EGO_ITEM_ASSOCIATIONS item_sup,
                        -- hz_parties hp,
                        -- hz_party_sites hps
                        -- where 1=1
                        -- and item_sup.inventory_item_id=item_b.inventory_item_id
                        -- and item_sup.organization_id=item_b.organization_id
                        -- and item_sup.supplier_id=hp.party_id
                        -- and hps.party_SITE_ID=item_sup.SUPPLIER_SITE_ID
                        -- and  item_sup.primary_flag='Y'
                        -- ) PARTY_SITE_NAME,
                        TO_CHAR(item_b.CREATION_DATE, 'DD-MON-YYYY') CreationDateMonth
                      , isv.inventory_item_status_name product_status
                FROM
                        egp_system_items_vl item_b
                      , GTIN_N_Dim_dtls item_atr
                      , egp_item_classes_vl icv
                      , egp_item_status_vl isv
                      , EGO_ITEM_ASSOCIATIONS item_sup
                      , hz_parties hp
                      , hz_party_sites hps
                      , INV_UNITS_OF_MEASURE_VL invuom
                WHERE
                        1                        =1
                AND     item_b.inventory_item_id = item_atr.inventory_item_id(+)
                        --  GTIN_N_Dim_dtls---
                        --AND item_b.organization_id              = item_atr.organization_id(+)
                AND     item_b.master_org_id                                                   = item_atr.organization_id(+) --Added master ORGANIZATION_id
                AND     icv.item_class_code                                                    = item_atr.category_code ( +)
                AND     item_b.master_org_id                                                   = item_b.organization_id
                AND     item_b.inventory_item_status_code                                      = isv.inventory_item_status_code (+)
                AND     item_atr.pack_type(                                                 +) ='Case'
                AND     item_b.item_catalog_group_id                                           = icv.item_class_id
                AND     isv.inventory_item_status_name                                         ='Active'
                AND     item_sup.inventory_item_id(                                                                +)                                         = item_b.inventory_item_id
                AND     item_sup.organization_id(                                                                  +)                                         = item_b.organization_id
                AND     item_sup.supplier_id                                                   = hp.party_id(      +)
                AND     item_sup.SUPPLIER_SITE_ID                                              = hps.party_SITE_ID(+)
                AND     invuom.uom_code                                                        = item_b.PRIMARY_UOM_CODE
                        --AND  item_sup.primary_flag(+)='Y'
                and     (
                                item_b.CREATION_DATE BETWEEN :P_From_Date AND :P_To_Date+1 )
                --OR (trunc(item_b.CREATION_DATE) Between nvl(:P_From_Date,sysdate-1) and nvl(:P_To_Date,sysdate))
                
                union
                
                select
                        2 AS common
                      , null Transaction_item_number
                      , null item_description
                      ,
                        -- item_b.PRIMARY_UOM_CODE      Primary_uom,
                        null Primary_uom
                      , null MINIMUM_ORDER_QUANTITY
                      , null MAXIMUM_ORDER_QUANTITY
                      , null CREATION_DATE
                      ,
                        --TO_CHAR(item_b.CREATION_DATE, 'DD-Mon-YYYY', 'nls_date_language=english') CREATION_DATE ,
                        null CREATED_BY
                      , null case_pack
                      , null pack_type
                      , null uom_for_dimension_old
                      , null height
                      , null width
                      , null Depth
                      , null UOM_FOR_VOLUME
                      , null UOM_FOR_WEIGHT
                      , null VOLUME
                      , null WEIGHT
                      , null AS FromDate
                      , null AS ToDate
                      , null AS warehouse
                      , null Primary_supliers
                      , null PARTY_SITE_NAME
                      , null CreationDateMonth
                      , null product_status
                FROM
                        dual
                where
                        1=1
                and     NOT EXISTS
                        (
                                select
                                        2
                                FROM
                                        egp_system_items_vl item_b
                                      , GTIN_N_Dim_dtls item_atr
                                      , egp_item_classes_vl icv
                                      , egp_item_status_vl isv
                                      , EGO_ITEM_ASSOCIATIONS item_sup
                                      , hz_parties hp
                                      , hz_party_sites hps
                                      , INV_UNITS_OF_MEASURE_VL invuom
                                WHERE
                                        1                        =1
                                AND     item_b.inventory_item_id = item_atr.inventory_item_id(+)
                                        --  GTIN_N_Dim_dtls---
                                        --AND item_b.organization_id              = item_atr.organization_id(+)
                                AND     item_b.master_org_id                                                   = item_atr.organization_id(+) --Added master ORGANIZATION_id
                                AND     icv.item_class_code                                                    = item_atr.category_code ( +)
                                AND     item_b.master_org_id                                                   = item_b.organization_id
                                AND     item_b.inventory_item_status_code                                      = isv.inventory_item_status_code (+)
                                AND     item_atr.pack_type(                                                 +) ='Case'
                                AND     item_b.item_catalog_group_id                                           = icv.item_class_id
                                AND     isv.inventory_item_status_name                                         ='Active'
                                AND     item_sup.inventory_item_id(                                                                +)                                         = item_b.inventory_item_id
                                AND     item_sup.organization_id(                                                                  +)                                         = item_b.organization_id
                                AND     item_sup.supplier_id                                                   = hp.party_id(      +)
                                AND     item_sup.SUPPLIER_SITE_ID                                              = hps.party_SITE_ID(+)
                                AND     invuom.uom_code                                                        = item_b.PRIMARY_UOM_CODE
                                        --AND  item_sup.primary_flag(+)='Y'
                                and     (
                                                item_b.CREATION_DATE BETWEEN :P_From_Date AND :P_To_Date+1 ) ) )