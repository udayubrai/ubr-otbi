-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_LOOKUPS
-- PARAMS  : :P_LOOKUP_CODE, :P_LOOKUP_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 127.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select * from fnd_lookups where upper(lookup_type) LIKE UPPER('%'||:P_lookup_type||'%')
and upper(lookup_code) LIKE UPPER('%'||:P_Lookup_Code||'%')



select
-- LOOKUP_CODE
 MEANING
-- , DESCRIPTION
-- , LOOKUP_TYPE
from
 fnd_lookups
where
 upper(LOOKUP_TYPE)     in  upper('MD_FSC_DETAILS')
 and upper(LOOKUP_CODE) in  upper('MD FSC certificate number ')

