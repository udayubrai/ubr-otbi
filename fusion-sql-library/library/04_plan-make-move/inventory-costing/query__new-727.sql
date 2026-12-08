-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : FND_LOOKUPS, INV_TRANSACTION_TYPES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 727.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  TRANSACTION_TYPE_NAME
, DESCRIPTION
-- , TRANSACTION_ACTION_ID
, (
    select
      Meaning
    from
      fnd_lookups
    where
      lookup_type    = 'INV_TRANSACTION_ACTION'
      and lookup_code= transaction_action_id
  )
  Transaction_type_Action
  , DECODE(CREATED_BY, 'SEED_DATA_FROM_APPLICATION', 'System', CREATED_BY) Defined_by
  , decode(STATUS_CONTROL_FLAG,1,'Yes',2,'No',STATUS_CONTROL_FLAG) Enable_Status_Control
  , to_char(START_DATE,'mm/dd/yyyy','nls_date_language=english') START_DATE
  , to_char(END_DATE,'mm/dd/yyyy','nls_date_language=english') END_DATE
from
  INV_TRANSACTION_TYPES_VL
  order by TRANSACTION_TYPE_NAME