-- ============================================================
-- REPORT  : Query (bursting-and-delivery)
-- MODULE  : 07_custom-and-unclassified / bursting-and-delivery
-- TABLES  : 
-- PARAMS  : :P_MODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 134@2024-10-03_174359 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  1                AS KEY
  , 'Combe EDI855 Report' AS TEMPLATE
  , 'en-us' LOCALE
  , 'xml' OUTPUT_FORMAT
  , 'FTP' DEL_CHANNEL
  , 'Combe EDI855 Report'||'_'||Sysdate OUTPUT_NAME
  , 'Test'PARAMETER1
  ,
  CASE
  WHEN
    :P_MODE='Trigger 855'
  THEN
    'user@example.com'
  else
    'user@example.com'
  end PARAMETER2
  , 'Sunrise@1551' PARAMETER3
  , '/Outbound/Cleo' PARAMETER4
  , 'XXCMB_EDI855_POAcknowledgement'||' '||TRUNC(SYSDATE)PARAMETER5
  , 'true' PARAMETER6
from
  Dual