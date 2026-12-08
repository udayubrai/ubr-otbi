-- ============================================================
-- REPORT  : Requisitions Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 910.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : requisitions, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         papf.person_number      AS candidate_number
       , pnf.display_name        AS candidate_name
       , irj.requisition_number  AS job_requisition_number
       , qtb.questionnaire_title AS questionnaire_name
       , qqt.question_text       AS question
       ,
         CASE
         WHEN
           qans.single_choice_answer IS NOT NULL
         THEN
           qans.single_choice_answer
         ELSE
           qresp.text_response
         END                   AS candidate_response
FROM     irc_candidates        icand
       , per_all_people_f      papf
       , per_person_names_f    pnf
       , irc_submissions       isub
       , irc_requisitions_b    irj
       , hrt_qa_responses      qresp
       , hrt_questionnaires_tl qtb
       , hrt_questions_tl      qqt
       , (
                SELECT
                       qlo.list_option_id
                     , qlo.option_text       AS single_choice_answer
                FROM   hrt_qstn_lbls_opts_tl qlo
                WHERE  qlo.language = USERENV('LANG') ) qans
WHERE    icand.person_id        = papf.person_id
AND      papf.person_id         = pnf.person_id
AND      pnf.name_type          = 'GLOBAL'
AND      icand.person_id     = isub.person_id
AND      isub.submission_id     = qresp.object_id
AND      qresp.object_type_code = 'IRC_SUBMISSIONS'
AND      qresp.questionnaire_id = qtb.questionnaire_id
AND      qresp.question_id      = qqt.question_id
AND      isub.requisition_id    = irj.requisition_id( +)
AND      qresp.list_option_id   = qans.list_option_id(+)
AND      papf.effective_start_date BETWEEN pnf.effective_start_date AND pnf.effective_end_date
AND      TRUNC(SYSDATE) BETWEEN papf.effective_start_date AND papf.effective_end_date
AND      qtb.language = USERENV('LANG')
AND      qqt.language = USERENV('LANG')
ORDER BY papf.person_number
       , qresp.questionnaire_id
       ,
    qresp.question_id