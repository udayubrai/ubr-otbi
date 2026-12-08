-- ============================================================
-- REPORT  : Items Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORGS_V, CST_LAYER_COSTS, CST_TRANSACTIONS, CST_VAL_UNITS_VL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_TERRITORIES_VL, HR_LOCATIONS, INV_ORG_PARAMETERS, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_HEADERS_ALL
-- PARAMS  : :P_TRANSFER_ORDER, :P_TRANSFER_ORDER_LINE_ITEM, :P_TRANSFER_ORDER_LINE_ITEM_US, :P_TRANSFER_ORDER_RECEIPT, :P_TRANSFER_ORDER_RECEIPT_US, :P_TRANSFER_ORDER_TO_ORG_US, :P_TRANSFER_ORDER_US
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 835.sql (last saved 2025-07-28)
-- FAMILY  : F360 (master)
-- TAGS    : items, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH COST AS
  (
    SELECT
      CCOV.COST_ORG_NAME
      , CCBV.COST_BOOK_CODE
      , CLC.TRANSACTION_ID
      , CVUV.VAL_UNIT_CODE
      , ESI.ITEM_NUMBER
      , CLC.QUANTITY
      -- , CLC.ADJ_POSTED_FLAG
      , CT.TXN_SOURCE_DOC_NUMBER
      -- ,CCEV.COST_ELEMENT_CODE
      , SUM(
        CASE
        WHEN
          CCEV.COST_ELEMENT_TYPE = 'MATERIAL'
        THEN
          ROUND(UNIT_COST,6)
        else
          0
        end) FOB_Cost
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_TYPE = 'PROFIT_IN_INVENTORY'
        THEN
          ROUND(UNIT_COST,6)*-1
        else
          0
        end) Markup
      , ct.TXN_SOURCE_DOC_TYPE
      , ct.TXN_SOURCE_REF_DOC_TYPE
      , ct.TXN_SOURCE_REF_DOC_NUMBER
      , CT.INVENTORY_ITEM_ID
      , CT.INVENTORY_ORG_ID
    FROM
      CST_LAYER_COSTS CLC
      ,CST_COST_BOOKS_vl CCBV
      ,CST_COST_ORGS_V CCOV
      ,CST_COST_ELEMENTS_VL CCEV
      ,CST_VAL_UNITS_VL CVUV
      ,CST_TRANSACTIONS CT
      ,EGP_SYSTEM_ITEMS_VL ESI
    WHERE
      1                            =1
    AND CLC.COST_BOOK_ID           = CCBV.COST_BOOK_ID
    AND CLC.COST_ORG_ID            = CCOV.COST_ORG_ID
    AND CLC.COST_ELEMENT_ID        = CCEV.COST_ELEMENT_ID
    AND CLC.VAL_UNIT_ID            = CVUV.VAL_UNIT_ID
    AND CLC.TRANSACTION_ID         = CT.TRANSACTION_ID
    AND CT.INVENTORY_ITEM_ID       = ESI.INVENTORY_ITEM_ID
    AND CT.INVENTORY_ORG_ID        = ESI.ORGANIZATION_ID
    AND UPPER(CCOV.COST_ORG_NAME)  = 'SN US OPS COST ORG'
    AND UPPER(CCBV.COST_BOOK_CODE) = 'SN US OPS COST BOOK'
    AND CT.TXN_SOURCE_REF_DOC_TYPE = 'TO'
    AND CLC.COST_TRANSACTION_TYPE  <> 'ISSUE'
    AND CLC.TRANSACTION_ID NOT IN
      (
        SELECT
          CLC1.TRANSACTION_ID
        FROM
          CST_LAYER_COSTS CLC1
          ,CST_COST_ELEMENTS_VL CCEV1
          ,CST_TRANSACTIONS CT1
          ,CST_COST_BOOKS_vl CCBV1
          ,CST_COST_ORGS_V CCOV1
        WHERE
          1 =1
          -- AND CLC.LAYER_COST_ID= CLC1.LAYER_COST_ID
        AND CCEV1.COST_ELEMENT_CODE     = 'Mark-up'
        AND CLC1.TRANSACTION_ID         = CT1.TRANSACTION_ID
        AND CLC1.COST_ELEMENT_ID        = CCEV1.COST_ELEMENT_ID
        AND CLC1.COST_TRANSACTION_TYPE  <> 'ISSUE'
        AND CT1.TXN_SOURCE_REF_DOC_TYPE = 'TO'
        AND UPPER(CCOV1.COST_ORG_NAME)  = 'SN US OPS COST ORG'
        AND UPPER(CCBV1.COST_BOOK_CODE) = 'SN US OPS COST BOOK'
        AND CLC1.COST_BOOK_ID           = CCBV1.COST_BOOK_ID
        AND CLC1.COST_ORG_ID            = CCOV1.COST_ORG_ID )
    GROUP BY
      CCOV.COST_ORG_NAME
      , CCBV.COST_BOOK_CODE
      , CLC.TRANSACTION_ID
      , CVUV.VAL_UNIT_CODE
      , CLC.QUANTITY
      , ESI.ITEM_NUMBER
      , CT.TXN_SOURCE_DOC_NUMBER
      , CT.TXN_SOURCE_DOC_TYPE
      , CT.TXN_SOURCE_REF_DOC_TYPE
      , CT.TXN_SOURCE_REF_DOC_NUMBER
      ,CT.INVENTORY_ITEM_ID
      ,CT.INVENTORY_ORG_ID )---
  ---
  , COST2 AS
  (
    SELECT
      CCOV.COST_ORG_NAME
      , CCBV.COST_BOOK_CODE
      , CLC.TRANSACTION_ID
      , CVUV.VAL_UNIT_CODE
      , ESI.ITEM_NUMBER
      , CLC.QUANTITY
      -- , CLC.ADJ_POSTED_FLAG
      , CT.TXN_SOURCE_DOC_NUMBER
      -- ,CCEV.COST_ELEMENT_CODE
      , SUM(
        CASE
        WHEN
          CCEV.COST_ELEMENT_TYPE = 'MATERIAL'
        THEN
          ROUND(UNIT_COST,6)
        else
          0
        end) FOB_Cost
      ,SUM (
        CASE
        WHEN
          CCEV.COST_ELEMENT_TYPE = 'PROFIT_IN_INVENTORY'
        THEN
          ROUND(UNIT_COST,6)*-1
        else
          0
        end) Markup
      , ct.TXN_SOURCE_DOC_TYPE
      , ct.TXN_SOURCE_REF_DOC_TYPE
      , ct.TXN_SOURCE_REF_DOC_NUMBER
      , CT.INVENTORY_ITEM_ID
      , CT.INVENTORY_ORG_ID
    FROM
      CST_LAYER_COSTS CLC
      ,CST_COST_BOOKS_vl CCBV
      ,CST_COST_ORGS_V CCOV
      ,CST_COST_ELEMENTS_VL CCEV
      ,CST_VAL_UNITS_VL CVUV
      ,CST_TRANSACTIONS CT
      ,EGP_SYSTEM_ITEMS_VL ESI
    WHERE
      1                            =1
    AND CLC.COST_BOOK_ID           = CCBV.COST_BOOK_ID
    AND CLC.COST_ORG_ID            = CCOV.COST_ORG_ID
    AND CLC.COST_ELEMENT_ID        = CCEV.COST_ELEMENT_ID
    AND CLC.VAL_UNIT_ID            = CVUV.VAL_UNIT_ID
    AND CLC.TRANSACTION_ID         = CT.TRANSACTION_ID
    AND CT.INVENTORY_ITEM_ID       = ESI.INVENTORY_ITEM_ID
    AND CT.INVENTORY_ORG_ID        = ESI.ORGANIZATION_ID
    AND UPPER(CCOV.COST_ORG_NAME)  = 'SN US OPS COST ORG'
    AND UPPER(CCBV.COST_BOOK_CODE) = 'SN US OPS COST BOOK'
    AND CT.TXN_SOURCE_REF_DOC_TYPE = 'TO'
    AND CLC.COST_TRANSACTION_TYPE  <> 'ISSUE'
    AND CLC.TRANSACTION_ID NOT IN
      (
        SELECT
          CLC1.TRANSACTION_ID
        FROM
          CST_LAYER_COSTS CLC1
          ,CST_COST_ELEMENTS_VL CCEV1
          ,CST_TRANSACTIONS CT1
          ,CST_COST_BOOKS_vl CCBV1
          ,CST_COST_ORGS_V CCOV1
        WHERE
          1 =1
          -- AND CLC.LAYER_COST_ID= CLC1.LAYER_COST_ID
        AND CCEV1.COST_ELEMENT_CODE     = 'Mark-up'
        AND CLC1.TRANSACTION_ID         = CT1.TRANSACTION_ID
        AND CLC1.COST_ELEMENT_ID        = CCEV1.COST_ELEMENT_ID
        AND CLC1.COST_TRANSACTION_TYPE  <> 'ISSUE'
        AND CT1.TXN_SOURCE_REF_DOC_TYPE = 'TO'
        AND UPPER(CCOV1.COST_ORG_NAME)  = 'SN US OPS COST ORG'
        AND UPPER(CCBV1.COST_BOOK_CODE) = 'SN US OPS COST BOOK'
        AND CLC1.COST_BOOK_ID           = CCBV1.COST_BOOK_ID
        AND CLC1.COST_ORG_ID            = CCOV1.COST_ORG_ID )
    GROUP BY
      CCOV.COST_ORG_NAME
      , CCBV.COST_BOOK_CODE
      , CLC.TRANSACTION_ID
      , CVUV.VAL_UNIT_CODE
      , CLC.QUANTITY
      , ESI.ITEM_NUMBER
      , CT.TXN_SOURCE_DOC_NUMBER
      , CT.TXN_SOURCE_DOC_TYPE
      , CT.TXN_SOURCE_REF_DOC_TYPE
      , CT.TXN_SOURCE_REF_DOC_NUMBER
      ,CT.INVENTORY_ITEM_ID
      ,CT.INVENTORY_ORG_ID )
  ------new with---
  , FREIGHT_TERMS AS
  (
    SELECT
      FREIGHT_TERMS_LOOKUP_CODE AS FREIGHT_TERMS_LOOKUP_CODE
      , Segment1                AS PO_Number
    FROM
      PO_HEADERS_ALL
    where
      TYPE_LOOKUP_CODE= 'STANDARD' )
  , Global_Trade AS
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.ATTRIBUTE_NUMBER5 Total_Rate_Per
      , e.category_code
      , e.LAST_UPDATE_DATE
      , e.ATTRIBUTE_CHAR1 Source
      , e.ATTRIBUTE_CHAR2 Destination
      , FTV.territory_short_name Source_country_EFF
      , FTV1.territory_short_name Destination_country_EFF
    FROM
      EGO_ITEM_EFF_B e
      , fnd_territories_vl FTV
      , fnd_territories_vl FTV1
    WHERE
      1=1
    AND UPPER(e.context_code) IN ( 'TARIFF' )
    AND implementation_date IS NOT NULL
    AND acd_type = 'PROD'
    AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
    AND FTV.territory_code  =E.ATTRIBUTE_CHAR1
    AND FTV1.territory_code =E.ATTRIBUTE_CHAR2)
  , Source_Cntry AS
  (
    SELECT
      FTL.TERRITORY_SHORT_NAME SOURCE_COUNTRY
      , HLA.LOCATION_ID
    FROM
      hr_locations HLA
      , fnd_territories_vl FTL
    WHERE
      1                    =1
    AND FTL.territory_code = HLA.country)
  , Destination_Cntry AS
  (
    SELECT
      FTL.TERRITORY_SHORT_NAME Destination_COUNTRY
      , HLA.LOCATION_ID
    FROM
      hr_locations HLA
      , fnd_territories_vl FTL
    WHERE
      1                    =1
    AND FTL.territory_code = HLA.country)
  , Source_Cntry2 AS
  (
    SELECT
      FTL.TERRITORY_SHORT_NAME SOURCE_COUNTRY
      , HLA.LOCATION_ID
    FROM
      hr_locations HLA
      , fnd_territories_vl FTL
    WHERE
      1                    =1
    AND FTL.territory_code = HLA.country)
  , Destination_Cntry2 AS
  (
    SELECT
      FTL.TERRITORY_SHORT_NAME Destination_COUNTRY
      , HLA.LOCATION_ID
    FROM
      hr_locations HLA
      , fnd_territories_vl FTL
    WHERE
      1                    =1
    AND FTL.territory_code = HLA.country)
  ,TRANSFER_ORDER AS
  (
    SELECT
      ITOH.HEADER_NUMBER
      , ITOL.LINE_NUMBER
      , IOD.ORGANIZATION_CODE Transfer_Order_from_Org
      , IOD.BUSINESS_UNIT_NAME Transfer_Order_from_BU
      , IODV.ORGANIZATION_CODE Transfer_Order_to_Org
      , FT.FREIGHT_TERMS_LOOKUP_CODE
      , ITOL.ATTRIBUTE_CHAR2 BOL_NUMBER
      , ITOL.ATTRIBUTE_CHAR3 CONTAINER_NUMBER
      , ITOL.ATTRIBUTE_CHAR5 PO_NUMBER
      , ITOL.ATTRIBUTE_CHAR6 PO_LINE_NUMBER
      , ITOL.ATTRIBUTE_CHAR7 PO_SCH_NUMBER
      , ITOL.DESTINATION_ORGANIZATION_ID
      , ITOL.INVENTORY_ITEM_ID
      -- , FTL.TERRITORY_SHORT_NAME SOURCE_COUNTRY
      , GT.Total_Rate_Per
      -- , IOP.ATTRIBUTE1 INV_ORG_TYPE
    FROM
      INV_TRANSFER_ORDER_HEADERS ITOH
      , INV_TRANSFER_ORDER_LINES ITOL
      , INV_ORGANIZATION_DEFINITIONS_V IOD
      , INV_ORGANIZATION_DEFINITIONS_V IODV
      -- , inv_org_parameters iop
      , FREIGHT_TERMS FT
      , Source_Cntry SC
      , Destination_Cntry DC
      , Global_Trade GT
    WHERE
      1                                  =1
    AND ITOH.HEADER_ID                   = ITOL.HEADER_ID
    AND ITOL.SOURCE_ORGANIZATION_ID      = IOD.ORGANIZATION_ID
    AND ITOL.DESTINATION_ORGANIZATION_ID = IODV.ORGANIZATION_ID
    AND ITOL.ATTRIBUTE_CHAR5             = FT.PO_Number(+)
    and IOD.LOCATION_ID                  = SC.LOCATION_ID
    and IODV.LOCATION_ID                 = DC.LOCATION_ID
    AND ITOL.INVENTORY_ITEM_ID           = GT.inventory_item_id(      +)
    AND SC.SOURCE_COUNTRY                = GT.Source_country_EFF(     +)
    AND DC.Destination_COUNTRY           = GT.Destination_country_EFF(+)
    AND IOD.BUSINESS_UNIT_NAME           ='BU_SN_HK'
    -- AND IOP.BUSINESS_UNIT_ID             = IOD.BUSINESS_UNIT_ID
  )
  ,TRANSFER_ORDER2 AS
  (
    SELECT
      ITOH.HEADER_NUMBER
      , ITOL.LINE_NUMBER
      , IOD.ORGANIZATION_CODE Transfer_Order_from_Org
      , IOD.BUSINESS_UNIT_NAME Transfer_Order_from_BU
      , IODV.ORGANIZATION_CODE Transfer_Order_to_Org
      , FT.FREIGHT_TERMS_LOOKUP_CODE
      , ITOL.ATTRIBUTE_CHAR2 BOL_NUMBER
      , ITOL.ATTRIBUTE_CHAR3 CONTAINER_NUMBER
      , ITOL.ATTRIBUTE_CHAR5 PO_NUMBER
      , ITOL.ATTRIBUTE_CHAR6 PO_LINE_NUMBER
      , ITOL.ATTRIBUTE_CHAR7 PO_SCH_NUMBER
      , ITOL.DESTINATION_ORGANIZATION_ID
      , ITOL.INVENTORY_ITEM_ID
      -- , FTL.TERRITORY_SHORT_NAME SOURCE_COUNTRY
      , GT.Total_Rate_Per
      , IOP.ATTRIBUTE1 INV_ORG_TYPE
    FROM
      INV_TRANSFER_ORDER_HEADERS ITOH
      , INV_TRANSFER_ORDER_LINES ITOL
      , INV_ORGANIZATION_DEFINITIONS_V IOD
      , INV_ORGANIZATION_DEFINITIONS_V IODV
      , FREIGHT_TERMS FT
      , Source_Cntry SC
      , Destination_Cntry DC
      , Global_Trade GT
      , inv_org_parameters iop
    WHERE
      1                                  =1
    AND ITOH.HEADER_ID                   = ITOL.HEADER_ID
    AND ITOL.SOURCE_ORGANIZATION_ID      = IOD.ORGANIZATION_ID
    AND ITOL.DESTINATION_ORGANIZATION_ID = IODV.ORGANIZATION_ID
    AND ITOL.ATTRIBUTE_CHAR5             = FT.PO_Number(+)
    and IOD.LOCATION_ID                  = SC.LOCATION_ID
    and IODV.LOCATION_ID                 = DC.LOCATION_ID
      -- AND FTL.territory_code               = HLA.country
    AND ITOL.INVENTORY_ITEM_ID = GT.inventory_item_id(      +)
    AND SC.SOURCE_COUNTRY      = GT.Source_country_EFF(     +)
    AND DC.Destination_COUNTRY = GT.Destination_country_EFF(+)
    AND IOP.ORGANIZATION_ID    = IOD.ORGANIZATION_ID )
	
 /*  ,MASTER_ITEM_PRODUCT_FAMILY AS
  (
    SELECT
      *
    FROM
      (
        SELECT
          e.inventory_item_id
          , e.organization_id
          , e.ATTRIBUTE_CHAR5 MASTER_ITEM_PRODUCT_FAMILY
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
          UPPER(e.context_code) IN ( 'PRODUCT DEVELOPMENT' )
        AND implementation_date IS NOT NULL
          -- AND organization_id               = :p_morg
        AND acd_type = 'PROD'
        AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1) )
    WHERE
      row_num = 1) */
	  
SELECT
  COST.COST_ORG_NAME                AS  Cost_Organization
  ,COST.COST_BOOK_CODE              AS Cost_Book
  ,COST.TXN_SOURCE_DOC_NUMBER       AS Transfer_Order_Receipt_Number
  ,ITOH.HEADER_NUMBER               AS Transfer_Order_number
  ,ITOH.LINE_NUMBER                 AS Line
  ,ITOH.Transfer_Order_from_Org     AS Transfer_Order_from_Org
  ,ITOH.Transfer_Order_to_Org       AS Transfer_Order_to_Org
  ,COST.QUANTITY                    AS Transfer_Order_Line_Quantity
  ,COST.ITEM_NUMBER                 AS Transfer_Order_Line_Item
  ,ITOH.BOL_NUMBER                  AS BOL_NUMBER
  ,ITOH.CONTAINER_NUMBER            AS CONTAINER_NUMBER
  ,ITOH.PO_NUMBER                   AS PO_NUMBER
  ,ITOH.PO_LINE_NUMBER              AS PO_LINE_NUMBER
  ,ITOH.PO_SCH_NUMBER               AS PO_SCH_NUMBER
  ,COST.VAL_UNIT_CODE               AS Valuation_Unit
  ,COST.TRANSACTION_ID              AS TRANSACTION_ID
  ,COST.FOB_Cost                    AS FOB_Cost
  ,COST.Markup                      AS Markup
  ,ITOH2.INV_ORG_TYPE               AS INV_ORG_TYPE
  ,COST2.TXN_SOURCE_DOC_NUMBER      AS Transfer_Order_Receipt_Number_US
  ,ITOH2.HEADER_NUMBER              AS Transfer_Order_number_US
  ,ITOH2.Transfer_Order_from_Org    AS Transfer_Order_from_Org_US
  ,ITOH2.Transfer_Order_to_Org      AS Transfer_Order_to_Org_US
  ,COST2.QUANTITY                   AS Transfer_Order_Line_Quantity_US
  ,COST2.ITEM_NUMBER                AS Transfer_Order_Line_Item_US
  ,ITOH2.BOL_NUMBER                 AS BOL_NUMBER_US
  ,ITOH2.CONTAINER_NUMBER           AS CONTAINER_NUMBER_US
  ,ITOH2.PO_NUMBER                  AS PO_NUMBER_US
  ,ITOH2.PO_LINE_NUMBER             AS PO_LINE_NUMBER_US
  ,ITOH2.PO_SCH_NUMBER              AS PO_SCH_NUMBER_US
  ,COST2.VAL_UNIT_CODE              AS Valuation_Unit_US
  ,COST2.TRANSACTION_ID             AS TRANSACTION_ID_US
  ,COST2.FOB_Cost                   AS FOB_Cost_US
  ,COST2.Markup                     AS Markup_US
  ,ITOH.FREIGHT_TERMS_LOOKUP_CODE   AS Freight_Terms
  ,ITOH.Total_Rate_Per              AS DUTY_PERCENTAGE
  -- ,MIPF.MASTER_ITEM_PRODUCT_FAMILY AS Product_Family
   -- Case
  -- when
    -- INV_ORG_TYPE = 'WSP'
  -- then
    -- cost2.Markup
  -- else
   -- COST.Markup  
  -- end             AS Markup_Adg
 
FROM
  TRANSFER_ORDER ITOH
  , TRANSFER_ORDER2 ITOH2
  , COST
  , COST2
 
WHERE
  1                                 =1
AND COST.TXN_SOURCE_REF_DOC_NUMBER  = ITOH.HEADER_NUMBER(               +)
AND COST.INVENTORY_ITEM_ID          = ITOH.INVENTORY_ITEM_ID(           +)
AND COST.INVENTORY_ORG_ID           = ITOH.DESTINATION_ORGANIZATION_ID( +)
AND COST2.TXN_SOURCE_REF_DOC_NUMBER = ITOH2.HEADER_NUMBER(              +)
AND COST2.INVENTORY_ITEM_ID         = ITOH2.INVENTORY_ITEM_ID(          +)
AND COST2.INVENTORY_ORG_ID          = ITOH2.DESTINATION_ORGANIZATION_ID(+)
-- AND COST.INVENTORY_ITEM_ID          = MIPF.INVENTORY_ITEM_ID(           +)
AND ITOH.PO_NUMBER                  = ITOH2.PO_NUMBER
AND ITOH.PO_LINE_NUMBER             = ITOH2.PO_LINE_NUMBER
AND ITOH.PO_SCH_NUMBER              = ITOH2.PO_SCH_NUMBER
AND ITOH.BOL_NUMBER                 = ITOH2.BOL_NUMBER
AND ITOH.CONTAINER_NUMBER           = ITOH2.CONTAINER_NUMBER
AND ITOH.HEADER_NUMBER              <> ITOH2.HEADER_NUMBER
  -- AND ITOH2.PO_NUMBER='20100767'
AND ITOH.Transfer_Order_from_Org IS NOT NULL
AND UPPER(COST.VAL_UNIT_CODE) not like '%SHIPPING%'
AND UPPER(COST2.VAL_UNIT_CODE) not like '%SHIPPING%'


    AND (
        ITOH.HEADER_NUMBER IN (:P_Transfer_ORDER )
      OR COALESCE(:P_Transfer_ORDER, NULL) IS NULL )
    AND (
        COST.TXN_SOURCE_DOC_NUMBER IN (:P_Transfer_Order_Receipt )
      OR COALESCE(:P_Transfer_Order_Receipt, NULL) IS NULL )
    AND (
       COST.ITEM_NUMBER IN (:P_TRANSFER_ORDER_LINE_ITEM)
      OR COALESCE(:P_TRANSFER_ORDER_LINE_ITEM, NULL) IS NULL )
	  
	  AND (
        ITOH2.INV_ORG_TYPE  IN (:P_Transfer_Order_To_Org_US )
      OR COALESCE(:P_Transfer_Order_To_Org_US, NULL) IS NULL )
    AND (
        ITOH2.HEADER_NUMBER IN (:P_Transfer_ORDER_US )
      OR COALESCE(:P_Transfer_ORDER_US, NULL) IS NULL )
    AND (
        COST2.TXN_SOURCE_DOC_NUMBER IN (:P_Transfer_Order_Receipt_US )
      OR COALESCE(:P_Transfer_Order_Receipt_US, NULL) IS NULL )
    AND (
       COST2.ITEM_NUMBER IN (:P_TRANSFER_ORDER_LINE_ITEM_US)
      OR COALESCE(:P_TRANSFER_ORDER_LINE_ITEM_US, NULL) IS NULL)	  
  -- AND COST.INVENTORY_ORG_ID          = MIPF.organization_id(+)
  -- and ITOH.Transfer_Order_from_Org ='INV_SN_HK'
  -- and ITOH.Transfer_Order_from_BU ='BU_SN_HK'
  -- AND COST.Markup >= 0
  ---and COST.TXN_SOURCE_DOC_NUMBER IN  ('1035', '1003', '1010')
  -- and COST.TXN_SOURCE_DOC_NUMBER='1035'
  --AND ITOH.HEADER_NUMBER='368128'
  ---AND ITOH.HEADER_NUMBER IN ('349116','389116')
ORDER BY
  ITOH.HEADER_NUMBER