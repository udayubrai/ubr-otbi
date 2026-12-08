-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_LINE_LOCATIONS_ARCHIVE_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 399.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
  (
    select
      line_location_id
    , to_char(last_update_date,'iw') wk1
    , last_update_date
    , to_char(lag(Last_update_date) over (partition by line_location_id order by
                                          last_update_date),'iw') Lag_upd
    from
      po_line_locations_Archive_all
  )
where
  wk1-lag_upd>1