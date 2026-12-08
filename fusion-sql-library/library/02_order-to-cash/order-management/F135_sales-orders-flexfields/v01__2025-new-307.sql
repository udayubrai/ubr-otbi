-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 307@2025-02-06_152528 (last saved 2025-07-28)
-- FAMILY  : F135 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select 
  DLA.SOURCE_ORDER_NUMBER SO_NO
  , DLA.LINE_NUMBER SO_LINE_NO
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR1  as upcCode_2000
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR2  as buyersInternalNum_2000AN
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR3  as buyersPartNum_2000BP
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR4  as vendorsItemNumber_2000VN
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR5  as purchasersItemCode_2000PI
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR6  as buyersItemNumber_2000IN
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR7  as buyersCatalogNumber_2000CB
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR8  as upcConsumerPackageCode_2000UI
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR9  as uPCEanShippingContainer_2000UK
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR10 as vendorsStyleNumber_2000VA
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR11 as vendorsCatalogNumber_2000VC
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR12 as customerPoLineNumber_2000LNUM
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR13 as customerItemNumber_2001
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR14 as packQuantity_2002
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR15 as price_2003
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR16 as innerPack_2005
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR17 as unitOfMeasure_2006
  , EDI_850_LCDATA1.ATTRIBUTE_CHAR18 as quantityOrdered_2007
  , General_Context.ATTRIBUTE_CHAR1  as TMS_SHIPMENT_NUMBER
  , General_Context.ATTRIBUTE_CHAR9  as TMS_ORDER_NUMBER
  , General_Context.ATTRIBUTE_CHAR2  as CARRIER_SCAC
  , General_Context.ATTRIBUTE_CHAR4  as Ship_Type
  , General_Context.ATTRIBUTE_CHAR3  as Carrier_Pickup_Date
  , General_Context.ATTRIBUTE_CHAR5  as Deliver_Service
  , General_Context.ATTRIBUTE_CHAR6  as TMS_STATUS
  , General_Context.ATTRIBUTE_CHAR7  as WMS_STATUS
  , General_Context.ATTRIBUTE_CHAR8  as Qty_Cancel_Reason_Code
  , General_Context.ATTRIBUTE_CHAR10 as BN_NUMBER
  , General_Context.ATTRIBUTE_CHAR11 as BLM_Account_Number
  , General_Context.ATTRIBUTE_DATE1  as Delivery_Appt_Window_Start
  , General_Context.ATTRIBUTE_DATE2  as Delivery_Appt_Window_End
  , General_Context.ATTRIBUTE_DATE3  as Actual_Delivered_Date
FROM
  doo_headers_all dha
  , doo_lines_all dla
  , doo_fulfill_lines_all dlf
  , doo_fulfill_lines_eff_b EDI_850_LCDATA1
  , doo_fulfill_lines_eff_b General_Context
where
  1                                    =1
AND dlf.line_id                        = dla.line_id
AND dha.submitted_flag                 = 'Y'
AND dla.header_id                      = dha.header_id
AND EDI_850_LCDATA1.FULFILL_LINE_ID(+) = dlf.FULFILL_LINE_ID
AND General_Context.FULFILL_LINE_ID(+) = dlf.FULFILL_LINE_ID
AND EDI_850_LCDATA1.context_code(   +) ='EDI_850_LCDATA1'
AND General_Context.context_code(   +) = 'General_Context'
AND dlf.status_code NOT             IN ('BACKORDERED')
AND dha.SOURCE_ORDER_NUMBER= '1000139'