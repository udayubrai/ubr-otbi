-- ============================================================
-- REPORT  : Employees Approvals (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : PER_ALL_ASSIGNMENTS_F, PER_PEOPLE_F, PER_PERSON_NAMES_F, PER_ROLES_DN_VL, PER_USER_ROLES, PER_USERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 377.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, approvals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  pu.username
, TO_CHAR(pu.creation_date, 'DD-MON-YYYY') user_creation_date
, DECODE(pu.suspended
         , 'Y', 'Yes'
         , 'No') account_suspended
, DECODE(pu.hr_terminated
         ,'Y','Yes'
         ,'No')    account_hr_terminated
, ppn.display_name employee_name
, ppn.first_name
, ppn.middle_names
, ppn.last_name
, pp.person_number          employee_number
, hl.internal_location_code location_code
, hl.location_name
, pj.job_code
, pj.name
, pj.approval_authority
, TO_CHAR(pa.last_update_date, 'DD-MON-YYYY') as assign_update_date
, pa.last_updated_by                          as assign_updated_by
, super.supervisor_name
, super.supervisor_number
, prd.role_name
, TO_CHAR(pur.start_date, 'DD-MON-YYYY') role_start_date
, TO_CHAR(pur.end_date, 'DD-MON-YYYY')   role_end_date
, pur.active_flag                        role_active_flag
, pu.active_flag                         User_Active
, pp.effective_start_date PP_effective_start_date
, pa.effective_start_date pa_effective_start_date
, ppn.effective_start_date ppn_effective_start_date
, pp.effective_end_date pp_effective_end_date
, pa.effective_end_date pa_effective_end_date
, ppn.effective_end_date ppn_effective_end_date
FROM
  per_users             pu
, per_user_roles        pur
, per_roles_dn_vl       prd
, per_person_names_f    ppn
, per_people_f          pp
, per_all_assignments_f pa
, (
    SELECT DISTINCT
                         pas.person_id
    , ppn_s.display_name supervisor_name
    , pp_s.person_number supervisor_number
    FROM
      per_assignment_supervisors_f pas
    , per_person_names_f           ppn_s
    , per_people_f                 pp_s
    WHERE
      pas.primary_flag = 'Y'
      AND TRUNC(SYSDATE) BETWEEN pas.effective_start_date AND pas.effective_end_date
      AND TRUNC(SYSDATE) BETWEEN ppn_s.effective_start_date AND ppn_s.effective_end_date
      AND TRUNC(SYSDATE) BETWEEN pp_s.effective_start_date AND pp_s.effective_end_date
      AND ppn_s.person_id = pas.manager_id
      AND pp_s.person_id  = ppn_s.person_id
  )
               super
, hr_locations hl
, per_jobs     pj
WHERE
  pp.person_id (+)= pu.person_id
   AND TRUNC(SYSDATE) BETWEEN nvl(trunc(pp.effective_start_date),trunc(sysdate)-1) AND nvl(trunc(pp.effective_end_date),trunc(sysdate)+1)
  AND pur.user_id (+)  = pu.user_id
  AND prd.role_id      = pur.role_id
  AND ppn.person_id (+)= pu.person_id
  AND pa.person_id (+) = pu.person_id
   AND TRUNC(SYSDATE) BETWEEN NVL(trunc(pa.effective_start_date),trunc(sysdate)-1) AND NVL(trunc(pa.effective_end_date),trunc(sysdate)+1)
  AND ppn.name_type(+) = 'GLOBAL'
    AND (TRUNC(SYSDATE) BETWEEN NVL(trunc(ppn.effective_start_date),trunc(sysdate)-1) AND nvl(trunc(ppn.effective_end_date),trunc(sysdate)+1))
  AND pa.primary_flag(+)    = 'Y'
  AND hl.location_id(+)  = pa.location_id
  AND pj.job_id(+)       = pa.job_id
  AND super.person_id(+) = pa.person_id
 AND pu.active_flag    <> 'Y'
ORDER BY
  pu.username
, prd.role_name