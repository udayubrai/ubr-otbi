-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_EF_CATEGORY_CONTEXTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 982.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       *
from   fnd_ef_category_contexts efcc
where  1                                   =1
and    efcc.descriptive_flexfield_code not like ('%ORA%')
and    efcc.descriptive_flexfield_code not like ('%PER%')
and    efcc.descriptive_flexfield_code not like ('%PAY%')
AND UPPER(efcc.DESCRIPTIVE_FLEXFIELD_CODE) like ('%PO%')