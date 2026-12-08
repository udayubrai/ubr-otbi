-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 909.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         -- Candidate
         cand.person_id AS candidate_person_id
       , cand.candidate_number
       
         -- Questionnaire
         -- , qnr.questionnaire_id
       -- , qnr.questionnaire_code
       -- , qnr.qstnr_version_num
       -- , qnr.status AS questionnaire_status
       ,
         -- Question (association row within the questionnaire)
         qq.qstnr_question_id
       , qq.question_id
       , qq.qstn_version_num
       , qq.seq_num   AS question_seq_num
       , qq.mandatory AS question_mandatory
       ,
         -- Response header (participant's attempt)
         qr.qstnr_response_id
       , qr.qstnr_participant_id
       , qr.attempt_num
       , qr.status AS response_status
       , qr.submitted_date_time
       , qr.total_score
       , qr.latest_attempt_flag
       ,
         -- Response detail (answer given to a specific question)
         qsr.qstn_response_id
       , qsr.sub_question_id
       , qsr.qstn_answer_id
       , qsr.answer_text
       , qsr.answer_list
       , qsr.answer_clob
       , qsr.score AS response_score
       , qsr.answer_comments
       ,
         -- Answer master (score/weight definition for the selected answer)
         -- ans.qstnr_answer_id
       -- , ans.answer_id
       -- , ans.score AS answer_master_score
       -- , ans.rating_level_id
FROM     irc_candidates         cand
       , hrq_qstnr_participants qp
       , hrq_qstnr_responses    qr
       , hrq_qstn_responses     qsr
       -- , hrq_qstnr_answers      ans
       , hrq_qstnr_questions    qq
       -- , hrq_questionnaires_b   qnr
WHERE
         -- Candidate -> Participant
         -- NOTE: Not a documented FK in the Oracle data dictionary.
         -- HRQ_QSTNR_PARTICIPANTS.PARTICIPANT_ID is populated by the subscriber
         -- application (Recruiting) with the candidate's PERSON_ID.
         -- Verify against your instance before relying on this in production.
         qp.participant_id(+) = cand.person_id
         -- Participant -> Response header
AND      qr.qstnr_participant_id(+) = qp.participant_id
         -- Response header -> Response detail (answer per question)
AND      qsr.qstnr_response_id(+) = qr.qstnr_response_id
         -- Response detail -> Answer master (score/weight for chosen answer)
AND      ans.qstnr_answer_id(+) = qsr.qstn_answer_id
         -- Response detail -> Questionnaire question (which question this answers)
AND      qq.qstnr_question_id(+) = qsr.qstnr_question_id
         -- Questionnaire question -> Questionnaire header
-- AND      qnr.questionnaire_id( +) = qp.questionnaire_id -- see note below
-- AND      qnr.business_group_id(+) = qq.business_group_id
