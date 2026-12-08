-- ============================================================
-- REPORT  : Requisitions (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ALL_ORGANIZATION_UNITS_F
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 908.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : requisitions
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       isc.submission_id
     , hqr.questionnaire_response_id
     , hqr.participant_id
     , hqr.status
FROM   irc_submissions     isc
     , hrq_qstnr_responses hqr
WHERE  isc.person_id      = hqr.subject_id
AND    isc.requisition_id = 300000199073013
AND    isc.person_id      = 300000199041373




---------------
Select * From HRT_CONTENT_TYPES_TL
 
--Select * from HRT_RATING_LEVELS_B
 
--Select * from HRT_RATING_LEVELS_TL
 
--Select * from HRT_PROFILE_ITEMS where content_type_id = 109
 
 
--select * from IRC_REQUISITIONS_B where geography_id = 300000197600511
 
select * from per_locations where internal_location_code = '5331420'
 
SELECT X.*
 
FROM IRC_GEO_HIER_NODES_IDEN X
 
WHERE
 
X.GEOGRAPHY_NODE_ID IN(SELECT Y.GEOGRAPHY_NODE_ID FROM IRC_REQUISITIONS_B Y)
 
select * from IRC_STATES_B where type_code = 'REQUISITION'..
 
 
select * FROM IRC_BC_REQ_SP_ASSGMNTS
 
--select * from HRQ_QUESTIONNAIRES_TL where NAME = 'External Prescreening Questionnaire --- 1'
 
select * from HRQ_QUESTIONS_B where question_code = 'DQ_01A'
 
 
select * from HR_ALL_ORGANIZATION_UNITs_F
 
select * from HRQ_QUESTIONNAIRES_B where questionnaire_code like 'ARE_HM_QUICK_FEEDBACK'
 
 
EXTERNAL-1715365556752-1
 
 
--Select * from HRQ_QUESTIONNAIRES_TL where NAME like 'External%'
 
--Select * from HRQ_QUESTIONNAIRES_B where QUESTIONNAIRE_ID = 300000025559148
 
--Select * from HRQ_QSTNR_SECTIONS_B where QUESTIONNAIRE_ID = 300000025559148
 
--Select * from HRQ_QUESTIONNAIRES_B where QUESTIONNAIRE_ID = 300000025559148
 
--Select * from HRQ_QSTNR_RESPONSES
 
select * from IRC_SUBMISSIONS
 
select * from IRC_CANDIDATES where
 
Candidate - CAN465936777
Questionnaire_id = 300000025559148
Questionnaire code - EXTERNAL-1715365556752-1
question_code = 'DQ_01A'
QUESTIONNAIRE_CODE='EXTERNAL-1715365556752-1'
Main candidate table - IRC_CANDIDATES
 
 
Person_ID=300000199041373 (FROM IRC_CANDIDATES)
Submission_ID=300000199073917 ( from IRC_SUBMISSIONS)

