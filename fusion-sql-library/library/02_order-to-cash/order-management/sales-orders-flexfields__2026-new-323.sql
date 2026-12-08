-- ============================================================
-- REPORT  : Sales Orders Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_EFF_B, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL, FND_LOOKUP_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 323.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With RMA_TYPE_VALUE AS
     (
            SELECT
                   FFVV.flex_value AS value_Code
                 , FFVV.description AS description
            FROM   fnd_flex_value_sets fvs
                 , FND_FLEX_VALUES_VL FFVV
            WHERE  fvs.flex_value_set_name = 'XX_RMA_TYPE1' -- your value set code
            AND    fvs.flex_value_set_id = FFVV.flex_value_set_id)
   , DFF_Location_Address AS
     (
            select
                   LOOKUP_CODE AS Location
                 , MEANING AS Address
                 , regexp_substr(meaning, '[^,]+', 1, 1)
                   ||','
                   ||CHR(13)
                   ||regexp_substr(meaning, '[^,]+', 1, 2)
                   ||','
                   ||CHR(13)
                   ||regexp_substr(meaning, '[^,]+', 1, 3)
                   ||','
                   ||regexp_substr(meaning, '[^,]+', 1, 4)
                   ||','
                   ||CHR(13)
                   ||regexp_substr(meaning, '[^,]+', 1, 5) Formatted_Address
            from   FND_LOOKUP_VALUES_VL
            WHERE  1 =1
            AND    LOOKUP_TYPE ='XX_RETURN_LOCATION'
            AND    ENABLED_FLAG='Y'
            AND    SYSDATE BETWEEN NVL(START_DATE_ACTIVE, SYSDATE) AND NVL(END_DATE_ACTIVE, SYSDATE) )
   , RMA_Header_DFF AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR1 RMA_Reference
                 , RTY.description RMA_TYPE
                 , DHE.ATTRIBUTE_CHAR3 Case_Number
                 , DHE.ATTRIBUTE_CHAR4 HELPDESK_NUMBER
                 , DHE.ATTRIBUTE_CHAR5 End_user
                 , DHE.ATTRIBUTE_CHAR6 RMA_REQUESTED_BY
                 , DHE.ATTRIBUTE_CHAR7 T2_CONTACT
                 , DFFLA.Formatted_Address Return_to_Location
                 , DHE.ATTRIBUTE_CHAR9 RMA_Sales_Person
                 , DHE.ATTRIBUTE_CHAR10 RMA_Original_No
                 , DHE.ATTRIBUTE_CHAR11 RMA_External_Doc
                 , DHE.HEADER_ID
                 , DHE.ATTRIBUTE_CHAR8
            FROM   DOO_HEADERS_EFF_B DHE
                 , RMA_TYPE_VALUE RTY
                 , DFF_Location_Address DFFLA
            WHERE  1=1
            AND    UPPER(DHE.CONTEXT_CODE) ='RMA INFO'
            AND    DHE.ATTRIBUTE_CHAR2 = RTY.value_Code(+)
            AND    DFFLA.Location(+)=DHE.ATTRIBUTE_CHAR8
            AND    DHE.ATTRIBUTE_CHAR8 is not null)
SELECT
       *
FROM RMA_Header_DFF