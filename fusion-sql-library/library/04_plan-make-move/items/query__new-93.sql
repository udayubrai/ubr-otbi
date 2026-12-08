-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_STRUCTURES_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 93.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 select
  -- pk1_value
 -- , pk2_value
 -- , count(pk2_value)
 -- , pk2_value
 *
 from
  -- egp_system_items_b ESI2
  egp_structures_b
  where 1=1
  -- AND ECB.pk1_value                     = ESI2.inventory_item_id
  -- AND ECB.pk2_value                     = ESI2.organization_id
  -- AND ECB.pk1_value=100000006749245
  -- group by pk1_value, pk2_value
  -- order by pk1_value
  and PK2_VALUE <> 300000005035866