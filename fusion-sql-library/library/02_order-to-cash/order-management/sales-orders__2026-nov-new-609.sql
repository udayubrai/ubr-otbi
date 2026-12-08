-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_STATUSES_VL, FND_LOOKUP_VALUES_VL, MSC_SR_LOOKUP_VALUES_VL
-- PARAMS  : :P_ORDER, :P_ORDER_TYPE, :P_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 609.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			Sales Order Validation Detail 	-- Status		                        	|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 11 Mar 2026    		| Uday Bhasker      | Creation of the report as per the initial discussion			|
*===========================================================================================================*
*/
SELECT
         DHA.ORDER_NUMBER
       ,
         CASE
           -- If this source line has only 1 fulfillment line (not split)
         WHEN
           COUNT(*) OVER
                         (
                           PARTITION BY DFLA.HEADER_ID
                           , DLA.DISPLAY_LINE_NUMBER
                         )
           = 1
         THEN
           TO_CHAR(DLA.DISPLAY_LINE_NUMBER)
           -- If this source line has multiple fulfillment lines (split)
         ELSE
           TO_CHAR(DLA.DISPLAY_LINE_NUMBER)
           ||'.'
           ||TO_CHAR(DFLA.FULFILL_LINE_NUMBER)
         END AS LINE_NUMBER
       , (
                         SELECT DISTINCT
                                         DSV.DISPLAY_NAME AS DISPLAY_NAME
                         FROM            DOO_STATUSES_VL DSV
                         WHERE           1 = 1
                         AND             DSV.STATUS_CODE = DFLA.STATUS_CODE
                         AND             ORCHESTRATION_APPLICATION_ID=10008 ) AS LINE_STATUS
       , dfla.STATUS_CODE
       , FLV.MEANING AS ORDER_TYPE
       , DHA.CREATED_BY
       , DHA.CANCEL_REASON_CODE
	   , DFLA.COMMENTS
       , (
                SELECT
                       FL.MEANING
                FROM   MSC_SR_LOOKUP_VALUES_VL FL
                WHERE  DFLA.CANCEL_REASON_CODE=FL.LOOKUP_CODE
                AND    FL.LOOKUP_TYPE(+) = 'RETURN_REASON') CANCEL_REASON
FROM     DOO_HEADERS_ALL DHA
       , DOO_LINES_ALL DLA
       , DOO_FULFILL_LINES_ALL DFLA
       , FND_LOOKUP_VALUES_VL FLV
WHERE    1 =1
         -- AND    dfla.STATUS_CODE   ='CANCELLED'
AND      DHA.SUBMITTED_FLAG = 'Y'
AND      DHA.HEADER_ID = DLA.HEADER_ID
AND      DLA.LINE_ID = DFLA.LINE_ID
AND      DHA.ORDER_TYPE_CODE =FLV.LOOKUP_CODE(+)
AND      FLV.LOOKUP_TYPE(+) ='ORA_DOO_ORDER_TYPES'
AND      (
           dfla.STATUS_CODE IN (:P_STATUS )
           OR COALESCE(:P_STATUS, NULL) IS NULL )
AND      (
           DHA.ORDER_NUMBER IN (:P_ORDER )
           OR COALESCE(:P_ORDER, NULL) IS NULL )
AND      (
           DHA.ORDER_TYPE_CODE IN (:P_ORDER_TYPE )
           OR COALESCE(:P_ORDER_TYPE, NULL) IS NULL )
ORDER BY 1
       ,2