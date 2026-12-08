-- ============================================================
-- REPORT  : Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 744.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct
                segment1
from            GL_CODE_COMBINATIONS
where           segment1 in ('101'
                           , '102'
                           , '103'
                           , '104'
                           , '105'
                           , '131'
                           , '132'
                           , '150'
                           , '151'
                           , '152'
                           , '153'
                           , '154'
                           , '186'
                           , '187'
                           , '161'
                           , '163'
                           , '164'
                           , '165'
                           , '302'
                           , '303'
                           , '304'
                           , '305'
                           , '306'
                           , '307'
                           , '308'
                           , '331'
                           , '341'
                           , '342'
                           , '361'
                           , '371'
                           , '381'
                           , '391'
                           , '392'
                           , '395'
                           , '501'
                           , '502'
                           , '503'
                           , '504'
                           , '531'
                           , '899'
                           , '901'
                           , '902'
                           , '903')
order by segment1