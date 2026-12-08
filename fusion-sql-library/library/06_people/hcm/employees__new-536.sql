-- ============================================================
-- REPORT  : Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F, PER_PERIODS_OF_SERVICE, PER_PERSON_NAMES_F_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 536.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*     SELECT
      PPP.PROJECT_ID
    , PPN.FULL_NAME
    , PAP.PERSON_NUMBER
    , PAP.PERSON_ID
    FROM
      PJF_PROJECT_PARTIES  PPP
    , PER_ALL_PEOPLE_F     PAP
    , PER_PERSON_NAMES_F_V PPN
    WHERE
      1                          =1
      AND PPP.RESOURCE_SOURCE_ID = PAP.PERSON_ID
      AND PAP.PERSON_ID          = PPN.PERSON_ID
      -- AND GREATEST(SYSDATE, PPP.START_DATE_ACTIVE) BETWEEN TRUNC(PAP.EFFECTIVE_START_DATE) AND TRUNC(PAP.EFFECTIVE_END_DATE)
      -- AND GREATEST(SYSDATE, PPP.START_DATE_ACTIVE) BETWEEN TRUNC(PPN.EFFECTIVE_START_DATE) AND TRUNC(PPN.EFFECTIVE_END_DATE)
      and PPP.PROJECT_ID= 300000003610698 */
	  
	  
	  
	   SELECT
                  PersonNamePEO.PERSON_NAME_ID
                , PersonNamePEO.EFFECTIVE_START_DATE
                , PersonNamePEO.EFFECTIVE_END_DATE
                , PersonNamePEO.DISPLAY_NAME
                , PersonNamePEO.FIRST_NAME
                , PersonNamePEO.FULL_NAME
                , PersonNamePEO.HONORS
                , PersonNamePEO.LAST_NAME
                , PersonNamePEO.MIDDLE_NAMES
                , PersonNamePEO.PREVIOUS_LAST_NAME
                , PersonNamePEO.TITLE
                , PersonDetailsPEO.PERSON_ID
                , PersonDetailsPEO.EFFECTIVE_START_DATE AS DETAILS_EFFECTIVE_START_DATE
                , PersonDetailsPEO.EFFECTIVE_END_DATE   AS DETAILS_EFFECTIVE_END_DATE
                , PersonDetailsPEO.PRIMARY_EMAIL_ID
                , PersonDetailsPEO.PRIMARY_PHONE_ID
                , AssignmentPEO.ASSIGNMENT_ID
                , AssignmentPEO.EFFECTIVE_START_DATE AS ASG_EFFECTIVE_START_DATE
                , AssignmentPEO.EFFECTIVE_END_DATE   AS ASG_EFFECTIVE_END_DATE
                , AssignmentPEO.EFFECTIVE_LATEST_CHANGE
                , AssignmentPEO.EFFECTIVE_SEQUENCE
                , AssignmentPEO.ASSIGNMENT_STATUS_TYPE
                , AssignmentPEO.ORGANIZATION_ID
                , AssignmentSupervisorPEO.MANAGER_ID
                , AssignmentSupervisorPEO.MANAGER_ASSIGNMENT_ID
                FROM
                  PER_PERSON_NAMES_F_V         PersonNamePEO
                , PER_ALL_PEOPLE_F             PersonDetailsPEO
                , PER_ALL_ASSIGNMENTS_M        AssignmentPEO
                , PER_PERIODS_OF_SERVICE       PeriodOfServicePEO
                , PER_ASSIGNMENT_SUPERVISORS_F AssignmentSupervisorPEO
                WHERE
                  PersonNamePEO.PERSON_ID                                                                = PersonDetailsPEO.PERSON_ID
                  AND PersonDetailsPEO.PERSON_ID                                                         = AssignmentPEO.PERSON_ID
                  AND AssignmentPEO.PERIOD_OF_SERVICE_ID                                                 = PeriodOfServicePEO.PERIOD_OF_SERVICE_ID
                  AND PeriodOfServicePEO.PRIMARY_FLAG                                                    = 'Y'
                  AND NVL(PeriodOfServicePEO.ACTUAL_TERMINATION_DATE,TO_DATE('31-12-4712','DD-MM-YYYY')) =
                  (
                    SELECT
                      MAX(NVL(PersonWR1.ACTUAL_TERMINATION_DATE,TO_DATE('31-12-4712','DD-MM-YYYY')))
                    FROM
                      PER_PERIODS_OF_SERVICE PersonWR1
                    WHERE
                      PersonWR1.PERSON_ID        = PeriodOfServicePEO.PERSON_ID
                      AND PersonWR1.PRIMARY_FLAG = 'Y'
                  )
                  AND AssignmentPEO.PERIOD_OF_SERVICE_ID    = PeriodOfServicePEO.PERIOD_OF_SERVICE_ID
                  AND AssignmentPEO.PERSON_ID               = PeriodOfServicePEO.PERSON_ID
                  AND AssignmentPEO.PRIMARY_FLAG            = 'Y'
                  AND AssignmentPEO.EFFECTIVE_LATEST_CHANGE = 'Y'
                  AND AssignmentPEO.ASSIGNMENT_TYPE IN ('E'
                                                      , 'C'
                                                      , 'N'
                                                      , 'P' )
                  AND AssignmentPEO.ASSIGNMENT_ID = AssignmentSupervisorPEO.ASSIGNMENT_ID(+)
                  AND
                  (
                    'LINE_MANAGER'
                  )
                  = AssignmentSupervisorPEO.MANAGER_TYPE(+)
                  AND TRUNC(sysdate) BETWEEN PersonNamePEO.EFFECTIVE_START_DATE AND PersonNamePEO.EFFECTIVE_END_DATE
                  AND TRUNC(sysdate) BETWEEN PersonDetailsPEO.EFFECTIVE_START_DATE AND PersonDetailsPEO.EFFECTIVE_END_DATE
                  AND TRUNC(sysdate) BETWEEN AssignmentPEO.EFFECTIVE_START_DATE AND AssignmentPEO.EFFECTIVE_END_DATE
                  AND TRUNC(sysdate) BETWEEN AssignmentSupervisorPEO.EFFECTIVE_START_DATE(+) AND AssignmentSupervisorPEO.EFFECTIVE_END_DATE(+)
           