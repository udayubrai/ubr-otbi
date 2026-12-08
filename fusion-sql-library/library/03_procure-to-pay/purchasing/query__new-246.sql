-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_ACTION_HISTORY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 246.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
                when pah1.action_code in ('COMMUNICATION')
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
                  and action_code      = 'COMMUNICATION'
                  and object_type_code = 'PO'
              )
              and pah1.action_code in ('COMMUNICATION')
              and pah1.object_type_code = 'PO'
              and pah1.object_id        = pah_final.object_id
          )
          and pah_final.object_id        = 300000009334554 -- PO_HEADER_ID
          -- and pah_final.po_version_id    = 300000009408612-- CURRENT_VERSION_ID
          and pah_final.object_type_code = 'PO'