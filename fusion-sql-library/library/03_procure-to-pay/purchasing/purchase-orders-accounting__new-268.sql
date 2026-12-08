-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_ACTION_HISTORY, PO_HEADERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 268.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Reject_notes as
(
  select
    note
  , ACTION_CODE
  , ACTION_DATE
  , OBJECT_ID     -- pha.po_header_id
  , po_version_id -- pha.CURRENT_VERSION_ID
  from
    po_action_history pah_final
  where
    1                =1
    and sequence_num =
    (
      select
        case
          when pah1.action_code in ('REJECT')
            then sequence_num
            else sequence_num+1
        end new_sequence_num
      from
        po_action_history pah1
      where
        pah1.sequence_num =
        (
          select
            max(sequence_num)
          from
            po_action_history pah2
          where
            pah1.object_id       = pah2.object_id
            and action_code      = 'REJECT'
            and object_type_code = 'PO'
        )
        and pah1.action_code in ('REJECT')
        and pah1.object_type_code = 'PO'
        and pah1.object_id        = pah_final.object_id
    )
    -- and pah_final.object_id        = 300000009334801 -- PO_HEADER_ID
    -- and pah_final.po_version_id    = 300000009334856-- CURRENT_VERSION_ID
    and pah_final.object_type_code = 'PO'
)
select
  pha.Segment1
from
  po_headers_all pha
, Reject_notes   rn
where
  1                          =1
  and pha.po_header_id       = rn.object_id
  and pha.CURRENT_VERSION_ID = rn.po_version_id