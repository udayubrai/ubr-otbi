-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 911.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       *
from   hrq_qstn_responses
where  LAST_UPDATED_BY   = 'user@example.com'
AND    QSTNR_RESPONSE_ID = 300000199073981
and    QSTN_RESPONSE_ID  = 300000199073989
AND    QSTNR_QUESTION_ID = 300000198858996
and    PARTICIPANT_ID    =300000198917343
and    PERSON_ID         =300000199041373
-----------
SELECT
       HQR.ANSWER_TEXT
     , HQRR.ATTEMPT_NUM
     , HQR.QSTNR_QUESTION_ID
     , HQRR.QSTNR_RESPONSE_ID
FROM   hrq_qstn_responses  HQR
     , hrq_qstnr_responses HQRR
where  1                      =1
and    HQR.QSTNR_RESPONSE_ID  = HQRR.QSTNR_RESPONSE_ID
AND    HQRR.QSTNR_RESPONSE_ID = 300000199073981
AND    HQR.QSTNR_QUESTION_ID  = 300000198858996
------------
select
       icand.CANDIDATE_NUMBER
     , icand.OBJECT_STATUS
     , icand.PERSON_ID
	 , icand.candidate_id
FROM   irc_candidates icand
, irc_submissions       isub
where  icand.Person_ID=300000199041373
AND      icand.person_id     = isub.person_id