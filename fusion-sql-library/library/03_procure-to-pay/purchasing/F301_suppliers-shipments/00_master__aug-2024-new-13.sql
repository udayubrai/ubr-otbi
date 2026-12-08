-- ============================================================
-- REPORT  : Suppliers Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_V, FUN_ALL_BUSINESS_UNITS_V, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_FROM_DATE, :P_ITEM_NUMBER, :P_SUPPLIER, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Aug 2024/new 13.sql (last saved 2025-07-28)
-- FAMILY  : F301 (master)
-- TAGS    : suppliers, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
REPORTNAME/DATAMODELNAME : Vendor_Performance_On Quantity Delivery Report
MODULE : PO
PURPOSE: Vendor_Performance_On Quantity Delivery Report
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR
DESCRIPTION
** --   --------       -------
-------------------------------
** 1   03/07/24      UDAY BHASKAR           INITIAL VERSION 1.0
***************************************************************************/
SELECT
  c.*
  ,SUM(c.CNT_TOT)OVER
                      (
                        PARTITION BY c.Supplier
                      )
  tot_CNT_Percent_Difference
  ,ROUND((((SUM(c.CNT_TOT)OVER
                               (
                                 PARTITION BY c.Supplier
                               )
  )/c.tot_Percent_Difference)),2) Percent_in_Tolerance
FROM
  (
    select
      B.*
      ,count (
        case
        when
          Percent_Difference    >=0
          and Percent_Difference<Percent_tolerance
        THEN
          1
        else
          NULL
        END) OVER
                  (
                    PARTITION BY Supplier
                      ,Purchase_Order_Number
                  )
      CNT_TOT
    FROM
      (
        select
          A.*
          ,
          CASE
          when
            Number_Percent_Difference = 0
          then
            0
          else
            ((Number_Percent_Difference/Ordered_Quantity)*100)
          end Percent_Difference
        FROM
          (
            select
              FABU.BU_NAME                                              AS Business_Unit
              , PSV.VENDOR_NAME                                         AS Supplier
              , PSV.segment1                                            AS Supplier_num
              , ESI.ITEM_NUMBER                                         AS ITEM_NUMBER
              , nvl(PLA.QUANTITY,0)                                     AS Ordered_Quantity
              , plla.QUANTITY_RECEIVED                                  AS QUANTITY_RECEIVED
              , PHA.SEGMENT1||'/'||PLA.LINE_NUM||'/'||PLLA.SHIPMENT_NUM AS Purchase_Order_Number
              , (nvl(plla.QUANTITY_RECEIVED,0)-nvl(PLA.QUANTITY,0))   AS Number_Percent_Difference
              , nvl(ESI.QTY_RCV_TOLERANCE,0)                            AS Percent_tolerance
              , count(nvl(ESI.QTY_RCV_TOLERANCE,0))over
                                                        (
                                                          partition by PSV.VENDOR_NAME
                                                        )
                                  AS tot_Percent_Difference
              , PLLA.NEED_BY_DATE AS Requested_Delivery_Date
            FROM
              FUN_ALL_BUSINESS_UNITS_V FABU
              , PO_HEADERS_ALL PHA
              , PO_LINES_ALL PLA
              , PO_LINE_LOCATIONS_ALL PLLA
              , EGP_SYSTEM_ITEMS_V ESI
              , POZ_SUPPLIERS_V PSV
            where
              1                              =1
            AND PHA.PRC_BU_ID                =FABU.BU_ID
            AND PHA.PO_HEADER_ID             =PLA.PO_HEADER_ID
            AND PLA.PO_LINE_ID               =PLLA.PO_LINE_ID
            AND PLA.ITEM_ID                  =ESI.INVENTORY_ITEM_ID
            AND PLLA.SHIP_TO_ORGANIZATION_ID =ESI.ORGANIZATION_ID
            AND PHA.type_lookup_code         ='STANDARD'
            AND PHA.vendor_id                =psv.vendor_id
            AND pha.DOCUMENT_STATUS not in('INCOMPLETE'
                                           ,'CANCELED')
            AND PLA.LINE_STATUS<>'CANCELED'
			AND PLA.ITEM_ID IS NOT NULL
            -- and PSV.segment1='10012'
          )A )B)C
WHERE
  1=1
AND (
    (
      C.Business_Unit) IN (:P_BUSINESS_UNIT)
  OR COALESCE(:P_BUSINESS_UNIT, NULL) IS NULL )
AND (
    (
      C.Supplier) IN (:P_SUPPLIER)
  OR COALESCE(:P_SUPPLIER, NULL) IS NULL )
AND (
    (
      C.ITEM_NUMBER) IN (:P_ITEM_NUMBER)
  OR COALESCE(:P_ITEM_NUMBER, NULL) IS NULL )
AND (
    (
      :P_FROM_DATE IS NULL
    AND :P_TO_DATE IS NULL)
  OR (
      (
        :P_FROM_DATE IS NOT NULL
      AND :P_TO_DATE IS NOT NULL)
    AND TRUNC(C.Requested_Delivery_Date) BETWEEN :P_FROM_DATE AND :P_TO_DATE))