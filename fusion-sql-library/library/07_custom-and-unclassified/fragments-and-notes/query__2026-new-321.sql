-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_LOOKUP_VALUES_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 321.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       LOOKUP_CODE AS Location
     , MEANING     AS Address
	 , regexp_substr(meaning, '[^,]+', 1, 1) ||','||CHR(13)||
	  regexp_substr(meaning, '[^,]+', 1, 2)  ||','||CHR(13)||
	  regexp_substr(meaning, '[^,]+', 1, 3)  ||','||
	  regexp_substr(meaning, '[^,]+', 1, 4)  ||','||CHR(13)||
	  regexp_substr(meaning, '[^,]+', 1, 5)  Formatted_Address
	 
from   FND_LOOKUP_VALUES_VL
WHERE  1           =1
AND    LOOKUP_TYPE ='XX_RETURN_LOCATION'
AND    ENABLED_FLAG='Y'
AND    SYSDATE BETWEEN NVL(START_DATE_ACTIVE, SYSDATE) AND NVL(END_DATE_ACTIVE, SYSDATE)