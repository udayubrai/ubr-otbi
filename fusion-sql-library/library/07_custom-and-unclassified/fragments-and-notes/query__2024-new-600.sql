-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_VS_TYPED_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 600.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Company AS
(
  SELECT
    ValueSetTypedValuePEO.DESCRIPTION
    , ValueSetTypedValuePEO.VALUE
    , ValueSetTypedValuePEO.VALUE_SET_CODE
  FROM
    FND_VS_TYPED_VALUES_VL ValueSetTypedValuePEO
  WHERE
    ValueSetTypedValuePEO.VALUE_SET_CODE in ('Company SN_JP_Ledger') )