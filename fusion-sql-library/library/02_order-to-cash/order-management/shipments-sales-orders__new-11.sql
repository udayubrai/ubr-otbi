-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_SYSTEM_ITEMS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 11.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       ESIB.ITEM_NUMBER       AS CUSTOMERITEMNUMBER
     , NULL                   AS DESIGNATEDCARRIERID
     , NULL                   AS DESIGNATEDPARCELRATESHOPGROUPID
     , NULL                   AS DESIGNATEDSHIPVIAID
     , NULL                   AS DESIGNATEDSERVICELINEID
     , NULL                   AS DESIGNATEDSHIPMENTID
     , ESIB.INVENTORY_ITEM_ID AS ITEMID
     , DFLA.ORDERED_QTY       AS ORDEREDQUANTITY
     , DFLA.ORDERED_UOM       AS QUANTITYUOMID
     , NULL                   AS REFERENCEORDER
     , NULL                   AS REFERENCEORDERLINE
     , DFLA.UNIT_LIST_PRICE   AS UNITPRICE
     , DHA.ORDER_NUMBER       AS MEDGSALEORDERNUMBER
     , DLA.LINE_NUMBER        AS MEDGSALEORDERLINENUMBER
     , TO_NUMBER(DLA.DISPLAY_LINE_NUMBER||
       '.'                              ||
              DFLA.FULFILL_LINE_NUMBER) AS MEDGORACLESHIPMENTNUMBER
     , NULL                             AS MEDGORACLESHIPMENTLINENUMBER
     , NULL                             AS VASDETAILS
     , DFLA.ACTUAL_SHIP_DATE            AS ACTUALSHIPDATE
FROM
       DOO_HEADERS_ALL       DHA
     , DOO_LINES_ALL         DLA
     , DOO_FULFILL_LINES_ALL DFLA
     , EGP_SYSTEM_ITEMS_V    ESIB
WHERE
       1                                  =1
       AND DHA.HEADER_ID                  = DLA.HEADER_ID
       AND DLA.LINE_ID                    = DFLA.LINE_ID
       AND DHA.SUBMITTED_FLAG             = 'Y'
       AND DFLA.INVENTORY_ITEM_ID         = ESIB.INVENTORY_ITEM_ID
       AND DFLA.INVENTORY_ORGANIZATION_ID = ESIB.INVENTORY_ORGANIZATION_ID
UNION ALL
SELECT
       NULL AS CUSTOMERITEMNUMBER
     , NULL AS DESIGNATEDCARRIERID
     , NULL AS DESIGNATEDPARCELRATESHOPGROUPID
     , NULL AS DESIGNATEDSHIPVIAID
     , NULL AS DESIGNATEDSERVICELINEID
     , NULL AS DESIGNATEDSHIPMENTID
     , NULL AS ITEMID
     , NULL AS ORDEREDQUANTITY
     , NULL AS QUANTITYUOMID
     , NULL AS REFERENCEORDER
     , NULL AS REFERENCEORDERLINE
     , NULL AS UNITPRICE
     , NULL AS MEDGSALEORDERNUMBER
     , NULL AS MEDGSALEORDERLINENUMBER
     , NULL AS MEDGORACLESHIPMENTNUMBER
     , NULL AS MEDGORACLESHIPMENTLINENUMBER
     , NULL AS VASDETAILS
     , NULL AS ACTUALSHIPDATE
FROM
       DUAL