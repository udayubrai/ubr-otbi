-- ============================================================
-- REPORT  : Sales Orders Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 818.sql (last saved 2025-07-28)
-- FAMILY  : F079 (variant)
-- TAGS    : sales-orders, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
       (
            WITH WAREHOUSE_PACKING_CODES AS
                 (
                        SELECT
                               ATTRIBUTE_CHAR1 STORE_PACKING_CODE_EACH
                             , ATTRIBUTE_CHAR2 STORE_PACKING_CODE_CASE
                             , HEADER_ID
                        FROM
                               DOO_HEADERS_EFF_B
                        WHERE
                               CONTEXT_CODE = 'WAREHOUSE_PACKING_CODES'
                 )
            select
                   NULL                        AS INSTRUCTIONID
                 , 'STORE_PACKING_CODE_EACH'   AS INSTRUCTIONTYPE
                 , WPC.STORE_PACKING_CODE_EACH AS INSTRUCTIONTEXT1
                 , DHA.ORDER_NUMBER
                 , DLA.LINE_NUMBER
            from
                   DOO_HEADERS_ALL         DHA
                 , DOO_LINES_ALL           DLA
                 , DOO_FULFILL_LINES_ALL   DFLA
                 , WAREHOUSE_PACKING_CODES WPC
            where
                   1                      =1
                   AND DHA.HEADER_ID      = DLA.HEADER_ID
                   AND DLA.LINE_ID        = DFLA.LINE_ID
                   AND DHA.SUBMITTED_FLAG = 'Y'
                   AND DHA.HEADER_ID      = WPC.HEADER_ID(+)
            UNION ALL
            select
                   NULL                        AS INSTRUCTIONID
                 , 'STORE_PACKING_CODE_CASE'   AS INSTRUCTIONTYPE
                 , WPC.STORE_PACKING_CODE_CASE AS INSTRUCTIONTEXT1
                 , DHA.ORDER_NUMBER
                 , DLA.LINE_NUMBER
            from
                   DOO_HEADERS_ALL         DHA
                 , DOO_LINES_ALL           DLA
                 , DOO_FULFILL_LINES_ALL   DFLA
                 , WAREHOUSE_PACKING_CODES WPC
            where
                   1                      =1
                   AND DHA.HEADER_ID      = DLA.HEADER_ID
                   AND DLA.LINE_ID        = DFLA.LINE_ID
                   AND DHA.SUBMITTED_FLAG = 'Y'
                   AND DHA.HEADER_ID      = WPC.HEADER_ID(+)
            UNION ALL
            select
                   NULL                      AS INSTRUCTIONID
                 , 'PACKING_INSTRUCTIONS'    AS INSTRUCTIONTYPE
                 , DFLA.PACKING_INSTRUCTIONS AS INSTRUCTIONTEXT1
                 , DHA.ORDER_NUMBER
                 , DLA.LINE_NUMBER
            from
                   DOO_HEADERS_ALL       DHA
                 , DOO_LINES_ALL         DLA
                 , DOO_FULFILL_LINES_ALL DFLA
            where
                   1                      =1
                   AND DHA.HEADER_ID      = DLA.HEADER_ID
                   AND DLA.LINE_ID        = DFLA.LINE_ID
                   AND DHA.SUBMITTED_FLAG = 'Y'
            UNION ALL
            select
                   NULL                       AS INSTRUCTIONID
                 , 'SHIPPING_INSTRUCTIONS'    AS INSTRUCTIONTYPE
                 , DFLA.SHIPPING_INSTRUCTIONS AS INSTRUCTIONTEXT1
                 , DHA.ORDER_NUMBER
                 , DLA.LINE_NUMBER
            from
                   DOO_HEADERS_ALL       DHA
                 , DOO_LINES_ALL         DLA
                 , DOO_FULFILL_LINES_ALL DFLA
            where
                   1                      =1
                   AND DHA.HEADER_ID      = DLA.HEADER_ID
                   AND DLA.LINE_ID        = DFLA.LINE_ID
                   AND DHA.SUBMITTED_FLAG = 'Y'
       )
where
       INSTRUCTIONTEXT1 is not null