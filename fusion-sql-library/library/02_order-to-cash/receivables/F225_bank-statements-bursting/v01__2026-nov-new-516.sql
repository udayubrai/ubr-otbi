-- ============================================================
-- REPORT  : Bank Statements Bursting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_STATEMENT_DELIVERY, AR_STATEMENT_HEADERS, FND_SETID_SETS_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_PRINT_FLAG, :P_REQUEST_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 516.sql (last saved 2026-11-25)
-- FAMILY  : F225 (variant)
-- TAGS    : bank-statements, bursting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       stmt.statement_delivery_id KEY
     ,
       --  'Statement Generation Report' TEMPLATE,
       'VRRM_Statement Generation Report' TEMPLATE
     , 'RTF'                              TEMPLATE_FORMAT
     , 'PDF'                              OUTPUT_FORMAT
     , stmt.delivery_method_code          DEL_CHANNEL
     , party.PARTY_NAME
       ||'_'
       ||accounts.ACCOUNT_NUMBER
       ||'_'
       ||site.PARTY_SITE_NUMBER   output_name
     , stmt.contact_email_address PARAMETER1
     , null                       PARAMETER2
     , stmt.from_email_name
       ||'<'
       ||stmt.from_email_address
       ||'>'                       PARAMETER3
     , stmt.email_subject          PARAMETER4
     , stmt.email_body             PARAMETER5
     , 'true'                      PARAMETER6
     , stmt.reply_to_email_address PARAMETER7
     ,
       CASE
       when
         SetIdSet.SET_NAME in ('US Parking Solutions'
                             , 'CA Parking Solutions')
       then
         'user@example.com,user@example.com'
       else
         ''
       END                    PARAMETER8
FROM   AR_STATEMENT_DELIVERY  stmt
     , HZ_PARTIES             party
     , HZ_CUST_ACCOUNTS       accounts
     , HZ_CUST_ACCT_SITES_ALL sitesp
     , HZ_PARTY_SITES         site
     , FND_SETID_SETS_VL      SetIdSet
WHERE  sitesp.CUST_ACCT_SITE_ID=stmt.SEND_TO_ADDRESS_ID
and    accounts.party_id       = party.party_id
and    sitesp.cust_account_id  = accounts.cust_account_id
and    site.PARTY_SITE_ID      =sitesp.PARTY_SITE_ID
AND    sitesp.set_id           =SetIdSet.set_id
AND    :P_PRINT_FLAG           = 'EMAIL'

UNION

SELECT distinct
                stmt.send_to_Address_id KEY
              ,
                -- 'Statement Generation Report' TEMPLATE,
                'VRRM_Statement Generation Report' TEMPLATE
              , 'RTF'                              TEMPLATE_FORMAT
              , 'PDF'                              OUTPUT_FORMAT
              , null                               DEL_CHANNEL
              , party.PARTY_NAME
                ||'_'
                ||accounts.ACCOUNT_NUMBER
                ||'_'
                ||site.PARTY_SITE_NUMBER output_name
              , null                     PARAMETER1
              , null                     PARAMETER2
              , null                     PARAMETER3
              , null                     PARAMETER4
              , null                     PARAMETER5
              , null                     PARAMETER6
              , null                     PARAMETER7
              ,
                CASE
                when
                  SetIdSet.SET_NAME in ('US Parking Solutions'
                                      , 'CA Parking Solutions')
                then
                  'user@example.com,user@example.com'
                else
                  ''
                END                    PARAMETER8
FROM            AR_STATEMENT_HEADERS   stmt
              , HZ_PARTIES             party
              , HZ_CUST_ACCOUNTS       accounts
              , HZ_CUST_ACCT_SITES_ALL sitesp
              , HZ_PARTY_SITES         site
              , FND_SETID_SETS_VL      SetIdSet
where           sitesp.CUST_ACCT_SITE_ID                                                        =stmt.SEND_TO_ADDRESS_ID
and             accounts.party_id                                                               = party.party_id
and             sitesp.cust_account_id                                                          = accounts.cust_account_id
and             site.PARTY_SITE_ID                                                              =sitesp.PARTY_SITE_ID
and             stmt.request_id                                                                 = :P_REQUEST_ID
AND             :P_PRINT_FLAG                                                                   = 'PRINT'
AND             sitesp.set_id                                                                   =SetIdSet.set_id
AND             AR_ARXSGPO_XMLP_PKG.GET_DELIVERY_FLAG(stmt.SEND_TO_ADDRESS_ID,stmt.customer_id) = 'PRINT'