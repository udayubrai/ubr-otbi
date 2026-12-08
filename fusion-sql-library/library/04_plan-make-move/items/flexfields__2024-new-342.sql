-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_ITEM_CLASSES_VL, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_ASSORT_PRODUCT, :P_ASSORT_PRODUCT_DESC, :P_CUSTOMS_CODE_TYPE, :P_DESTINATION_COUNTRY, :P_ITEM, :P_ITEM_DESC, :P_PRODUCT, :P_PRODUCT_DESC, :P_SOURCE_COUNTRY, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 342.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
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
    , component_status
    , prod_org_id
    , prod_org
    , comp_qty
    , effective_qty
    , path
    , sortsequence
    , lvl
    , seq
    , source_bill_sequence_id
    , start_date
    , end_date
    , comp_uom
    , component_sequence_id
    , user_item_type
    , Sep_Stru_Qty
    , Sep_Comp_Qty) AS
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
      --, iop.organization_code||i.item_number  wareandprod
    FROM
      EGP_STRUCTURES_B ESI2
      , egp_system_items_vl i
      , inv_org_parameters iop
      , fnd_lookup_values_vl usr_item_type
      --                               ,ss_boms_int SBI
      -- ,EGP_ITEM_REVISIONS_B eirb
    WHERE
      1                   =1
    AND esi2.pk1_value    = i.inventory_item_id
    AND esi2.pk2_value    = i.organization_id
    AND i.organization_id = iop.organization_id
      --AND iop.organization_id           = iop.master_organization_id            ---
    AND i.item_type                                 = usr_item_type.lookup_code (+) -- SxD
    AND usr_item_type.lookup_type (              +) = 'EGP_ITEM_TYPE'
      --  and esi2.assort_product in (select  sbi.bom_item from ss_boms_int sbi where 1=1 and chunk_id = 1)
    AND esi2.pk1_value IN
      (
        SELECT
          i.inventory_item_id
          -- , i.organization_id
          -- i.item_number
        FROM
          egp_system_items_vl i
          , inv_org_parameters iop
        WHERE
          1                     =1
        AND iop.organization_id = i.organization_id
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
        -- , i.organization_code||BOMs.assort_product wareandprod
      FROM
        BOM BOMs
        , EGP_STRUCTURES_B ESB
        , EGP_COMPONENTS_B ECB
        , EGP_SYSTEM_ITEMS_VL i
        , fnd_lookup_values_vl usr_item_type
        -- , EGP_ITEM_REVISIONS_B eirb
      WHERE
        1                                                              =1
      AND ecb.pk1_value                                                = i.inventory_item_id
      AND ecb.pk2_value                                                = i.organization_id
      AND BOMs.prod_id                                                 = ESB.pk1_value
      AND BOMS.prod_org_id                                             = ESB.pk2_value
      AND ESB.ALTERNATE_BOM_DESIGNATOR                                 ='Primary'
      AND ECB.BILL_SEQUENCE_ID                                         = ESB.SOURCE_BILL_SEQUENCE_ID
      AND i.item_type                                                  = usr_item_type.lookup_code (+)
      AND usr_item_type.lookup_type (                               +) = 'EGP_ITEM_TYPE'
      AND ECB.IMPLEMENTATION_DATE IS NOT NULL
      AND to_timestamp(ECB.effectivity_date)    <= SYSDATE
      AND TRUNC(NVL(ECB.DISABLE_DATE, SYSDATE)) >= TRUNC(SYSDATE) ) --
  , custom_codes AS
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.attribute_char1 source_country_code
      , e.attribute_char2 destination_country_code
      , e.attribute_char3 customs_code_type
      , e.attribute_char4 customs_code
      , e.attribute_char5 duty
      , e.attribute_char6 product_class
      , e.attribute_number1 additional_tariff
      , e.attribute_number2 total
      , e.attribute_number3 VAT
      , e.attribute_number4 Freight
      , e.category_code
    FROM
      EGO_ITEM_EFF_B e
      , inv_org_parameters iop
    WHERE
      1                     =1
    and iop.organization_id = e.organization_id
    and iop.organization_id = iop.master_organization_id
    and UPPER(e.context_code) IN ( 'MD_CUSTOMS_INFO' )
    AND acd_type = 'PROD'
    AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )--
  , Packaging_Attributes AS
  (
    SELECT
      *
    FROM
      (
        SELECT
          e.inventory_item_id
          , e.organization_id
          , e.attribute_Number1 Assorted_Quantity
          , e.category_code
          , ROW_NUMBER() OVER
                              (
                                PARTITION BY organization_id
                                  ,inventory_item_id
                                ORDER BY version_start_date DESC
                              )
          AS row_num
        FROM
          EGO_ITEM_EFF_B e
        WHERE
          UPPER(e.context_code) IN ( 'MD_PACKAGING_ATTRIBUTES' )
        AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
        AND acd_type = 'PROD'
        AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
    WHERE
      row_num = 1 )--
  , Custom_code AS
  (
    select
      i.Item_number
        , i.description item_desc
        , cc.source_country_code
        , cc.destination_country_code
        , cc.customs_code_type
        , cc.customs_code
        , Decode(cc.customs_code_type
        ,'Import', cc.customs_code
          , NULL) "I- HTS Code"
        , Decode(cc.customs_code_type
        ,'Export', cc.customs_code
          , NULL) "E- Schedule B"
      , TO_NUMBER(cc.duty) duty
      , cc.additional_tariff
      , cc.total
      , cc.VAT
      , pa.Assorted_Quantity
      , cc.Freight
      , cc.product_class
	  , i.inventory_item_id
	  , i.organization_id
    from
      custom_codes cc
      , egp_system_items_vl i
      , egp_item_classes_vl icv
      , Packaging_Attributes pa
    where
      1                         =1
    and i.organization_id       = i.master_org_id -- Limit to  master org
    and i.inventory_item_id     = cc.inventory_item_id
    and i.master_org_id         = cc.organization_id
    AND i.item_catalog_group_id = icv.item_class_id
    AND icv.item_class_code     = cc.category_code
    and i.inventory_item_id     = pa.inventory_item_id
    and i.master_org_id         = pa.organization_id
    AND icv.item_class_code     = pa.category_code
    AND (
        :P_Item IS NULL
      OR (
          UPPER(i.item_number) LIKE UPPER('%' || :P_Item || '%') ) )
    AND (
        :P_Item_Desc IS NULL
      OR (
          UPPER(i.description) LIKE UPPER('%' || :P_Item_Desc || '%') ) )
    AND (
        (
          cc.source_country_code ) in (:P_Source_Country)
      or COALESCE (:P_Source_Country,null) is null )
    AND (
        (
          cc.destination_country_code ) in (:P_Destination_Country)
      or COALESCE (:P_Destination_Country,null) is null )
    AND (
        (
          cc.customs_code_type ) in (:P_customs_code_type)
      or COALESCE (:P_customs_code_type,null) is null ))
SELECT
  BOM.*
  , BOM.assort_product||BOM.prod_org wareandprod
  , Sum(Comp_Qty) over
                       (
                         PARTITION by BOM.assort_product||BOM.prod_org
                       )
  - Sep_Stru_Qty new_qty
  
  , CUCO.source_country_code
  , CUCO.destination_country_code
  , CUCO.customs_code_type
  , CUCO.customs_code
  , CUCO."I- HTS Code"
  , CUCO."E- Schedule B"
  , CUCO.duty
  , CUCO.additional_tariff
  , CUCO.total
  , CUCO.Assorted_Quantity
  , CUCO.Freight
  , CUCO.product_class
  
FROM
  BOM
  , Custom_code CUCO
WHERE
  1=1
  AND BOM.prod_id = CUCO.inventory_item_id(+)
AND (
    :P_Assort_Product IS NULL
  OR (
      UPPER( BOM.assort_product) LIKE UPPER('%' || :P_Assort_Product || '%') ) )
AND (
    :P_Assort_Product_Desc IS NULL
  OR (
      UPPER( BOM.assort_product_desc) LIKE UPPER('%' || :P_Assort_Product_Desc || '%') ) )
AND (
    :P_Product IS NULL
  OR (
      UPPER( BOM.product) LIKE UPPER('%' || :P_Product || '%') ) )
AND (
    :P_Product_Desc IS NULL
  OR (
      UPPER( BOM.Prod_Desc) LIKE UPPER('%' || :P_Product_Desc || '%') ) )
AND (
    BOM.prod_org IN (:P_WAREHOUSE )
  OR COALESCE(:P_WAREHOUSE, NULL) IS NULL )
ORDER BY
  assort_product
  , seq DESC