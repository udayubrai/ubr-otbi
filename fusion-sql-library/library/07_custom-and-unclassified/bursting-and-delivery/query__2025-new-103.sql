-- ============================================================
-- REPORT  : Query (bursting-and-delivery)
-- MODULE  : 07_custom-and-unclassified / bursting-and-delivery
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 103@2024-09-27_185729 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  tpm_paty_name as KEY
  , -- It must be same as deliver by--
  --'ENFI Items With No Asset RTF.rtf' TEMPLATE, -- Fusion Report template name--
  'en-US' LOCALE
  , 'xlsx' OUTPUT_FORMAT
  , -- output format pdf rtf text etc.-- 'ENFi TPM Item Master - '|| TO_CHAR(sysdate,'MM/DD/YYYY HH24:MI:SS') OUTPUT_NAME
  , --- Report Output Name Which you want to give ---
  --TPM_File_name OUTPUT_NAME,
  'FTP' DEL_CHANNEL
  , -- delivery channel name email, fax,print,ftp etc---
  'ENFIFTP' PARAMETER1
  , -- Server name---
  NULL PARAMETER2
  ,-- Username --
  NULL PARAMETER3
  ,--Password ---
  -- '/Internal/TPM/' PARAMETER4,
  '/Outbound/TPM/'||organization_code PARAMETER4
  ,
  --'ENFI TPM Item Master - 123'||'.xlsx' PARAMETER5, --Remote File Name --
  TPM_File_name||'.xlsx' PARAMETER5
  , --Remote File Name
  'true' PARAMETER6
  , --Secure (set this value to 'true' to enable Secure FTP)
  NULL AS PARAMETER7
FROM
  DUAL