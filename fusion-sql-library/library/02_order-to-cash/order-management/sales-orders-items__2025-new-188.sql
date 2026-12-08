-- ============================================================
-- REPORT  : Sales Orders Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, INV_ORGANIZATION_DEFINITIONS_V
-- PARAMS  : :P_BUSINESS_UNIT, :P_ORDER_NUMBER, :P_SUBINVENTORY, :P_WAREHOUSE, :SCHEDULE_SHIP_DATE_FROM, :SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 188@2024-10-16_191505 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName: OTIF Sales and Replenishment Orders
DataSetName: Main
Purpose: OTIF Sales and Replenishment Orders
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------        ------------       -------------------------------
** 1    06/02/2024      K.Shivani           Initial Version
** 2    14/10/2024      Uday
SQL tuning done
**************************************************************************
*/
WITH Main_First AS
  (
    SELECT
      DHA.ORDER_NUMBER                                       AS ORDER_NUMBER
      ,NULL                                                  AS CC
      ,DLA.SOURCE_LINE_NUMBER||'.'||DFLA.FULFILL_LINE_NUMBER AS LINE
      ,ESIV.ITEM_NUMBER                                      AS ORDERED_ITEM
      ,ESIV.DESCRIPTION                                      AS ITEM_DESCRIPTION
      ,DFLA.ORDERED_QTY                                      AS REQUESTED_QTY
      ,DFLA.SHIPPED_QTY                                      AS SHIPPED_QTY
      ,DFLA.CANCELED_QTY                                     AS QTY_CANCELLED
      ,DFLA.SCHEDULE_SHIP_DATE                               AS SCHEDULE_SHIP_DATE
      ,DFLA.ACTUAL_SHIP_DATE                                 AS ACTUAL_SHIP_DATE
      ,DFLA.STATUS_CODE                                      AS STATUS
      ,
      case
      when
        DFLA.SHIPPED_QTY is null
      then
        0
      else
        (ROUND((nvl(decode(DFLA.SHIPPED_QTY
              ,0,1,DFLA.SHIPPED_QTY),1)/nvl(decode(DFLA.ORDERED_QTY
          ,0,1,DFLA.ORDERED_QTY),1)),2)*100)
      end                                                                  AS IN_FULL
      ,TO_CHAR(DFLA.SCHEDULE_SHIP_DATE,'MON','NLS_DATE_LANGUAGE =ENGLISH') AS MONTH
      ,
      case
      when
        (DFLA.ACTUAL_SHIP_DATE -2)<=DFLA.SCHEDULE_SHIP_DATE
      then
        100
      when
        (DFLA.ACTUAL_SHIP_DATE -2)>DFLA.SCHEDULE_SHIP_DATE
      then
        0
      else
        0
      end ON_TIME
	  , DHA.ORDER_TYPE_CODE
    FROM
      DOO_HEADERS_ALL DHA
      ,DOO_LINES_ALL DLA
      ,DOO_FULFILL_LINES_ALL DFLA
      ,EGP_SYSTEM_ITEMS_VL ESIV
      ,fun_all_business_units_v houft
      , INV_ORGANIZATION_DEFINITIONS_V iop
    WHERE
      1                               =1
    AND dha.ORG_ID                    = houft.BU_ID
    AND DHA.HEADER_ID                 =DLA.HEADER_ID
    AND DLA.LINE_ID                   =DFLA.LINE_ID
    AND DHA.SUBMITTED_FLAG            ='Y'
    AND DLA.INVENTORY_ITEM_ID         = ESIV.INVENTORY_ITEM_ID
    AND DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
    and dfla.FULFILL_ORG_ID           = iop.ORGANIZATION_ID
    AND DHA.ORDER_TYPE_CODE NOT IN ('USC DROPSHIP RETURN'
                                   , 'RETURN')
    AND UPPER(DFLA.STATUS_CODE) IN('CLOSED'
                                   ,'CANCELED')
    AND (
        houft.BU_NAME IN (:P_BUSINESS_UNIT)
      OR COALESCE (:P_BUSINESS_UNIT,NULL) IS NULL )
    AND (
        DHA.ORDER_NUMBER IN (:P_ORDER_NUMBER)
      OR COALESCE(:P_ORDER_NUMBER, NULL) IS NULL )
    AND (
        DFLA.SUBINVENTORY IN (:P_SUBINVENTORY)
      OR COALESCE (:P_SUBINVENTORY,NULL) IS NULL
      OR DFLA.SUBINVENTORY is null )
    AND (
        IOP.ORGANIZATION_NAME IN (:P_Warehouse)
      OR COALESCE(:P_Warehouse, NULL) IS NULL )
    AND (
        trunc(DFLA.SCHEDULE_SHIP_DATE) between nvl(:schedule_ship_date_from,trunc(DFLA.SCHEDULE_SHIP_DATE))
      and nvl(:schedule_ship_date_to,trunc(DFLA.SCHEDULE_SHIP_DATE) )
      or DFLA.SCHEDULE_SHIP_DATE is null)
    -- AND   DHA.ORDER_NUMBER in('40005534') 	
  )
  , Main_second AS
  (
    SELECT
      ORDER_NUMBER
      ,CC
      ,LINE
      ,ORDERED_ITEM
      ,ITEM_DESCRIPTION
      ,REQUESTED_QTY
      ,SHIPPED_QTY
      ,QTY_CANCELLED
      ,IN_FULL
      ,STATUS
      ,MONTH
      ,SCHEDULE_SHIP_DATE
      ,ACTUAL_SHIP_DATE
      ,ON_TIME
      -- ,SHIP_TO_LOCATION
      ,((IN_FULL*ON_TIME)/100)OTIF
	  , ORDER_TYPE_CODE
    FROM
      Main_First )
  , Main_Third as
  (
    SELECT
      ORDER_NUMBER
      ,CC
      ,LINE
      ,ORDERED_ITEM
      ,ITEM_DESCRIPTION
      ,REQUESTED_QTY
      ,SHIPPED_QTY
      ,QTY_CANCELLED
      ,IN_FULL
      ,STATUS
      ,MONTH
      ,SCHEDULE_SHIP_DATE
      ,ACTUAL_SHIP_DATE
      ,ON_TIME
      -- ,SHIP_TO_LOCATION
      ,OTIF
      ,AVG(OTIF)over
                     (
                       partition by ORDER_NUMBER
                     )
      OTIF_3
      ,
      case
      when
        (AVG(OTIF)over
                       (
                         partition by ORDER_NUMBER
                       )
        )>95
      THEN
        'Hit'
      ELSE
        'Missed'
      end PERFORMANCE
      , TO_CHAR(SCHEDULE_SHIP_DATE,'YYMM','NLS_DATE_LANGUAGE =ENGLISH') ORDER_NEW
	  , ORDER_TYPE_CODE
    FROM
      Main_second )
  , Main_Fourth AS
  (
    SELECT
      MONTH
      -- ,ORDER_NUMBER
      ,COUNT(ORDER_NUMBER)ORDER_NUMBER
      ,NVL(
        CASE
        WHEN
          PERFORMANCE='Hit'
        THEN
          COUNT(ORDER_NUMBER)
        END,0) TOTAL_HIT
      ,NVL(
        CASE
        WHEN
          PERFORMANCE='Missed'
        THEN
          COUNT(ORDER_NUMBER)
        END ,0)TOTAL_MISSED
      ,ORDER_NEW
    FROM
      Main_Third
    GROUP BY
      month
      ,PERFORMANCE
      ,ORDER_NEW )
SELECT
  MONTH
  ,(SUM(TOTAL_HIT)+SUM(TOTAL_MISSED)) ORDER_COUNT
  ,SUM(TOTAL_HIT)TOTAL_HIT
  ,SUM(TOTAL_MISSED)TOTAL_MISSED
  ,(SUM(TOTAL_HIT)   /(SUM(TOTAL_HIT)+SUM(TOTAL_MISSED))) HIT_PERCENT
  ,(SUM(TOTAL_MISSED)/(SUM(TOTAL_HIT)+SUM(TOTAL_MISSED)))MISSED_PERCENT
  ,ORDER_NEW
FROM
  Main_Fourth
group by
  month
  ,ORDER_NEW