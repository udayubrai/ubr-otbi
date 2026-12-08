-- ============================================================
-- REPORT  : Adjustments Items (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 677.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : adjustments, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
,
Case
when
  eitem.item_number = 'FREIGHT'
then
  'FREIGHT'
when
  eitem.item_number = 'TARIFF'
then
  'TARIFF'
when
  UPPER(c.description) like '%PRICE ADJUSTMENT%'
then
  'DISCOUNT'
when
  UPPER(c.description) like '%ADJUSTMENT%PRICE OVERRIDE%'
then
  'DISCOUNT'
else
  eitem.item_number
END XX_Item_Number -- Added on 28-Jan-2026