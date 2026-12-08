-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 925.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       HQR.ANSWER_TEXT  RES_ANSWER_TEXT
     , HQRR.ATTEMPT_NUM RES_ATTEMPT_NUM
     , HQR.QSTNR_QUESTION_ID
     , HQRR.QSTNR_RESPONSE_ID
     , HQRR.QSTNR_PARTICIPANT_ID
     , ans.ANSWER_TYPE          ANS_ANSWER_TYPE
     , ans.ANSWER_TEXT          ANS_ANSWER_TEXT
FROM   hrq_qstn_responses       HQR
     , hrq_qstnr_responses      HQRR
     , HRQ_ALL_QSTN_RESPONSES_V ANS
where  1                      =1

and    HQR.QSTNR_RESPONSE_ID  = HQRR.QSTNR_RESPONSE_ID
AND    HQRR.QSTNR_RESPONSE_ID = 300000199073981
AND    HQR.QSTNR_QUESTION_ID  = 300000198858996
------------
Select
       ANS.*
from   IRC_CANDIDATES             IC
     , IRC_SUBMISSIONS            IRS
     , HRQ_QSTNR_PARTICIPANTS     HRP
     , HRQ_QSTNR_PCPT_RESPONSES_V HRPQ
     , HRQ_QUESTIONS_VL           HRQVL
     , HRQ_ALL_QSTN_RESPONSES_V   ANS
Where  IC.person_id = IRS.person_id
       -- AND    IRS.SUB_ID_CHAR       = HRP.SUBJECT_ID
and    HRP.PARTICIPANT_ID    = HRPQ.PARTICIPANT_ID
and    HRPQ.QUESTION_CODE    = HRQVL.QUESTION_CODE
and    HRPQ.QSTN_RESPONSE_ID = ANS.QSTN_RESPONSE_ID
and    IC.person_id          = 300000199041373