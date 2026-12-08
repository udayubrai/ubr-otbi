-- ============================================================
-- REPORT  : Journals Revenue (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_CATEGORIES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, GL_PERIODS, XLA_AE_LINES
-- PARAMS  : :FROM_ACCOUNT, :FROM_ACCT_DATE, :FROM_DEPARTMENT, :FROM_ENTITY, :FROM_FUTURE1, :FROM_FUTURE2, :FROM_INTERCO, :FROM_LOCATION, :FROM_SERVICE, :P_EXT_REF, :PERIOD_FROM, :PERIOD_TO, :TO_ACCOUNT, :TO_ACCT_DATE, :TO_DEPARTMENT, :TO_FUTURE1, :TO_FUTURE2, :TO_INTERCO, :TO_LOCATION, :TO_SERVICE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 739.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                1                                                                                 query
              , gcc.segment1                                                                      entity
              , gl_flexfields_pkg.Get_description_sql (gcc.chart_of_accounts_id, 1, gcc.segment1) entity_description
              , gcc.segment2                                                                      department
              , gl_flexfields_pkg.Get_description_sql (gcc.chart_of_accounts_id, 2, gcc.segment2) department_description
              , gcc.segment3                                                                      account
              , gl_flexfields_pkg.Get_description_sql (gcc.chart_of_accounts_id, 3, gcc.segment3) account_description
              , gcc.segment4                                                                      service_offering
              , gl_flexfields_pkg.Get_description_sql (gcc.chart_of_accounts_id, 4, gcc.segment4) service_description
              , gcc.segment5                                                                      location
              , gl_flexfields_pkg.Get_description_sql (gcc.chart_of_accounts_id, 5, gcc.segment5) location_description
              , gcc.segment6                                                                      intercompany
              , gl_flexfields_pkg.Get_description_sql (gcc.chart_of_accounts_id, 6, gcc.segment6) intercompany_description
              , gcc.segment7                                                                      future1
              , gcc.segment8                                                                      future2
              , gjs.user_je_source_name                                                           je_source
              , gjh.period_name                                                                   accounting_period
              , gp_jh.period_year
              , gjc.user_je_category_name category
              , gjb.name                  batch
              , gjh.name                  journal_name
              , Decode (gjb.status
                      , 'P', 'Posted'
                      , 'Unposted')                                batch_status
              , To_char (gjb.posted_date, 'MM/DD/YYYY hh24:mi:ss') posting_date
              , Decode(gjb.approval_status_code
                     , 'Z', 'Not Required'
                     , 'A', 'Approved'
                     , 'Not Approved')                                approval_status
              , Trim (gjl.description)                                line_description
              , Trim (gjh.description)                                journal_description
              , Nvl(gjl.currency_code, 'USD')                         entered_currency_code
              , gjl.entered_dr                                        entered_dr
              , gjl.entered_cr                                        entered_credit
              , Nvl (gjl.entered_dr, 0) - Nvl (gjl.entered_cr, 0)     entered_net
              , gl.currency_code                                      accounted_currency_code
              , gjl.accounted_dr                                      accounted_debit
              , gjl.accounted_cr                                      accounted_credit
              , Nvl (gjl.accounted_dr, 0) - Nvl (gjl.accounted_cr, 0) accounted_net
              , gl.name
              , To_char(gjh.default_effective_date, 'MM/DD/YYYY') accounting_date
              , TRIM(gjb.description)                             batch_desc
              , TRIM(gjl.je_line_num)                             je_line_num
              , decode(gjc.user_je_category_name
                     , 'External Revenue', (
                              select
                                     xal.description
                              from   xla_ae_lines         xal
                                   , gl_import_references gir
                              where  gjh.je_header_id  = gir.je_header_id
                              and    gjl.je_line_num   = gir.je_line_num
                              and    gir.gl_sl_link_id = xal.gl_sl_link_id
                              and    rownum            = 1)
                     , NULL) vendor_name
              , NULL         trx_number
              , NULL         trx_date
              , gjb.approver_employee_id
              , gjh.je_header_id
              , gjh.je_category
              , gjh.ACCRUAL_REV_EFFECTIVE_DATE   rev_effective_date
              , gjh.ACCRUAL_REV_PERIOD_NAME      rev_period_name
              , gjh.ACCRUAL_REV_STATUS           rev_status
              , gjh.ACCRUAL_REV_JE_HEADER_ID     rev_je_header_id
              , gjh.ACCRUAL_REV_CHANGE_SIGN_FLAG rev_method
              , gjh.accrual_rev_flag             rev_flag
              , gcc.code_combination_id
              , gjh.external_reference
FROM            gl_je_headers        gjh
              , gl_je_lines          gjl
              , gl_je_batches        gjb
              , gl_code_combinations gcc
              , gl_je_categories     gjc
              , gl_ledgers           gl
              , gl_periods           gp_jh
              , gl_periods           gp_from
              , gl_periods           gp_to
              , gl_je_sources        gjs
WHERE           1                       = 1
AND             gjs.je_source_name      = gjh.je_source
AND             gjh.je_header_id        = gjl.je_header_id
AND             gjh.period_name         = gp_jh.period_name
AND             gp_jh.period_set_name   = 'Calendar Year'
AND             gp_from.period_set_name = 'Calendar Year'
AND             gp_to.period_set_name   = 'Calendar Year'
AND             gp_from.period_name     = :PERIOD_FROM
AND             gp_to.period_name       = :PERIOD_TO
AND             gp_jh.start_date        > = gp_from.start_date
AND             gp_jh.end_date          < = gp_to.end_date
AND             gjh.je_batch_id         = gjb.je_batch_id
AND             gcc.code_combination_id = gjl.code_combination_id
AND             gl.ledger_id            = gjh.ledger_id
AND             gjh.je_category         = gjc.je_category_name
AND             gjb.status              = 'P'
AND             (
                  gcc.segment1 in decode(:From_Entity
                                       , 'All',gcc.segment1
                                       , :From_Entity)
                  or gcc.segment1 in (:From_Entity))
AND             gcc.segment2 BETWEEN Nvl(:From_Department, gcc.segment2) AND Nvl(:To_Department, gcc.segment2)
AND             gcc.segment3 BETWEEN Nvl(:From_Account, gcc.segment3) AND Nvl(:To_Account, gcc.segment3)
AND             gcc.segment4 BETWEEN Nvl(:From_Service, gcc.segment4) AND Nvl(:To_Service, gcc.segment4)
AND             gcc.segment5 BETWEEN Nvl(:From_Location, gcc.segment5) AND Nvl(:To_Location, gcc.segment5)
AND             gcc.segment6 BETWEEN Nvl(:From_Interco, gcc.segment6) AND Nvl(:To_Interco, gcc.segment6)
AND             gcc.segment7 BETWEEN Nvl(:From_Future1, gcc.segment7) AND Nvl(:To_Future1, gcc.segment7)
AND             gcc.segment8 BETWEEN Nvl(:From_Future2, gcc.segment8) AND Nvl(:To_Future2, gcc.segment8)
                -- AND    gl.name IN ('US USGAAP USD' )
-- AND             gjs.user_je_source_name         IN (:source)
AND             nvl(gjh.external_reference,' ') IN NVL(:P_Ext_Ref,nvl(gjh.external_reference,' '))
AND             nvl(gjh.default_effective_date,' ') between nvl(:From_Acct_Date,gjh.default_effective_date) and nvl(:To_Acct_Date,gjh.default_effective_date)
                --and gjb.name = 'Receivables A 1686170000002 1686169 N'