-- ============================================================
-- REPORT  : Sales Orders Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_EFF_B, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 279.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH RMA_TYPE_VALUE AS
     (
       SELECT
         , FFVV.flex_value AS value_Code
         , FFVV.description AS description
       FROM fnd_flex_value_sets fvs
         , FND_FLEX_VALUES_VL FFVV
       WHERE fvs.flex_value_set_name = 'XX_RMA_TYPE1' -- your value set code
       AND fvs.flex_value_set_id = FFVV.flex_value_set_id)
     , RMA_Header_DFF AS
     (
       SELECT
         DHE.ATTRIBUTE_CHAR1 RMA_Reference
         , DHE.ATTRIBUTE_CHAR2||'-'||RTY.description RMA_TYPE
         , DHE.ATTRIBUTE_CHAR3 Case_Number
         , DHE.ATTRIBUTE_CHAR4 HELPDESK_NUMBER
         , DHE.ATTRIBUTE_CHAR5 End_user
         , DHE.ATTRIBUTE_CHAR6 RMA_REQUESTED_BY
         , DHE.ATTRIBUTE_CHAR7 T2_CONTACT
         , DHE.ATTRIBUTE_CHAR8 Return_to_Location
         -- , DFFLA.Address Return_to_Location
         , DHE.HEADER_ID
       FROM DOO_HEADERS_EFF_B DHE
         , RMA_TYPE_VALUE RTY
       WHERE 1=1
       AND UPPER(DHE.CONTEXT_CODE) ='RMA INFO'
	   AND DHE.ATTRIBUTE_CHAR2 = RTY.value_Code(+)
       -- AND DFFLA.Location(+)=DHE.ATTRIBUTE_CHAR8
     )
	 select * from RMA_Header_DFF