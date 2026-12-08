-- ============================================================
-- REPORT  : Employees Banks (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, FUN_USER_ROLE_DATA_ASGNMNTS, INV_ORG_PARAMETERS, PER_ROLES_DN_VL, PER_USER_ROLES, PER_USERS, PO_AGENT_ASSIGNMENTS
-- PARAMS  : :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/all Security.sql (last saved 2026-11-03)
-- FAMILY  : none (single query)
-- TAGS    : employees, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select bu.bu_name
,bu.bu_id
from FUN_ALL_BUSINESS_UNITS_V bu
where 1=1
and bu.status = 'A'
and bu.bu_id in ( select distinct furda.org_id
from per_users pu
,FUN_USER_ROLE_DATA_ASGNMNTS furda
where 1=1
and pu.USER_GUID = furda.USER_GUID
and nvl(furda.active_flag,'N') = 'Y'
and sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
and upper(pu.username) = upper(:xdo_user_name)
-- and upper(pu.username) = upper('<login userid>')
)
 
-------------------------
AR:
select
    bu.bu_name
  , bu.bu_id
from
    FUN_ALL_BUSINESS_UNITS_V bu
where
    1             =1
    and bu.status = 'A'
    and bu.bu_id in
    (
        select distinct
            furda.org_id
        from
            per_users                   pu
          , FUN_USER_ROLE_DATA_ASGNMNTS furda
        where
            1                              =1
            and pu.USER_GUID               = furda.USER_GUID
            and nvl(furda.active_flag,'N') = 'Y'
            and sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
            and upper(pu.username) = upper(:xdo_user_name)
    )
order by
    1
select bu.bu_name,bu.bu_id
from   fun_all_business_units_v bu
where  1 = 1
       and bu.status = 'A'
       and bu.bu_id in (select distinct furda.org_id
                        from   per_users pu,
                               fun_user_role_data_asgnmnts furda
                        where  1 = 1
                               and pu.user_guid = furda.user_guid
                               and nvl(furda.active_flag, 'N') = 'Y'
                               and sysdate between furda.start_date_active and
nvl(furda.end_date_active, sysdate)
and Upper(pu.username) = Upper(:xdo_user_name)
-- and upper(pu.username) = upper('')
)
order by 1
---------------------
Inv:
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
-----------------------------
Bank:
select bu.bu_name,bu.bu_id
from   fun_all_business_units_v bu
where  1 = 1
       and bu.status = 'A'
       and bu.bu_id in (select distinct furda.org_id
                        from   per_users pu,
                               fun_user_role_data_asgnmnts furda
                        where  1 = 1
                               and pu.user_guid = furda.user_guid
                               and nvl(furda.active_flag, 'N') = 'Y'
                               and sysdate between furda.start_date_active and
nvl(furda.end_date_active, sysdate)
and Upper(pu.username) = Upper(:xdo_user_name)
-- and upper(pu.username) = upper('')
)
order by 1
----------------------
PR:
select
         bu.bu_name
from
         FUN_ALL_BUSINESS_UNITS_V bu
where
         1             =1
         and bu.status = 'A'
         and bu.bu_id in
         (
                select
                       pass.PRC_BU_ID
                from
                       PO_AGENT_ASSIGNMENTS pass
                     , per_users            pu
                where
                       1=1
                       -- and pu.USER_GUID = FND_GLOBAL.USER_GUID
                       and pu.person_id       = pass.agent_id
                       and pass.active_flag   = 'Y'
                      and upper(pu.username) = upper(:xdo_user_name)
         )
order by
         1
----------------
WO:
select
	iop.organization_code
  , iop.organization_id
from
	inv_org_parameters iop
where
	1=1
	and iop.organization_id in
	(
		select distinct
			furda.INV_ORGANIZATION_ID
		from
			per_users pu , FUN_USER_ROLE_DATA_ASGNMNTS furda
		where
			1                              =1
			and pu.USER_GUID               = furda.USER_GUID
			and nvl(furda.active_flag,'N') = 'Y'
			and sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
			and upper(pu.username) = upper(:xdo_user_name)
	)
order by
	1
	--------------
select
distinct
(select organization_Code from inv_org_parameters where organization_id = furda.MFG_ORGANIZATION_ID
and MFG_PLANT_FLAG='Y' and nvl(CONTRACT_MFG_FLAG,'N') <>'Y') org_code
from
per_user_roles p
,per_roles_dn_vl r
,per_users u
,FUN_USER_ROLE_DATA_ASGNMNTS furda
where 1=1
and p.role_id = r.role_id
and p.user_id=u.user_id
and furda.user_guid=u.user_guid
and r.role_common_name=furda.role_name
and furda.active_flag='Y'
and furda.role_name  = 'KCO_MFG_REPORTS'
and u.username=fnd_global.user_name
---------------------
Cost:
select
    iop.organization_code
  , iop.organization_id
from
    inv_org_parameters iop
 
where
    1=1
    and iop.organization_id in
    (
        select distinct
            furda.INV_ORGANIZATION_ID
        from
            per_users                   pu
          , FUN_USER_ROLE_DATA_ASGNMNTS furda
        where
            1                              =1
            and pu.USER_GUID               = furda.USER_GUID
            and nvl(furda.active_flag,'N') = 'Y'
            and sysdate between furda.start_date_active and nvl(furda.end_date_active,sysdate)
            and upper(pu.username) = upper(:xdo_user_name)
    )
order by
    1
------------------------
AR:
select bu.bu_name,bu.bu_id
from   fun_all_business_units_v bu
where  1 = 1
       and bu.status = 'A'
       and bu.bu_id in (select distinct furda.org_id
                        from   per_users pu,
                               fun_user_role_data_asgnmnts furda
                        where  1 = 1
                               and pu.user_guid = furda.user_guid
                               and nvl(furda.active_flag, 'N') = 'Y'
                               and sysdate between furda.start_date_active and
nvl(furda.end_date_active, sysdate)
and Upper(pu.username) = Upper(:xdo_user_name)
-- and upper(pu.username) = upper('')
)
--------------------
WO
select
distinct
(select organization_Code from inv_org_parameters where organization_id = furda.MFG_ORGANIZATION_ID
and MFG_PLANT_FLAG='Y' and nvl(CONTRACT_MFG_FLAG,'N') <>'Y') org_code
from
per_user_roles p
,per_roles_dn_vl r
,per_users u
,FUN_USER_ROLE_DATA_ASGNMNTS furda
where 1=1
and p.role_id = r.role_id
and p.user_id=u.user_id
and furda.user_guid=u.user_guid
and r.role_common_name=furda.role_name
and furda.active_flag='Y'
and furda.role_name in ('ORA_WIE_PRODUCTION_SUPERVISOR_JOB','ORA_WIE_PRODUCTION_OPERATOR_JOB')
and u.username=fnd_global.user_name