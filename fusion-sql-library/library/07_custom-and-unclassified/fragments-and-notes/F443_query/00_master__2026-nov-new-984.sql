-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_APPL_TAXONOMY, FND_DF_CONTEXTS_VL, FND_DF_SEGMENTS_VL, FND_EF_CATEGORY_CONTEXTS, FND_EF_CONTEXT_USAGES, FND_VS_VALUE_SETS
-- PARAMS  : :P_ATTRIBUTE, :P_COLOUM, :P_DFF_NAME, :P_TABLE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 984.sql (last saved 2026-11-25)
-- FAMILY  : F443 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  efcc.context_code "Attribute_Group_Internal_Name"
          , fdc.context_identifier "Attribute_Group_API_Name"
          , fdc.name "Attribute_Group_Display Name"
          , fdc.description "Attribute_Group_Description"
          , fdc.protected_flag "Protected_Flag"
          , fdc.multirow_flag "Multirow_Flag"
          , efcu.FLEXFIELD_USAGE_CODE
          , efcu.VIEW_PRIVILEGE_NAME
          , efcu.EDIT_PRIVILEGE_NAME
          , efcu.RAISE_POST_EVENT_FLAG
          , DECODE(efcu.C_EXT_ATTRIBUTE1
          ,'I','Inherited'
      ,'D','Defaulted'
        , efcu.C_EXT_ATTRIBUTE1) Style_to_SKU
          , DECODE(efcu.C_EXT_ATTRIBUTE2
          ,'I','Inherited'
      ,'D','Defaulted'
        , efcu.C_EXT_ATTRIBUTE2) Master_to_Child
  , fds.SEQUENCE_NUMBER
  , fds.segment_CODE "Attribute_Internal_Name"
  , fds.segment_identifier "Attribute_API_Name"
  , fds.name "Attribute_Name"
  , fds.description "Attribute_Description"
  , fds.column_name "Attribute_Database_Column"
  , fds.enabled_flag "Attribute_Enabled_Flag"
  , fds.REQUIRED_FLAG "Attribute_Required_Flag"
  , fds.DISPLAY_TYPE "Attribute_Display_Type"
  , fds.MULTIROW_UNIQUE_KEY_FLAG "Attribute_Multirow_Unique_Flag"
  , fds.BI_ENABLED_FLAG "Attribute_BI_Enabled_Flag"
  , fds.prompt "Prompt"
  , fds.short_prompt "Short_Prompt"
  , vs.value_set_code "Value_Set_Code"
  , fds.TERMINOLOGY_HELP_TEXT
  , fds.UOM_CLASS
  , fds.DISPLAY_WIDTH
  , fds.DISPLAY_HEIGHT
  , fds.DEFAULT_VALUE
  ,efcc.descriptive_flexfield_code
  -- ,ftb.table_name
from
  fnd_ef_category_contexts efcc
  , fnd_df_contexts_vl fdc
  , FND_EF_context_usages efcu
  , fnd_df_segments_vl fds
  , fnd_vs_value_sets vs
  ,FND_APPL_TAXONOMY FAV
  -- ,FND_TABLES FTB
where
  1 =1
  -- and efcc.descriptive_flexfield_code='DOO_HEADERS_ADD_INFO'
  -- and efcc.context_CODE like '%NIRA%'
-- and efcc.descriptive_flexfield_code not like ('%ORA%')
-- and efcc.descriptive_flexfield_code not like ('%PER%')
-- and efcc.descriptive_flexfield_code not like ('%PAY%')
-- and efcc.descriptive_flexfield_code not like ('%EGO%')
and efcc.descriptive_flexfield_code not like ('%DOO%')
and efcu.descriptive_flexfield_code     = efcc.descriptive_flexfield_code
and fdc.descriptive_flexfield_code      = efcc.descriptive_flexfield_code
and efcu.context_CODE                   = efcc.context_CODE
and fdc.context_CODE                    = efcc.context_CODE
and fds.context_CODE(                                      +)                = efcc.context_CODE
and fds.value_set_id                    = vs.value_set_id (+)
and fav.ENTERPRISE_ID                   =efcc.ENTERPRISE_ID
  -- and FAV.PRODUCT_CODE=FTB.APPLICATION_SHORT_NAME
AND (
    :P_Table IS NULL
  OR (
      UPPER( efcc.descriptive_flexfield_code) LIKE UPPER('%' || :P_Table || '%') ) )
AND (
    :P_Coloum IS NULL
  OR (
      UPPER( efcc.context_code) LIKE UPPER('%' || :P_Coloum || '%') ) )
AND (
    :P_Attribute IS NULL
  OR (
      UPPER( fdc.name) LIKE UPPER('%' || :P_Attribute || '%') ) )
AND (
    :P_DFF_Name IS NULL
  OR (
      UPPER( fds.segment_CODE) LIKE UPPER('%' || :P_DFF_Name || '%') ) )
  -- and upper(vs.value_set_code)='MD Source Country'
  -- order by
  -- efcc.context_CODE
  -- efcc.context_CODE