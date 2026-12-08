-- ============================================================
-- REPORT  : Sales Orders Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 552.sql (last saved 2026-11-25)
-- FAMILY  : F135 (master)
-- TAGS    : sales-orders, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with RMA_FULFILL_LINE_DFF AS
     (
            SELECT
                   DFLE.ATTRIBUTE_CHAR1 RMA_Serial_Number
                 , DFLE.ATTRIBUTE_CHAR2 RMA_Lot_Number
                 , DFLE.ATTRIBUTE_CHAR3 RMA_Comments
                 , DFLE.ATTRIBUTE_DATE1 RMA_Warranty_Expiry_Date
                 , DFLE.ATTRIBUTE_CHAR4 RMA_Case_Number
                   -- , DFLE.ATTRIBUTE_CHAR5 GL_PROJECT
                   -- , DFLE.ATTRIBUTE_CHAR6 GL_SERIAL
                   -- , DFLE.ATTRIBUTE_CHAR8 GL_Lot_Number
                   -- , DFLE.ATTRIBUTE_CHAR9 GL_Product_Line
                 , DFLE.FULFILL_LINE_ID
            FROM   DOO_FULFILL_LINES_EFF_B DFLE
            WHERE  1                        =1
            AND    UPPER(DFLE.CONTEXT_CODE) ='RMA LINE INFO')
select distinct
                dha.order_number
FROM            RMA_FULFILL_LINE_DFF  RFLD
              , DOO_FULFILL_LINES_ALL DFLA
              , DOO_HEADERS_ALL       DHA
              , DOO_LINES_ALL         DLA
where           1                    =1
AND             DFLA.FULFILL_LINE_ID = RFLD.FULFILL_LINE_ID (+)
AND             DHA.SUBMITTED_FLAG   = 'Y'
AND             DHA.HEADER_ID        =DLA.HEADER_ID
AND             DLA.LINE_ID          =DFLA.LINE_ID
AND RMA_Case_Number is not null