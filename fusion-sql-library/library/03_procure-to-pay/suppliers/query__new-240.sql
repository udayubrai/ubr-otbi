-- ============================================================
-- REPORT  : Query (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : HZ_PARTIES, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 240.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT hp.PARTY_NAME
FROM poz_suppliers ps
, hz_parties hp
where ps.party_id = hp.party_id
and ps.po_header_id = pha.po_header_id