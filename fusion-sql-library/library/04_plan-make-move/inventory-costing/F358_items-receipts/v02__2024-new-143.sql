-- ============================================================
-- REPORT  : Items Receipts (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_DEL_ONHAND_VALUATIONS, CST_TRANSACTIONS, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, INV_UOM_CLASSES_B
-- PARAMS  : :P_DATE_FROM, :P_DATE_TO, :P_DESTINATION_COUNTRY, :P_FREIGHT, :P_PACK_TYPE, :P_PRODUCT_NAME, :P_UOM, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 143.sql (last saved 2025-07-28)
-- FAMILY  : F358 (variant)
-- TAGS    : items, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*----------------------------------------------------------------------------------------------*
--* $*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date             Programmer           Change Req#  Description
--* -------------   -------------------  ----------   -------------------------------------------------------*
--* 24 April 2023   Uday Bhaskar                    Onhand Conversion Helper
--* -------------   -------------------  ------------ -------------------------------------------------------*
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
                                 AND cls.uom_class             = uom.uom_class
                                 AND UPPER(cls.uom_class_code) = 'DIMENSION'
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
                                 AND cls.uom_class             = uom.uom_class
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
                                 AND cls.uom_class             = uom.uom_class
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
            SELECT
                   A.*
                 , height_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_input,base_uom_dim),4) AS height
                 , width_old  * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_input,base_uom_dim),4) AS width
                 , Depth_old  * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_dimension_input,base_uom_dim),4) AS Depth
                 , Volume_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_volume_input,base_uom_vol),4)    AS Unit_Volume
                 , Weight_old * ROUND(inv_convert.Inv_um_convert(inventory_item_id,4, 1,NULL,NULL,uom_for_weight_input,base_uom_weight),4) AS Unit_Weight
            FROM
                   (
                          SELECT
                                 e.inventory_item_id
                               , e.organization_id
                               , e.attribute_number1  sl_no
                               , e.attribute_char1    GTIN_No
                               , e.attribute_char2    pack_type
                               , e.attribute_char3    base_item
                               , e.attribute_number4  quantity
                               , e.attribute_number5  height_old
                               , e.attribute_number6  width_old
                               , e.attribute_number7  Depth_old
                               , e.attribute_char5    uom_for_dimension_input
                               , e.attribute_char6    uom_for_volume_input
                               , e.attribute_char7    uom_for_weight_input
                               , e.attribute_number8  Volume_old
                               , e.attribute_number9  Weight_old
                               , e.ATTRIBUTE_NUMBER16 Cases_Per_Pallet
                               , e.ATTRIBUTE_NUMBER17 Tiers_Per_Pallet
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
                                 1 =1
                                 AND UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
                                 AND implementation_date IS NOT NULL
                                 AND acd_type                      = 'PROD'
                                 AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                   )
                   A
     )
   , custom_codes AS
     (
            SELECT
                   e.inventory_item_id
                 , e.organization_id
                 , e.attribute_char1   source_country_code
                 , e.attribute_char2   destination_country_code
                 , e.attribute_char3   customs_code_type
                 , e.attribute_char4   customs_code
                 , e.attribute_char5   duty
                 , e.attribute_number1 additional_tariff
                 , e.attribute_number2 total
                 , e.attribute_number3 VAT
                 , e.attribute_number4 Freight
                 , e.category_code
            FROM
                   EGO_ITEM_EFF_B     e
                 , inv_org_parameters iop
            WHERE
                   1                       =1
                   and iop.organization_id = e.organization_id
                   and iop.organization_id = iop.master_organization_id
                   and UPPER(e.context_code) IN ( 'MD_CUSTOMS_INFO' )
                   AND acd_type = 'PROD'
                   AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
     )
   , acct_rcpt_trx as
     (
            select
                   ct.transaction_id
                 , ct.inventory_item_id
                 , ct.inventory_org_id
                 , ct.transaction_date
                 , ct.cost_date
                 , ct.quantity
                 , cdov.unit_cost
                 , ct.TXN_SOURCE_DOC_NUMBER                                                                                                                                         inv_transaction_id
                 , SUBSTR(imt.TRANSACTION_REFERENCE, instr(imt.TRANSACTION_REFERENCE,'-',1)+1, instr(imt.TRANSACTION_REFERENCE,',',1) - instr(imt.TRANSACTION_REFERENCE,'-',1) -1 ) INV_TRANSACTION_REFERENCE
            from
                   cst_transactions          ct
                 , cst_del_onhand_valuations cdov
                 , INV_MATERIAL_TXNS         IMT
            where
                   1                                =1
                   and ct.Cost_transaction_type     = 'RECEIPT'            -- only account alias receipts
                   and ct.TXN_SOURCE_REF_DOC_TYPE   = 'Account Alias'      -- Only account alias
                   and ct.TXN_SOURCE_REF_DOC_NUMBER = 'On-hand Conversion' -- scope only for on-hand conversion
                   and ct.cost_status               = 'C'                  -- Only costed transactions
                   and ct.transaction_id            = cdov.REC_TRXN_ID
                   and ct.TXN_SOURCE_DOC_NUMBER     = IMT.TRANSACTION_ID(+)
                   and sysdate between cdov.start_date and cdov.end_date
                   and ct.transaction_date between :p_date_from and :p_date_to
                   
                   /*  (both should be defautled to sysdate-1 and sysdate)  they may ask for time also */
     )
-- Main query
SELECT
       i.item_number                  product_name
     , i.description                  product_description
     , i.organization_code            organization_code
     , isv.inventory_item_status_name product_status
     , gd.pack_type pack_type_GD 
     , gd.Unit_Volume Unit_Volume_GD
     , gd.base_uom_vol base_uom_vol_GD
     , cc.source_country_code
     , cc.destination_country_code
     , cc.duty
     , cc.additional_tariff
     , cc.Freight
       -- , i.PRIMARY_UOM_CODE
     , iuom.unit_of_measure
     , TRX_RCPT.transaction_id
     , TRX_RCPT.unit_cost
     , TRX_RCPT.quantity quantity_TRX_RCPT
     , TRX_RCPT.INV_TRANSACTION_REFERENCE
	 , gd.*
FROM
       egp_system_items_vl     i
     , egp_item_classes_vl     icv
     , GTIN_N_Dim_dtls         gd
     , fnd_lookup_values_vl    usr_item_type
     , egp_item_status_vl      isv
     , inv_org_parameters      iop
     , fnd_lookups             fl
     , custom_codes            cc
     , inv_units_of_measure_vl iuom
     , acct_rcpt_trx           TRX_RCPT
WHERE
       1                                 =1
       AND i.trade_item_descriptor       = fl.lookup_code(+)
       AND fl.LOOKUP_TYPE(+)             = 'EGP_PACK_TYPE'
       AND iop.organization_id           = i.organization_id
       AND i.item_catalog_group_id       = icv.item_class_id
       AND i.inventory_item_status_code  = isv.inventory_item_status_code (+)
       AND i.item_type                   = usr_item_type.lookup_code (+)
       AND usr_item_type.lookup_type (+) = 'EGP_ITEM_TYPE'
       AND i.inventory_item_id           = gd.inventory_item_id(+)
       --AND i.organization_id             = gd.organization_id(+)
       AND i.master_org_id     = gd.organization_id(+) ---added master ORGANIZATION_id
       AND icv.item_class_code = gd.category_code (+)
       AND i.inventory_item_id = cc.inventory_item_id(+)
       AND i.master_org_id     = cc.organization_id(+)
       AND icv.item_class_code = cc.category_code(+)
       AND i.PRIMARY_UOM_CODE  = iuom.uom_code (+)
       AND i.inventory_item_id = TRX_RCPT.inventory_item_id
       AND i.organization_id   = TRX_RCPT.inventory_org_id
	   AND gd.pack_type != 'Each'
       AND
       (
              iop.organization_code IN (:P_WAREHOUSE )
              OR COALESCE(:P_WAREHOUSE, NULL) IS NULL
       )
       AND
       (
              :P_PRODUCT_NAME IS NULL
              OR
              (
                     UPPER( i.item_number) LIKE UPPER('%' ||
                            :P_PRODUCT_NAME               ||
                     '%')
              )
       )
       AND
       (
              (
                     cc.destination_country_code
              )
              in (:P_Destination_Country)
              or COALESCE (:P_Destination_Country,null) is null
              or cc.destination_country_code            is null
       )
       AND
       (
              gd.pack_type IN (:P_pack_type )
              OR COALESCE(:P_pack_type, NULL) IS NULL
       )
       AND
       (
              cc.Freight IN (:P_Freight )
              OR COALESCE(:P_Freight, NULL) IS NULL
              or cc.Freight                 is null
       )
       AND
       (
              iuom.unit_of_measure IN (:P_UOM )
              OR COALESCE(:P_UOM, NULL) IS NULL
       )
ORDER BY
       i.organization_code
     , i.item_number