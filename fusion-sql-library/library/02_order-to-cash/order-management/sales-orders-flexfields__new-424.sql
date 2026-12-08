-- ============================================================
-- REPORT  : Sales Orders Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_ALL, DOO_HEADERS_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 424.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
DOO_HEADERS_ALL - Header_id DFF descriptive flexfeids Attribute1 Attribute_number1 Attribute_date1



select
dhe.*

dhe.ATTRIBUTE_CHAR3 Sales_Manager_Email	

from
  DOO_HEADERS_EFF_B dhe
  ,doo_headers_all dha
  where 
  dhe.header_id = dha.header_id
  and context_code = 'Sales' 
  and order_number= '100011101' 
  
group by
  CONTEXT_CODE
  
  
  
  
  sal