-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, FND_TERRITORIES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_B, INV_UOM_CLASSES_B, INV_UOM_CONVERSIONS, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_CUSTOMER_CATEGORY, :P_END_DATE, :P_ITEM_NUMBER, :P_ORDER_NUMBER, :P_START_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 283@2025-01-27_193217 (last saved 2025-07-28)
-- FAMILY  : F123 (master)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SHIPMENT AS
  (
    SELECT
      -- WND.delivery_id
      SUM(wdd.shipped_quantity) shipped_qty
      ,WDD.SALES_ORDER_NUMBER
      -- ,wdd.source_shipment_id
    FROM
      wsh_new_deliveries wnd
      , wsh_delivery_assignments wda
      , wsh_delivery_details wdd
      , INV_ORG_PARAMETERS IO
    where
      wnd.ORGANIZATION_ID      = IO.ORGANIZATION_ID
    AND IO.ORGANIZATION_CODE   = 'USCA_PLANT'
    AND wnd.delivery_id        = wda.delivery_id
    AND wdd.delivery_detail_id = wda.delivery_detail_id
    AND (
        (
          trunc(wnd.actual_ship_date)) BETWEEN nvl(:P_START_DATE, trunc(wnd.actual_ship_date))
      AND nvl(:P_END_DATE, trunc(wnd.actual_ship_date)) )
    GROUP BY
      WDD.SALES_ORDER_NUMBER )
  ,CONVERSION_DET AS
  (
    
SELECT
  INTRACONV.INVENTORY_ITEM_ID INVENTORY_ITEM_ID
  , INTRACONV.UOM_CODE FROM_UOM_CODE
  , UOM.UOM_CODE TO_BASE_UOM
  ,
  CASE
  when
    INTRACONV.INVENTORY_ITEM_ID IN
    (
      SELECT
        inventory_item_id
      FROM
        egp_system_items_b esi
      WHERE
        1                   =1
      AND esi.master_org_id = esi.inventory_organization_id
      AND item_number IN ('60341'
                         ,'60363'
                         ,'60339'))
  then
    10
  WHEN
    INTRACONV.INVENTORY_ITEM_ID IN
    (
      SELECT
        inventory_item_id
      FROM
        egp_system_items_b esi
      WHERE
        1                   =1
      AND esi.master_org_id = esi.inventory_organization_id
      AND item_number IN ('60246'
                         ,'60331' ))
  THEN
    5
  else
    INTRACONV.CONVERSION_RATE
  end CONVERSION_RATE
  , INTRACONV.UOM_CLASS UOM_CLASS
  , cls.uom_class_code
      , INTRACONV.UOM_CLASS UOM_CLASS
      , cls.uom_class_code
    FROM
      FUSION.INV_UOM_CONVERSIONS INTRACONV
      , FUSION.INV_UNITS_OF_MEASURE_B UOM
      , INV_UOM_CLASSES_B cls
    WHERE
      -- INTRACONV.INVENTORY_ITEM_ID =100000107278198
      INTRACONV.INVENTORY_ITEM_ID > 0
    AND UOM.UOM_CLASS             = INTRACONV.UOM_CLASS
    AND cls.uom_class             = uom.uom_class
    and UOM.UOM_CODE              ='KG'
    AND UOM.BASE_UOM_FLAG         = 'Y'
    AND UOM_CLASS_CODE            ='Weight')
  ,ORDER_DETAILS AS
  (
    SELECT DISTINCT
      DHA.ORDER_NUMBER                                                      AS order_number
      ,DHA.sales_channel_code                                               AS sales_channel_code
      ,TO_CHAR(dfla.actual_ship_date,'MON-YY','NLS_DATE_LANGUAGE =ENGLISH') as shipment_month
      -- ,dfla.actual_ship_date as actual_ship_date
      ,dfla.unit_selling_price AS unit_selling_price
      ,FABU.BU_NAME            AS business_unit_name
      ,DfLA.INVENTORY_ITEM_ID
      ,DfLA.INVENTORY_ORGANIZATION_ID
      , hp.party_number       AS customer_number
      , hp.party_name         AS customer_name
      , hl.country            AS country_code
      ,FND.nls_territory      AS country_name
      ,HCSU.attribute1        AS REGION
      ,hcsa.attribute1        AS SECTOR
      , NVL(okh.attribute3,0) AS freight_charges_sa
      , NVL(okh.attribute4,0) AS gross_premium
      , NVL(okh.attribute1,0) AS NY_estimated
      ,SHIPMENT.shipped_qty
      ,DFLA.ORDERED_UOM
      -- ,NULL AS price_in_mt
      ,NULL AS shipped_qty_mt
      ,CON.CONVERSION_RATE
      ,(
        (
          (
            CASE
            WHEN
              DFLA.ORDERED_UOM='MT'
            THEN
              SHIPMENT.shipped_qty
            WHEN
              DFLA.ORDERED_UOM='KG'
            THEN
              1000
            ELSE
              (1000/CON.CONVERSION_RATE)
            END )  * dfla.unit_selling_price)/
        Case
        when
          dha.TRANSACTIONAL_CURRENCY_CODE='SAR'
        then
          3.75
        else
          1
        END)price_in_mt
      ,hca.customer_class_code
    FROM
      DOO_HEADERS_ALL DHA
      -- ,DOO_LINES_ALL DLA
      ,DOO_FULFILL_LINES_ALL DFLA
      ,FUN_ALL_BUSINESS_UNITS_V fabu
      , hz_cust_accounts hca
      , hz_parties hp
      , hz_party_sites hps
      , hz_locations hl
      ,hz_cust_site_uses_all HCSU
      ,hz_cust_acct_sites_all hcsa
      ,fnd_territories_vl FND
      ,okc_k_headers_all_b okh
      , okc_k_lines_b okl
      ,SHIPMENT SHIPMENT
      ,CONVERSION_DET CON
    WHERE
      1                    =1
    AND FABU.BU_NAME       = 'USCA'
    AND DHA.SUBMITTED_FLAG ='Y'
    AND DHA.HEADER_ID      =DfLA.HEADER_ID
      -- AND DLA.LINE_ID              =DFLA.LINE_ID
    AND dha.org_id              =fabu.bu_id
    AND hca.party_id            = DFLA.ship_to_party_id
    AND hp.party_id             = hca.party_id
    AND hp.party_id             = hps.party_id
    AND hps.party_site_id       = DFLA.ship_to_party_site_id
    AND hps.location_id         = hl.location_id
    AND FND.territory_code      = hl.country
    AND hcsu.site_use_id        = dflA.bill_to_site_use_id
    AND hcsu.cust_acct_site_id  = hcsa.cust_acct_site_id
    AND okh.id                  = okl.dnz_chr_id
    AND DHA.agreement_header_id = okh.ID
    and okl.MAJOR_VERSION in
      (
        Select
          Max(MAJOR_VERSION)
        FROM
          OKC_K_LINES_B okl_1
        where
          okl_1.dnz_chr_id =okl.dnz_chr_id )
    and okh.MAJOR_VERSION in
      (
        Select
          Max(MAJOR_VERSION)
        FROM
          OKC_K_HEADERS_ALL_B okh_1
        where
          okh_1.id =okh.id )
      -- AND dfl.fulfill_line_id           = SHIPMENT.source_shipment_id
    AND DHA.ORDER_NUMBER      = SHIPMENT.SALES_ORDER_NUMBER
    AND DfLA.INVENTORY_ITEM_ID=CON.INVENTORY_ITEM_ID(+)
    AND DFLA.ORDERED_UOM      =CON.FROM_UOM_CODE(    +)
      -- and DHA.ORDER_NUMBER        ='234960'
    AND (
        (
          trunc(DFLA.actual_ship_date)) BETWEEN nvl(:P_START_DATE, trunc(DFLA.actual_ship_date))
      AND nvl(:P_END_DATE, trunc(DFLA.actual_ship_date))
        -- OR DFLA.actual_ship_date IS NULL
      ) )
-- select * from order_details
SELECT
  ITEM.item_number
  ,ORDER_DET.order_number
  ,ORDER_DET.sales_channel_code
  ,ORDER_DET.shipment_month
  ,ORDER_DET.unit_selling_price
  ,ORDER_DET.business_unit_name
  ,ORDER_DET.customer_number
  ,ORDER_DET.customer_name
  ,ORDER_DET.country_code
  ,ORDER_DET.country_name
  ,ORDER_DET.REGION
  ,ORDER_DET.SECTOR
  ,ORDER_DET.freight_charges_sa
  ,ORDER_DET.gross_premium
  ,ORDER_DET.NY_estimated
  ,ORDER_DET.shipped_qty shipped_qty_mt
  ,ORDER_DET.ORDERED_UOM
  ,ect.category_name ITEM_CATALOG
  ,ORDER_DET.inventory_item_id
  ,ORDER_DET.CONVERSION_RATE
  ,ORDER_DET.price_in_mt
  ,(ORDER_DET.price_in_mt         *ORDER_DET.shipped_qty)sales_value
  ,((((ORDER_DET.price_in_mt      *ORDER_DET.shipped_qty)/ORDER_DET.shipped_qty)*3.75)/20)CF_price
  ,((ORDER_DET.freight_charges_sa * 3.75) / 20) freight_charges
  ,(((((ORDER_DET.price_in_mt     *ORDER_DET.shipped_qty)/ORDER_DET.shipped_qty)*3.75)/20)-((ORDER_DET.freight_charges_sa* 3.75) / 20))ex_work_price
  ,(ORDER_DET.gross_premium       - ORDER_DET.freight_charges_sa) net_premium
  ,(ORDER_DET.shipped_qty         * (ORDER_DET.gross_premium - ORDER_DET.freight_charges_sa)) net_prem_value
  , (ORDER_DET.NY_estimated       * ORDER_DET.shipped_qty) ny_value
  ,((ORDER_DET.freight_charges_sa * ORDER_DET.shipped_qty) * 3.75) freight_value
  , (ORDER_DET.price_in_mt        - ORDER_DET.gross_premium) london_level
  ,((((((ORDER_DET.price_in_mt    *ORDER_DET.shipped_qty)/ORDER_DET.shipped_qty)*3.75)/20)-((ORDER_DET.freight_charges_sa* 3.75) / 20))*ORDER_DET.shipped_qty*20)ex_work_sales
  ,((ORDER_DET.price_in_mt        - ORDER_DET.gross_premium) * ORDER_DET.shipped_qty) london_value
  , ((ORDER_DET.price_in_mt       - (ORDER_DET.NY_estimated* 22.0462))) gross_prem_over_ny
  , (((ORDER_DET.price_in_mt      - (ORDER_DET.NY_estimated * 22.0462))* ORDER_DET.shipped_qty)) gross_prem_value_over_ny
FROM
  EGP_SYSTEM_ITEMS_VL ITEM
  ,ORDER_DETAILS ORDER_DET
  ,egp_categories_tl ect
  , egp_item_cat_assignments eict
  , egp_category_sets_tl ECST
WHERE
  1                                     =1
AND ORDER_DET.inventory_item_id         = ITEM.inventory_item_id
AND ORDER_DET.inventory_organization_id = ITEM.organization_id
AND eict.inventory_item_id              = ITEM.inventory_item_id
AND ect.category_id                     = eict.category_id
AND eict.category_set_id                =ECST.category_set_id
AND UPPER(category_set_name)            = 'BRAND'
AND ect.language                        = 'US'
AND ECST.language                       = 'US'
and business_unit_name                  = 'USCA'
  -- AND ORDER_DET.ORDER_NUMBER           IN   ('50027367','234815','234818','234844')
AND (
    (
      ORDER_DET.order_number) IN (:P_ORDER_NUMBER)
  OR COALESCE(:P_ORDER_NUMBER, NULL) IS NULL )
AND (
    (
      ITEM.item_number) IN (:P_ITEM_NUMBER)
  OR COALESCE(:P_ITEM_NUMBER, NULL) IS NULL )
AND (
    (
      ORDER_DET.customer_class_code) IN (:P_CUSTOMER_CATEGORY)
  OR COALESCE(:P_CUSTOMER_CATEGORY, NULL) IS NULL )
order by
  ITEM.item_number
  ,ORDER_DET.customer_number
  ,ORDER_DET.order_number