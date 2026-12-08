-- ============================================================
-- REPORT  : Employees Customers (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : HWM_EXT_ATTRB_DETAIL_V, HWM_EXT_TIMECARD_DETAIL_V, HWM_TM_REC, HWM_TM_REC_GRP_SUM, HWM_TM_REP_S_PJC_ATRBS_V, PER_ALL_ASSIGNMENTS_M, PER_ASSIGNMENT_SUPERVISORS_F, PER_DEPARTMENTS, PER_PERSON_NAMES_F, PJB_PROJ_CONT_CUST_V, PJF_PROJ_ELEMENTS_B, PJF_PROJ_ROLE_TYPES_B, PJF_PROJ_ROLE_TYPES_TL, PJF_PROJECT_TYPES_B, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_TASKS_V
-- PARAMS  : :P_CUSTOMER, :P_PROJECT, :P_RESPONSIBLE_DEPARTMENT, :P_SERVICE_PERIOD, :P_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 124.sql (last saved 2026-11-13)
-- FAMILY  : F433 (variant)
-- TAGS    : employees, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  tcdet.measure
  , rec.resource_id
  , substr(rec.part_date, 1, 10)  part_date
  , substr(rec.start_time, 1, 10) start_time
  , prj.name                      project
  , prj.description               project_description
  , ptv.task_number               task
  , prtt.project_role_name        role
  , paam.ASS_ATTRIBUTE3           emp_id
  , paam.ASS_ATTRIBUTE2           discipline
  , paam.ass_attribute_number1    expected_utilization
  , paam.assignment_name          stream
  , paam.system_person_type       group_category
  , ppf.display_name              name
  , ppf.legislation_code          country
  , pd.name                       department
  ,
  case
  when
    prj.name ='Non Project'
  then
    pd.name --Changed
  else
    pds.name
  end responsible_department
  ,
  -- TEST.contract_number ,
  htgs.scheduled_hours
  , htgs.recorded_hours
  ,
  CASE
  WHEN
    prj.name IN
    (
      select
        ppb.SEGMENT1
      From PJF_PROJECT_TYPES_B pptb
        , pjf_projects_all_b   ppb
      where 1                        =1
        and ppb.PROJECT_TYPE_ID      = pptb.PROJECT_TYPE_ID
        and pptb.ENABLE_BILLING_FLAG = 'N'
        and ppb.SEGMENT1 not in ('PRESALE_SOW'
                                 , 'Non Project') )
  THEN
    'Indirect Project'
  WHEN
    prj.name = 'PRESALE_SOW'
  THEN
    'Client Non-Billable'
  WHEN
    ptv.task_number = 'Non-billable'
  THEN
    'Client Non-Billable'
  WHEN
    ppeb.billable_flag = 'Y'
  THEN
    'Client Billable'
  WHEN
    ppeb.billable_flag         = 'N'
    AND ppeb.service_type_code = ''
  THEN
    ppeb.element_number
  WHEN
    ppeb.SERVICE_TYPE_CODE in ('Patch & Release Testing'
                               , 'Others')
  THEN
    'Client Non-Billable'
  ELSE
    ppeb.element_number
  END AS worktype
  ,
  -- ppeb.ELEMENT_NUMBER WorkType,
  /*    CASE
  WHEN ppeb.element_number IN ( 'Holiday', 'Vacation', 'Sick Leave' ) THEN
  9 - tcdet.measure
  ELSE
  tcdet.measure
  END                           AS billable_hours,*/
  CASE
  WHEN
    tcdet.measure = 9
    AND ppeb.element_number IN ('Holiday'
                                , 'Vacation'
                                , 'Sick Leave')
  THEN
    9 - tcdet.measure
  WHEN
    tcdet.measure = 8
    AND ppeb.element_number IN ('Holiday'
                                , 'Vacation'
                                , 'Sick Leave')
  THEN
    8 - tcdet.measure
  ELSE
    tcdet.measure
  END               AS billable_hours
  , ppcv.party_name customer
  , (
    SELECT
      htra.ATTRIBUTE_VARCHAR3
    FROM hwm_ext_attrb_detail_v htra
    WHERE rec.tm_rec_id    = htra.usages_source_id
    AND rec.tm_rec_version = htra.usages_source_version
    AND rec.tm_rec_id      = htra.tm_rec_id
    AND attribute_category = 'ORA_CUSTOM' ) category
  , (
    select
      ppnf.DISPLAY_NAME
    from per_assignment_supervisors_f pasf
      , per_person_names_f            ppnf
    where 1               =1
    AND ppnf.person_id    = pasf.manager_id
    AND ppnf.name_type    = 'GLOBAL'
    AND paam.person_id    = pasf.person_id
    AND pasf.manager_type = 'LINE_MANAGER'
    AND TRUNC(:p_service_period) BETWEEN pasf.effective_start_date AND pasf.effective_end_date
    AND TRUNC(:p_service_period) BETWEEN ppnf.effective_start_date AND ppnf.effective_end_date ) supervisorname
  , ppb.ATTRIBUTE1_NUMBER                                                                        Project_hours
FROM hwm_tm_rec                                                                                  rec
  , hwm_ext_timecard_detail_v                                                                    tcdet
  , hwm_tm_rep_s_pjc_atrbs_v                                                                     tcpav
  , pjf_projects_all_tl                                                                          prj
  , pjf_tasks_v                                                                                  ptv
  , pjf_proj_role_types_tl                                                                       prtt
  , pjf_proj_role_types_b                                                                        prb
  , pjt_project_resource                                                                         ppo
  , per_all_assignments_m                                                                        paam
  , per_person_names_f                                                                           ppf
  , per_departments                                                                              pd
  , per_departments                                                                              pds
  , pjf_projects_all_b                                                                           ppb
  , pjf_proj_elements_b                                                                          ppeb
  ,
  /*
  (
  Select
  max(a.CONTRACT_ID),
  A.MAJOR_VERSION,
  a.contract_number,
  b.project_id
  from
  okc_k_headers_all_b a,
  pjb_cntrct_proj_links b
  where
  a.ID = b.CONTRACT_ID(+)
  AND a.MAJOR_VERSION = b.MAJOR_VERSION(+)
  AND a.template_yn = 'N'
  	  AND a.STS_CODE = 'ACTIVE'
  AND (
  (
  a.version_type IN ('A', 'C')
  AND a.sts_code IN (
  'ACTIVE', 'EXPIRED', 'HOLD', 'CLOSED'
  )
  )
  OR (
  a.version_type = 'C'
  AND a.sts_code = 'UNDER_AMENDMENT'
  )
  )
  GROUP BY
  A.MAJOR_VERSION,
  a.contract_number,
  A.contract_number,
  b.project_id
  ) test ,*/
  hwm_tm_rec_grp_sum     htgs
  , pjb_proj_cont_cust_v ppcv
WHERE 1                  = 1
AND rec.tm_rec_id        = tcdet.tm_rec_id
AND rec.orig_tm_rec_id   = tcdet.orig_tm_rec_id
AND tcdet.tm_rec_id      = tcpav.usages_source_id
AND tcdet.tm_rec_version = tcpav.usages_source_version
AND tcpav.pjc_project_id = prj.project_id
AND prj.project_id       = ptv.project_id
AND tcpav.pjc_task_id    = ptv.task_id -- AND tcpav.PJC_TASK_ID = ppo.project_role_id
AND prj.project_id       = ppo.project_id (      +)
AND rec.resource_id      = ppo.person_id (       +)
AND ppo.project_role_id  = prb.project_role_id ( +)
AND prb.project_role_id  = prtt.project_role_id (+)
AND rec.resource_id      = paam.person_id
AND paam.person_id       = ppf.person_id
AND paam.organization_id = pd.organization_id
  -- AND test.project_id = ppb.project_id(+)
AND ppb.project_id      = prj.project_id
AND pds.organization_id = ppb.carrying_out_organization_id
  --  AND ptv.project_id = prj.project_id(+) -- AND rec.TM_REC_ID = tcdet.ORIG_TM_REC_ID
  --AND rec.RESOURCE_ID = tcdet.RESOURCE_ID
AND htgs.resource_id                      = rec.resource_id
AND to_char(htgs.stop_time, 'MM/DD/YYYY') = to_char(rec.part_date, 'MM/DD/YYYY')
  -- AND substr(rec.part_date, 1, 10) = '2024-11-15'
  --and rec.RESOURCE_ID = ppo.RESOURCE_SOURCE_ID
  -- AND rec.resource_id = '300000004197339'
AND paam.primary_flag = 'Y'
AND ppf.name_type     = 'GLOBAL' -- AND  rec.GRP_TYPE_ID='202'
  --  AND htgs.status = 'SUBMITTED'
  -- AND substr(rec.part_date, 1, 10) = '2025-03-15'
AND prj.project_id      = ppeb.project_id
AND tcpav.pjc_task_id   = ppeb.proj_element_id
AND ppcv.project_id (+) = ppeb.project_id
  -- AND paam.ass_attribute4 is not null
AND rec.resource_id = ppf.person_id
AND rec.resource_id = ppo.person_id (+)
AND EXISTS
  (
    SELECT
      1
    FROM hwm_ext_attrb_detail_v htra
    WHERE rec.tm_rec_id    = htra.usages_source_id
    AND rec.tm_rec_version = htra.usages_source_version
    AND rec.tm_rec_id      = htra.tm_rec_id )
and (
    ppo.RESOURCE_ID != '-1'
    or ppo.RESOURCE_ID is null)
AND ppf.effective_end_date >= :p_service_period
AND prj.project_id         = ppb.project_id
AND ppb.project_id         = ppeb.project_id
  -- AND to_char(ppf.EFFECTIVE_START_DATE, 'MM/DD/YYYY') = to_char(paam.EFFECTIVE_START_DATE, 'MM/DD/YYYY')
AND trunc(:p_service_period) BETWEEN trunc(ppf.effective_start_date) AND trunc(ppf.effective_end_date)
  -- AND trunc(:p_service_period) <= trunc(paam.effective_end_date)
  --------- Added By Som
AND (
    trunc(:p_service_period) <= trunc(paam.effective_end_date)
    OR (
      (
        TRUNC(paam.EFFECTIVE_END_DATE)       >= TRUNC(:p_service_period, 'MM')
        and TRUNC(paam.EFFECTIVE_START_DATE) <= :p_service_period) ) )
  -- and	trunc(:p_service_period) <= trunc(paam.effective_end_date) 	
  ---------
AND rec.unit_of_measure = 'HR'
AND rec.latest_version  = 'Y'
AND rec.orig_tm_rec_id IS NOT NULL
AND paam.assignment_status_type = 'ACTIVE'
AND paam.assignment_type IN ( 'E'
                              , 'C' )
AND (
    prj.name = :p_customer
    OR :p_customer IS NULL )
AND (
    prj.description = :p_project
    OR :p_project IS NULL )
AND (
    pds.name = :p_responsible_department
    OR :p_responsible_department IS NULL )
AND (
    substr(to_date(to_char(rec.part_date, 'MM-DD-YYYY'), 'MM-DD-YYYY'), 1, 10) = :p_service_period )
AND (
    substr(to_date(to_char(rec.part_date, 'MM-DD-YYYY'), 'MM-DD-YYYY'), 1, 10) = :p_service_period )
AND (
    (
      coalesce(NULL, :p_status) IS NULL )
    OR (
      htgs.status IN ( :p_status ) ) )