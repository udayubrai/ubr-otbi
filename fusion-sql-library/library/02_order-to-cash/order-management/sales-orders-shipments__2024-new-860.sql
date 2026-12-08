-- ============================================================
-- REPORT  : Sales Orders Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 860.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Ship_to_Stores_or_DC AS
  (
    SELECT
      dheb.ATTRIBUTE_CHAR1 Order_for_Store_or_DC
	  ,dheb.header_id
    FROM
      doo_headers_eff_b dheb
    WHERE
      1                   =1
    AND dheb.context_code = 'Ship to Stores or DC')
  , CREDIT_CHK_INFO AS
  (
    SELECT
      dheb.ATTRIBUTE_CHAR1 Credit_Check_Request
      ,dheb.ATTRIBUTE_CHAR2 Credit_Check_Result
      ,dheb.ATTRIBUTE_NUMBER1 Order_Amount
	  ,dheb.header_id
    FROM
      doo_headers_eff_b dheb
    WHERE
      1                   =1
    AND dheb.context_code = 'CREDIT_CHK_INFO')
  , SNJP_BIC_Camera_EFF AS
  (
    SELECT
      dheb.ATTRIBUTE_CHAR1 BIC_Camera_Floor_Code
      ,dheb.ATTRIBUTE_CHAR2 BIC_CAMERA_or_Kojima
      ,dheb.ATTRIBUTE_CHAR3 Color_and_Standard
      ,dheb.ATTRIBUTE_CHAR4 EDI_Category
	  ,dheb.header_id
    FROM
      doo_headers_eff_b dheb
    WHERE
      1                   =1
    AND dheb.context_code = 'SNJP_BIC Camera EFF')
  , SNJP_Header_EFF AS
  (
    SELECT
      dheb.ATTRIBUTE_CHAR1 Category_Code_For_China_Store
      ,dheb.ATTRIBUTE_CHAR2 K_new_store_flag
      ,dheb.ATTRIBUTE_CHAR3 Yodobashi_Camera_delivery_location
      ,dheb.ATTRIBUTE_CHAR4 Delivery_Location_for_Nojima
      ,dheb.ATTRIBUTE_CHAR5 Category_Code_For_Chain_Store
      ,dheb.ATTRIBUTE_CHAR6 Slip_Category
      ,dheb.ATTRIBUTE_CHAR7 Yodobashi_Camera_Delivery_Notification_Number
      ,dheb.ATTRIBUTE_CHAR8 Delivery_to_Consumer_Home_Flag
      ,dheb.ATTRIBUTE_CHAR9 Voucher_Number
	  ,dheb.header_id
    FROM
      doo_headers_eff_b dheb
    WHERE
      1                   =1
    AND dheb.context_code = 'SNJP_Header_EFF')
  , SN_NA_ADD_HDR_INFO as
  (
    SELECT
      dheb.ATTRIBUTE_CHAR12 DEPARTMENT_NUMBER
      ,dheb.header_id
    FROM
      doo_headers_eff_b dheb
    WHERE
      1                   =1
    AND dheb.context_code = 'SN_NA_ADD_HDR_INFO')