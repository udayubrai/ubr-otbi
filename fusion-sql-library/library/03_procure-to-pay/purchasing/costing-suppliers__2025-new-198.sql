-- ============================================================
-- REPORT  : Costing Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : CST_COST_BOOKS_VL, CST_STD_COSTS, CST_VAL_UNITS_VL, EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 198@2024-10-24_143056 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : costing, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* WITH ITEM_STD_CST AS
  (
    
                                                          SELECT ROUND(csc.total_cost, 4)total_cost
                                                          ,csc.inventory_item_id
                                                          FROM cst_std_costs csc
                                                                        ,CST_VAL_UNITS_VL val
                                                                        ,cst_cost_books_vl book
                                                          WHERE 1=1
                                                          -- csc.inventory_item_id = egp.inventory_item_id
                                                                        -- AND book.COST_BOOK_CODE = 'VLS_STD_CST_BK'
                                                                        AND book.cost_book_id = val.cost_book_id
                                                                        AND val.cost_book_id = csc.cost_book_id(+)
                                                                        AND val.VAL_UNIT_ID = csc.VAL_UNIT_ID(+)
                                                                        -- AND REVERSE(SUBSTR(REVERSE(val.VAL_UNIT_CODE), 1, INSTR(REVERSE(val.VAL_UNIT_CODE), '_') - 1)) = org.organization_code
                                                                        AND trunc(SYSDATE) BETWEEN EFFECTIVE_START_DATE
                                                                                      AND EFFECTIVE_END_DATE
                                                                        AND csc.status_code = 'PUBLISHED'
                                                                        -- and csc.inventory_item_id=100000011475118
        -- AND cststandardcostpeo.inventory_item_id = 100000011475118
       ) */

    SELECT
      PLA.QUANTITY                                   As QUANTITY
      ,ITEM.ITEM_NUMBER                              AS ITEM
      , ITEM.DESCRIPTION                             AS ITEM_DESCRIPTION
      , (PLA.UNIT_PRICE*PLA.QUANTITY)                AS LINE_AMOUNT
      ,PSV.segment1                                  AS Supplier
      ,pha.segment1                                  AS po_number
      ,PSV.VENDOR_NAME                               As Vendor_Name
      ,FABUV.bu_name                                 AS Business_Unit
      ,PLA.UNIT_PRICE                                As Unit_Price
      ,Category.CATEGORY_NAME                        AS CATEGORY_NAME
      ,Null                                          as FISCAL_YEAR
      ,Null                                          as TOTAL_STDCST
      -- ,(PLA.UNIT_PRICE -CST.total_cost )*PLA.QUANTITY as TOTAL_VPRICE
      -- , CST.total_cost                                as STD_COST
      ,ITEM.INVENTORY_ITEM_ID
      ,IOP.ORGANIZATION_CODE
      , PLA.ITEM_ID
                ,(
                                                          SELECT ROUND(csc.total_cost, 4)
                                                          FROM cst_std_costs csc
                                                                        ,CST_VAL_UNITS_VL val
                                                                        ,cst_cost_books_vl book
                                                          WHERE 1=1
                                                          and csc.inventory_item_id = ITEM.inventory_item_id
                                                                        -- AND book.COST_BOOK_CODE = 'VLS_STD_CST_BK'
                                                                        AND book.cost_book_id = val.cost_book_id
                                                                        AND val.cost_book_id = csc.cost_book_id(+)
                                                                        AND val.VAL_UNIT_ID = csc.VAL_UNIT_ID(+)
                                                                        -- AND REVERSE(SUBSTR(REVERSE(val.VAL_UNIT_CODE), 1, INSTR(REVERSE(val.VAL_UNIT_CODE), '_') - 1)) = org.organization_code
                                                                        AND trunc(SYSDATE) BETWEEN EFFECTIVE_START_DATE
                                                                                      AND EFFECTIVE_END_DATE
                                                                        AND csc.status_code = 'PUBLISHED'
                                                                        -- and csc.inventory_item_id=100000011475118
                                                          ) item_cost
    FROM
      PO_HEADERS_ALL PHA
      , PO_LINES_ALL PLA
      , PO_LINE_LOCATIONS_ALL PLLA
      , POZ_SUPPLIERS_V PSV
      , FUN_ALL_BUSINESS_UNITS_V FABUV
      , EGP_SYSTEM_ITEMS_VL ITEM
      , EGP_CATEGORIES_VL category
      ,INV_ORG_PARAMETERS IOP
      -- ,ITEM_STD_CST CST
    WHERE
      1                              =1
    AND PHA.PO_HEADER_ID             =PLA.PO_HEADER_ID
    AND PLA.PO_LINE_ID               =PLLA.PO_LINE_ID
    AND PHA.type_lookup_code         ='STANDARD'
    AND PHA.vendor_id                =psv.vendor_id
    AND PHA.prc_bu_id                =FABUV.bu_id
    AND PLA.ITEM_ID                  =ITEM.INVENTORY_ITEM_ID (+)
    AND PLLA.SHIP_TO_ORGANIZATION_ID = ITEM.ORGANIZATION_ID(  +)
    AND PLA.CATEGORY_ID              = Category.CATEGORY_ID(  +)
    AND IOP.ORGANIZATION_ID          = PLLA.SHIP_TO_ORGANIZATION_ID
    -- AND ITEM.INVENTORY_ITEM_ID       = CST.inventory_item_id(+)
      -- AND ITEM.ORGANIZATION_ID           = CST.INVENTORY_ORG_ID(+)
     
    ORDER BY
      ITEM.ITEM_NUMBER
      ,PSV.VENDOR_NAME

 
Thanks & Regards,
 
Shivani Kurlapally
Business Architecture Associate
Mobile :+91-8317520908 (IST) 
HDC3B, Hyderabad, India
 
 

