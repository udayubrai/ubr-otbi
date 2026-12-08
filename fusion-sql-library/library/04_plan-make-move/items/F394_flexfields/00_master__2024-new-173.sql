-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_ASSORT_PRODUCT, :P_ASSORT_PRODUCT_DESC, :P_PRODUCT, :P_PRODUCT_DESC, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 173.sql (last saved 2025-07-28)
-- FAMILY  : F394 (master)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH BOM
        (
                assort_product_id
                , assort_product
                , assort_product_desc
                , Parent_item_id
                , Parent_item
                , Parent_Desc
                , prod_id
                , product
                , prod_desc
                ,component_status
                ,prod_org_id
                , prod_org
                ,comp_qty
                , effective_qty
                , path
                , sortsequence
                ,lvl
                , seq
                , source_bill_sequence_id
                , start_date
                , end_date
                , comp_uom
                , component_sequence_id
                , user_item_type
                , Sep_Stru_Qty
                , Sep_Comp_Qty
                ,FSC_Indicator
                ,Language) AS
        (
                SELECT
                        i.inventory_item_id assort_product_id
                        , i.item_number assort_product      -- Assortment
                        , i.description assort_product_desc -- Assortment Description
                        , i.inventory_item_id Parent_item_id
                        , i.item_number Parent_item -- Product
                        , i.description Parent_Desc -- Product Description
                        , i.inventory_item_id prod_id
                        , i.item_number product
                        , i.description prod_desc
                        , i.inventory_item_status_code component_status -- added by prashant jadhav on 31-Jan-23
                        , iop.organization_id prod_org_id
                        , iop.organization_code prod_org             -- Warehouse
                        , To_Number(ESI2.Attribute_Number1) Comp_Qty -- Base Quantity
                        , 1 Effective_Qty
                        , i.item_number path
                        , TO_CHAR(1, '0009') SortSequence
                        , 1 lvl
                        , to_number(NULL) seq
                        , ESI2.source_bill_sequence_id -- rowid/sequence id?
                        -- , to_char(null) DRAWING_SEQ_NUM
                        -- , to_char(null) MTBM
                        -- , to_char(null) MTBM_UOM
                        , to_date(NULL) start_date -- Flavor Start Date
                        , to_date(NULL) end_date   -- Flavor End Date
                        ,(
                                select
                                        IUOM.UNIT_OF_MEASURE
                                from
                                        inv_units_of_measure_vl iuom
                                where
                                        iuom.uom_code=i.PRIMARY_UOM_CODE) comp_uom
                        -- , eirb.revision          irev  /* item revision */
                        , 0 component_sequence_id
                        , usr_item_type.meaning user_item_type
                        , To_Number(ESI2.Attribute_Number1) Sep_Stru_Qty
                        , To_Number(NULL) Sep_Comp_Qty
                        , PA.FSC_Indicator
                        , PA.Language
                        --, iop.organization_code||i.item_number  wareandprod
                FROM
                        EGP_STRUCTURES_B ESI2
                        , egp_system_items_vl i
                        , inv_org_parameters iop
                        , fnd_lookup_values_vl usr_item_type
                        , (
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
                                        row_num = 1) PA
                        --                               ,ss_boms_int SBI
                        -- ,EGP_ITEM_REVISIONS_B eirb
                WHERE
                        1                 =1
                AND     esi2.pk1_value    = i.inventory_item_id
                AND     esi2.pk2_value    = i.organization_id
                AND     i.organization_id = iop.organization_id
                        --AND iop.organization_id           = iop.master_organization_id            ---
                AND     i.item_type                                 = usr_item_type.lookup_code (+) -- SxD
                AND     usr_item_type.lookup_type (              +) = 'EGP_ITEM_TYPE'
                        --  and esi2.assort_product in (select  sbi.bom_item from ss_boms_int sbi where 1=1 and chunk_id = 1)
                AND     i.inventory_item_id = PA.inventory_item_id(+)
                AND     i.MASTER_ORG_ID     = PA.organization_id(  +) ---- added MASTER_ORG_ID
                AND     esi2.pk1_value                             IN
                        (
                                SELECT
                                        i.inventory_item_id
                                        -- , i.organization_id
                                        -- i.item_number
                                FROM
                                        egp_system_items_vl i
                                        , inv_org_parameters iop
                                WHERE
                                        1                   =1
                                AND     iop.organization_id = i.organization_id
                                --AND iop.organization_id = iop.master_organization_id
                        ) -- identified assemblies list. Must here
                        
                        UNION ALL
                        
                        SELECT
                                BOMs.assort_product_id assort_product_id
                                , BOMs.assort_product assort_product
                                , BOMs.assort_product_desc assort_product_desc
                                , BOMs.prod_id Parent_item_id
                                , BOMs.product Parent_item
                                , BOMs.Parent_Desc Parent_Desc
                                , i.inventory_item_id prod_id
                                , i.item_number product
                                , i.description prod_desc
                                , i.inventory_item_status_code component_status -- added by prashant jadhav on 31-Jan-23
                                , i.organization_id prod_org_id
                                , i.organization_code prod_org
                                , ecb.component_quantity Comp_Qty
                                , BOMs.Effective_Qty*ecb.component_quantity Effective_Qty
                                , BOMs.path || '->' || i.item_number path
                                , BOMs.SortSequence || TO_CHAR(ECB.item_num, '0009') SortSequence
                                , BOMs.lvl + 1 lvl
                                , ECB.item_num seq
                                , BOMs.source_bill_sequence_id
                                , ecb.effectivity_Date start_date
                                , ecb.disable_date end_date
                                , (
                                        select
                                                IUOM.UNIT_OF_MEASURE
                                        from
                                                inv_units_of_measure_vl iuom
                                        where
                                                iuom.uom_code=ecb.primary_uom_code) comp_uom
                                -- , eirb.revision          irev    /* item revision */
                                , ecb.component_sequence_id
                                , usr_item_type.meaning user_item_type
                                , To_Number(NULL) Sep_Stru_Qty
                                , SUM (ecb.component_quantity) over
                                                                    (
                                                                            Partition by BOMs.prod_id
                                                                    )
                                Sep_Comp_Qty
                                , PA.FSC_Indicator
                                , PA.Language
                                -- , i.organization_code||BOMs.assort_product wareandprod
                        FROM
                                BOM BOMs
                                , EGP_STRUCTURES_B ESB
                                , EGP_COMPONENTS_B ECB
                                , EGP_SYSTEM_ITEMS_VL i
                                , fnd_lookup_values_vl usr_item_type
                                , (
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
                                                                --UPPER(e.context_code) IN ( 'MD_PACKAGING_ATTRIBUTES' ) please proper context code
                                                        AND     implementation_date IS NOT NULL
                                                                -- AND organization_id               = :p_morg
                                                        AND     acd_type = 'PROD'
                                                        AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
                                        WHERE
                                                row_num = 1) PA
                                -- , EGP_ITEM_REVISIONS_B eirb
                        WHERE
                                1                                                            =1
                        AND     ecb.pk1_value                                                = i.inventory_item_id
                        AND     ecb.pk2_value                                                = i.organization_id
                        AND     BOMs.prod_id                                                 = ESB.pk1_value
                        AND     BOMS.prod_org_id                                             = ESB.pk2_value
                        AND     ESB.ALTERNATE_BOM_DESIGNATOR                                 ='Primary'
                        AND     ECB.BILL_SEQUENCE_ID                                         = ESB.SOURCE_BILL_SEQUENCE_ID
                        AND     i.item_type                                                  = usr_item_type.lookup_code (+)
                        AND     usr_item_type.lookup_type (                               +) = 'EGP_ITEM_TYPE'
                        AND     ECB.IMPLEMENTATION_DATE IS NOT NULL
                        AND     to_timestamp(ECB.effectivity_date)    <= SYSDATE
                        AND     TRUNC(NVL(ECB.DISABLE_DATE, SYSDATE)) >= TRUNC(SYSDATE) 
						                AND     i.inventory_item_id = PA.inventory_item_id(+)
                AND     i.MASTER_ORG_ID     = PA.organization_id(  +) ---- added MASTER_ORG_ID
						)
SELECT
        BOM.*
        ,BOM.assort_product || BOM.prod_org wareandprod
        , Sum(Comp_Qty) over
                             (
                                     PARTITION by BOM.assort_product || BOM.prod_org
                             )
        - Sep_Stru_Qty new_qty
FROM
        BOM
WHERE
        1=1
AND     (
                :P_Assort_Product IS NULL
        OR (
                        UPPER( BOM.assort_product) LIKE UPPER('%' || :P_Assort_Product || '%') ) )
AND     (
                :P_Assort_Product_Desc IS NULL
        OR (
                        UPPER( BOM.assort_product_desc) LIKE UPPER('%' || :P_Assort_Product_Desc || '%') ) )
AND     (
                :P_Product IS NULL
        OR (
                        UPPER( BOM.product) LIKE UPPER('%' || :P_Product || '%') ) )
AND     (
                :P_Product_Desc IS NULL
        OR (
                        UPPER( BOM.Prod_Desc) LIKE UPPER('%' || :P_Product_Desc || '%') ) )
AND     (
                BOM.prod_org IN (:P_WAREHOUSE )
        OR COALESCE(:P_WAREHOUSE, NULL) IS NULL )
        -- Filters  Assortment Product Wild card search
        -- Filters  Assortment Product  desc Wild card search
        -- Filters  Product Wild card search
        -- Filters   Product  desc Wild card search
ORDER BY
        assort_product
        , seq DESC