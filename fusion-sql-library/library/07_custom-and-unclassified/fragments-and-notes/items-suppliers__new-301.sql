-- ============================================================
-- REPORT  : Items Suppliers (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_LOOKUPS
-- PARAMS  : :P_ITEM_NUMBER, :P_MEANING
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 301.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select LOOKUP_CODE Item_number
, ENABLED_FLAG Enabled
, START_DATE_ACTIVE Start_Date
, END_DATE_ACTIVE End_Date
, Meaning 
, Description Vendor
, Tag Is_Primary
from
  fnd_lookups
where
  upper(Meaning) LIKE UPPER('%'||
    :P_Meaning                 ||
  '%')
  and upper(lookup_code) LIKE UPPER('%'||
    :P_Item_number                     ||
  '%')