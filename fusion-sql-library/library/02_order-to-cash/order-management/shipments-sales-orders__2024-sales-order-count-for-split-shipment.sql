-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_CARRIERS_V, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_LOOKUPS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/Sales order count for Split shipment .sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        count(so) so_c
      , so
from
        (
                select  distinct
                        count(wdd.sales_order_number) sales_order_number
                      , wdd.sales_order_number so
                from
                        dual
                      , wsh_lookups sl
                      , wsh_lookups mot
                      , wsh_carriers_v wc
                      , wsh_delivery_details wdd
                      , wsh_delivery_assignments wda
                      , wsh_new_deliveries wnd
                where
                        1               =1
                and     released_status != 'D'
                        -- and    (
                        -- wdd.attribute3     = :p_bol or
                        -- coalesce(:p_bol, NULL) IS NULL )
                AND     wdd.source_line_type   = 'SALES_ORDER'
                and     wdd.delivery_detail_id = wda.delivery_detail_id(+)
                and     wda.delivery_id        = wnd.delivery_id(       +)
                        -- Carrier from shipping module
                and     wnd.carrier_id = wc.carrier_id(+)
                        -- Mode of Transport from shipping module
                and     wnd.mode_of_transport                      = mot.lookup_code(+)
                and     mot.lookup_type(                        +) = 'WSH_MODE_OF_TRANSPORT'
                        -- Service Level from shipping module
                and     wnd.service_level                     = sl.lookup_code(+)
                and     sl.lookup_type(                    +) = 'WSH_SERVICE_LEVELS'
                and     wdd.attribute3 is null
                        -- and wdd.sales_order_number='24300377.923648'
                group by
                        wnd.delivery_name
                      , wdd.sales_order_number
                -- having
        )
group by
        so
having
        count(so) >1