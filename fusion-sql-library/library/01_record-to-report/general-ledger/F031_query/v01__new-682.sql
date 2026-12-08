-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_FLEX_VALUE_SETS, FND_FLEX_VALUES_VL, GL_LEDGER_SEGMENT_VALUES, GL_LEDGERS
-- PARAMS  : :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 682.sql (last saved 2025-07-28)
-- FAMILY  : F031 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  ffv.flex_value ||
  ' - '          ||
    ffv.description company_description
, ffv.flex_value
-- , ffvs.flex_value_set_name
FROM
  gl_ledgers               gl
, gl_ledger_segment_values glsv
, fnd_flex_values_vl       ffv
, fnd_flex_value_sets      ffvs
WHERE 1=1
  -- gl.name                   LIKE 'C%'
  AND gl.name                  = nvl(:p_ledger, gl.name)
  AND gl.ledger_id             = glsv.ledger_id
  AND ffvs.flex_value_set_id   = ffv.flex_value_set_id
  AND ffvs.flex_value_set_name = 'UTAC_COA_Company'
  AND glsv.segment_value       = ffv.flex_value
ORDER BY
  ffv.flex_value ||
  ' - '          ||
    ffv.description
	
SELECT
  ffv.flex_value ||
  ' - '          ||
    ffv.description location
, ffv.flex_value
FROM
  fnd_flex_values_vl  ffv
, fnd_flex_value_sets ffvs
WHERE
  ffvs.flex_value_set_id       = ffv.flex_value_set_id
  AND ffvs.flex_value_set_name = 'UTAC_COA_Company'