-- ============================================================
-- REPORT  : Accounting (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : AR_REF_ACCOUNTS_ALL, FND_LOOKUP_VALUES, FND_SETID_SETS_VL, GL_CODE_COMBINATIONS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1108.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- =====================================================================================
-- Purpose : Retrieves the active watermark/logo tag for each customer account by
--           deriving the company from the receivables reference account and
--           matching the company description to the XX_LE_LOGO_MAP lookup.
-- =====================================================================================
-- Change History:
-- Ver   Date           Author        Description
--   --------       -------        -------------------------------
-- 1    09/29/26        Uday        Stamp a watermark on report output
-- =====================================================================================
WITH ACCount AS
     (
            SELECT
                   CustomerAccount.CUST_ACCOUNT_ID    AS CUST_ACCT_ID
                 , CustomerAccount.PARTY_ID           AS ACCOUNT_PARTY_ID
                 , CustomerAccount.STATUS             AS ACCOUNT_STATUS
                 , CustomerAccountSiteUse.SITE_USE_ID AS SITE_USE_ID
                 , CustomerAccountSite.SET_ID         AS CustomerAccountSite_SET_ID
                   ----
            FROM   HZ_CUST_ACCOUNTS       CustomerAccount
                 , HZ_CUST_ACCT_SITES_ALL CustomerAccountSite
                 , FND_SETID_SETS_VL      SetIdSet
                 , HZ_CUST_SITE_USES_ALL  CustomerAccountSiteUse
                 , HZ_PARTIES             HP
            WHERE  CustomerAccount.CUST_ACCOUNT_ID       = CustomerAccountSite.CUST_ACCOUNT_ID(     +)
            AND    CustomerAccountSite.SET_ID            = SetIdSet.SET_ID(                         +)
            AND    CustomerAccountSite.CUST_ACCT_SITE_ID = CustomerAccountSiteUse.CUST_ACCT_SITE_ID(+)
            AND    CustomerAccount.PARTY_ID              = hp.PARTY_ID )
   , Ref_Acct AS
     (
            SELECT
                   ReferenceAccount.SOURCE_REF_ACCOUNT_ID
                 , ReferenceAccount.SOURCE_REF_TABLE
                 , ReferenceAccount.BU_ID AS REF_ACCT_BU_ID
                 , CodeCombinationRec.CODE_COMBINATION_ID
                 , CodeCombinationRec.SEGMENT1                                                                                    AS Company
                 , gl_flexfields_pkg.get_description_sql(CodeCombinationRec.chart_of_accounts_id, 1, CodeCombinationRec.segment1) AS company_desc
            FROM   AR_REF_ACCOUNTS_ALL                                                                                            ReferenceAccount
                 , GL_CODE_COMBINATIONS                                                                                           CodeCombinationRec
            WHERE  ReferenceAccount.REC_CCID = CodeCombinationRec.CODE_COMBINATION_ID )
   , Ref_Acc_Company AS
     (
                     SELECT DISTINCT
                                     ACCount.CUST_ACCT_ID
                                   , Ref_Acct.Company
                                   , Ref_Acct.company_desc
                     FROM            ACCount
                                   , Ref_Acct
                     WHERE           ACCount.SITE_USE_ID = Ref_Acct.SOURCE_REF_ACCOUNT_ID)
SELECT
       flv.tag
     , rac.CUST_ACCT_ID
FROM   Ref_Acc_Company   RAC
     , fnd_lookup_values flv
WHERE  1                =1
AND    flv.description  = RAC.company_desc
AND    flv.lookup_type  = 'XX_LE_LOGO_MAP'
AND    flv.enabled_flag = 'Y'
AND    SYSDATE BETWEEN NVL(flv.start_date_active,SYSDATE-1) AND NVL(flv.end_date_active,SYSDATE+1)