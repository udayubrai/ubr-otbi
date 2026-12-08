-- ============================================================
-- REPORT  : Items Receipts (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_DEL_ONHAND_VALUATIONS, CST_TRANSACTIONS, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_ITEM_STATUS_VL, EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, INV_UOM_CLASSES_B
-- PARAMS  : :P_DATE_FROM, :P_DATE_TO, :P_DESTINATION_COUNTRY, :P_FREIGHT, :P_PACK_TYPE, :P_PRODUCT_NAME, :P_UOM, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 37.sql (last saved 2025-07-28)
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
                   /* and IMT.TRANSACTION_ID NOT IN (1508507
                                               , 1508517
                                               , 1508750
                                               , 1508753
                                               , 1508756
                                               , 1508758
                                               , 1508473
                                               , 1508888
                                               , 1508739
                                               , 1508743
                                               , 1508907
                                               , 1508778
                                               , 1508780
                                               , 1508484
                                               , 1508771
                                               , 1508843
                                               , 1508864
                                               , 1508896
                                               , 1508832
                                               , 1508734
                                               , 1508735
                                               , 1508775
                                               , 1508467
                                               , 1508821
                                               , 1508916
                                               , 1508933
                                               , 1508661
                                               , 1508530
                                               , 1508532
                                               , 1508586
                                               , 1508675
                                               , 1508680
                                               , 1508549
                                               , 1508693
                                               , 1508615
                                               , 1508619
                                               , 1508621
                                               , 1508623
                                               , 1508627
                                               , 1508591
                                               , 1508593
                                               , 1508596
                                               , 1508564
                                               , 1508568
                                               , 1508570
                                               , 1508572
                                               , 1508573
                                               , 1509444
                                               , 1509580
                                               , 1509583
                                               , 1509586
                                               , 1509589
                                               , 1509592
                                               , 1509596
                                               , 1509598
                                               , 1509602
                                               , 1509605
                                               , 1509608
                                               , 1509611
                                               , 1509615
                                               , 1509618
                                               , 1509480
                                               , 1509394
                                               , 1509484
                                               , 1509486
                                               , 1509491
                                               , 1509500
                                               , 1509503
                                               , 1509463
                                               , 1509465
                                               , 1509467
                                               , 1509532
                                               , 1509416
                                               , 1509418
                                               , 1509420
                                               , 1509524
                                               , 1509789
                                               , 1509793
                                               , 1509715
                                               , 1509721
                                               , 1509732
                                               , 1509735
                                               , 1509738
                                               , 1509845
                                               , 1509828
                                               , 1509830
                                               , 1509552
                                               , 1509562
                                               , 1509565
                                               , 1509887
                                               , 1509695
                                               , 1509698
                                               , 1509661
                                               , 1509770
                                               , 1509773
                                               , 1509776
                                               , 1509840
                                               , 1509819
                                               , 1509865
                                               , 1509910
                                               , 1509915
                                               , 1509874
                                               , 1509889
                                               , 1509587
                                               , 1509590
                                               , 1509595
                                               , 1509614
                                               , 1509620
                                               , 1509575
                                               , 1509852
                                               , 1509767
                                               , 1509563
                                               , 1509557
                                               , 1509650
                                               , 1509630
                                               , 1509635
                                               , 1509538
                                               , 1509545
                                               , 1509644
                                               , 1509662
                                               , 1509693
                                               , 1509525
                                               , 1509678
                                               , 1509681
                                               , 1509669
                                               , 1509656
                                               , 1509533
                                               , 1509808
                                               , 1509802
                                               , 1509711
                                               , 1509788
                                               , 1509937
                                               , 1509931
                                               , 1509740
                                               , 1509720
                                               , 1509724
                                               , 1509761
                                               , 1509902
                                               , 1510060
                                               , 1510051
                                               , 1510054
                                               , 1510109
                                               , 1510130
                                               , 1510079
                                               , 1509992
                                               , 1510000
                                               , 1510004
                                               , 1510009
                                               , 1508772
                                               , 1508889
                                               , 1508592
                                               , 1508639
                                               , 1508620
                                               , 1508483
                                               , 1508602
                                               , 1508504
                                               , 1508506
                                               , 1508487
                                               , 1508645
                                               , 1508558
                                               , 1508628
                                               , 1508630
                                               , 1508470
                                               , 1508649
                                               , 1508651
                                               , 1508652
                                               , 1508520
                                               , 1508523
                                               , 1508525
                                               , 1508527
                                               , 1508529
                                               , 1508531
                                               , 1508533
                                               , 1508662
                                               , 1508664
                                               , 1508492
                                               , 1508610
                                               , 1508481
                                               , 1508599
                                               , 1508777
                                               , 1508730
                                               , 1508785
                                               , 1508689
                                               , 1508690
                                               , 1508672
                                               , 1508745
                                               , 1508704
                                               , 1508697
                                               , 1508749
                                               , 1508754
                                               , 1508755
                                               , 1508757
                                               , 1509504
                                               , 1509506
                                               , 1509508
                                               , 1509510
                                               , 1509513
                                               , 1509515
                                               , 1509474
                                               , 1509476
                                               , 1509458
                                               , 1509374
                                               , 1509388
                                               , 1509380
                                               , 1509391
                                               , 1509487
                                               , 1509409
                                               , 1509368
                                               , 1509366
                                               , 1509395
                                               , 1509401
                                               , 1509356
                                               , 1509775
                                               , 1509719
                                               , 1509713
                                               , 1509733
                                               , 1509700
                                               , 1509683
                                               , 1509641
                                               , 1509623
                                               , 1509544
                                               , 1509550
                                               , 1509651
                                               , 1509579
                                               , 1509585
                                               , 1509591
                                               , 1509657
                                               , 1509660
                                               , 1509984
                                               , 1509987
                                               , 1509993
                                               , 1509905
                                               , 1510337
                                               , 1510067
                                               , 1510333
                                               , 1509918
                                               , 1509948
                                               , 1510090
                                               , 1510344
                                               , 1510323
                                               , 1510391
                                               , 1510329
                                               , 1510167
                                               , 1510169
                                               , 1510355
                                               , 1510357
                                               , 1510372
                                               , 1510374
                                               , 1510376
                                               , 1509956
                                               , 1509959
                                               , 1509968
                                               , 1509970
                                               , 1510013
                                               , 1510017
                                               , 1510020
                                               , 1510026
                                               , 1510029
                                               , 1510032
                                               , 1510041
                                               , 1510287
                                               , 1510289
                                               , 1510291
                                               , 1510294
                                               , 1510296
                                               , 1511134
                                               , 1511139
                                               , 1511304
                                               , 1511310
                                               , 1511318
                                               , 1511321
                                               , 1511326
                                               , 1511331
                                               , 1511063
                                               , 1509002
                                               , 1508941
                                               , 1508943
                                               , 1508945
                                               , 1508949
                                               , 1511107
                                               , 1511081
                                               , 1511084
                                               , 1511088
                                               , 1511093
                                               , 1511205
                                               , 1511208
                                               , 1511211
                                               , 1511213
                                               , 1511223
                                               , 1511226
                                               , 1511229
                                               , 1511232
                                               , 1511235
                                               , 1511115
                                               , 1511366
                                               , 1511372
                                               , 1511379
                                               , 1511390
                                               , 1511403
                                               , 1511409
                                               , 1511413
                                               , 1511423
                                               , 1511425
                                               , 1511430
                                               , 1511432
                                               , 1511433
                                               , 1511436
                                               , 1511437
                                               , 1511440
                                               , 1511176
                                               , 1511394
                                               , 1511381
                                               , 1511302
                                               , 1511322
                                               , 1509004
                                               , 1511183
                                               , 1511186
                                               , 1511189
                                               , 1511192
                                               , 1508986
                                               , 1508991
                                               , 1511237
                                               , 1511240
                                               , 1511243
                                               , 1511294
                                               , 1511388
                                               , 1511336
                                               , 1511339
                                               , 1511285
                                               , 1511158
                                               , 1511137
                                               , 1511140
                                               , 1511206
                                               , 1511221
                                               , 1511271
                                               , 1511035
                                               , 1511049
                                               , 1511164
                                               , 1511448
                                               , 1511449
                                               , 1511450
                                               , 1511451
                                               , 1511073
                                               , 1511077
                                               , 1511080
                                               , 1511083
                                               , 1511090
                                               , 1511095
                                               , 1511104
                                               , 1511058
                                               , 1511061
                                               , 1509010
                                               , 1509013
                                               , 1511170
                                               , 1511460
                                               , 1510070
                                               , 1510358
                                               , 1510362
                                               , 1510366
                                               , 1510371
                                               , 1510168
                                               , 1510170
                                               , 1510155
                                               , 1510145
                                               , 1510147
                                               , 1510256
                                               , 1510375
                                               , 1510379
                                               , 1510381
                                               , 1510383
                                               , 1510385
                                               , 1510388
                                               , 1510390
                                               , 1510395
                                               , 1510089
                                               , 1510018
                                               , 1509936
                                               , 1510042
                                               , 1510056
                                               , 1509957
                                               , 1509967
                                               , 1509971
                                               , 1510126
                                               , 1510136
                                               , 1510138
                                               , 1510179
                                               , 1510190
                                               , 1509988
                                               , 1509991
                                               , 1510030
                                               , 1510096
                                               , 1510099
                                               , 1510102
                                               , 1510105
                                               , 1510066
                                               , 1510006
                                               , 1510216
                                               , 1510326
                                               , 1510212
                                               , 1510202
                                               , 1510242
                                               , 1510244
                                               , 1510246
                                               , 1510220
                                               , 1510265
                                               , 1511292
                                               , 1508834
                                               , 1511254
                                               , 1508950
                                               , 1511207
                                               , 1511210
                                               , 1511117
                                               , 1511120
                                               , 1511180
                                               , 1511059
                                               , 1508887
                                               , 1508890
                                               , 1508898
                                               , 1508901
                                               , 1508904
                                               , 1508906
                                               , 1511087
                                               , 1511284
                                               , 1508929
                                               , 1508876
                                               , 1508856
                                               , 1508859
                                               , 1508863
                                               , 1509015
                                               , 1508970
                                               , 1508973
                                               , 1508975
                                               , 1511168
                                               , 1508960
                                               , 1508935
                                               , 1508937
                                               , 1508938
                                               , 1508940
                                               , 1511133
                                               , 1511135
                                               , 1508984
                                               , 1511272
                                               , 1511267
                                               , 1509349
                                               , 1509351
                                               , 1509352
                                               , 1509347
                                               , 1510183
                                               , 1510189
                                               , 1510195
                                               , 1510199
                                               , 1510340
                                               , 1510117
                                               , 1510213
                                               , 1510217
                                               , 1510219
                                               , 1510223
                                               , 1510226
                                               , 1510228
                                               , 1511074
                                               , 1508802
                                               , 1508809
                                               , 1508813
                                               , 1511419
                                               , 1509410
                                               , 1509784
                                               , 1509923
                                               , 1510128
                                               , 1510131
                                               , 1510139
                                               , 1510143
                                               , 1510148
                                               , 1510243
                                               , 1510245
                                               , 1510249
                                               , 1510251
                                               , 1510253
                                               , 1510255
                                               , 1510262
                                               , 1510264
                                               , 1511147
                                               , 1511153
                                               , 1511169
                                               , 1511175
                                               , 1508838
                                               , 1508845
                                               , 1508857
                                               , 1508891
                                               , 1508912
                                               , 1510271
                                               , 1510273
                                               , 1510275
                                               , 1510277
                                               , 1510279
                                               , 1510282
                                               , 1510284
                                               , 1510286
                                               , 1510292
                                               , 1510293
                                               , 1510295) */
                   /*  (both should be defautled to sysdate-1 and sysdate)  they may ask for time also */
     )
-- Main query
SELECT
       i.item_number                  product_name
     , i.description                  product_description
     , i.organization_code            organization_code
     , isv.inventory_item_status_name product_status
     , gd.pack_type
     , gd.Unit_Volume
     , gd.base_uom_vol
     , cc.source_country_code
     , cc.destination_country_code
     , cc.duty
     , cc.additional_tariff
     , cc.Freight
       -- , i.PRIMARY_UOM_CODE
     , iuom.unit_of_measure
     , TRX_RCPT.transaction_id
     , TRX_RCPT.unit_cost
     , TRX_RCPT.quantity
     , TRX_RCPT.INV_TRANSACTION_REFERENCE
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
	    -- AND
       -- (
              -- (
                     -- cc.source_country_code
              -- )
              -- in (:P_source_country_code)
              -- or COALESCE (:P_source_country_code,null) is null
              -- or cc.source_country_code            is null
       -- )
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