-- ============================================================
-- REPORT  : Subledger (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 401.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       count(fa.asset_id) asset_id
from   fa_additions_vl fa
     , xla_transaction_entities xte
	 where xte.source_id_int_1 = fa.asset_id