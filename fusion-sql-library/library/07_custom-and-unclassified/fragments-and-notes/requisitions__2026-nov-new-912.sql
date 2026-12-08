-- ============================================================
-- REPORT  : Requisitions (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 912.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : requisitions
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select
       ANS.*
from   IRC_CANDIDATES             IC
     , IRC_SUBMISSIONS            IRS
     , HRQ_QSTNR_PARTICIPANTS     HRP
     , HRQ_QSTNR_PCPT_RESPONSES_V HRPQ
     , HRQ_QUESTIONS_VL           HRQVL
     , HRQ_ALL_QSTN_RESPONSES_V   ANS
Where  IC.person_id          = IRS.person_id
AND    IRS.SUB_ID_CHAR       = HRP.SUBJECT_ID
and    HRP.PARTICIPANT_ID    = HRPQ.PARTICIPANT_ID
and    HRPQ.QUESTION_CODE    = HRQVL.QUESTION_CODE
and    HRPQ.QSTN_RESPONSE_ID = ANS.QSTN_RESPONSE_ID
and    IC.person_id          = 300000199041373
---------------
Select
       irc_submissions.SUBMISSION_ID
     , irc_candidates.CANDIDATE_NUMBER
     , hrq_ptcpnt_questions_V.QUESTION_CODE
     , hrq_ptcpnt_questions_V.QUESTION_TEXT
     , hrq_ptcpnt_responses_V.ANSWER_TEXT
     , hrq_ptcpnt_questions_V.QUESTION_TYPE
     , HRQ_PTCPNT_RESPONSES_V.ANSWER_LIST
     , HRQ_QSTN_RESPONSE_LIST_V.DESCRIPTION
     , irc_submissions.SUBM_LAST_MODIFIED_DATE
from   irc_candidates
     , irc_submissions
     , irc_requisitions_b
     , IRC_IM_REQ_QSTNRS
     , hrq_ptcpnt_responses_V
     , hrq_ptcpnt_questions_V
     , HRQ_QSTN_RESPONSE_LIST_V
where  irc_submissions.SUBMISSION_ID           =300000199073917
-- and    HRQ_PTCPNT_RESPONSES_V.SUBSCRIBER_ID    =4
and    irc_candidates.PERSON_ID                =irc_submissions.PERSON_ID
and    IRC_SUBMISSIONS.REQUISITION_ID          =irc_requisitions_b.REQUISITION_ID
and    irc_requisitions_b.REQUISITION_ID       =IRC_IM_REQ_QSTNRS.REQUISITION_ID
and    IRC_IM_REQ_QSTNRS.QUESTIONNAIRE_ID      =hrq_ptcpnt_responses_V.questionnaire_ID
and    hrq_ptcpnt_questions_V.QSTNR_QUESTION_ID=hrq_ptcpnt_responses_V.QSTNR_QUESTION_ID
and    HRQ_QSTN_RESPONSE_LIST_V.ANSWER_ID      =HRQ_PTCPNT_RESPONSES_V.QSTN_ANSWER_ID