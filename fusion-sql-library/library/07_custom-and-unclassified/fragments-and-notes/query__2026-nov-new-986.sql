-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_DESCR_FLEX_COL_USAGE_VL, FND_FLEX_VALUE_SETS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 986.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         ffdcuv.end_user_column_name    AS "Name"
       , ffdcuv.application_column_name AS "Table Column"
       , ffdcuv.form_left_prompt        AS "Prompt"
       , ffdcuv.flex_value_set_id
       , ffvs.flex_value_set_name AS "Value Set"
       , ffdcuv.column_seq_num    AS "Segment"
       , ffdcuv.CREATED_BY
       , ffdcuv.CREATION_DATE
       , ffdcuv.LAST_UPDATE_DATE
       , ffdcuv.LAST_UPDATED_BY
FROM     fnd_descr_flex_col_usage_vl ffdcuv
       , fnd_flex_value_sets         ffvs
WHERE    ffdcuv.descriptive_flexfield_name    = 'PO_LINES'
AND      ffdcuv.application_id                = 201 -- Purchasing application_id
AND      ffdcuv.descriptive_flex_context_code = 'Global Data Elements'
AND      ffdcuv.flex_value_set_id             = ffvs.flex_value_set_id (+)
ORDER BY ffdcuv.column_seq_num