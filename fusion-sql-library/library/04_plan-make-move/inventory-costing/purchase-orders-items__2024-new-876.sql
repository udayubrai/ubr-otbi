-- ============================================================
-- REPORT  : Purchase Orders Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORGS_V, CST_LAYER_COSTS, CST_TRANSACTIONS, CST_VAL_UNITS_VL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, FND_TERRITORIES_B, FND_TERRITORIES_TL, FND_TERRITORIES_VL, HR_LOCATIONS, INV_ORG_PARAMETERS, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_HEADERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 876.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, items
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
    and CT.TXN_SOURCE_DOC_TYPE     ='RCV'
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
      , T1.territory_short_name Source_country_EFF
      , T2.territory_short_name Destination_country_EFF
    FROM
      EGO_ITEM_EFF_B e
      , FND_TERRITORIES_TL T1
      , FND_TERRITORIES_B B1
      , FND_TERRITORIES_TL T2
      , FND_TERRITORIES_B B2
    WHERE
      1                   =1
    AND B1.TERRITORY_CODE = T1.TERRITORY_CODE
    AND T1.LANGUAGE       = USERENV('LANG')
    AND B2.TERRITORY_CODE = T2.TERRITORY_CODE
    AND T2.LANGUAGE       = USERENV('LANG')
    AND UPPER(e.context_code) IN ( 'TARIFF' )
    AND implementation_date IS NOT NULL
    AND acd_type = 'PROD'
    AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
    AND B1.territory_code =E.ATTRIBUTE_CHAR1
    AND B2.territory_code =E.ATTRIBUTE_CHAR2)

  ,Cntry_code AS
  (
    SELECT
      FTL.TERRITORY_SHORT_NAME SOURCE_COUNTRY
      , HLA.LOCATION_ID SOURCE_LOCATION_ID
      , FTL1.TERRITORY_SHORT_NAME Destination_COUNTRY
      , HLA1.LOCATION_ID Destination_LOCATION_ID
    FROM
      hr_locations HLA
      , fnd_territories_vl FTL
      , hr_locations HLA1
      , fnd_territories_vl FTL1
    WHERE
      1                     =1
    AND FTL.territory_code  = HLA.country
    AND FTL1.territory_code = HLA1.country )
  , TRANSFER_ORDER AS
  (
    SELECT
      ITOH.HEADER_NUMBER
      , ITOL.LINE_NUMBER
      , IOD.ORGANIZATION_CODE Transfer_Order_from_Org
      , IOD.BUSINESS_UNIT_NAME Transfer_Order_from_BU
      , IODV.ORGANIZATION_CODE Transfer_Order_to_Org
      , FT.FREIGHT_TERMS_LOOKUP_CODE
      , ITOL.ATTRIBUTE_CHAR5
      , ITOL.DESTINATION_ORGANIZATION_ID
      , ITOL.INVENTORY_ITEM_ID
      , GT.Total_Rate_Per
      , IOP.ATTRIBUTE1 INV_ORG_TYPE
      , FL.LOOKUP_TYPE Scenario
    FROM
      INV_TRANSFER_ORDER_HEADERS ITOH
      , INV_TRANSFER_ORDER_LINES ITOL
      , INV_ORGANIZATION_DEFINITIONS_V IOD
      , INV_ORGANIZATION_DEFINITIONS_V IODV
      , PO_HEADERS_ALL FT
      , Cntry_code cc
      , Global_Trade GT
      , inv_org_parameters iop
      , FND_lookups FL
    WHERE
      1                                  =1
    AND ITOH.HEADER_ID                   = ITOL.HEADER_ID
    AND ITOL.SOURCE_ORGANIZATION_ID      = IOD.ORGANIZATION_ID
    AND ITOL.DESTINATION_ORGANIZATION_ID = IODV.ORGANIZATION_ID
    AND ITOL.ATTRIBUTE_CHAR5             = FT.SEGMENT1(+)
      -- and IOD.LOCATION_ID                  = SC.LOCATION_ID
    and IOD.LOCATION_ID = cC.SOURCE_LOCATION_ID
    and IODV.LOCATION_ID       = cC.Destination_LOCATION_ID
    AND FT.TYPE_LOOKUP_CODE    = 'STANDARD'
    AND IOP.ORGANIZATION_ID    = IODV.ORGANIZATION_ID
    AND FL.DESCRIPTION         = IOP.ATTRIBUTE1
    AND ITOL.INVENTORY_ITEM_ID = GT.inventory_item_id( +)
      -- AND SC.SOURCE_COUNTRY                = GT.Source_country_EFF(     +)
    AND CC.SOURCE_COUNTRY = GT.Source_country_EFF( +)
      -- AND DC.Destination_COUNTRY           = GT.Destination_country_EFF(+)
    AND CC.Destination_COUNTRY = GT.Destination_country_EFF(+)
    AND IOD.BUSINESS_UNIT_NAME ='BU_SN_HK' ) 
select
  COST.COST_ORG_NAME
  ,COST.COST_BOOK_CODE
  ,COST.TXN_SOURCE_DOC_NUMBER
  ,COST.QUANTITY
  ,COST.ITEM_NUMBER
  ,COST.VAL_UNIT_CODE
  ,COST.FOB_Cost
  ,COST.Markup
  ,COST.TRANSACTION_ID
from
  COST