-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FUN_USER_ROLE_DATA_ASGNMNTS, INV_ORG_PARAMETERS, PER_USERS
-- PARAMS  : :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/Org Security.sql (last saved 2026-01-06)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select iop.organization_code 
	  ,iop.organization_id 
 from inv_org_parameters iop 
 where 1=1
   and iop.organization_id in ( select distinct furda.INV_ORGANIZATION_ID 
							from per_users pu
								,FUN_USER_ROLE_DATA_ASGNMNTS furda
							where 1=1
							 and pu.USER_GUID = furda.USER_GUID
							 and nvl(furda.active_flag,'N') = 'Y'
							 and sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate) 
							 and upper(pu.username) = upper(:xdo_user_name)
							-- and upper(pu.username) = upper('<login userid>')
						)
 order by 1