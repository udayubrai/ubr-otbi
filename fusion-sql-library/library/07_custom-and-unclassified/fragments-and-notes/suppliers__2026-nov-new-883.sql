-- ============================================================
-- REPORT  : Suppliers (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 883.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
CASE
WHEN
  "Inventory Items"."Sustainability Attribute" = 'RSPO MB (KCO Mass Balance Required)'
  AND "Supplier"."Supplier Site"."Supplier Site Name" NOT LIKE '%RSPO'
THEN
  'Non-RSPO'
WHEN
  "Inventory Items"."Sustainability Attribute" = 'RSPO MB (KCO Mass Balance Required)'
  AND "Supplier"."Supplier Site"."Supplier Site Name" LIKE '%RSPO'
THEN
  'RSPO MB'
WHEN
  "Inventory Items"."Sustainability Attribute" = 'RSPO MB (KCO Mass Balance Not Required)'
THEN
  'RSPO MB'
WHEN
  "Inventory Items"."Sustainability Attribute" = 'Conventional Palm'
THEN
  'RSPO'
WHEN
  "Inventory Items"."Sustainability Attribute" = 'RSPO Segregated'
THEN
  'RSPO Segregated'
ELSE
  'Exclude'
 END
 
 "Net Received Quantity in MT" * "Inventory Items"."Palm Percentage"