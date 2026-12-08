-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_MESSAGE_REQUESTS, DOO_MESSAGES_VL, DOO_ORDER_HEADERS_ALL_INT, DOO_ORDER_LINES_ALL_INT
-- PARAMS  : :LOADREQUESTID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 770.sql (last saved 2025-07-28)
-- FAMILY  : F075 (variant)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  source_transaction_number ORDER_NUMBER
, product_number
, null empty
, message_text
, interface_status_code STATUS
, transaction_on
, NULL attribute1
, NULL attribute2
, NULL attribute3
FROM
  (
    SELECT DISTINCT
           dohai.source_transaction_number
    , NULL product_number
    , NULL message_text
    ,
       --interface_status_code,
       DECODE(dohai.interface_status_code
              , 'IMPORTED', 'S')             interface_status_code
    , to_char(transaction_on, 'DD-MON-YYYY') transaction_on
    FROM
      fusion.doo_order_headers_all_int dohai
    where
      dohai.interface_status_code = 'IMPORTED'
      --and dohai.source_transaction_number = '900200121'
      AND dohai.load_request_id = nvl(:loadrequestid, dohai.load_request_id)
    UNION
    select
      source_transaction_number
    , product_number
    , LISTAGG(message_text, ',') WITHIN GROUP( ORDER BY source_transaction_number ) message_text
    , interface_status_code
    , transaction_on
    from
      (
        SELECT DISTINCT
          dohai.source_transaction_number
        , dolai.product_number
        , dmv.message_text
        ,
           --interface_status_code,
           DECODE(dohai.interface_status_code
                  , 'ERROR', 'E')                interface_status_code
        , to_char(transaction_on, 'DD-MON-YYYY') transaction_on
        FROM
          fusion.doo_order_headers_all_int dohai
        , fusion.doo_order_lines_all_int   dolai
        , fusion.doo_messages_vl           dmv
        , fusion.doo_message_requests      dmr
        WHERE
          dohai.source_transaction_id     = dmv.msg_entity_id1
          AND dohai.source_transaction_id = dolai.source_transaction_id
          AND dohai.interface_status_code = 'ERROR'
          AND dohai.load_request_id       = dohai.load_request_id
          AND dmr.active_flag             = 'Y'
          AND dmv.msg_request_id          = dmr.msg_request_id
          --and dohai.source_transaction_number = '900200121'
          AND dohai.load_request_id = nvl(:loadrequestid, dohai.load_request_id)
      )
      dual
    where
      1=1
    group by
      source_transaction_number
    , product_number
    , interface_status_code
    , transaction_on
  )
  dual
WHERE
  1 = 1
order by
  interface_status_code