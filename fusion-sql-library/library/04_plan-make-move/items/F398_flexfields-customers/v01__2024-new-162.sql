-- ============================================================
-- REPORT  : Flexfields Customers (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_ASSOCIATIONS, EGO_ITEM_EFF_B, EGO_VERSIONS_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_RELATIONSHIPS_B, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, HZ_PARTIES, HZ_PARTY_SITES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :FSC_INDICATOR, :P_CONSUMER_PACKAGE_TYPE, :P_CREATION_FROM_DATE, :P_CREATION_TO_DATE, :P_FROM_DATE, :P_LANGUAGE, :P_MASTER_CATEGORY, :P_PRIMARY_SOURCING_CATEGORY, :P_PRODUCT_CLASS, :P_PRODUCT_NAME, :P_PRODUCT_STATUS, :P_SUB_CATEGORY, :P_SUB_SUB_CATEGORY, :P_TO_DATE, :P_USER_ITEM_TYPE, :P_WAREHOUSE, :PACK_TYPE, :SOURCING_ID, :SPACE, :STYLE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 162.sql (last saved 2025-07-28)
-- FAMILY  : F398 (variant)
-- TAGS    : flexfields, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- Melissa and Doug specific Item EFF attributes COUNT___ (22901)  after COUNT___ (3296)
--changes by Ninad - added columns - primary_uom_code,SHIPPABLE_ITEM_FLAG
---select count(*) from (
-- Melissa and Doug specific Item EFF attributes COUNT___ (22901)  after COUNT___ (3296)
--changes by Ninad - added columns - primary_uom_code,SHIPPABLE_ITEM_FLAG
-- 25-JAN-2023 Rakesh    OE-57   Add FSC claim and Consumable Item to Master Item Details Report
-- 05-Apr-2023 Rakesh    ITSM-4669   Master Items Details Report Search Malfunction
-- 05-Apr-2023 Rakesh    ITSM-4732   Master Data Report returning wrong style numbers on products
--12-Apr-2023        Amol     O2C-phase3 enhancement  (Style item are eliminated, new master_id,source_id,WMS_attribute are added
--20-Apr-2023        Amol     O2C-phase3 enhancement  (new Sourcing_Primary_Category LOV and Source_id Parameter are added)
--19-Jun-2023 Uday   O2C-Phase3 UAT FIX (Given Style item, report shows style item along with associated Item number)
--03-Aug-2023 Uday   Added UPC_Item
--in dev1  Master_ID is e.attribute_number1 and dev2 attribute_char1
--in dev1 Sourcing_ID is e.attribute_number2 and dev2 attribute_char2
-- select count(*)
-- from
-- (
WITH GTIN_N_Dim_dtls AS
        (
                SELECT -- Union for Finished Goods  item class
                        e.inventory_item_id
                      , e.organization_id
                      , e.attribute_number1 sl_no
                      , e.attribute_char1 GTIN_No
                      , e.attribute_char2 pack_type
                      , e.attribute_char3 base_item
                        -- , e.attribute_char4   cd_logic
                        -- , e.attribute_number3 check_digit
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
                        -- , base_uom
                WHERE
                        1 =1
                        --    AND    e.category_code       in ('MD_Finished_Goods' ,'MD_POD')
                AND     UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
                AND     implementation_date IS NOT NULL
                        -- AND organization_id               = :p_morg
                AND     acd_type = 'PROD'
                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                /*    UNION
                SELECT -- Union for other than Finished Goods  item class
                e.inventory_item_id
                , e.organization_id
                , e.attribute_number1 sl_no
                , TO_CHAR(NULL) GTIN_No
                , e.attribute_char1 pack_type
                , TO_CHAR(NULL) base_item
                -- , e.attribute_char4   cd_logic
                -- , e.attribute_number3 check_digit
                , e.attribute_number2 quantity_old
                , e.attribute_number3 height_old
                , e.attribute_number4 width_old
                , e.attribute_number5 Depth_old
                , e.attribute_char2 uom_for_dimension
                , e.attribute_char3 uom_for_volume
                , e.attribute_char4 uom_for_weight
                , e.attribute_number6 Volume_old
                , e.attribute_number7 Weight_old
                , e.category_code
                , e.LAST_UPDATE_DATE
                FROM
                EGO_ITEM_EFF_B e
                -- , base_uom
                WHERE
                1 =1
                AND    e.category_code not   in ('MD_Finished_Goods''MD_POD')
                AND    UPPER(e.context_code) IN ( 'MD_DIMENSIONS' )
                AND    implementation_date IS NOT NULL
                -- AND organization_id               = :p_morg
                AND    acd_type = 'PROD'
                AND    SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) */
        )
      , Style_Item AS
        (
                SELECT
                        e.inventory_item_id
                      , e.organization_id
                      , e.style_item_id
                      ,
                        case
                        when
                                e.style_item_id = e.inventory_item_id
                        then
                                null
                        else
                                e1.item_number
                        end style_item_number
                      , e.item_number original_item_number
                      , e.LAST_UPDATE_DATE
                      , e1.item_number param_style_item
                FROM
                        egp_system_items_vl e
                      , egp_system_items_vl e1
                WHERE
                        1                  =1
                AND     e.STYLE_ITEM_ID(  +) = e1.inventory_item_id
                AND     e.organization_id(+) = e1.organization_id
                        --AND e.organization_id = e.master_org_id
                AND     e1.item_type = 'STYLE' )
      , Sourcing_item AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        eb.related_item_id related_item_id
                                      , flv.meaning related_item_type
                                      , er.item_number related_items
                                      , er.description related_item_description
                                      , eb.organization_id
                                      , eb.inventory_item_id
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY eb.organization_id
                                                                        ,eb.inventory_item_id
                                                                        ,eb.ITEM_RELATIONSHIP_TYPE
                                                                        ,eb.sub_type
                                                                  ORDER BY eb.creation_date DESC
                                                          )
                                        AS row_num
                                      , eb.LAST_UPDATE_DATE
                                FROM
                                        EGP_ITEM_RELATIONSHIPS_B eb
                                      , egp_system_items_vl er
                                      , fnd_lookup_values_vl flv
                                WHERE
                                        1                         = 1
                                AND     eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
                                AND     er.inventory_item_id      = eb.related_item_id
                                AND     er.organization_id        = er.master_org_id
                                AND     eb.acd_type               = 'PROD'
                                AND     flv.LOOKUP_CODE           = eb.sub_type
                                AND     flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
                                AND     flv.meaning               = 'SourcingID' )
                WHERE
                        row_num = 1 )
      , MasterProduct_item AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        eb.related_item_id related_item_id
                                      , flv.meaning related_item_type
                                      , er.item_number related_items
                                      , er.description related_item_description
                                      , eb.organization_id
                                      , eb.inventory_item_id
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY eb.organization_id
                                                                        ,eb.inventory_item_id
                                                                        ,eb.ITEM_RELATIONSHIP_TYPE
                                                                        ,eb.sub_type
                                                                  ORDER BY eb.creation_date DESC
                                                          )
                                        AS row_num
                                      , eb.LAST_UPDATE_DATE
                                FROM
                                        EGP_ITEM_RELATIONSHIPS_B eb
                                      , egp_system_items_vl er
                                      , fnd_lookup_values_vl flv
                                WHERE
                                        1                         = 1
                                AND     eb.ITEM_RELATIONSHIP_TYPE = 'RELATED_ITEM'
                                AND     er.inventory_item_id      = eb.related_item_id
                                AND     er.organization_id        = er.master_org_id
                                AND     eb.acd_type               = 'PROD'
                                AND     flv.LOOKUP_CODE           = eb.sub_type
                                AND     flv.lookup_type           = 'EGP_RELATIONSHIP_TYPES'
                                AND     flv.meaning               = 'MasterProductID' )
                WHERE
                        row_num = 1 )
      , Sourcing_Packaging_Attributes AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        e.inventory_item_id
                                      , e.organization_id
                                      , e.ATTRIBUTE_CHAR1 MD_Metal_Detection_Required
                                      , e.ATTRIBUTE_CHAR2 MD_Packaging_Method
                                      , e.ATTRIBUTE_CHAR3 MD_Retail_Ready
                                      , e.category_code
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY organization_id
                                                                        ,inventory_item_id
                                                                  ORDER BY version_start_date DESC
                                                          )
                                        AS row_num
                                      , e.LAST_UPDATE_DATE
                                FROM
                                        EGO_ITEM_EFF_B e
                                WHERE
                                        UPPER(e.context_code) IN ( 'MD_SOURCING_PACKAGING_ATTRIBUTES' )
                                AND     implementation_date IS NOT NULL
                                        -- AND organization_id               = :p_morg
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
                WHERE
                        row_num = 1 )
      , Compliance_Attributes AS
        (
                SELECT
                        *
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
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY organization_id
                                                                        ,inventory_item_id
                                                                  ORDER BY version_start_date DESC
                                                          )
                                        AS row_num
                                      , e.LAST_UPDATE_DATE
                                FROM
                                        EGO_ITEM_EFF_B e
                                WHERE
                                        UPPER(e.context_code) IN ( 'MD_COMPLIANCE_ATTRIBUTES' )
                                AND     implementation_date IS NOT NULL
                                        -- AND organization_id = :p_morg
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
                WHERE
                        row_num = 1 )
      , Category AS
        (
                SELECT
                        *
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
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY organization_id
                                                                        ,inventory_item_id
                                                                  ORDER BY version_start_date DESC
                                                          )
                                        AS row_num
                                      , e.LAST_UPDATE_DATE
                                FROM
                                        EGO_ITEM_EFF_B e
                                WHERE
                                        UPPER(e.context_code) IN ( 'MD_CATEGORY' )
                                AND     implementation_date IS NOT NULL
                                        -- AND organization_id               = :p_morg
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
                WHERE
                        row_num = 1 )
      , Item_Sourcing_Category AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        e.inventory_item_id
                                      , e.organization_id
                                      , e.ATTRIBUTE_CHAR1 Sourcing_Primary_Category
                                      , e.ATTRIBUTE_CHAR2 Sourcing_Sub_Category
                                      , e.category_code
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY organization_id
                                                                        ,inventory_item_id
                                                                  ORDER BY version_start_date DESC
                                                          )
                                        AS row_num
                                      , e.LAST_UPDATE_DATE
                                FROM
                                        EGO_ITEM_EFF_B e
                                WHERE
                                        UPPER(e.context_code) IN ( 'MD_ITEM_SOURCING_CATEGORY' )
                                AND     implementation_date IS NOT NULL
                                        -- AND organization_id = :p_morg
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
                WHERE
                        row_num = 1 )
      , Packaging_Attributes AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        e.inventory_item_id
                                      , e.organization_id
                                      , e.ATTRIBUTE_NUMBER1 Assorted_Quantity
                                      , e.attribute_char1 FSC_Indicator
                                      , e.attribute_char2 FSC_Claims
                                      , e.attribute_char3 Language
                                      , e.attribute_char4 Consumer_Package_Type
                                      , e.attribute_char7 MD_Piece_Count
                                      , e.attribute_char6 consumable_item
                                      , e.category_code
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY organization_id
                                                                        ,inventory_item_id
                                                                  ORDER BY version_start_date DESC
                                                          )
                                        AS row_num
                                      , e.LAST_UPDATE_DATE
                                FROM
                                        EGO_ITEM_EFF_B e
                                WHERE
                                        UPPER(e.context_code) IN ( 'MD_PACKAGING_ATTRIBUTES' )
                                AND     implementation_date IS NOT NULL
                                        -- AND organization_id               = :p_morg
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
                WHERE
                        row_num = 1 )
      , Packaging_Types AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        e.inventory_item_id
                                      , e.organization_id
                                      , e.attribute_char1 MD_Packaging_Types
                                      , e.category_code
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY organization_id
                                                                        ,inventory_item_id
                                                                  ORDER BY version_start_date DESC
                                                          )
                                        AS row_num
                                      , e.LAST_UPDATE_DATE
                                FROM
                                        EGO_ITEM_EFF_B e
                                WHERE
                                        UPPER(e.context_code) IN ( 'MD_PACKAGING_TYPES' )
                                AND     implementation_date IS NOT NULL
                                        -- AND organization_id               = :p_morg
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
                WHERE
                        row_num = 1 )
      , Legacy_Attributes AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        e.inventory_item_id
                                      , e.organization_id
                                      , e.attribute_char1 Forecast_Def_UOM
                                      , e.category_code
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY organization_id
                                                                        ,inventory_item_id
                                                                  ORDER BY version_start_date DESC
                                                          )
                                        AS row_num
                                      , e.LAST_UPDATE_DATE
                                FROM
                                        EGO_ITEM_EFF_B e
                                WHERE
                                        UPPER(e.context_code) IN ( 'MD_LEGACY_ATTRIBUTES' )
                                AND     implementation_date IS NOT NULL
                                        -- AND organization_id               = :p_morg
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
                WHERE
                        row_num = 1 )
      , Customs_Code AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        e.inventory_item_id
                                      , e.organization_id
                                      , e.attribute_char1 source_country_code
                                      , e.attribute_char2 destination_country_code
                                      , e.attribute_char3 customs_code_type
                                      , e.attribute_char4 Custom_Code
                                      , e.attribute_char5 duty
                                      , e.attribute_number1 additional_tariff
                                      , e.attribute_number2 total
                                      , e.attribute_number3 VAT
                                      , e.category_code
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY organization_id
                                                                        ,inventory_item_id
                                                                  ORDER BY version_start_date DESC
                                                          )
                                        AS row_num
                                      , e.LAST_UPDATE_DATE
                                FROM
                                        EGO_ITEM_EFF_B e
                                WHERE
                                        UPPER(e.context_code) IN ( 'MD_CUSTOMS_INFO' )
                                AND     implementation_date IS NOT NULL
                                        -- AND organization_id               = :p_morg
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
                WHERE
                        row_num = 1 )
      , ohq AS
        (
                SELECT
                        ioqd.inventory_item_id
                      , ioqd.organization_id
                      , SUM(ioqd.primary_transaction_quantity) prim_qty
                      , SUM(ioqd.transaction_Quantity) qty
                      , ioqd.LAST_UPDATE_DATE
                FROM
                        INV_ONHAND_QUANTITIES_DETAIL ioqd
                WHERE
                        1=1
                GROUP BY
                        ioqd.inventory_item_id
                      , ioqd.organization_id
                      , ioqd.LAST_UPDATE_DATE )
                    , item_Associations as
        (
                select
                        item.INVENTORY_ITEM_ID
                      , item.ORGANIZATION_ID
                        -- ,party.party_name
                      , LISTAGG(site.PARTY_SITE_NAME,',')within group(order by ega.creation_date) party_site_name
                      , LISTAGG(party.PARTY_NAME,',')within group(order by ega.creation_date) party_name
                from
                        EGO_ITEM_ASSOCIATIONS ega
                      , EGP_SYSTEM_ITEMS_B item
                      , inv_org_parameters iop
                      , hz_parties party
                      , hz_party_sites site
                where
                        ega.INVENTORY_ITEM_ID =item.INVENTORY_ITEM_ID
                and     ega.ORGANIZATION_ID   =item.ORGANIZATION_ID
                and     iop.organization_id   =item.ORGANIZATION_ID
                and     ega.PRIMARY_FLAG      ='Y'
                and     ega.status_code       ='1'
                        -- and item.item_number='7209986'
                and     ega.ACD_TYPE ='PROD'
                and     ega.IMPLEMENTATION_DATE is not NULL
                and     ega.VERSION_END_DATE is null
                and     party.party_id     =ega.supplier_id
                and     site.PARTY_SITE_ID =ega.SUPPLIER_SITE_ID
                group by
                        item.INVENTORY_ITEM_ID
                      , item.ORGANIZATION_ID )
                    ,
        ----------------------New added EFF-----------------------------------------
        MD_wms_attributes as
        (
                SELECT
                        e.inventory_item_id
                      , e.organization_id
                      , e.attribute_char1 plush_indicator
                      , e.attribute_char2 conveyable_flag
                      , e.attribute_char3 fragile_indicator
                      , e.attribute_char6 NMFC_Code
                      , e.attribute_number1 product_expiration_date
                      , e.category_code
                      ,e.context_code
                FROM
                        EGO_ITEM_EFF_B e
                        -- , base_uom
                WHERE
                        1 =1
                AND     UPPER(e.context_code) IN ('MD_ADDITIONAL_WMS_ATTRIBUTES'
                                               ,'WMS_ATTRIBUTES')
                AND     implementation_date IS NOT NULL
                AND     acd_type = 'PROD' )
      , MD_Master_sourcing_ids as
        (
                SELECT
                        e.inventory_item_id
                      , e.organization_id
                      , e.attribute_char1 Master_ID   --in dev1  Master_ID is e.attribute_number1 and dev2 attribute_char1
                      , e.attribute_char2 Sourcing_ID --in dev1 Sourcing_ID is e.attribute_number2 and dev2 attribute_char2
                      , e.category_code
                      , e.context_code
                FROM
                        EGO_ITEM_EFF_B e
                        -- , base_uom
                WHERE
                        1 =1
                AND     UPPER(e.context_code) IN ('MD_MASTER_SOURCING_IDS')
                AND     implementation_date IS NOT NULL
                AND     acd_type = 'PROD' )
      ,UPC AS
        (
                SELECT
                        attribute_char2 ITEM_UPC
                      , inventory_item_id
                      , organization_id
                FROM
                        ego_item_eff_b eieb
                WHERE
                        1                 =1
                AND     Upper(eieb.context_code)   = 'MD_UPC_GENERATION'
                AND     change_line_id    = -1
                AND     version_id        = -1
                
                UNION
                
                SELECT
                        attribute_char2 ITEM_UPC
                      , inventory_item_id
                      , organization_id
                FROM
                        ego_item_eff_b eieb
                      , ego_versions_b egvb
                WHERE
                        1                   =1
                AND     Upper(eieb.context_code)   = 'MD_UPC_GENERATION'
                AND     egvb.version_id     = eieb.version_id
                AND     egvb.change_line_id = eieb.change_line_id
                AND     trunc(sysdate) BETWEEN nvl(egvb.start_effectivity_date, sysdate-1)
                AND     nvl(egvb.end_effectivity_date, sysdate+1)
                AND     egvb.status_code = 'COMPLETED' )



--	
-- Main query
--	
--select * from gtin_details
SELECT
        i.item_number product_name        --ok
      , i.description product_description --ok
        --, REGEXP_REPLACE(i.LONG_DESCRIPTION,'[^a-z_A-Z ]')  --i.LONG_DESCRIPTION Product_long_description --new added column   REGEXP_REPLACE(i.LONG_DESCRIPTION,'[^a-z_A-Z ]')
      , regexp_replace
        ( LONG_DESCRIPTION, '[[:space:]]+', ' ' ) Product_long_description
      , i.organization_code organization_code --ok
      , i.inventory_item_id
      , i.organization_id
      , i.item_catalog_group_id
      , iuom.unit_of_measure primary_uom_code
      , fl.meaning Pack_Type --ok
      , icv.item_class_id
      , icv.item_class_name product_group --ok
      , icv.item_class_code product_class
      , isv.inventory_item_status_name product_status --ok
        --, usr_item_type.meaning user_item_type          --ok
        /*, CASE
        WHEN (
        isv.inventory_item_status_name IN (
        'NonInventory'
        ,'NonTransactable'
        )
        AND (TRIM(usr_item_type.meaning) = 'Style Item')
        )
        THEN NULL
        ELSE usr_item_type.meaning
        END user_item_type */
      , TRIM(usr_item_type.meaning) user_item_type
      , ohq.prim_qty oh_qty
      , gd.GTIN_No GTIN_No      --ok
      , ipk.GTIN_No ipk_gtin_no --ok
      , cas.GTIN_No cas_gtin_no
      , ECas.GTIN_No ECase_gtin_no
      , wcas.GTIN_No wcas_gtin_no
      , POD.GTIN_No POD_gtin_no
      , Pal.GTIN_No Pal_gtin_no
      , PDQ.GTIN_No PDQ_gtin_no
      , Soft.GTIN_No Soft_gtin_no
      , Alt1.GTIN_No Alt1_gtin_no
      ,standard.GTIN_No standard_gtin_no
      ,Customer.GTIN_No Customer_gtin_no
        -- , TO_NUMBER(.GTIN_No)         cas_gtin_no
        -- , TO_NUMBER(.GTIN_No)         cas_gtin_no
      , SI.style_item_number style_item --ok
        --, soi.related_item_description sourcing_description      --ok
      ,REPLACE(replace(soi.related_item_description, CHR(10), ''), CHR(13), '') sourcing_description
      , msid.Sourcing_ID sourcing_items --ok              --sourcing_id from EFF
        --, mpi.related_item_description MasterProduct_description --ok
      ,REPLACE(replace(mpi.related_item_description, CHR(10), ''), CHR(13), '') MasterProduct_description
      , msid.Master_ID MasterProduct_items --ok                  --master_id from EFF
      , ct.MD_Master_Category              --ok
      , ct.MD_Sub_Category                 --ok
      , ct.MD_Sub_Sub_Category             --ok
      , ct.Brand                           --ok
      , ct.MD_ABC_Framework                --ok
      , ct.Licensor                        --ok
      , pa.FSC_Indicator                   --ok
      , pa.Language                        --ok
      , pa.Consumer_Package_Type           --ok
      , pa.Assorted_Quantity
      , pa.consumable_item
      , isc.Sourcing_Primary_Category --ok
      , isc.Sourcing_Sub_Category     --ok
      , pa.FSC_Claims
      , pt.MD_Packaging_Types --ok
      , la.Forecast_Def_UOM   --ok
      , cc.Custom_Code        --ok
      , ca.MD_AGE_GROUP       --ok
      , ca.MD_SAFTEYWARNINGS  --ok
      , ca.MD_SAFTEYWARNINGS2 --ok
      , ca.MD_SAFTEYWARNINGS3 --ok
      , ca.MD_SAFTEYWARNINGS4
      , ca.MD_SHELF_LIFE                --ok
      , spa.MD_Metal_Detection_Required --ok
      , spa.MD_Packaging_Method
      , spa.MD_Retail_Ready --ok
      , i.LAST_UPDATE_DATE item_LAST_UPDATE_DATE
      , gd.LAST_UPDATE_DATE gd_LAST_UPDATE_DATE
      , ipk.LAST_UPDATE_DATE ipk_LAST_UPDATE_DATE
      , cas.LAST_UPDATE_DATE cas_LAST_UPDATE_DATE
      , ECas.LAST_UPDATE_DATE ECas_LAST_UPDATE_DATE
      , wcas.LAST_UPDATE_DATE wcas_LAST_UPDATE_DATE
      , POD.LAST_UPDATE_DATE POD_LAST_UPDATE_DATE
      , Pal.LAST_UPDATE_DATE Pal_LAST_UPDATE_DATE
      , PDQ.LAST_UPDATE_DATE PDQ_LAST_UPDATE_DATE
      , Soft.LAST_UPDATE_DATE Soft_LAST_UPDATE_DATE
      , Alt1.LAST_UPDATE_DATE Alt1_LAST_UPDATE_DATE
      , si.LAST_UPDATE_DATE si_LAST_UPDATE_DATE
      , soi.LAST_UPDATE_DATE soi_LAST_UPDATE_DATE
      , mpi.LAST_UPDATE_DATE mpi_LAST_UPDATE_DATE
      , ct.LAST_UPDATE_DATE ct_LAST_UPDATE_DATE
      , pa.LAST_UPDATE_DATE pa_LAST_UPDATE_DATE
      , pt.LAST_UPDATE_DATE pt_LAST_UPDATE_DATE
      , la.LAST_UPDATE_DATE la_LAST_UPDATE_DATE
      , cc.LAST_UPDATE_DATE cc_LAST_UPDATE_DATE
      , ca.LAST_UPDATE_DATE ca_LAST_UPDATE_DATE
      , spa.LAST_UPDATE_DATE spa_LAST_UPDATE_DATE
      , isc.LAST_UPDATE_DATE isc_LAST_UPDATE_DATE
      , ia.party_name Supplier_name
      , ia.party_site_name Address_name
      , i.SHIPPABLE_ITEM_FLAG
      , mdwa.plush_indicator        --new added
      ,mdwa.fragile_indicator       --new added
      ,mdwa.conveyable_flag         --new added
      ,mdwa.product_expiration_date --new added
      ,mdwa.NMFC_Code --new added
      ,trunc(i.creation_date) creation_date
	  , UPC.ITEM_UPC
FROM
        egp_system_items_vl i
      , egp_item_classes_vl icv
      , GTIN_N_Dim_dtls gd   -- Each
      , GTIN_N_Dim_dtls ipk  -- inner pack
      , GTIN_N_Dim_dtls cas  -- case        	
      , GTIN_N_Dim_dtls ECas --   ECase       	
      , GTIN_N_Dim_dtls wcas --   wcas        	
      , GTIN_N_Dim_dtls POD  --   POD         	
      , GTIN_N_Dim_dtls Pal  --   Pal         	
      , GTIN_N_Dim_dtls PDQ  --   PDQ         	
      , GTIN_N_Dim_dtls Soft --   PDQ         	
      , GTIN_N_Dim_dtls Alt1 --   PDQ         	
      ,GTIN_N_Dim_dtls standard
      ,GTIN_N_Dim_dtls Customer
      , Style_Item si
      , Sourcing_item soi
      , MasterProduct_item mpi
      , Category ct
      , Packaging_Attributes pa
      , Packaging_Types pt
      , Legacy_Attributes la
      , Customs_Code cc
      , Compliance_Attributes ca
      , sourcing_packaging_attributes spa
      , fnd_lookup_values_vl usr_item_type
      , ohq
      , egp_item_status_vl isv
      , inv_org_parameters iop
      , Item_Sourcing_Category isc
      , fnd_lookups fl
      , item_Associations IA
      , inv_units_of_measure_vl iuom
      , MD_Master_sourcing_ids msid --new added
      , MD_wms_attributes mdwa      --new added
      , UPC      --new added
WHERE
        1 =1
        -- and i.inventory_item_id = 100000006807120
        -- and i.organization_id = 300000005035866
        -- and iop.organization_id = iop.master_organization_id
        -- and i.master_org_id = i.organization_id
AND     i.trade_item_descriptor                     = fl.lookup_code(+)
AND     fl.LOOKUP_TYPE(                          +) = 'EGP_PACK_TYPE'
AND     iop.organization_id                         = i.organization_id
AND     i.item_catalog_group_id                     = icv.item_class_id
AND     i.inventory_item_status_code                = isv.inventory_item_status_code (+)
AND     i.inventory_item_id                         = gd.inventory_item_id(           +)
        -- AND    i.organization_id            = gd.organization_id(+)
AND     i.MASTER_ORG_ID                             = gd.organization_id(                           +) ------added MASTER_ORG_ID
AND     icv.item_class_code                         = gd.category_code (                            +)
AND     gd.pack_type(                                                       +) = 'Each'
AND     i.inventory_item_id                         = ipk.inventory_item_id(+)
        -- AND    i.organization_id            = ipk.organization_id(+)
AND     i.MASTER_ORG_ID                              = ipk.organization_id(                           +) ----added MASTER_ORG_ID
AND     icv.item_class_code                          = ipk.category_code (                            +)
AND     ipk.pack_type (                                                      +) = 'Inner Pack'
AND     i.inventory_item_id                          = cas.inventory_item_id(+)
        -- AND    i.organization_id            = cas.organization_id(+)
AND     i.MASTER_ORG_ID                              = cas.organization_id(                            +) ----- added MASTER_ORG_ID
AND     icv.item_class_code                          = cas.category_code (                             +)
AND     cas.pack_type (                                                       +) = 'Case'
AND     i.inventory_item_id                          = ecas.inventory_item_id(+)
        -- AND    i.organization_id            = ecas.organization_id(+)
AND     i.MASTER_ORG_ID                               = ecas.organization_id(                            +) ----- added MASTER_ORG_ID
AND     icv.item_class_code                           = ecas.category_code (                             +)
AND     ecas.pack_type (                                                       +) = 'Ecomm Case'
AND     i.inventory_item_id                           = wcas.inventory_item_id(+)
        -- AND    i.organization_id            = wcas.organization_id(+)
AND     i.MASTER_ORG_ID                               = wcas.organization_id(                           +) ----- added MASTER_ORG_ID
AND     icv.item_class_code                           = wcas.category_code (                            +)
AND     wcas.pack_type (                                                      +) = 'Walmart Case'
AND     i.inventory_item_id                           = POD.inventory_item_id(+)
        -- AND    i.organization_id            = POD.organization_id(+)
AND     i.MASTER_ORG_ID                              = POD.organization_id(                           +) ---- added MASTER_ORG_ID
AND     icv.item_class_code                          = POD.category_code (                            +)
AND     POD.pack_type (                                                      +) = 'POD'
AND     i.inventory_item_id                          = Pal.inventory_item_id(+)
        -- AND    i.organization_id            = Pal.organization_id(+)
AND     i.MASTER_ORG_ID                              = Pal.organization_id(                           +) ---- added MASTER_ORG_ID
AND     icv.item_class_code                          = Pal.category_code (                            +)
AND     Pal.pack_type (                                                      +) = 'Pallet'
AND     i.inventory_item_id                          = PDQ.inventory_item_id(+)
        -- AND    i.organization_id            = PDQ.organization_id(+)
AND     i.MASTER_ORG_ID                              = PDQ.organization_id(                            +) ----- added MASTER_ORG_ID
AND     icv.item_class_code                          = PDQ.category_code (                             +)
AND     PDQ.pack_type (                                                       +) = 'PDQ/Display Tray'
AND     i.inventory_item_id                          = Soft.inventory_item_id(+)
        -- AND    i.organization_id            = Soft.organization_id(+)
AND     i.MASTER_ORG_ID                               = Soft.organization_id(                            +) ---- added MASTER_ORG_ID
AND     icv.item_class_code                           = Soft.category_code (                             +)
AND     Soft.pack_type (                                                       +) = 'Soft Transition'
AND     i.inventory_item_id                           = Alt1.inventory_item_id(+)
        -- AND    i.organization_id            = Alt1.organization_id(+)
AND     i.MASTER_ORG_ID                               = Alt1.organization_id(                                +) ---- added MASTER_ORG_ID
AND     icv.item_class_code                           = Alt1.category_code (                                 +)
AND     Alt1.pack_type (                                                           +) = 'Inner Pack Alt1'
AND     i.inventory_item_id                           = standard.inventory_item_id(+)
        -- AND   i.organization_id = standard.organization_id(+)
AND     i.MASTER_ORG_ID                                   = standard.organization_id(                                +) --- added MASTER_ORG_ID
AND     icv.item_class_code                               = standard.category_code(                                  +)
AND     standard.pack_type(                                                            +) = 'Standard Case Pack Transition'
AND     i.inventory_item_id                               = customer.inventory_item_id(+)
        -- AND   i.organization_id = customer.organization_id(+)
AND     i.MASTER_ORG_ID                                   = customer.organization_id(                          +) --- added MASTER_ORG_ID
AND     icv.item_class_code                               = customer.category_code(                            +)
AND     customer.pack_type(                                                      +) = 'Customer Variable'
AND     i.inventory_item_id                               = si.inventory_item_id(+)
AND     i.organization_id                                 = si.organization_id(  +)
        -- Sourcing item
        -- AND i.inventory_item_id           = soi.related_item_id(+)
AND     i.inventory_item_id = soi.inventory_item_id(+)
AND     i.organization_id   = soi.organization_id(  +)
        -- AND i.inventory_item_id           = mpi.related_item_id(+)
AND     i.inventory_item_id = mpi.inventory_item_id(+)
AND     i.organization_id   = mpi.organization_id(  +)
AND     i.inventory_item_id = ct.inventory_item_id( +)
        -- AND    i.organization_id             = ct.organization_id(+)
AND     i.MASTER_ORG_ID     = ct.organization_id(  +) ----- added MASTER_ORG_ID
AND     icv.item_class_code = ct.category_code (   +)
AND     i.inventory_item_id = PA.inventory_item_id(+)
        -- AND    i.organization_id             = PA.organization_id(+)
AND     i.MASTER_ORG_ID     = PA.organization_id(  +) ---- added MASTER_ORG_ID
AND     icv.item_class_code = PA.category_code (   +)
AND     i.inventory_item_id = Pt.inventory_item_id(+)
        -- AND    i.organization_id             = Pt.organization_id(+)
AND     i.MASTER_ORG_ID     = Pt.organization_id(  +) ----added MASTER_ORG_ID
AND     icv.item_class_code = Pt.category_code (   +)
AND     i.inventory_item_id = la.inventory_item_id(+)
        -- AND    i.organization_id             = la.organization_id(+)
AND     i.MASTER_ORG_ID     = la.organization_id(  +) ----- added MASTER_ORG_ID
AND     icv.item_class_code = la.category_code (   +)
AND     i.inventory_item_id = cc.inventory_item_id(+)
        -- AND    i.organization_id             = cc.organization_id(+)
AND     i.MASTER_ORG_ID     = cc.organization_id(  +) ------ added MASTER_ORG_ID
AND     icv.item_class_code = cc.category_code (   +)
AND     i.inventory_item_id = ca.inventory_item_id(+)
        -- AND    i.organization_id             = ca.organization_id(+)
AND     i.MASTER_ORG_ID     = ca.organization_id(   +) ------ added MASTER_ORG_ID
AND     icv.item_class_code = ca.category_code (    +)
AND     i.inventory_item_id = spa.inventory_item_id(+)
        -- AND    i.organization_id             = spa.organization_id(+)
AND     i.MASTER_ORG_ID     = spa.organization_id(  +) ----added MASTER_ORG_ID
AND     icv.item_class_code = spa.category_code (   +)
AND     i.inventory_item_id = isc.inventory_item_id(+)
        -- AND    i.organization_id             = isc.organization_id(+)
AND     i.MASTER_ORG_ID                                     = isc.organization_id(                                   +) ----added MASTER_ORG_ID
AND     icv.item_class_code                                 = isc.category_code (                                    +)
AND     i.item_type                                         = usr_item_type.lookup_code (                            +)
AND     usr_item_type.lookup_type (                                                  +) = 'EGP_ITEM_TYPE'
AND     i.inventory_item_id                                 = ohq.inventory_item_id( +)
AND     i.master_org_id                                     = ohq.organization_id (  +)
and     i.inventory_item_id                                 = ia.inventory_item_id(  +)
and     i.ORGANIZATION_ID                                   = ia.ORGANIZATION_ID(    +)
AND     i.PRIMARY_UOM_CODE                                  = iuom.uom_code (        +)
and     i.inventory_item_id                                 = msid.inventory_item_id(+) --new added
        -- and    i.ORGANIZATION_ID             = msid.ORGANIZATION_ID(+)   --new added
and     i.MASTER_ORG_ID     = msid.ORGANIZATION_ID(  +) -- added MASTER_ORG_ID
and     i.inventory_item_id = mdwa.inventory_item_id(+) --new added
and     i.inventory_item_id = UPC.inventory_item_id(+) --new added
        -- and    i.ORGANIZATION_ID             = mdwa.ORGANIZATION_ID(+)   --new added
and     i.MASTER_ORG_ID = mdwa.ORGANIZATION_ID(+) -- added MASTER_ORG_ID
and     i.MASTER_ORG_ID = UPC.ORGANIZATION_ID(+) -- added MASTER_ORG_ID
and     (
                SI.PARAM_STYLE_ITEM IN (:STYLE )
        OR COALESCE(:STYLE , NULL) IS NULL )
and     (
                pt.MD_Packaging_Types IN (:PACK_TYPE )
        OR COALESCE(:PACK_TYPE , NULL) IS NULL )
and     (
                :FSC_INDICATOR IS NULL
        OR (
                        UPPER( pa.FSC_Indicator) LIKE UPPER('%'
                        || --new added
                        :FSC_INDICATOR
                        ||      '%') ) )
AND     (
                iop.organization_code IN (:P_WAREHOUSE )
        OR COALESCE(:P_WAREHOUSE, NULL) IS NULL )
AND     (
                icv.item_class_id IN (:P_PRODUCT_CLASS )
        OR COALESCE(:P_PRODUCT_CLASS, NULL) IS NULL )
AND     (
                isv.inventory_item_status_name IN (:P_PRODUCT_STATUS )
        OR COALESCE(:P_PRODUCT_STATUS, NULL) IS NULL )
AND     (
                ct.MD_Master_Category IN (:P_MASTER_CATEGORY )
        OR COALESCE(:P_MASTER_CATEGORY, NULL) IS NULL )
AND     (
                ct.MD_Sub_Category IN (:P_SUB_CATEGORY )
        OR COALESCE(:P_SUB_CATEGORY, NULL) IS NULL )
AND     (
                ct.MD_Sub_Sub_Category IN (:P_SUB_SUB_CATEGORY )
        OR COALESCE(:P_SUB_SUB_CATEGORY, NULL) IS NULL )
AND     (
                :P_PRODUCT_NAME IS NULL
        OR (
                        -- --UPPER( i.item_number) LIKE UPPER('%' || :P_PRODUCT_NAME || '%')
                        UPPER( i.item_number) = UPPER(:P_PRODUCT_NAME ) ) )
AND     (
                isc.Sourcing_Primary_Category IN (:P_PRIMARY_SOURCING_CATEGORY )
        OR COALESCE(:P_PRIMARY_SOURCING_CATEGORY, NULL) IS NULL )
        -- AND    (
        -- :P_PRIMARY_SOURCING_CATEGORY IS NULL
        -- OR (
        -- UPPER(isc.Sourcing_Primary_Category ) LIKE UPPER('%' || :P_PRIMARY_SOURCING_CATEGORY || '%') ) )
AND     (
                :Sourcing_ID IS NULL
        OR (
                        /*  UPPER( i.item_number) LIKE UPPER('%' || :P_PRODUCT_NAME || '%') ) */
                        UPPER( msid.Sourcing_ID) = UPPER(:Sourcing_ID ) ) )
AND     (
                (
                        TRUNC(i.creation_date)) BETWEEN NVL(:P_CREATION_FROM_DATE, TRUNC(i.creation_date))
        AND NVL(:P_CREATION_TO_DATE, TRUNC(i.creation_date))
        OR (
                        :P_CREATION_FROM_DATE IS NULL
                AND :P_CREATION_TO_DATE IS NULL
                AND i.creation_date IS NULL ) )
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
AND     (
                (
                        (
                                TRUNC(i.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                i.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                or (
                                TRUNC(gd.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                gd.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                or (
                                TRUNC(ipk.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                ipk.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(cas.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                cas.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                or (
                                TRUNC(ECas.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                ECas.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                or (
                                TRUNC(wCas.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                wCas.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(POD.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                POD.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                or (
                                TRUNC(pal.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                pal.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(PDQ.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                PDQ.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                or (
                                TRUNC(Soft.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                Soft.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(ALT1.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                ALT1.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(si.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                si.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(soi.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                soi.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(mpi.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                mpi.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(ca.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                ca.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(pa.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                pa.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(pt.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                pt.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(la.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                la.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(cc.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                cc.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(ca.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                ca.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(spa.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                spa.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                TRUNC(isc.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                isc.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
                OR (
                                :P_FROM_DATE IS NULL
                        AND :P_TO_DATE IS NULL ) ) )
AND     (
                trim(usr_item_type.meaning) IN (:P_USER_ITEM_TYPE)
        OR COALESCE(:P_USER_ITEM_TYPE, NULL) IS NULL )
AND     (
                pa.LANGUAGE IN (:P_LANGUAGE)
        OR COALESCE(:P_LANGUAGE, NULL) IS NULL )
AND     (
                pa.Consumer_Package_Type IN (:P_CONSUMER_PACKAGE_TYPE)
        OR COALESCE(:P_CONSUMER_PACKAGE_TYPE, NULL) IS NULL )
ORDER BY
        i.organization_code
      , i.item_number
        -- )