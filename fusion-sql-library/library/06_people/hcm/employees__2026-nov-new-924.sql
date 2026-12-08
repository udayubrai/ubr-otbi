-- ============================================================
-- REPORT  : Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : PER_ALL_PEOPLE_F, PER_ALLOCATED_CHECKLISTS_VL, PER_ALLOCATED_TASKS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 924.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       allocated_task_id
     , question_code
     , question_text
     , person_id
     , questionnaire_code
     , nvl(answer_text, answer_multi) answer_text
FROM   (
              SELECT
                     hrqq.questionnaire_code
                   , pac.person_id
                   , allocated_task_id
                   , hqv.question_code
                   , hqv.question_text
                   , hprv.answer_text
                   , (
                            SELECT
                                   hqat.long_text
                            FROM   hrq_qstn_answers_vl hqat
                            WHERE  hprv.answer_list IS NOT NULL
                            AND    regexp_substr(hprv.answer_list, '[^,;]+', 1) = hqat.qstn_answer_id ) answer_multi
                     -----
              FROM   per_allocated_checklists_vl pac
                   , PER_ALLOCATED_TASKS_VL      pat
                   , hrq_ptcpnt_responses_v      hprv
                   , hrq_qstnr_all_qstns_v       hqaqv
                   , hrq_questions_vl            hqv
                   , hrq_questionnaires_vl       hrqq
                   , per_all_people_f            papf
              WHERE  pac.allocated_checklist_id = pat.allocated_checklist_id
              and    pac.CHECKLIST_NAME         = 'Preboarding Journey'
              AND    pat.questionnaire_id       = hprv.questionnaire_id
              AND    pat.document_entity_id     = hprv.participant_id
              and    pat.TASK_NAME              = 'Outside Interest Activities'
              AND    hqaqv.qstnr_question_id    = hprv.qstnr_question_id
              AND    hqv.question_id            = hqaqv.question_id
              AND    hrqq.questionnaire_id      = hqaqv.questionnaire_id
              AND    pac.person_id              = papf.person_id
              AND    papf.person_number         = '600882'
    )