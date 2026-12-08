-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_STATUSES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 783.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                dha.order_number
FROM            doo_lines_all         dla
              , doo_fulfill_lines_all dfla
              , doo_statuses_vl       dsv
              , doo_headers_all       dha
WHERE           dla.line_id     = dfla.line_id
AND             dha.header_id   =dla.header_id
AND             dsv.status_code = dfla.status_code
                -- Exclude entire order if ANY line is in Shipped status
AND             dla.header_id NOT IN
                (
                                SELECT DISTINCT
                                                dla_inner.header_id
                                FROM            doo_lines_all         dla_inner
                                              , doo_fulfill_lines_all dfla_inner
                                              , doo_statuses_vl       dsv_inner
                                WHERE           dla_inner.line_id      = dfla_inner.line_id
                                AND             dsv_inner.status_code  = dfla_inner.status_code
                                AND             dsv_inner.display_name = 'Shipped'
                                AND             dla_inner.open_flag    = 'Y' )
                -- All remaining shippable (non-cancelled) lines must be in Awaiting Shipping
/*  AND             dla.header_id NOT IN
                (
                                SELECT DISTINCT
                                                dla_inner2.header_id
                                FROM            doo_lines_all         dla_inner2
                                              , doo_fulfill_lines_all dfla_inner2
                                              , doo_statuses_vl       dsv_inner2
                                WHERE           dla_inner2.line_id     = dfla_inner2.line_id
                                AND             dsv_inner2.status_code = dfla_inner2.status_code
                                AND             dla_inner2.open_flag   = 'Y'
                                                -- Shippable lines that are NOT in Awaiting Shipping and NOT Cancelled
                                 AND             dsv_inner2.display_name NOT IN ( 'Awaiting Shipping'
                                                                               , 'Canceled' )  )  */
                -- At least one line must be in Awaiting Shipping
AND             EXISTS
                (
                       SELECT
                              1
                       FROM   doo_lines_all         dla_check
                            , doo_fulfill_lines_all dfla_check
                            , doo_statuses_vl       dsv_check
                       WHERE  dla_check.header_id   = dla.header_id
                       AND    dla_check.line_id     = dfla_check.line_id
                       AND    dsv_check.status_code = dfla_check.status_code
                       and    dfla.schedule_ship_date is not null
                       AND    dfla.actual_ship_date is null
                              -- AND    dsv_check.display_name = 'Awaiting Shipping'
                       AND    dla_check.open_flag = 'Y' )
AND             dha.order_number='3777664'