-- ============================================================
-- REPORT  : Query (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADER_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 864.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  col1
from
  Doo_header_all
where
  rt.Transfer_order_line_id =
select distinct
  (todet.tol_line_id, todet.Transfer_line_num)
from
  todetails todet
  
  
  
  
  
 ------------ Original
  and rt.Transfer_order_line_id in
  (
    select distinct
	   todet.Transfer_order_line_id
    from
      todetails todet
	  
  )
  Hema No 
  Divya- 
  Bharat- yes 
  nishita- yes
  Vidya----
  