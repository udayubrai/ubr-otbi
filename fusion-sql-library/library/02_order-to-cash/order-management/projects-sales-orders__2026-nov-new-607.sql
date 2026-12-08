-- ============================================================
-- REPORT  : Projects Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_LINES_ALL, FND_LOOKUP_VALUES_VL
-- PARAMS  : :P_ORDER, :P_ORDER_TYPE, :P_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 607.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			Sales Order Validation Detail 	-- LINE DFF		                        	|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 11 Mar 2026    		| Uday Bhasker      | Creation of the report as per the initial discussion			|
*===========================================================================================================*
*/
WIth FULFILL_LINE_DFF_PROJECT AS
     (
            SELECT
                   DFLE.ATTRIBUTE_CHAR1 Project_Number
                 , DFLE.ATTRIBUTE_CHAR2 Task_Number
                 , DFLE.ATTRIBUTE_CHAR3 Expenditure_Type
                 , DFLE.ATTRIBUTE_CHAR4 Expenditure_Organization
                 , DFLE.FULFILL_LINE_ID
            FROM   DOO_FULFILL_LINES_EFF_B DFLE
            WHERE  1 =1
            AND    UPPER(DFLE.CONTEXT_CODE) ='Project Details')
     --
   , FULFILL_LINE_DFF_GENERAL AS
     (
            SELECT
                   DFLE.ATTRIBUTE_CHAR1 SUBS_SERIAL_NUMBER
                 , DFLE.ATTRIBUTE_CHAR2 SUB_LOT_NUMBER
                 , DFLE.ATTRIBUTE_CHAR3 Subscription_Description
                 , DFLE.ATTRIBUTE_DATE1 SF_Quote_Closing_Date
                 , DFLE.ATTRIBUTE_DATE2 Subscription_Invoice_Date
                 , DFLE.ATTRIBUTE_CHAR6 SF_Sales_Order_Number
                 , DFLE.ATTRIBUTE_DATE3 SF_Opportunity_Closing_Date
                 , DFLE.FULFILL_LINE_ID
            FROM   DOO_FULFILL_LINES_EFF_B DFLE
            WHERE  1 =1
            AND    UPPER(DFLE.CONTEXT_CODE) ='GENERAL')
   , FULFILL_LINE_DFF_RMA AS
     (
            SELECT
                   DFLE.ATTRIBUTE_CHAR1 RMA_Serial_Number
                 , DFLE.ATTRIBUTE_CHAR2 RMA_Lot_Number
                 , DFLE.ATTRIBUTE_DATE1 RMA_Warranty_Expiry_Date
                 , DFLE.ATTRIBUTE_CHAR3 RMA_Comments
                 , DFLE.FULFILL_LINE_ID
            FROM   DOO_FULFILL_LINES_EFF_B DFLE
            WHERE  1 =1
            AND    UPPER(DFLE.CONTEXT_CODE) ='RMA Line Info')
SELECT
       DHA.ORDER_NUMBER
     , FLEP.Project_Number
     , FLEP.Task_Number
     , FLEP.Expenditure_Type
     , FLEP.Expenditure_Organization
     , FLEG.SUBS_SERIAL_NUMBER
     , FLEG.SUB_LOT_NUMBER
     , FLEG.Subscription_Description
     , FLEG.SF_Quote_Closing_Date
     , FLEG.Subscription_Invoice_Date
     , FLEG.SF_Sales_Order_Number
     , FLEG.SF_Opportunity_Closing_Date
     , FLER.RMA_Serial_Number
     , FLER.RMA_Lot_Number
     , FLER.RMA_Warranty_Expiry_Date
     , FLER.RMA_Comments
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
     , FLV.MEANING AS ORDER_TYPE
FROM   DOO_HEADERS_ALL DHA
     , DOO_LINES_ALL DLA
     , DOO_FULFILL_LINES_ALL DFLA
     , FULFILL_LINE_DFF_PROJECT FLEP
     , FULFILL_LINE_DFF_GENERAL FLEG
     , FULFILL_LINE_DFF_RMA FLER
     , FND_LOOKUP_VALUES_VL FLV
WHERE  1 =1
AND    DHA.SUBMITTED_FLAG = 'Y'
AND    DHA.HEADER_ID = DLA.HEADER_ID
AND    DLA.LINE_ID = DFLA.LINE_ID
AND    DFLA.FULFILL_LINE_ID = FLEP.FULFILL_LINE_ID(+)
AND    DFLA.FULFILL_LINE_ID = FLEG.FULFILL_LINE_ID(+)
AND    DFLA.FULFILL_LINE_ID = FLER.FULFILL_LINE_ID(+)
AND    DHA.ORDER_TYPE_CODE =FLV.LOOKUP_CODE(+)
AND    FLV.LOOKUP_TYPE(+) ='ORA_DOO_ORDER_TYPES'
AND    (
         DHA.ORDER_NUMBER IN (:P_ORDER )
         OR COALESCE(:P_ORDER, NULL) IS NULL )
AND    (
         dfla.STATUS_CODE IN (:P_STATUS )
         OR COALESCE(:P_STATUS, NULL) IS NULL )
AND    (
         DHA.ORDER_TYPE_CODE IN (:P_ORDER_TYPE )
         OR COALESCE(:P_ORDER_TYPE, NULL) IS NULL )
 	