-- ============================================================
-- REPORT  : Aging Trial Balance (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 22.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : aging, trial-balance
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
argument1	300000470319319	
argument2	null	
argument3	null	
argument4	null	
argument5	300000470129769	
argument6	Invoice Type	
argument7	N	
argument8	N	
argument9	null	
argument10	null	
argument11	null
argument12	null	
argument13	Monthly Aging Periods	
argument14	null	
argument15	null	
argument16	null

argument1 = 300000470319319; argument5 = 300000470129769; argument6 = Invoice Type; argument7 = N; argument8 = N; argument13 = Monthly Aging Periods;

Coonection: Oracle Financial ERP

Oracle AP ERP 

argument1 = 300000470129769; argument2 = 300000470319319; argument3 = $END_PERIODKEY[yyyy-MM-dd]$; argument5 = 2001; argument6 = 300000478598891; argument7 = N; argument8 = N; argument9 = 300000470129772; 

argument1 = 300000470129772; argument2 = 300000470319371; argument3 = $END_PERIODKEY[yyyy-MM-dd]$; argument5 = 2001; argument6 = 300000478922073; argument7 = N; argument8 = N; argument9 = 300000470129772;

/oracle/apps/ess/financials/payables/shared/
TrialBalanceReport

REGEXP_SUBSTR(UD3,'[^.]+',2,3)

CASE
WHEN UD2x = 'IGNORE' THEN 'IGNORE'Z
WHEN UD3x = 'IGNORE' THEN 'IGNORE'
ELSE UD2X||'-'||UD3X||'-'||'ALL'
END,
VALID_FLAG=
CASE
WHEN UD2x = 'IGNORE' THEN 'I'
ELSE 'Y'
END

<P_LEDGER_ID-300000470129772
<P_BUSINESS_UNIT_ID-300000470319371
<P_AS_OF_DATE-2024-03-31T00:00:00.000+00:00</P_AS_OF_DATE>
<P_COA_ID-2001
<P_ACCOUNT300000478922073</P_ACCOUNT>
<P_NEGATIVE_BAL_ONLY>N</P_NEGATIVE_BAL_ONLY>
<P_FUTURE_DATED_PMT>N</P_FUTURE_DATED_PMT>
<P_DEFAULT_LEDGER_ID> 300000470129772