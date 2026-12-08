-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_ITEM_RELATIONSHIPS_B, EGP_TRADING_PARTNER_ITEMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 75@2024-09-16_182004 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  eb.inventory_item_id
  ,ep.TP_ITEM_NUMBER Tp_number
  ,ep.TP_ITEM_DESC
  ,ep.tp_type
  -- ,hp.party_name
  ,ep.part_status_code part_status_code
  ,eb.Status_code Status_code
  ,eb.PREFERENCE_NUMBER
  -- ,hp.PARTY_NUMBER
  -- ,hp.party_id
FROM
  EGP_ITEM_RELATIONSHIPS_B eb
  -- , egp_system_items_b er
  , egp_trading_partner_items ep
  -- , hz_parties hp
  -- ,fnd_lookup_values_vl flv
WHERE
  1                      = 1
-- AND er.inventory_item_id = eb.inventory_item_id
-- AND er.organization_id   = er.master_org_id
AND ep.tp_item_id        = eb.tp_item_id
AND ep.tp_item_number    ='10011509049343'