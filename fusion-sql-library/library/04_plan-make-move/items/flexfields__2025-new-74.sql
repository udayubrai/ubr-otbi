-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_RELATIONSHIPS_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, EGP_TRADING_PARTNER_ITEMS, FND_LOOKUP_VALUES_VL, HZ_PARTIES
-- PARAMS  : :P_ITEM_UPC
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 74@2024-09-16_180254 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Trading_partner AS
  (
    SELECT
      eb.inventory_item_id
      ,ep.TP_ITEM_NUMBER Tp_number
      ,ep.TP_ITEM_DESC
      ,ep.tp_type
      ,hp.party_name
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
    AND hp.party_id          =ep.TRADING_PARTNER_ID
    and flv.LOOKUP_CODE      =ep.tp_type
    and flv.lookup_type      ='EGP_TP_TYPES' )
  , ITEM_UPC AS
  (
    SELECT
      EFF.inventory_item_id
      , EFF.organization_id
      , EFF.ATTRIBUTE_CHAR1 AS item_UPC_Code
    FROM
      EGO_ITEM_EFF_B EFF
    WHERE
      UPPER(EFF.CONTEXT_CODE)='CMB_PRODUCT_IDENTIFIERS'
    and EFF.ACD_TYPE         ='PROD')
SELECT
  esi.inventory_item_id
  , esi.item_number
  , tp.tp_number
  , tp.TP_ITEM_DESC
  , tp.party_name
  , tp.Allocation_Quantity
  , tp.Promotional_Item
  , tp.Rank_number
  , IU.item_UPC_Code
FROM
  egp_system_items_b esi
  , Trading_partner tp
  , ITEM_UPC IU
WHERE
  1 =1
  -- AND UPPER(item_number) IN ('FG100001-CRP1'
  -- , 'FG100800-CRP1')
AND esi.master_org_id     = esi.inventory_organization_id
AND esi.inventory_item_id = tp.inventory_item_id
AND esi.inventory_item_id = IU.inventory_item_id
AND tp.Promotional_Item   = 'Yes'
AND (
    IU.item_UPC_Code IN (:P_ITEM_UPC )
  OR COALESCE(:P_ITEM_UPC, NULL) IS NULL )