-- ============================================================
-- REPORT  : Purchase Orders (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_DF_CONTEXTS_VL, FND_DF_FLEXFIELDS_VL, FND_DF_SEGMENTS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 983.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT flex.application_id,
       flex.descriptive_flexfield_code AS descriptive_flexfield_name,
       flex.name                       AS title,
       ctx.context_code                AS descriptive_flex_context_code,
       ctx.name                        AS descriptive_flex_context_name,
       seg.column_name                 AS application_column_name,
       seg.segment_code                AS end_user_column_name,
       seg.prompt                      AS form_left_prompt
FROM   fnd_df_flexfields_vl flex,
       fnd_df_contexts_vl ctx,
       fnd_df_segments_vl seg
WHERE 1=1
 -- flex.descriptive_flexfield_code = 'PO_LINES'
 AND upper(flex.name) like '%PURCHASE ORDER%'
AND    flex.application_id = ctx.application_id
AND    flex.descriptive_flexfield_code = ctx.descriptive_flexfield_code
AND    ctx.application_id = seg.application_id
AND    ctx.descriptive_flexfield_code = seg.descriptive_flexfield_code
AND    ctx.context_code = seg.context_code
ORDER  BY seg.sequence_number