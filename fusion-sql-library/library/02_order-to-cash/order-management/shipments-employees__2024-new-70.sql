-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : INV_MATERIAL_TXNS, INV_PICK_SLIP_NUMBERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_ORDER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 70.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        wnd.delivery_name shipment_number
      ,wdd.delivery_detail_id shipment_line_number
      ,ipsn.pick_slip_number
      ,mmt.pick_slip_line_number pick_slip_line_number
FROM
        wsh_new_deliveries wnd
      ,wsh_delivery_assignments wda
      ,wsh_delivery_details wdd
        --,inv_pick_slip_lines_v ipslv
      ,INV_PICK_SLIP_NUMBERS ipsn
      ,inv_material_txns mmt
WHERE
        1                      =1
AND     wnd.delivery_id        = wda.delivery_id
AND     wda.delivery_detail_id = wdd.delivery_detail_id
AND     wdd.released_status    = 'Y'
        --AND wdd.source_line_id = ipslv.delivery_detail_id
        --AND wnd.delivery_name = ipslv.delivery_number
        --AND wDd.TRANSACTION_ID = ipslv.TRANSACTION_ID
AND     wdd.source_header_number = :P_ORDER_NUMBER
AND     ipsn.pick_slip_batch_id  = wdd.batch_id
AND     mmt.pick_slip_number     = ipsn.pick_slip_number
AND     mmt.TRANSACTION_ID       = WDD.TRANSACTION_ID
ORDER BY
        ipsn.pick_slip_number
      ,mmt.pick_slip_line_number
        /*select  wnd.delivery_name shipment_number
        ,wdd.delivery_detail_id shipment_line_number
        --,wdd.source_header_number so_number
        ,ipslv.pick_slip_number
        ,ipslv.pick_slip_line pick_slip_line_number
        from wsh_new_deliveries wnd
        ,wsh_delivery_assignments wda
        ,wsh_delivery_details wdd
        ,inv_pick_slip_lines_v ipslv
        where 1=1
        and wnd.delivery_id = wda.delivery_id
        and wda.delivery_detail_id = wdd.delivery_detail_id
        and wdd.released_status        = 'Y'
        --  and wdd.delivery_detail_id = ipslv.delivery_detail_id
        and wdd.source_line_id = ipslv.delivery_detail_id
        and wnd.delivery_name = ipslv.delivery_number
        AND wDd.TRANSACTION_ID = ipslv.TRANSACTION_ID
        -- and itm.subinventory_code = 'staging'
        and wdd.source_header_number = :P_ORDER_NUMBER
        */