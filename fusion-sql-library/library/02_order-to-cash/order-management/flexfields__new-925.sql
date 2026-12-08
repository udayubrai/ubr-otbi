-- ============================================================
-- REPORT  : Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 925.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
, ORDER_LINE_NOTES AS
(
       SELECT
              ATTRIBUTE_CHAR5 Gift_Registry_Message
            , ATTRIBUTE_CHAR6 Gift_Message
            , FULFILL_LINE_ID
       FROM
              DOO_FULFILL_LINES_EFF_B
       WHERE
              CONTEXT_CODE = 'ORDER_LINE_NOTES'
)
, VAS_DETAILS as
(
       SELECT
              ATTRIBUTE_CHAR1 VAS_DETAILS
            , FULFILL_LINE_ID
       FROM
              DOO_FULFILL_LINES_EFF_B
       WHERE
              CONTEXT_CODE = 'VAS_DETAILS'
)