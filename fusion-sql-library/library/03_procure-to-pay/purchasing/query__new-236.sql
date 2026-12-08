-- ============================================================
-- REPORT  : Query (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_ACTION, PO_ACTION_HISTORY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 236.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with PO_Action as
  (
    SELECT
     pah.ACTION_DATE -- can be taken as MIN to get the first Action date(communucation date)
    , pah.OBJECT_ID   -- will be joined with PO_Header_id\
    , pah.ACTION_CODE
    , pah.NOTE
    , pah.PO_VERSION_ID
	,SEQUENCE_NUM
      -- count(pah.action_code),action_code
      -- pah.*
    FROM
      po_action_history pah
    WHERE
      1 =1
      -- AND pah.action_code = 'REJECT'
      -- AND pah.OBJECT_ID   = ph.po_header_id
      -- and NOTE is not null

  )
with PO_Action as
  (
    SELECT
     pah.ACTION_DATE -- can be taken as MIN to get the first Action date(communucation date)
    , pah.OBJECT_ID   -- will be joined with PO_Header_id\
    , pah.ACTION_CODE
    , pah.NOTE
    , pah.PO_VERSION_ID
	,SEQUENCE_NUM
      -- count(pah.action_code),action_code
      -- pah.*
    FROM
      po_action_history pah
    WHERE
      1 =1
      AND pah.action_code = 'COMMUNICATION'
      -- AND pah.OBJECT_ID   = ph.po_header_id 300000009334554
      -- and NOTE is not null

  )
select
  -- ACTION_CODE
 NOTE
, OBJECT_ID
, ACTION_DATE
,PO_VERSION_ID
-- , max(SEQUENCE_NUM)
from
  PO_Action
where
  action_code = 'COMMUNICATION'
  --and OBJECT_ID = 300000009334801
  
  order by OBJECT_ID
  
  