-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 863.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================


DECODE(esiv.planning_make_buy_code
					 , 2,(nvl(esiv.preprocessing_lead_time, 0) + nvl(esiv.postprocessing_lead_time, 0) + nvl(esiv.full_lead_time, 0))
					 , esiv.cumulative_total_lead_time) AS lead_time