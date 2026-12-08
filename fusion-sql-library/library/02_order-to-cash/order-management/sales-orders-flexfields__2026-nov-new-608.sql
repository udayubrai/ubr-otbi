-- ============================================================
-- REPORT  : Sales Orders Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, FND_LOOKUP_VALUES_VL
-- PARAMS  : :P_ORDER, :P_ORDER_TYPE, :P_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 608.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			Sales Order Validation Detail -- HEADER DFF		                        	|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 11 Mar 2026    		| Uday Bhasker      | Creation of the report as per the initial discussion			|
*===========================================================================================================*
*/
WITH HEADERS_EFF_SALES_FORCE_INFO AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR1 SF_Order_number
                 , DHE.ATTRIBUTE_CHAR2 SF_Quote_Number
                 , DHE.ATTRIBUTE_CHAR3 SF_Repair_Number
                 , DHE.ATTRIBUTE_CHAR4 SF_IRIS_PROFILE
                 , DHE.ATTRIBUTE_CHAR5 SF_Sales_Rep
                 , DHE.ATTRIBUTE_CHAR6 SF_Opportunity
                 , DHE.ATTRIBUTE_CHAR7 SF_External_doc
                 , DHE.ATTRIBUTE_CHAR8 SF_End_User
                 , DHE.ATTRIBUTE_CHAR17 shipto_ein
                 , DHE.HEADER_ID
            FROM   DOO_HEADERS_EFF_B DHE
            WHERE  1 =1
            AND    UPPER(DHE.CONTEXT_CODE) ='SALES FORCE INFO')
   , HEADERS_EFF_SHIPPING_INFO AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR2 PARTY_NAME
                 , DHE.ATTRIBUTE_CHAR3 PRIMARY_PHONE_NUMBER
                 , DHE.ATTRIBUTE_CHAR4 EMAIL_ADDRESS
                 , DHE.HEADER_ID
            FROM   DOO_HEADERS_EFF_B DHE
            WHERE  1 =1
            AND    UPPER(DHE.CONTEXT_CODE) ='SHIPPING INFO' )
   , Header_EFF_RMA AS
     (
            SELECT
                   DHE.ATTRIBUTE_CHAR2 RMA_TYPE
                 , DHE.ATTRIBUTE_CHAR3 Case_Number
                 , DHE.ATTRIBUTE_CHAR4 HELPDESK_NUMBER
                 , DHE.ATTRIBUTE_CHAR5 End_user
                 , DHE.ATTRIBUTE_CHAR6 RMA_REQUESTED_BY
                 , DHE.ATTRIBUTE_CHAR7 T2_CONTACT
                 , DHE.ATTRIBUTE_CHAR9 RMA_Sales_person
                 , DHE.ATTRIBUTE_CHAR10 RMA_Original_No
                 , DHE.ATTRIBUTE_CHAR11 RMA_External_doc
                 , DHE.HEADER_ID
            FROM   DOO_HEADERS_EFF_B DHE
            WHERE  1 =1
            AND    UPPER(DHE.CONTEXT_CODE) ='RMA INFO')
SELECT DISTINCT
                DHA.ORDER_NUMBER
              , HER.RMA_TYPE
              , HER.Case_Number
              , HER.HELPDESK_NUMBER
              , HER.End_user
              , HER.RMA_REQUESTED_BY
              , HER.T2_CONTACT
              , HER.RMA_Sales_person
              , HER.RMA_Original_No
              , HER.RMA_External_doc
              , HESI.PARTY_NAME
              , HESI.PRIMARY_PHONE_NUMBER
              , HESI.EMAIL_ADDRESS
              , HESFI.SF_Order_number
              , HESFI.SF_Quote_Number
              , HESFI.SF_Repair_Number
              , HESFI.SF_IRIS_PROFILE
              , HESFI.SF_Sales_Rep
              , HESFI.SF_Opportunity
              , HESFI.SF_External_doc
              , HESFI.SF_End_User
              , HESFI.shipto_ein
              , FLV.MEANING AS ORDER_TYPE
FROM            DOO_HEADERS_ALL DHA
              , DOO_LINES_ALL DLA
              , DOO_FULFILL_LINES_ALL DFLA
              , Header_EFF_RMA HER
              , HEADERS_EFF_SHIPPING_INFO HESI
              , HEADERS_EFF_SALES_FORCE_INFO HESFI
              , FND_LOOKUP_VALUES_VL FLV
WHERE           1 =1
AND             DHA.SUBMITTED_FLAG = 'Y'
AND             DHA.HEADER_ID = HER.HEADER_ID( +)
AND             DHA.HEADER_ID = HESI.HEADER_ID( +)
AND             DHA.HEADER_ID = HESFI.HEADER_ID(+)
AND             DHA.ORDER_TYPE_CODE =FLV.LOOKUP_CODE(+)
AND             FLV.LOOKUP_TYPE(+) ='ORA_DOO_ORDER_TYPES'
AND             DHA.SUBMITTED_FLAG = 'Y'
AND             DHA.HEADER_ID = DLA.HEADER_ID
AND             DLA.LINE_ID = DFLA.LINE_ID
AND             (
                  DHA.ORDER_NUMBER IN (:P_ORDER )
                  OR COALESCE(:P_ORDER, NULL) IS NULL )
AND             (
                  dfla.STATUS_CODE IN (:P_STATUS )
                  OR COALESCE(:P_STATUS, NULL) IS NULL )
AND             (
                  DHA.ORDER_TYPE_CODE IN (:P_ORDER_TYPE )
                  OR COALESCE(:P_ORDER_TYPE, NULL) IS NULL )