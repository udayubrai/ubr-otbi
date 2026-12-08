-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_ALL, GL_DAILY_RATES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_FREIGHT_COST_TYPES, WSH_FREIGHT_COSTS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 44.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  delivery_id
  ,sum(total_insurance_cost)total_insurance_cost
from
  (
    select
      wfc.delivery_id
      ,
      case
      when
        wfc.CURRENCY_CODE=
        (
          SELECT DISTINCT
            WDD.CURRENCY_CODE
          FROM
            WSH_NEW_DELIVERIES WND
            , wsh_delivery_assignments wda
            , wsh_delivery_details wdd
          WHERE
            WND.DELIVERY_ID         =WDA.DELIVERY_ID
          AND WDA.DELIVERY_DETAIL_ID=WDD.DELIVERY_DETAIL_ID
          AND WND.DELIVERY_ID       =wfc.delivery_id)
      THEN
        wfc.unit_amount*1
      else
        ROUND(wfc.unit_amount *
        (
          SELECT
            gdl.CONVERSION_RATE
          FROM
            gl_daily_rates GDL
          WHERE
            GDL.FROM_CURRENCY=wfc.CURRENCY_CODE
          AND TO_CURRENCY    =
            (
              SELECT DISTINCT
                WDD.CURRENCY_CODE
              FROM
                WSH_NEW_DELIVERIES WND
                , wsh_delivery_assignments wda
                , wsh_delivery_details wdd
              WHERE
                WND.DELIVERY_ID         =WDA.DELIVERY_ID
              AND WDA.DELIVERY_DETAIL_ID=WDD.DELIVERY_DETAIL_ID
              AND WND.DELIVERY_ID       =wfc.delivery_id)
          AND CONVERSION_TYPE           ='Corporate'
          AND CONVERSION_DATE           =
            (
              SELECT DISTINCT
                TRUNC(ORDERED_DATE)
              FROM
                WSH_NEW_DELIVERIES WND
                , wsh_delivery_assignments wda
                , wsh_delivery_details wdd
                , DOO_HEADERS_ALL DHA
              WHERE
                WND.DELIVERY_ID           =WDA.DELIVERY_ID
              AND WDA.DELIVERY_DETAIL_ID  =WDD.DELIVERY_DETAIL_ID
              AND WND.DELIVERY_ID         =wfc.delivery_id
              AND WDD.SOURCE_HEADER_NUMBER=DHA.ORDER_NUMBER
              and dha.status_code not in('DOO_REFERENCE'
                                         ,'DOO_DRAFT'))),2)
      end total_insurance_cost
    from
      wsh_freight_costs wfc
      , wsh_freight_cost_types wfct
    where
      wfc.freight_cost_type_id = wfct.freight_cost_type_id
    and wfc.delivery_detail_id is null
    and wfct.freight_cost_name = 'Insurance Cost'
    
    UNION
    
    select
      unique wnd.delivery_id
      , 0 total_insurance_cost
    from
      wsh_new_deliveries wnd
    where
      1=1 )
where
  1=1
group BY
  delivery_id