-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 724.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
case
        when parent_question.QUESTION_TYPE = 'INPUT_BOX'
          then
          case
            when D1.c14 in ('MULTIPLE_LINE_TEXT'
                          , 'SINGLE_LINE_TEXT'
                          , 'URL')
              then D1.c15
            when D1.c14 = 'DATE'
              then cast(D1.c16 as CHARACTER ( 1000 ) )
            when D1.c14 = 'DATE_AND_TIME'
              then cast(D1.c17 as CHARACTER ( 1000 ) )
            when D1.c14 = 'NUMBER'
              then cast(D1.c18 as CHARACTER ( 1000 ) )
          end
        when D1.c7 in ('MCMS'
                     , 'MCSS')
          then
          case
            when D1.QUESTION_TYPE = 'UNSPECIFIED_AGENCY'
              then D1.ACC_RESPONSE_TEXT
              else D1.c9
          end
      end