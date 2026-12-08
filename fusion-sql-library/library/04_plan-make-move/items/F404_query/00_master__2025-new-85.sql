-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_VL, EGP_TRADING_PARTNER_ITEMS, FND_LOOKUP_VALUES_VL, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 85@2024-09-18_193604 (last saved 2025-07-28)
-- FAMILY  : F404 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
   eb.inventory_item_id
      ,ep.TP_ITEM_NUMBER Tp_number
      ,ep.TP_ITEM_DESC
      ,ep.tp_type
      ,hp.party_name
      ,hp.STATUS
      ,ep.part_status_code part_status_code
      ,eb.Status_code Status_code
      ,eb.PREFERENCE_NUMBER
      ,hp.PARTY_NUMBER
      ,hp.party_id
      ,eb.ATTRIBUTE_NUMBER1 Allocation_Quantity
      ,eb.ATTRIBUTE1 Promotional_Item
      ,eb.PREFERENCE_NUMBER Rank_number
FROM
  EGP_ITEM_RELATIONSHIPS_B eb
  , egp_system_items_vl er
  , egp_trading_partner_items ep
  , hz_parties hp
  ,fnd_lookup_values_vl flv
WHERE
  1                      = 1
AND er.inventory_item_id = eb.inventory_item_id
AND er.organization_id   = er.master_org_id
AND ep.TP_ITEM_ID        = eb.TP_ITEM_ID
AND hp.party_id          = ep.TRADING_PARTNER_ID
AND flv.LOOKUP_CODE      = ep.tp_type
AND flv.lookup_type      = 'EGP_TP_TYPES'
-- AND eb.START_DATE_ACTIVE <= SYSDATE
AND eb.END_DATE_ACTIVE IS not NULL