-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ALL_ORGANIZATION_UNITS_X, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 293@2025-01-31_141223 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================

SELECT
		  hou.name
		FROM
		  inv_org_parameters iop,
		   hr_all_organization_units_x hou
		WHERE
		  1            =1
		-- AND 300000004618523 = iop.organization_id
        AND  IOP.organization_id = hou.organization_id