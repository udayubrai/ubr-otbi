-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_BALANCES, GL_CODE_COMBINATIONS, GL_LEDGERS
-- PARAMS  : :P_ACCT, :P_COMPANY, :P_CURRENCY_CODE, :P_LEGDER, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 748.sql (last saved 2026-11-25)
-- FAMILY  : F017 (master)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   			GL Subledger Summary Report  				                      	 |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|-----------------------|-------------------|------------------------------------------------------- |
| 12 May 2026    		| Uday Bhasker      | Creation of the report as per the initial discussion	 |
*===================================================================================================*
*/
SELECT
         *
FROM     (
                SELECT
                       (
                              select
                                     sum(A.begin_balance_dr - A.begin_balance_cr)
                              from   GL_BALANCES A
                              where  1                     =1
                              and    A.currency_code       = :P_CURRENCY_CODE
                              and    A.CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID
                              and    A.PERIOD_NAME         = :P_Period
                              and    A.LEDGER_ID           =GL.LEDGER_ID ) Begin_Balances
                     , (
                              select
                                     sum((a.begin_balance_dr - a.begin_balance_cr) + (a.period_net_dr - a.period_net_cr))
                              from   GL_BALANCES A
                              where  1                     =1
                              and    A.currency_code       = :P_CURRENCY_CODE
                              and    A.CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID
                              and    A.PERIOD_NAME         = :P_Period
                              and    A.LEDGER_ID           = GL.LEDGER_ID ) End_bal
                     , (
                              select
                                     sum( (a.period_net_dr - a.period_net_cr))
                              from   GL_BALANCES A
                              where  1                     =1
                              and    A.currency_code       = :P_CURRENCY_CODE
                              and    A.CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID
                              and    A.PERIOD_NAME =:P_Period
                              and    A.LEDGER_ID =GL.LEDGER_ID ) Period_net
                     , ( Gcc.SEGMENT1
                       ||'.'
                       ||Gcc.SEGMENT2
                       ||'.'
                       ||Gcc.SEGMENT3
                       ||'.'
                       ||Gcc.SEGMENT4
                       ||'.'
                       ||Gcc.SEGMENT5
                       ||'.'
                       ||Gcc.SEGMENT6
                       ||'.'
                       ||Gcc.SEGMENT7
                       ||'.'
                       ||Gcc.SEGMENT8
                       ||'.'
                       ||Gcc.SEGMENT9)                                                                   AS FUSION_SEGS
                     , Gcc.SEGMENT4                                                                      AS Account
                     , gl_flexfields_pkg.Get_description_sql (gcc.chart_of_accounts_id, 4, gcc.segment4) AS ACCOUNT_DESC
                     , Gcc.SEGMENT7                                                                      AS INTERCOMPANY
                     , gl_flexfields_pkg.Get_description_sql (gcc.chart_of_accounts_id, 7, gcc.segment7) AS INTERCOMPANY_DESC
                       ------------
                     , GL.name              AS Ledger_Name
                     , GLB.Period_Name      AS PERIOD_NAME
                     , NULL                 AS Acc_TYPE-- Lookup has to be created for Account type and map with the account segment.
                     , NULL                 AS TP_TYPE -- Lookup has to be created for Trading Partner and map with the Company segment.
                FROM   Gl_Code_Combinations Gcc
                     , Gl_Ledgers           Gl
                     , Gl_Balances          GLB
                       -- , Gl_Period_Statuses   Gps
                WHERE  1                       =1
                AND    Glb.Code_Combination_Id =Gcc.Code_Combination_Id
                AND    Glb.Ledger_Id           =Gl.Ledger_Id
                       -- AND    Gps.Period_Type         = Glb.Period_Type
                       -- AND    Gps.Period_Num          = Glb.Period_Num
                       -- AND    Gps.Period_Name =:P_Period
                AND    (
                         (
                           Gcc.Segment1 ) IN (:P_Company)
                         OR COALESCE (:P_Company,NULL) IS NULL )
                
                AND    (
                         (
                           Gcc.Segment4 ) IN (:P_Acct)
                         OR COALESCE (:P_Acct,NULL) IS NULL )
                
                AND    GL.name = :P_Legder
                AND    GLB.CURRENCY_CODE=:P_CURRENCY_CODE
                AND    GLB.Period_Name = :P_Period )
where    Period_net !=0
order by FUSION_SEGS