-- ============================================================
-- REPORT  : Employees Accounting (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : HR_ALL_ORGANIZATION_UNITS_F_VL, PER_ALL_PEOPLE_F, PER_EMAIL_ADDRESSES, PJF_PROJ_ELEMENTS_B, PJF_PROJ_ELEMENTS_TL, PJF_PROJECT_STATUSES_B, PJF_PROJECT_STATUSES_TL, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 659.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : employees, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- +------------------------------------------------------------------------------------------------ +
-- |                      Copyright (c) 2024 Automus  All rights reserved                            |
-- |                                                                                                 |
-- +------------------------------------------------------------------------------------------------ +
-- |Project Name    : Verra Mobility                                                                 |
-- |Data Model Name : Verra PEOT Details for CONCUR DM                                               |
-- |            ----------------------------------------------------------------------               |
-- |                                                                                                 |
-- |Version  Date        Author                Remarks                                               |
-- |-------- ----------- --------------------- ----------------------------------------------------- |
-- |1.0      12-02-2026  Samuel Vattepu    		Baselined Version                                    |
-- |1.0      07-04-2026  Uday Bhaskar    		Added new table for active status filter             |
-- +------------------------------------------------------------------------------------------------ +
SELECT
         ppa.segment1                              project_number
       , ppat.name                                 project_name
       , ppa.project_id                            project_id
       , to_char(ppa.start_date,'MM/DD/YYYY')      project_start_date
       , to_char(ppa.completion_date,'MM/DD/YYYY') project_finish_date
       ,
         --   peia.expenditure_item_id ,
         PPSt.PROJECT_STATUS_NAME                   project_status
       , ppe.element_number                        task_number
       , ppet.name                                 task_name
       , ppe.proj_element_id                       task_id
       , to_char(ppe.start_date,'MM/DD/YYYY')      task_planned_start_date
       , to_char(ppe.completion_date,'MM/DD/YYYY') task_planned_finish_date
       , ppa.attribute2                            fa_job_number
       , haou.name                                 expenditure_organization
       , haou.organization_id                      exp_organization_id
       , ppm.display_name                          pm_name
       , (
                SELECT
                       person_number
                FROM   per_all_people_f
                WHERE  person_id = ppm.person_id
                AND    ROWNUM    = 1) pm_employee_id
       ,
         --  ppm.person_id          pm_employee_id ,
         -- ppm.email                  pm_email_address	
         (
                SELECT
                       email_address
                FROM   per_email_addresses
                WHERE  person_id = ppm.person_id
                AND    ROWNUM    = 1) pm_email_address
FROM     pjf_projects_all_b           ppa
       , pjf_projects_all_tl          ppat
       ,
         --  pjc_exp_items_all       peia ,
         PJF_PROJ_ELEMENTS_B            ppe
       , PJF_PROJ_ELEMENTS_TL           ppet
       , hr_all_organization_units_f_vl haou
       , PJT_PRIMARYPROJMANAGER_V       ppm
	   , PJF_PROJECT_STATUSES_B PPSB -- Added on 07-04-2026
	   , PJF_PROJECT_STATUSES_TL PPST
WHERE    1                       = 1
AND      ppa.project_id          = ppat.project_id
AND      ppsb.PROJECT_SYSTEM_STATUS_CODE = 'ACTIVE'
AND ppa.PROJECT_STATUS_CODE = ppst.PROJECT_STATUS_CODE
AND ppa.project_status_code = PPSB.PROJECT_STATUS_CODE
AND      ppat.LANGUAGE           = USERENV('LANG')
AND      ppa.project_id          = ppe.project_id
         --AND peia.task_id = ppe.proj_element_id(+)
AND      ppe.proj_element_id              = ppet.proj_element_id
AND      ppe.object_type                  = 'PJF_TASKS'
AND      ppe.chargeable_flag              = 'Y'
AND      ppe.attribute1                   = 'Y'
AND      ppet.LANGUAGE                    = USERENV('LANG')
AND      ppa.carrying_out_organization_id = haou.organization_id
AND      ppa.project_id                   = ppm.project_id
AND      ppa.TEMPLATE_FLAG                = 'N'
         --AND ppe.proj_element_id IN (100000102310982,100000102310983)
         AND ppa.segment1 = 'PR-002279' --'ZZ11PR-006124' --'ZZ11PR-002066'--'PR-100360'  --'US - T2 FLOW23A'  -- id 300000048962192
ORDER BY ppa.segment1
       ,ppe.element_number