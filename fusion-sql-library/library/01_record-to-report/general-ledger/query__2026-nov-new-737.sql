-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_LEDGERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 737.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT distinct
	gl.name
FROM 
-- gl_access_sets gas
	-- ,gl_access_set_assignments gasa
	gl_ledgers gl
	-- ,fun_user_role_data_asgnmnts role
	-- ,per_users users
	-- ,per_user_roles pur
	-- ,per_roles_dn prd
where 
order by 1