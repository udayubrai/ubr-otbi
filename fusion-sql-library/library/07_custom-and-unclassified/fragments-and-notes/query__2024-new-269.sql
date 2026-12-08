-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : ZMM_NOTES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 269.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH , NOTES AS (
select source_object_uid
, note_txt
-- , ROW_NUMBER() over (partition by source_object_uid order by source_object_uid, creation_date) NB
from ZMM_NOTES
where source_object_code ='AR_TRANSACTION'
and NOTE_TYPE_CODE='M&D Internal Notes'
)