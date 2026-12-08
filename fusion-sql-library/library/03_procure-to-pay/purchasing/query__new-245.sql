-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_ACTION_HISTORY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 245.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  -- pah.ACTION_DATE -- can be taken as MIN to get the first Action date(communucation date)
-- , pah.OBJECT_ID   -- will be joined with PO_Header_id\
-- , pah.ACTION_CODE
-- , pah.NOTE
-- , pah.PO_VERSION_ID
-- , SEQUENCE_NUM
 count(action_code) cnt_obt,action_code
  -- count(pah.action_code),action_code
  -- pah.*
FROM
  po_action_history pah
WHERE
  1                   =1
  -- AND pah.action_code = 'APPROVE'
  group by action_code
  -- having count(OBJECT_ID)>1