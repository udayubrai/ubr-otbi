-- ============================================================
-- REPORT  : Employees Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_LOOKUPS, FND_CURRENCIES, HZ_CUST_ACCOUNTS, PER_PERSON_NAMES_F, PER_USERS, RA_CUST_TRX_TYPES_ALL
-- PARAMS  : :P_CUST_NUM, :P_DSO, :P_INVOICE_CURRENCY_CODE, :P_PARTY_NAME, :P_RANGE, :P_TRANS_TYPE, :P_TRX_CL, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 380.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        to_char(sysdate,'MM/DD/YY') rundate
        , to_char(sysdate,'HH24:MI:SS') runtime
        , :xdo_user_name username
        , (
                Select
                        PPF.DISPLAY_NAME
                From
                        PER_PERSON_NAMES_F PPF
                        , PER_USERS PU
                WHERE
                        PU.PERSON_ID    = PPF.PERSON_ID
                AND     UPPER(USERNAME) = UPPER(:xdo_user_name)
                AND     ROWNUM          < 2 ) AS name
        ,NVL(
        (
                SELECT
                        LISTAGG(distinct AR.MEANING, ',') WITHIN GROUP (ORDER BY AR.MEANING)
                FROM
                        AR_LOOKUPS AR
                WHERE
                        AR.LOOKUP_TYPE = 'INV/CM'
                AND     LOOKUP_CODE in ('INV'
                                       ,'CM'
                                       , 'DM')
                AND     (
                                AR.MEANING IN (:P_TRX_CL ) )),'ALL') P_TRX_CL
        , NVL(
        (
                select
                        LISTAGG(distinct HC.Account_number, ',' ON OVERFLOW TRUNCATE '~~~') WITHIN GROUP (ORDER BY HC.Account_number)
                from
                        hz_cust_accounts HC
                where
                        1=1
                AND     (
                                hc.account_number IN (:P_CUST_NUM ) ) ),'ALL') P_Cust_Num
        , NVL(
        (
                select
                        LISTAGG(distinct HC.ACCOUNT_NAME , ',' ON OVERFLOW TRUNCATE '~~~') WITHIN GROUP (ORDER BY HC.ACCOUNT_NAME )
                from
                        hz_cust_accounts HC
                where
                        1=1
                AND     (
                                hc.ACCOUNT_NAME IN (:P_Party_Name ) ) ),'ALL') P_Party_Name
        , NVL(
        (
                Select
                        LISTAGG(distinct rctt.name, ',') WITHIN GROUP (ORDER BY rctt.name)
                from
                        RA_CUST_TRX_TYPES_ALL rctt
                        , AR_LOOKUPS ar
                where
                        1=1
                and     rctt.name in (:P_TRANS_TYPE)),'ALL') P_TRANS_TYPE
        , NVL(
        (
                SELECT
                        LISTAGG(distinct CURRENCY_CODE, ',') WITHIN GROUP (ORDER BY CURRENCY_CODE)
                FROM
                        fnd_currencies
                where
                        1=1
                AND     CURRENCY_CODE IN (:P_invoice_currency_code)),'ALL') P_Currency
				
				, (select case when (:P_Range)=2 then 'Quarterly' else 'Yearly' end P_Range from Dual) P_Range
				, (select case when (:P_DSO)='Y' then 'Yes' else 'No' end P_DSO from Dual) P_DSO
				
from
        dual