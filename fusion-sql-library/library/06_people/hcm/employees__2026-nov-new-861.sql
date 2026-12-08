-- ============================================================
-- REPORT  : Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 861.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       -- Employee Details
       emp.person_number AS emp_person_number
     , emp_asg.assignment_number AS emp_assignment_number
     ,
       -- Manager Details
       mgr.person_number AS manager_person_number
     , mgr_asg.assignment_number AS manager_assignment_number
FROM   per_all_people_f emp
     , per_all_assignments_m emp_asg
     , per_assignment_supervisors_f sup
     , per_all_people_f mgr
     , per_all_assignments_m mgr_asg
WHERE  emp.person_id = emp_asg.person_id
AND    TRUNC(SYSDATE) BETWEEN emp_asg.effective_start_date AND emp_asg.effective_end_date
AND    emp_asg.primary_flag = 'Y'
AND    emp_asg.effective_latest_change = 'Y'
AND    emp_asg.assignment_id = sup.assignment_id (+)
AND    sup.manager_type (+) = 'LINE_MANAGER'
AND    TRUNC(SYSDATE) BETWEEN sup.effective_start_date (+) AND sup.effective_end_date (+)
AND    sup.manager_id = mgr.person_id (+)
AND    TRUNC(SYSDATE) BETWEEN mgr.effective_start_date (+) AND mgr.effective_end_date (+)
AND    sup.manager_assignment_id = mgr_asg.assignment_id (+)
AND    TRUNC(SYSDATE) BETWEEN mgr_asg.effective_start_date (+) AND mgr_asg.effective_end_date (+)
AND    TRUNC(SYSDATE) BETWEEN emp.effective_start_date AND emp.effective_end_date