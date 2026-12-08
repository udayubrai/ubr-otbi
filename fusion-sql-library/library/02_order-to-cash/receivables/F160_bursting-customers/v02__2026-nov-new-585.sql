-- ============================================================
-- REPORT  : Bursting Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, IEX_DUNNINGS, IEX_QUESTIONNAIRE_ITEMS
-- PARAMS  : :P_DRAFT_MODE, :P_EMAIL
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 585.sql (last saved 2026-11-25)
-- FAMILY  : F160 (variant)
-- TAGS    : bursting, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       ied.dunning_id KEY
     , ied.letter_name TEMPLATE
     , 'RTF' TEMPLATE_FORMAT
     , ied.locale LOCALE
     , 'PDF' OUTPUT_FORMAT
     , decode(:p_draft_mode
            , 'Y', decode(:p_email
                        , null, ied.dunning_method
                        , 'EMAIL')
            , ied.dunning_method) DEL_CHANNEL
     ,
       CASE
       WHEN
         ied.letter_name = 'Final Demand Letter'
       THEN
         'user@example.com'
       ELSE
         decode(:p_draft_mode
              , 'Y', decode(:p_email
                          , null, decode(ied.dunning_method
                                       , 'EMAIL',ied.contact_destination)
                          , :p_email)
              , decode(ied.dunning_method
                     , 'EMAIL',ied.contact_destination))
       END PARAMETER1
     , decode(:p_draft_mode
            , 'Y', decode(:p_email
                        , null, decode(ied.dunning_method
                                     , 'FAX',ied.contact_destination)
                        , null)
            , decode(ied.dunning_method
                   , 'FAX',ied.contact_destination)) PARAMETER2
     , decode(:p_draft_mode
            , 'Y', decode(:p_email
                        , null, decode(ied.dunning_method
                                     , 'EMAIL',(
                                              SELECT
                                                     questionnaire_varchar_value
                                              FROM   iex_questionnaire_items
                                              WHERE  questionnaire_code = 'DEFAULT_EMAIL_ADDRESS'
                                              AND    set_id = 0))
                        , (
                                 SELECT
                                        questionnaire_varchar_value
                                 FROM   iex_questionnaire_items
                                 WHERE  questionnaire_code = 'DEFAULT_EMAIL_ADDRESS'
                                 AND    set_id = 0))
            , decode(ied.dunning_method
                   , 'EMAIL',(
                            SELECT
                                   questionnaire_varchar_value
                            FROM   iex_questionnaire_items
                            WHERE  questionnaire_code = 'DEFAULT_EMAIL_ADDRESS'
                            AND    set_id = 0))) PARAMETER3
       /*   , decode(:p_draft_mode
       , 'Y', decode(:p_email
       , null, decode(ied.dunning_method
       , 'EMAIL',iex_dunning.dunning_letter_subject(ied.locale))
       , iex_dunning.dunning_letter_subject(ied.locale))
       , decode(ied.dunning_method
       , 'EMAIL',iex_dunning.dunning_letter_subject(ied.locale))) PARAMETER4 */
     , decode(:p_draft_mode
            , 'Y', decode(:p_email
                        , null, decode(ied.dunning_method
                                     , 'EMAIL','Dunning Letter - '
                                       ||HCA.ACCOUNT_NAME)
                        , 'Dunning Letter - '
                          ||HCA.ACCOUNT_NAME)
            , decode(ied.dunning_method
                   , 'EMAIL','Dunning Letter - '
                     ||HCA.ACCOUNT_NAME)) PARAMETER4
     , decode(:p_draft_mode
            , 'Y', decode(:p_email
                        , null, decode(ied.dunning_method
                                     , 'EMAIL', nvl(emailBody.questionnaire_varchar_value, iex_dunning.dunning_letter_body(ied.locale)) )
                        , nvl(emailBody.questionnaire_varchar_value, iex_dunning.dunning_letter_body(ied.locale)))
            , decode(ied.dunning_method
                   , 'EMAIL', nvl(emailBody.questionnaire_varchar_value, iex_dunning.dunning_letter_body(ied.locale)))) PARAMETER5
     , decode(:p_draft_mode
            , 'Y', decode(:p_email
                        , null, decode(ied.dunning_method
                                     , 'EMAIL','true')
                        , 'true')
            , decode(ied.dunning_method
                   , 'EMAIL','true')) PARAMETER6
     , decode(:p_draft_mode
            , 'Y', decode(:p_email
                        , null, decode(ied.dunning_method
                                     , 'EMAIL',(
                                              SELECT
                                                     questionnaire_varchar_value
                                              FROM   iex_questionnaire_items
                                              WHERE  questionnaire_code = 'DEFAULT_EMAIL_ADDRESS'
                                              AND    set_id = 0))
                        , (
                                 SELECT
                                        questionnaire_varchar_value
                                 FROM   iex_questionnaire_items
                                 WHERE  questionnaire_code = 'DEFAULT_EMAIL_ADDRESS'
                                 AND    set_id = 0))
            , decode(ied.dunning_method
                   , 'EMAIL',(
                            SELECT
                                   questionnaire_varchar_value
                            FROM   iex_questionnaire_items
                            WHERE  questionnaire_code = 'DEFAULT_EMAIL_ADDRESS'
                            AND    set_id = 0))) PARAMETER7
     ,
       CASE
       when
         BusinessUnit.BU_NAME in ('US Parking Solutions'
                                , 'CA Parking Solutions')
       then
         'user@example.com,user@example.com'
       else
         ''
       END PARAMETER8
FROM   iex_dunnings ied
     , iex_questionnaire_items emailBody
     , FUN_ALL_BUSINESS_UNITS_V BusinessUnit
     , hz_cust_accounts HCA
where  ied.letter_name = emailBody.questionnaire_code(+)
and    emailBody.questionnaire_date_value(+) = TO_DATE('01/01/2020','DD/MM/YYYY')
and    emailBody.questionnaire_number_value(+) = -1
and    emailbody.set_id(+) = 0
AND    ied.BU_ID =BusinessUnit.BU_ID(+)
AND    ied.CUST_ACCOUNT_ID= hca.CUST_ACCOUNT_ID(+)