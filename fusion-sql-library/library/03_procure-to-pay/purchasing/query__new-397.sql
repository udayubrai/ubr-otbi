-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_VERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 397.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================


select  
  count(distinct (to_char(Last_update_date,'IW'))) wks
, Line_location_id
from
  PO_line_locations_Archive_all 
  
group by
  Line_location_id
having
  count(distinct (to_char(Last_update_date,'IW'))) >2
  
  
  
  select  
  count(distinct (to_char(creation,'IW'))) wks
, PO_header_id
from
  PO_versions 
  
group by
  PO_header_id
having
  count(distinct (to_char(Last_update_date,'IW'))) >2