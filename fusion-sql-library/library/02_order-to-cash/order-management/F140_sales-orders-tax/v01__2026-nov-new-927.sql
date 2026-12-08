-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_CHARGE_COMPONENTS, DOO_ORDER_CHARGES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 927.sql (last saved 2026-11-25)
-- FAMILY  : F140 (variant)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                   docc.*
                 , dha.source_order_system
                 -- , nvl(docc.order_charge_component_id,docc.reference_order_charge_comp_id) occ_id
				 -- , docc.price_element_code
				 , doc.parent_entity_id
                   /* 	CASE when dha.source_order_system='JDE' THEN  nvl(docc.reference_order_charge_comp_id,docc.order_charge_component_id)
                   	ELSE nvl(docc.order_charge_component_id,docc.reference_order_charge_comp_id)
                   	END occ_id */
            FROM   doo_headers_all             dha
                 , doo_lines_all               dla
                 , doo_fulfill_lines_all       dfl
                 , doo_order_charges           doc
                 , doo_order_charge_components docc
            WHERE  1                   = 1
            AND    dha.header_id       = dla.header_id
            AND    dla.line_id         = dfl.line_id
            AND    dfl.header_id       = dha.header_id
            AND    dfl.fulfill_line_id = doc.parent_entity_id
            AND    doc.order_charge_id = docc.order_charge_id
            AND    dha.submitted_flag  = 'Y'
			and dha.order_number='3821556'
			and doc.parent_entity_id=300000020143683
                   --  AND dla.status_code = 'CLOSED'
            -- AND    docc.price_element_code != 'QP_NET_PRICE'