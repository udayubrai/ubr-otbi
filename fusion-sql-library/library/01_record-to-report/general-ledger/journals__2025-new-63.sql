-- ============================================================
-- REPORT  : Journals (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_JE_HEADERS, GL_JE_LINES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 63@2024-09-11_201315 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  GL_JE_LINES.*
FROM
  gl_je_headers GL_JE_HEADERS
  , gl_je_lines GL_JE_LINES
WHERE
  1                          =1
AND gl_je_lines.je_header_id = gl_je_headers.je_header_id