-- ============================================================
-- REPORT  : Shipments Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGP_SYSTEM_ITEMS_VL, WSH_DELIVERY_DETAILS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 1001.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT
          LISTAGG(mmt.pick_slip_number,',') WITHIN GROUP( ORDER BY mmt.pick_slip_number) pick_slip_number
        , wdd.source_header_number
        ,
           -- mmt.pick_slip_number,
           wdd.delivery_detail_id
        , mmt.pick_slip_line_number
        , msik.item_number
        , mmt.transaction_quantity
        , mmt.transaction_uom requested_pick_qty_uom_code
 FROM
          wsh_delivery_details wdd
        , 
		txns    mmt
        , egp_system_items_vl  msik
 WHERE
          1                                   =1
          AND wdd.move_order_line_id          = mmt.move_order_line_id
          AND wdd.inventory_item_id           = msik.inventory_item_id(+)
          AND wdd.organization_id             = msik.organization_id(+)
          AND NVL(mmt.transaction_quantity,-1)<0
 GROUP BY
          wdd.source_header_number
        , wdd.delivery_detail_id
        , mmt.pick_slip_line_number
        , msik.item_number
        , mmt.transaction_quantity
        , mmt.transaction_uom