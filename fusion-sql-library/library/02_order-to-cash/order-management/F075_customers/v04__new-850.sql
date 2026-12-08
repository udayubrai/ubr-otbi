-- ============================================================
-- REPORT  : Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_MESSAGE_REQUESTS, DOO_MESSAGES_VL, DOO_ORDER_HEADERS_ALL_INT, DOO_ORDER_LINES_ALL_INT
-- PARAMS  : :P_LOADREQUESTID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 850.sql (last saved 2025-07-28)
-- FAMILY  : F075 (variant)
-- TAGS    : customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         -- BATCH_NAME
       -- , SUB_BATCH_NAME
       -- , SOURCE_TRANSACTION_SYSTEM
       -- , CUSTOMER_PO_NUMBER
       -- , SOURCE_TRANSACTION_NUMBER
        SOURCE_TRANSACTION_LINE_NO
       , SOURCE_TRANSACTION_SCHEDULE_NO
       , REQUESTED_FULFILLMENT_ORG_CODE
       , PRODUCT_NUMBER
       , REQUESTED_SHIP_DATE
       , SCHEDULE_SHIP_DATE
       , ORDERED_QUANTITY
       , ORDERED_UOM
       -- , INTERFACE_STATUS_CODE
       -- , TRANSACTION_ON
	   -- , LOAD_REQUEST_ID
	   , MESSAGE_TEXT
	   , SOURCE_TRANSACTION_ID
 FROM
         (
                SELECT DISTINCT
                       dohai.batch_name
                     , dohai.sub_batch_name
                     , dohai.source_transaction_system
                     , dohai.CUSTOMER_PO_NUMBER
                     , dohai.source_transaction_number
                     , dolai.SOURCE_TRANSACTION_LINE_NO
                     , dolai.SOURCE_TRANSACTION_SCHEDULE_NO
                     , dolai.REQUESTED_FULFILLMENT_ORG_CODE
                     , dolai.PRODUCT_NUMBER
                     , TO_CHAR(dolai.REQUESTED_SHIP_DATE, 'YYYY-MM-DD HH24:MI:SS') REQUESTED_SHIP_DATE
                     , TO_CHAR(dolai.SCHEDULE_SHIP_DATE, 'YYYY-MM-DD HH24:MI:SS')  SCHEDULE_SHIP_DATE
                     , dolai.ORDERED_QUANTITY
                     , dolai.ORDERED_UOM
                     , dohai.INTERFACE_STATUS_CODE
                     , TO_CHAR(dohai.transaction_on, 'YYYY-MM-DD HH24:MI:SS') TRANSACTION_ON
					 , dohai.load_request_id
                     , NULL                                                   message_text
					 , dolai.source_transaction_id
                FROM
                       fusion.doo_order_headers_all_int dohai
                     , doo_order_lines_all_int          dolai
                where
                       dohai.interface_status_code           <> 'ERROR'
                       AND dohai.load_request_id              = nvl(:P_LOADREQUESTID, dohai.load_request_id)
                       AND dolai.LOAD_REQUEST_ID(+)           = dohai.LOAD_REQUEST_ID
                       AND dolai.source_transaction_id(+) = dohai.source_transaction_id
                UNION
                SELECT
                         BATCH_NAME
                       , SUB_BATCH_NAME
                       , SOURCE_TRANSACTION_SYSTEM
                       , CUSTOMER_PO_NUMBER
                       , SOURCE_TRANSACTION_NUMBER
                       , SOURCE_TRANSACTION_LINE_NO
                       , SOURCE_TRANSACTION_SCHEDULE_NO
                       , REQUESTED_FULFILLMENT_ORG_CODE
                       , PRODUCT_NUMBER
                       , REQUESTED_SHIP_DATE
                       , SCHEDULE_SHIP_DATE
                       , ORDERED_QUANTITY
                       , ORDERED_UOM
                       , INTERFACE_STATUS_CODE
                       , TRANSACTION_ON
					   , LOAD_REQUEST_ID
                       , LISTAGG(MESSAGE_TEXT, ',') WITHIN GROUP( ORDER BY SOURCE_TRANSACTION_NUMBER,SOURCE_TRANSACTION_LINE_NO ) MESSAGE_TEXT
					   , source_transaction_id
                from
                         (
                                SELECT DISTINCT
                                       dohai.batch_name
                                     , dohai.sub_batch_name
                                     , dohai.source_transaction_system
                                     , dohai.CUSTOMER_PO_NUMBER
                                     , dohai.source_transaction_number
                                     , dolai.SOURCE_TRANSACTION_LINE_NO
                                     , dolai.SOURCE_TRANSACTION_SCHEDULE_NO
                                     , dolai.REQUESTED_FULFILLMENT_ORG_CODE
                                     , dolai.PRODUCT_NUMBER
                                     , TO_CHAR(dolai.REQUESTED_SHIP_DATE, 'YYYY-MM-DD HH24:MI:SS') REQUESTED_SHIP_DATE
                                     , TO_CHAR(dolai.SCHEDULE_SHIP_DATE, 'YYYY-MM-DD HH24:MI:SS')  SCHEDULE_SHIP_DATE
                                     , dolai.ORDERED_QUANTITY
                                     , dolai.ORDERED_UOM
                                     , dohai.INTERFACE_STATUS_CODE
                                     , TO_CHAR(dohai.transaction_on, 'YYYY-MM-DD HH24:MI:SS') TRANSACTION_ON
                                     , dohai.load_request_id
									 , dmv.message_text
									 , dolai.source_transaction_id
                                FROM
                                       doo_order_headers_all_int dohai
                                     , doo_order_lines_all_int   dolai
                                     , doo_messages_vl           dmv
                                     , doo_message_requests      dmr
                                WHERE
                                       dohai.source_transaction_id     = dmv.msg_entity_id1
                                       AND dohai.source_transaction_id = dolai.source_transaction_id
                                       AND dohai.interface_status_code = 'ERROR'
                                       AND dohai.load_request_id       = dohai.load_request_id
                                       AND dmr.active_flag             = 'Y'
                                       AND dmv.msg_request_id          = dmr.msg_request_id
                                       AND dohai.load_request_id       = nvl(:P_LOADREQUESTID, dohai.load_request_id)
                         )
                         dual
                WHERE
                         1=1
                GROUP BY
                         BATCH_NAME
                       , SUB_BATCH_NAME
                       , SOURCE_TRANSACTION_SYSTEM
                       , CUSTOMER_PO_NUMBER
                       , SOURCE_TRANSACTION_NUMBER
                       , SOURCE_TRANSACTION_LINE_NO
                       , SOURCE_TRANSACTION_SCHEDULE_NO
                       , REQUESTED_FULFILLMENT_ORG_CODE
                       , PRODUCT_NUMBER
                       , REQUESTED_SHIP_DATE
                       , SCHEDULE_SHIP_DATE
                       , ORDERED_QUANTITY
                       , ORDERED_UOM
                       , INTERFACE_STATUS_CODE
                       , TRANSACTION_ON
					   , LOAD_REQUEST_ID
					   , SOURCE_TRANSACTION_ID
         )
         dual
WHERE
         1 = 1
ORDER BY
         -- LOAD_REQUEST_ID
	   -- , BATCH_NAME
       -- , SUB_BATCH_NAME
       -- , SOURCE_TRANSACTION_SYSTEM
       -- , CUSTOMER_PO_NUMBER
       -- , SOURCE_TRANSACTION_NUMBER
        SOURCE_TRANSACTION_LINE_NO
       , SOURCE_TRANSACTION_SCHEDULE_NO