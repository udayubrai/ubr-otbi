-- ============================================================
-- REPORT  : Onhand Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B_V, EGP_SYSTEM_ITEMS_TL_V, EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, INV_ITEM_LOCATIONS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS
-- PARAMS  : :P_INV_BU
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 609.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select count(*)
-- from
-- (
with Supplier AS
  (
    SELECT
      Supplier.SEGMENT1
    , Supplier.VENDOR_ID
    , Party.PARTY_ID
    , Party.PARTY_NAME
    FROM
      POZ_SUPPLIERS Supplier
    , HZ_PARTIES    Party
    WHERE
      Supplier.PARTY_ID = Party.PARTY_ID
  )
, Purchase_order as
  (
    SELECT
      PurchasingDocumentShipment.LINE_LOCATION_ID
    , PurchasingDocumentShipment.SHIP_TO_ORGANIZATION_ID
    , PurchasingDocumentLine.ITEM_ID
    , PurchasingDocumentHeader.PO_HEADER_ID
    , PurchasingDocumentHeader.SEGMENT1
    , POSystemParameters.INVENTORY_ORGANIZATION_ID
    , PurchasingDocumentHeader.vendor_id
    , egp.item_number
    , PurchasingDocumentHeader.DOCUMENT_STATUS
    FROM
      PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
    , PO_LINES_ALL             PurchasingDocumentLine
    , PO_HEADERS_ALL           PurchasingDocumentHeader
    , PO_SYSTEM_PARAMETERS_ALL POSystemParameters
    , egp_system_items_vl      EGP
    WHERE
      PurchasingDocumentShipment.PO_LINE_ID            = PurchasingDocumentLine.PO_LINE_ID
      AND PurchasingDocumentLine.PO_HEADER_ID          = PurchasingDocumentHeader.PO_HEADER_ID
      AND PurchasingDocumentHeader.PRC_BU_ID           = POSystemParameters.PRC_BU_ID
      AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE    = 'STANDARD'
      and PurchasingDocumentLine.ITEM_ID               = EGP.inventory_item_id
      and POSystemParameters.INVENTORY_ORGANIZATION_ID = EGP.organization_id
  )
, Agreement as
  (
    SELECT
      PurchasingDocumentLine.ITEM_DESCRIPTION
    , PurchasingDocumentLine.ITEM_ID
    , PurchasingDocumentLine.LINE_NUM
    , PurchasingDocumentLine.PO_LINE_ID
    , PurchasingDocumentLine.VENDOR_PRODUCT_NUM
    , PurchasingDocumentHeader.PO_HEADER_ID     AS PO_HEADER_ID1
    , PurchasingDocumentHeader.SEGMENT1         AS SEGMENT1246
    , PurchasingDocumentHeader.TYPE_LOOKUP_CODE AS TYPE_LOOKUP_CODE263
    , PurchasingDocumentHeader.VENDOR_ID
    , POSystemParameters.INVENTORY_ORGANIZATION_ID
    , Category.CATEGORY_ID   AS C_CATEGORY_ID
    , Category.CATEGORY_NAME AS C_CATEGORY_NAME
    FROM
      PO_LINES_ALL             PurchasingDocumentLine
    , PO_HEADERS_ALL           PurchasingDocumentHeader
    , PO_SYSTEM_PARAMETERS_ALL POSystemParameters
    , EGP_CATEGORIES_VL        Category
    WHERE
      (
        PurchasingDocumentLine.PO_HEADER_ID    = PurchasingDocumentHeader.PO_HEADER_ID
        AND PurchasingDocumentHeader.PRC_BU_ID = POSystemParameters.PRC_BU_ID
        AND PurchasingDocumentLine.CATEGORY_ID = Category.CATEGORY_ID(+)
      )
      AND
      (
        (
          PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'BLANKET'
        )
      )
      OR
      (
        (
          PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'CONTRACT'
        )
      )
  )





SELECT
  itembasepeo.inventory_item_id
, itembasepeo.item_number
, itembasepeo.organization_id AS organization_id1596
, itembasepeo.description     AS description2511
, itembasepeo.max_minmax_quantity
, itembasepeo.min_minmax_quantity
, 0                                                                                   as Stock_QTY
, Listagg(distinct Supplier.PARTY_NAME ,',')over(partition by PHA.PO_HEADER_ID)       AS supplier_name
, Listagg(distinct pha.segment1 ,',')over(partition by itembasepeo.inventory_item_id) AS po_num
, OrganizationParameterPEO.organization_code
, Null as SECONDARY_INVENTORY_NAME
  -- , pha.DOCUMENT_STATUS
FROM
  egp_system_items_vl itembasepeo
, INV_ORG_PARAMETERS  OrganizationParameterPEO
WHERE
  1                                            =1
  AND itembasepeo.ORGANIZATION_ID              = OrganizationParameterPEO.ORGANIZATION_ID
  AND itembasepeo.template_item_flag           = 'N'

  AND NVL(PHA.vendor_id,BPA.vendor_id)         = supplier.vendor_id(+)
  AND
  (
    OrganizationParameterPEO.organization_code IN (:P_INV_BU)
    OR coalesce(:P_INV_BU,null)is null
  )
  AND itembasepeo.inventory_item_id not in
  (
    select
      c2
    from
      (
        WITH sawith0 AS
          (
            SELECT
              t289381.c199842223 AS c1
            , t289381.c514647136 AS c3
            , t289381.c381433143 AS c4
            , t289381.c393481493 AS c5
            , t289381.c532986276 AS c6
            , t289381.c521330286 AS c7
            FROM
              (
                SELECT
                  v303726957.secondary_inventory_name AS c199842223
                , v378971821.organization_code        AS c514647136
                , v277053077.transaction_quantity     AS c381433143
                , v196696337.inventory_item_id        AS c393481493
                , v196696337.item_number              AS c532986276
                , v196696337.description2511          AS c521330286
                , v277053077.onhand_quantities_id     AS pka_onhandquantitiesid0
                , v196696337.organization_id1596      AS pka_organizationid0
                , v196696337.inventory_item_id1       AS pka_inventoryitemtranslationp0
                , v196696337.organization_id12573     AS pka_inventoryitemtranslationp1
                , v196696337.language2554             AS pka_inventoryitemtranslationp2
                , v303726957.organization_id          AS pka_organizationid1
                , v378971821.organization_id          AS pka_organizationid2
                FROM
                  (
                    SELECT
                      inventoryonhandpeo.onhand_quantities_id
                    , inventoryonhandpeo.inventory_item_id
                    , inventoryonhandpeo.organization_id
                    , inventoryonhandpeo.subinventory_code
                    , inventoryonhandpeo.transaction_quantity
                    , ( nvl(inventoryonhandpeo.locator_id, 0) ) AS locator_id_derived
                    FROM
                      inv_onhand_quantities_detail inventoryonhandpeo
                      -- YK
                  )
                  v277053077
                , (
                    SELECT
                      itembasepeo.inventory_item_id
                    , itembasepeo.item_number
                    , itembasepeo.organization_id          AS organization_id1596
                    , itemtranslationpeo.description       AS description2511
                    , itemtranslationpeo.inventory_item_id AS inventory_item_id1
                    , itemtranslationpeo.language          AS language2554
                    , itemtranslationpeo.organization_id   AS organization_id12573
                    FROM
                      egp_system_items_b_v  itembasepeo
                    , egp_system_items_tl_v itemtranslationpeo
                    WHERE
                      (
                        itembasepeo.inventory_item_id   = itemtranslationpeo.inventory_item_id
                        AND itembasepeo.organization_id = itemtranslationpeo.organization_id
                        AND
                        (
                          userenv('LANG')
                        )
                        = itemtranslationpeo.language
                      )
                      AND
                      (
                        (
                          (
                            itembasepeo.template_item_flag = 'N'
                          )
                        )
                      )
                  )
                  v196696337
                , (
                    SELECT
                      invsubinvpeo.organization_id
                    , invsubinvpeo.secondary_inventory_name
                    , ( 0 ) AS default_locator_id
                    FROM
                      inv_secondary_inventories invsubinvpeo
                  )
                  v303726957
                , (
                    SELECT
                      organizationparameterpeo.organization_code
                    , organizationparameterpeo.organization_id
                    FROM
                      inv_org_parameters organizationparameterpeo
                  )
                  v378971821
                WHERE
                  v277053077.organization_id        = v196696337.organization_id1596
                  AND v277053077.inventory_item_id  = v196696337.inventory_item_id
                  AND v277053077.organization_id    = v303726957.organization_id
                  AND v277053077.subinventory_code  = v303726957.secondary_inventory_name
                  AND v277053077.locator_id_derived = v303726957.default_locator_id
                  AND v277053077.organization_id    = v378971821.organization_id
                  AND
                  (
                    v378971821.organization_code IN (:P_INV_BU)
                    OR 'All'                     IN (:P_INV_BU ||
                                                     'All')
                  )
              )
              t289381
          )
        , sawith1 AS
          (
          (
            SELECT
              d1.c1 AS c1
            , ''    AS c2
            , d1.c3 AS c3
            , d1.c4 AS c4
            , d1.c5 AS c5
            , d1.c6 AS c6
            , d1.c7 AS c7
            FROM
              sawith0 d1
            UNION ALL
            SELECT
              t289382.c266773150 AS c1
            , t289382.c211026322 AS c2
            , t289382.c514647136 AS c3
            , t289382.c381433143 AS c4
            , t289382.c393481493 AS c5
            , t289382.c532986276 AS c6
            , t289382.c521330286 AS c7
            FROM
              (
                SELECT
                  v350447428.secondary_inventory_name1 AS c266773150
                , v350447428.locator_name              AS c211026322
                , v378971821.organization_code         AS c514647136
                , v277053077.transaction_quantity      AS c381433143
                , v196696337.inventory_item_id         AS c393481493
                , v196696337.item_number               AS c532986276
                , v196696337.description2511           AS c521330286
                , v277053077.onhand_quantities_id      AS pka_onhandquantitiesid0
                , v196696337.organization_id1596       AS pka_organizationid0
                , v196696337.inventory_item_id1        AS pka_inventoryitemtranslationp0
                , v196696337.organization_id12573      AS pka_inventoryitemtranslationp1
                , v196696337.language2554              AS pka_inventoryitemtranslationp2
                , v350447428.inventory_location_id     AS bdep_inventorylocationid0
                , v350447428.subinv_organization_id    AS pka_invsubinvpeoorganizationi0
                , v378971821.organization_id           AS pka_organizationid1
                FROM
                  (
                    SELECT
                      inventoryonhandpeo.onhand_quantities_id
                    , inventoryonhandpeo.inventory_item_id
                    , inventoryonhandpeo.locator_id
                    , inventoryonhandpeo.organization_id
                    , inventoryonhandpeo.transaction_quantity
                    FROM
                      inv_onhand_quantities_detail inventoryonhandpeo
                      ---*YK/
                  )
                  v277053077
                , (
                    SELECT
                      itembasepeo.inventory_item_id
                    , itembasepeo.item_number
                    , itembasepeo.organization_id          AS organization_id1596
                    , itemtranslationpeo.description       AS description2511
                    , itemtranslationpeo.inventory_item_id AS inventory_item_id1
                    , itemtranslationpeo.language          AS language2554
                    , itemtranslationpeo.organization_id   AS organization_id12573
                    FROM
                      egp_system_items_b_v  itembasepeo
                    , egp_system_items_tl_v itemtranslationpeo
                    WHERE
                      (
                        itembasepeo.inventory_item_id   = itemtranslationpeo.inventory_item_id
                        AND itembasepeo.organization_id = itemtranslationpeo.organization_id
                        AND
                        (
                          userenv('LANG')
                        )
                        = itemtranslationpeo.language
                      )
                      AND
                      (
                        (
                          (
                            itembasepeo.template_item_flag = 'N'
                          )
                        )
                      )
                  )
                  v196696337
                , (
                    SELECT
                      invlocatorpeo.inventory_location_id
                    , invlocatorpeo.structure_instance_number
                    , invlocatorpeo.subinventory_id
                    , invsubinvpeo.organization_id                                                                                                                                                                                AS subinv_organization_id
                    , invsubinvpeo.secondary_inventory_name                                                                                                                                                                       AS secondary_inventory_name1
                    , ( nvl2(invlocatorpeo.structure_instance_number, fnd_flex_ext.get_segs('INV', 'MTLL', invlocatorpeo.structure_instance_number, invlocatorpeo.inventory_location_id , invlocatorpeo.subinventory_id), NULL) ) AS locator_name
                    FROM
                      inv_item_locations        invlocatorpeo
                    , inv_secondary_inventories invsubinvpeo
                    WHERE
                      invlocatorpeo.organization_id (+)       = invsubinvpeo.organization_id
                      AND invlocatorpeo.subinventory_code (+) = invsubinvpeo.secondary_inventory_name
                  )
                  v350447428
                , (
                    SELECT
                      organizationparameterpeo.organization_code
                    , organizationparameterpeo.organization_id
                    FROM
                      inv_org_parameters organizationparameterpeo
                  )
                  v378971821
                WHERE
                  v277053077.organization_id       = v196696337.organization_id1596
                  AND v277053077.inventory_item_id = v196696337.inventory_item_id
                  AND v277053077.locator_id        = v350447428.inventory_location_id
                  AND v277053077.organization_id   = v378971821.organization_id
                  AND
                  (
                    v378971821.organization_code IN (:P_INV_BU)
                    OR 'All'                     IN (:P_INV_BU ||
                                                     'All')
                  )
              )
              t289382
          )
          )
        , sawith2 AS
          (
            SELECT
              SUM(d0.c4)              AS c1
            , d0.c5                   AS c2
            , d0.c7                   AS c3
            , d0.c6                   AS c4
            , d0.c3                   AS c5
            , d0.c2                   AS c6
            , d0.c1                   AS c7
            , replace(d0.c2, '.', '') AS c8
            FROM
              sawith1 d0
            GROUP BY
              d0.c1
            , d0.c2
            , d0.c3
            , d0.c5
            , d0.c6
            , d0.c7
          )
        SELECT
          d1.c1 AS c1
        , d1.c2 AS c2
        , d1.c3 AS c3
        , d1.c4 AS c4
        , d1.c5 AS c5
        , d1.c6 AS c6
        , d1.c7 AS c7
        , d1.c8 AS c8
        , d1.c9 AS c9
        FROM
          (
            SELECT
              0     AS c1
            , d1.c2 AS c2
            , --Inventory Item ID
              d1.c3 AS c3
            , d1.c4 AS c4
            , d1.c5 AS c5
            , d1.c6 AS c6
            , d1.c7 AS c7
            , d1.c8 AS c8
            , d1.c1 AS c9
            FROM
              sawith2 d1
            ORDER BY
              c5
            , c2
            , c4
            , c3
            , c7
            , c6
            , c8
          )
          d1
        WHERE
          ROWNUM <= 75001
      )
  )
union ALL
select
  inventory_item_id
, item_number
, organization_id1596
, description2511
, max_minmax_quantity
, min_minmax_quantity
, Sum(Stock_QTY) Stock_QTY
, supplier_name
, po_num
, organization_code
, SECONDARY_INVENTORY_NAME
  -- , DOCUMENT_STATUS
from
  (
    SELECT distinct
      itembasepeo.inventory_item_id
    , itembasepeo.item_number
    , itembasepeo.organization_id AS organization_id1596
    , itembasepeo.description     AS description2511
    , itembasepeo.max_minmax_quantity
    , itembasepeo.min_minmax_quantity
    , InventoryOnhandPEO.transaction_quantity                                             AS Stock_QTY
    , Listagg(distinct Supplier.PARTY_NAME ,',')over(partition by PHA.PO_HEADER_ID)       AS supplier_name
    , Listagg(distinct pha.segment1 ,',')over(partition by itembasepeo.inventory_item_id) AS po_num
    , OrganizationParameterPEO.organization_code
    , InvSubinvPEO.SECONDARY_INVENTORY_NAME
      -- , pha.DOCUMENT_STATUS
    FROM
      egp_system_items_vl          itembasepeo
    , INV_ONHAND_QUANTITIES_DETAIL InventoryOnhandPEO
    , INV_ORG_PARAMETERS           OrganizationParameterPEO
    , INV_SECONDARY_INVENTORIES    InvSubinvPEO
    , Supplier
    , Purchase_order PHA
    , Agreement      BPA
    WHERE
      1                                            =1
      AND itembasepeo.organization_id              = InventoryOnhandPEO.organization_id
      AND itembasepeo.inventory_item_id            = InventoryOnhandPEO.inventory_item_id
      AND itembasepeo.inventory_item_id            = NVL(PHA.ITEM_ID,BPA.ITEM_ID)
      and OrganizationParameterPEO.organization_id = NVL(PHA.INVENTORY_ORGANIZATION_ID,PHA.INVENTORY_ORGANIZATION_ID)
      AND itembasepeo.template_item_flag           = 'N'
      AND itembasepeo.ORGANIZATION_ID              = OrganizationParameterPEO.ORGANIZATION_ID
      and NVL(PHA.vendor_id,BPA.vendor_id)         = supplier.vendor_id(+)
      and InvSubinvPEO.SECONDARY_INVENTORY_NAME    = InventoryOnhandPEO.SUBINVENTORY_CODE
      and itembasepeo.ORGANIZATION_ID              = InvSubinvPEO.ORGANIZATION_ID
      AND
      (
        OrganizationParameterPEO.organization_code IN (:P_INV_BU)
        OR coalesce(:P_INV_BU,null)is null
      )
      -- and itembasepeo.item_number = '12047663'
      -- and itembasepeo.organization_id   = PHA.INVENTORY_ORGANIZATION_ID(+)
  )
where
  1=1
having
  SUM(Stock_QTY)< min_minmax_quantity
group by
  inventory_item_id
, item_number
, organization_id1596
, description2511
, max_minmax_quantity
, min_minmax_quantity
, supplier_name
, po_num
, organization_code
, SECONDARY_INVENTORY_NAME
  -- , DOCUMENT_STATUS
order by
  item_number
  -- )
  -- where Stock_QTY <> 0