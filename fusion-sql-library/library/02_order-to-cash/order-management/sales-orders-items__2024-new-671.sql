-- ============================================================
-- REPORT  : Sales Orders Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_VL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_ORDER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 671.sql (last saved 2025-07-28)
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
**************************************************************************
*/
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
  ,SHIP_TO_LOCATION
  ,OTIF
  ,((sum(ON_TIME)over
                      (
                        partition by ORDER_NUMBER
                      )
  )/(count(ORDER_NUMBER)over
                             (
                               partition by ORDER_NUMBER
                             )
  ))OTIF_3
  -- ,(((sum(ON_TIME)over (partition by ORDER_NUMBER))/(count(ORDER_NUMBER)over (partition by ORDER_NUMBER)))*100)OTIF_per
  ,
  case
  when
    (((sum(ON_TIME)over
                        (
                          partition by ORDER_NUMBER
                        )
    )/(count(ORDER_NUMBER)over
                               (
                                 partition by ORDER_NUMBER
                               )
    ))*100)>95
  THEN
    'Hit'
  ELSE
    'Missed'
  end PERFORMANCE
from
  (
    SELECT
      DHA.ORDER_NUMBER                                 AS ORDER_NUMBER
            ,NULL                                            AS CC
            ,DLA.LINE_NUMBER ||'.'||DFLA.FULFILL_LINE_NUMBER AS LINE
            ,ESIV.ITEM_NUMBER                                AS ORDERED_ITEM
            ,ESIV.DESCRIPTION                                AS ITEM_DESCRIPTION
            ,DLA.ORDERED_QTY                                 AS REQUESTED_QTY
            ,DFLA.SHIPPED_QTY                                AS SHIPPED_QTY
            ,DFLA.CANCELED_QTY                               AS QTY_CANCELLED
            ,(nvl(decode(DFLA.SHIPPED_QTY
            ,0,1,DFLA.SHIPPED_QTY),1)/nvl(decode(DLA.ORDERED_QTY
        ,0,1,DLA.ORDERED_QTY),1))                                                                                                                                                                     AS IN_FULL
      ,DFLA.STATUS_CODE                                                                                                                                                                               AS STATUS
      ,TO_CHAR(DFLA.SCHEDULE_SHIP_DATE,'MON','NLS_DATE_LANGUAGE =ENGLISH')                                                                                                                            AS MONTH
      ,DFLA.SCHEDULE_SHIP_DATE                                                                                                                                                                        AS SCHEDULE_SHIP_DATE
      ,DFLA.ACTUAL_SHIP_DATE                                                                                                                                                                          AS ACTUAL_SHIP_DATE
      ,ROUND(((CEIL(TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR')-DFLA.SCHEDULE_SHIP_DATE)+1)/ (CEIL(TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR')-DFLA.ACTUAL_SHIP_DATE )+1)),2) AS ON_TIME
      ,(
        SELECT
          sh_loc.CITY
        FROM
          ---SHIP_TO
          hz_locations sh_loc
          , hz_parties sh_party
          , hz_party_sites shpty_site
          , doo_order_addresses ship_doa
          , doo_headers_all dha2
        WHERE
          1 = 1
          ------SHIP_TO:
        AND sh_party.party_id         = shpty_site.party_id
        AND ship_doa.header_id        = dha2.header_id
        AND dha2.order_number         = dha.order_number
        AND dha2.header_id            = dha.header_id
        AND ship_doa.address_use_type = 'SHIP_TO'
        AND ship_doa.fulfill_line_id IS NULL
        AND ship_doa.party_id      = shpty_site.party_id
        AND ship_doa.party_site_id = shpty_site.party_site_id
        AND shpty_site.location_id = sh_loc.location_id ) AS SHIP_TO_LOCATION
            ,((nvl(decode(DFLA.SHIPPED_QTY
            ,0,1,DFLA.SHIPPED_QTY),1)/nvl(decode(DLA.ORDERED_QTY
        ,0,1,DLA.ORDERED_QTY),1))    *((CEIL(TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR')-DFLA.SCHEDULE_SHIP_DATE))/ (CEIL(TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR')-DFLA.ACTUAL_SHIP_DATE )))) AS OTIF
      ,NULL                                                                                                                                                                                                              AS OTIF_3
      ,NULL                                                                                                                                                                                                              AS PERFORMANCE
      ,DFLA.DESTINATION_LOCATION_ID
      ,CEIL(TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR')-DFLA.SCHEDULE_SHIP_DATE)DAYS_SHIP
      ,CEIL(TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR')-DFLA.ACTUAL_SHIP_DATE )DAYS_ACTUAL
      -- ,CEIL(DFLA.SCHEDULE_SHIP_DATE-TO_DATE(TO_CHAR(SYSDATE, 'DD-MON-RRRR'), 'DD-MON-RRRR') )DAYS
    FROM
      DOO_HEADERS_ALL DHA
      ,DOO_LINES_ALL DLA
      ,DOO_FULFILL_LINES_ALL DFLA
      ,EGP_SYSTEM_ITEMS_VL ESIV
      -- ,HR_LOCATIONS_ALL HL
    WHERE
      DHA.HEADER_ID                   =DLA.HEADER_ID
    AND DLA.LINE_ID                   =DFLA.LINE_ID
    AND DHA.SUBMITTED_FLAG            ='Y'
    AND DLA.INVENTORY_ITEM_ID         = ESIV.INVENTORY_ITEM_ID
    AND DLA.INVENTORY_ORGANIZATION_ID = ESIV.ORGANIZATION_ID
      -- AND HL.SHIP_TO_LOCATION_ID (+)=DFLA.DESTINATION_LOCATION_ID
    AND UPPER(DFLA.STATUS_CODE) IN('CLOSED'
                                   ,'CANCELED')
    AND (
        DHA.ORDER_NUMBER IN (:P_ORDER_NUMBER)
      OR COALESCE(:P_ORDER_NUMBER, NULL) IS NULL )
      -- AND   DHA.ORDER_NUMBER in('50000026','50000033') 	
      -- AND DFLA.DESTINATION_LOCATION_ID IS NOT NULL
    ORDER BY
      1 )
  -- group by
  -- ORDER_NUMBER