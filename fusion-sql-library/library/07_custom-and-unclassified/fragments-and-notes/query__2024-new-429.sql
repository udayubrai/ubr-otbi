-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 429.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select inspection_plan_id,
          ip_event_id,
          inventory_item_id,
          lot_number,
          inspection_status,
          inspected_by,
          qty_requested,
          uom_code,
          last_updated_by,
          subinventory_code
from qa_ip_events
where lot_number = 'IFI-1064'
and inspection_status = 'COMPLETE'
order by creation_date desc