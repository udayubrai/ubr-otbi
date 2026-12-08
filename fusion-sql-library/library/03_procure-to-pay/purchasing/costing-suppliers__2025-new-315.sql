-- ============================================================
-- REPORT  : Costing Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : CST_COST_BOOKS_VL, CST_STD_COSTS, CST_VAL_UNITS_VL, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_CATEGORY, :P_FROM_DATE, :P_SUPPLIER, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 315@2025-02-12_103214 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : costing, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
REPORTNAME/DATAMODELNAME : Supplier Spend Report
MODULE : PO
PURPOSE: Supplier Spend Report
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR
DESCRIPTION
** --   --------       -------
-------------------------------
** 1   03/07/24      K Shivani           INITIAL VERSION 1.0
** 2   12/02/25      K Shivani           Added Item Category from Item Master
***************************************************************************/
select
        Sum(det.AMT)Over
                         (
                                 Partition by det.Vendor_Name
                         )
                                                             Sup_AMT
      , STD_COST*QUANTITY                                    TOTAL_STDCST
      , ((nvl(UNIT_PRICE,0)-nvl(STD_COST,0))*nvl(QUANTITY,0))TOTAL_VPRICE
      , det.*
from
        (
                SELECT
                        PHA.SEGMENT1                                                 AS PO_NUMBER
                      , pha.creation_date                                            AS creation_date
                      , PLA.LINE_NUM                                                 AS PO_LINE
                      , PLA.QUANTITY                                                 As QUANTITY
                      , ITEM.ITEM_NUMBER                                             AS ITEM
                      , ITEM.DESCRIPTION                                             AS ITEM_DESCRIPTION
                      , nvl((PLA.UNIT_PRICE*nvl(PLA.QUANTITY,0)),NVL(PLLA.AMOUNT,0)) AS AMT
                      , PSV.segment1                                                 AS Supplier
                      , PSV.VENDOR_NAME                                              As Vendor_Name
                      , FABUV.bu_name                                                AS Business_Unit
                      , PLA.UNIT_PRICE                                               As Unit_Price
                      , ECT.DESCRIPTION                                              AS CATEGORY_NAME
                      , EXTRACT (YEAR FROM ADD_MONTHS (pha.creation_date , -3))      as FISCAL_YEAR
                        -- ,Null                                                         as TOTAL_STDCST
                        -- ,Null as TOTAL_VPRICE
                      , (
                                SELECT
                                        ROUND(Sum(csc.total_cost), 4)
                                FROM
                                        cst_std_costs     csc
                                      , CST_VAL_UNITS_VL  val
                                      , cst_cost_books_vl book
                                WHERE
                                        1                     =1
                                and     csc.inventory_item_id = ITEM.inventory_item_id
                                AND     book.cost_book_id     = val.cost_book_id
                                AND     val.cost_book_id      = csc.cost_book_id(+)
                                AND     val.VAL_UNIT_ID       = csc.VAL_UNIT_ID(+)
                                AND     trunc(SYSDATE) BETWEEN EFFECTIVE_START_DATE AND EFFECTIVE_END_DATE
                                AND     csc.status_code = 'PUBLISHED' ) as STD_COST
                FROM
                        PO_HEADERS_ALL           PHA
                      , PO_LINES_ALL             PLA
                      , PO_LINE_LOCATIONS_ALL    PLLA
                      , POZ_SUPPLIERS_V          PSV
                      , FUN_ALL_BUSINESS_UNITS_V FABUV
                      , EGP_SYSTEM_ITEMS_VL      ITEM
                      , EGP_CATEGORIES_TL        ECT
                      , EGP_CATEGORY_SETS_TL     ECS
                      , EGP_ITEM_CATEGORIES      EIC
                WHERE
                        1                            =1
                AND     PHA.PO_HEADER_ID             =PLA.PO_HEADER_ID
                AND     PLA.PO_LINE_ID               =PLLA.PO_LINE_ID
                AND     PHA.type_lookup_code         ='STANDARD'
                AND     PHA.vendor_id                =psv.vendor_id
                AND     PHA.prc_bu_id                =FABUV.bu_id
                AND     PLA.ITEM_ID                  =ITEM.INVENTORY_ITEM_ID(+)
                AND     PLLA.Ship_to_ORGANIZATION_ID = ITEM.ORGANIZATION_ID(+)
                        --  AND     PLA.CATEGORY_ID              = ECT.CATEGORY_ID(+)
                AND     ITEM.INVENTORY_ITEM_ID = EIC.INVENTORY_ITEM_ID
                AND     ITEM.ORGANIZATION_ID   = EIC.ORGANIZATION_ID
                AND     ECT.CATEGORY_ID        = EIC.CATEGORY_ID
                AND     EIC.CATEGORY_SET_ID    = ECS.CATEGORY_SET_ID
                AND     ECS.CATEGORY_SET_NAME  = 'Inventory Catalog'
                AND     ECT.LANGUAGE           = 'US'
                AND     ECS.LANGUAGE           = 'US'
                        --AND     ITEM.ITEM_NUMBER       ='IS100380'
                AND     (
                                (
                                        FABUV.bu_name) IN (:P_BUSINESS_UNIT)
                                OR COALESCE(:P_BUSINESS_UNIT, NULL) IS NULL )
                AND     (
                                (
                                        PSV.VENDOR_NAME) IN (:P_SUPPLIER)
                                OR COALESCE(:P_SUPPLIER, NULL) IS NULL )
                AND     (
                                (
                                        ECT.CATEGORY_NAME) IN (:P_Category)
                                OR COALESCE(:P_Category, NULL) IS NULL )
                AND     (
                                (
                                        TRUNC(pha.creation_date)) BETWEEN NVL(:P_FROM_DATE, TRUNC(pha.creation_date))
                                AND NVL(:P_TO_DATE, SYSDATE) )
                ORDER BY
                        PSV.VENDOR_NAME
                      , PHA.SEGMENT1
                      , PLA.LINE_NUM )Det
        -- where
        -- PO_NUMBER in('C100027','N100013')