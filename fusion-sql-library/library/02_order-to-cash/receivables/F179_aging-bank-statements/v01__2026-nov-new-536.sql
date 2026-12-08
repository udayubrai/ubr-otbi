-- ============================================================
-- REPORT  : Aging Bank Statements (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_REMIT_TO_LOCS_ALL, AR_STATEMENT_DELIVERY, AR_STATEMENT_HEADERS, FND_TERRITORIES_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_BASE_LANGUAGE, :P_PRINT_FLAG, :P_REQUEST_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 536.sql (last saved 2026-11-25)
-- FAMILY  : F179 (variant)
-- TAGS    : aging, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       *
from   (
                SELECT
                         MIN(sh.line_cluster_id)                 line_cluster_id
                       , MAX(sh.line_cluster_id)                 max_line_cluster_id
                       , sh.send_to_address_id                   send_to_address_id
                       , nvl(asd.STATEMENT_DELIVERY_ID,null)     STATEMENT_DELIVERY_ID
                       , sh.customer_id                          customer_id
                       , MAX(sh.site_use_id)                     site_use_id
                       , sh.statement_type                       statement_type
                       , sh.remit_to_address_seq_id              remit_to_address_id
                       , To_Char(sh.statement_date,'YYYY-MM-DD') statement_date
                       , sh.bucket1_heading                      bucket1_heading
                       , sh.bucket2_heading                      bucket2_heading
                       , sh.bucket3_heading                      bucket3_heading
                       , sh.bucket4_heading                      bucket4_heading
                       , sh.bucket5_heading                      bucket5_heading
                       , SUM(sh.bucket1)                         bucket1
                       , SUM(sh.bucket2)                         bucket2
                       , SUM(sh.bucket3)                         bucket3
                       , SUM(sh.bucket4)                         bucket4
                       , SUM(sh.bucket5)                         bucket5
                       , SUM(sh.finance_charges)                 finance_charges
                       , SUM(sh.total_amount_due)                total_amount_due
                       , sh.currency_code                        currency_code
                       , sh.monthly_interest_rate                monthly_interest_rate
                       , sh.error_no_send_to                     error_no_send_to
                       , sh.error_no_remit_to                    error_no_remit_to
                       , sh.error_amount_different               error_amount_different
                       ,
                         /*substrb(min(decode(NVL(LOC1.LOCATION_LANGUAGE, :p_base_language),
                         userenv('LANG'), NVL(ACCT_SITE1.translated_customer_name,
                         		SUBSTRB(PARTY.PARTY_NAME,1,50)),
                         SUBSTRB(PARTY.PARTY_NAME,1,50)) )|| decode(sh.statement_type, 'STMTS',
                         NULL, ' :'||sh.bill_to_location),1,50) send_customer_name,*/
                         substrb(MIN(decode(nvl(loc1.location_language, :p_base_language)
                                          , userenv('LANG'), nvl(acct_site1.translated_customer_name, substrb(party.party_name, 1, 50))
                                          , substrb(party.party_name, 1, 50))) , 1, 100) send_customer_name
                       , LTRIM(substrb( LOC1.address1,1,50 ))                            send_address1
                       , LTRIM(substrb( LOC1.address2,1,50 ))                            send_address2
                       , LTRIM(substrb( LOC1.address3,1,50 ))                            send_address3
                       , LTRIM(substrb( LOC1.address4,1,50 ))                            send_address4
                       , substrb( LOC1.city,1,30 )                                       send_city
                       , substrb( LOC1.state,1,30 )                                      send_state
                       , substrb( LOC1.postal_code,1,30 )                                send_postal_code
                       , LOC1.country                                                    send_country
                       , substrb( t1.territory_short_name,1,30 )                         send_country_desc
                       , LTRIM(substrb( LOC2.address1,1,50 ))                            remit_address1
                       , LTRIM(substrb( LOC2.address2,1,50 ))                            remit_address2
                       , LTRIM(substrb( LOC2.address3,1,50 ))                            remit_address3
                       , LTRIM(substrb( LOC2.address4,1,50 ))                            remit_address4
                       , substrb( LOC2.city,1,30 )                                       remit_city
                       , substrb( LOC2.state,1,30 )                                      remit_state
                       , substrb( LOC2.postal_code,1,30 )                                remit_postal_code
                       , LOC2.country                                                    remit_country
                       , substrb( t2.territory_short_name,1,30 )                         remit_country_desc
                       , c.ACCOUNT_NUMBER                                                cust_num
					   , c.ACCOUNT_NAME cust_name
                       , SUBSTRB(PARTY.PARTY_NAME,1,50)                                  send_to_customer_name
                       , MAX(decode(sh.statement_type
                                  , 'STMTS', NULL
                                  , sh.bill_to_location))                                                                                                                                                                                                send_to_bill_to_location
                       , LOC1.address1                                                                                                                                                                                                                   send_to_address1
                       , LOC1.address2                                                                                                                                                                                                                   send_to_address2
                       , LOC1.address3                                                                                                                                                                                                                   send_to_address3
                       , LOC1.address4                                                                                                                                                                                                                   send_to_address4
                       , LOC1.city                                                                                                                                                                                                                       send_to_city
                       , LOC1.state                                                                                                                                                                                                                      send_to_state
                       , LOC1.postal_code                                                                                                                                                                                                                send_to_postal_code
                       , LOC1.province                                                                                                                                                                                                                   send_to_province
                       , t1.territory_short_name                                                                                                                                                                                                         send_to_country_desc
                       , LOC2.address1                                                                                                                                                                                                                   remit_to_address1
                       , LOC2.address2                                                                                                                                                                                                                   remit_to_address2
                       , LOC2.address3                                                                                                                                                                                                                   remit_to_address3
                       , LOC2.address4                                                                                                                                                                                                                   remit_to_address4
                       , LOC2.city                                                                                                                                                                                                                       remit_to_city
                       , LOC2.state                                                                                                                                                                                                                      remit_to_state
                       , LOC2.postal_code                                                                                                                                                                                                                remit_to_postal_code
                       , LOC2.province                                                                                                                                                                                                                   remit_to_province
                       , t2.territory_short_name                                                                                                                                                                                                         remit_to_country_desc
                       , AR_ARXSGPO_XMLP_PKG.bucket_second_headingformula(sh.bucket1_heading, sh.bucket2_heading, sh.bucket3_heading, sh.bucket4_heading, sh.bucket5_heading)                                                                            bucket_second_heading
                       , AR_ARXSGPO_XMLP_PKG.c_calc_percentformula(sh.monthly_interest_rate)                                                                                                                                                             C_CALC_PERCENT
                       , AR_ARXSGPO_XMLP_PKG.c_error_messagesformula(c.ACCOUNT_NUMBER, sh.error_no_send_to, sh.error_no_remit_to, sh.error_amount_different, sh.customer_id)                                                                             C_ERROR_MESSAGES
                       , AR_ARXSGPO_XMLP_PKG.c_remit_to_addressformula(substrb ( LOC2.city , 1 , 30 ), substrb ( LOC2.state , 1 , 30 ), substrb ( LOC2.postal_code , 1 , 30 ), LOC2.country, substrb ( t2.territory_short_name , 1 , 30 ), LOC1.country) c_remit_to_address
                       , AR_ARXSGPO_XMLP_PKG.c_send_to_addressformula(substrb ( LOC1.city , 1 , 30 ), substrb ( LOC1.state , 1 , 30 ), substrb ( LOC1.postal_code , 1 , 30 ), LOC1.country, substrb ( t1.territory_short_name , 1 , 30 ))                c_send_to_address
                       ,
                         /*AR_ARXSGPO_XMLP_PKG.c_send_to_concatenatedformula(SUBSTRB ( PARTY.PARTY_NAME , 1 , 50 ), MAX ( decode ( sh.statement_type , 'STMTS' , NULL , sh.bill_to_location ) ), LOC1.address1, LOC1.address2, LOC1.address3, LOC1.address4, LOC1.city, LOC1.state, LOC1.postal_code, LOC1.province, LOC1.country, t1.territory_short_name) C_send_to_concatenated,*/
                         AR_ARXSGPO_XMLP_PKG.c_remit_to_concatenatedformula(LOC2.address1, LOC2.address2, LOC2.address3, LOC2.address4, LOC2.city, LOC2.state, LOC2.province, LOC2.postal_code, LOC2.country, t2.territory_short_name, LOC1.country) C_remit_to_concatenated
                       , AR_ARXSGPO_XMLP_PKG.c_yearly_interest_p                                                                                                                                                                                     c_yearly_interest
                       , AR_ARXSGPO_XMLP_PKG.c_monthly_interest_p_p                                                                                                                                                                                  c_monthly_interest_p
                       , AR_ARXSGPO_XMLP_PKG.c_no_send_add_p                                                                                                                                                                                         c_no_send_add
                       , AR_ARXSGPO_XMLP_PKG.c_amt_diff_p                                                                                                                                                                                            c_amt_diff
                       , AR_ARXSGPO_XMLP_PKG.c_no_remit_add_p                                                                                                                                                                                        c_no_remit_add
                       ,
                         CASE
                         WHEN
                           sh.statement_type    ='STMTS'
                           OR sh.statement_type = 'BILL_TO'
                         THEN
                           1
                         WHEN
                           sh.statement_type    ='ONACC_UNAPP'
                           OR sh.statement_type = 'SUMMARY'
                         THEN
                           2
                         WHEN
                           sh.statement_type ='STMTS_ONACC_UNAPP'
                         THEN
                           3
                         ELSE
                           9
                         end                                    order_seq
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE1_ID_p   MESSAGE1_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE2_ID_p   MESSAGE2_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE3_ID_p   MESSAGE3_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE4_ID_p   MESSAGE4_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE5_ID_p   MESSAGE5_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE6_ID_p   MESSAGE6_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE7_ID_p   MESSAGE7_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE1_TEXT_p MESSAGE1_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE2_TEXT_p MESSAGE2_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE3_TEXT_p MESSAGE3_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE4_TEXT_p MESSAGE4_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE5_TEXT_p MESSAGE5_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE6_TEXT_p MESSAGE6_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE7_TEXT_p MESSAGE7_TEXT
                FROM     ar_statement_headers                   sh
                       , AR_STATEMENT_DELIVERY                  asd
                       , HZ_CUST_ACCOUNTS                       c
                       , HZ_PARTIES                             PARTY
                       , fnd_territories_vl                     t1
                       , fnd_territories_vl                     t2
                       , HZ_LOCATIONS                           LOC1
                       , HZ_PARTY_SITES                         PARTY_SITE1
                       , HZ_LOCATIONS                           LOC2
                       , AR_REMIT_TO_LOCS_ALL                   REMIT_LOC2
                       ,
                         --HZ_PARTY_SITES  PARTY_SITE2,
                         /* FUSION INITIATIVE CHANGES BEGIN
                         	  HZ_CUST_ACCT_SITES ACCT_SITE2,
                         	  HZ_CUST_ACCT_SITES ACCT_SITE1, */
                         --HZ_CUST_ACCT_SITES_ALL ACCT_SITE2,
                         HZ_CUST_ACCT_SITES_ALL ACCT_SITE1
                         --hz_cust_site_uses_all SITE_USES
                         /*,HZ_ADDTNL_PARTY_NAMES PARTY_NAMES */
                         /* FUSION INITIATIVE CHANGES END */
                WHERE    sh.error_no_lines      = 'N'
                AND      sh.customer_id         = c.CUST_ACCOUNT_ID
                AND      c.PARTY_ID             = PARTY.PARTY_ID
                AND      sh.send_to_address_id  = ACCT_SITE1.CUST_ACCT_SITE_ID (+)
                and      asd.send_to_address_id = sh.send_to_address_id
                         --and SITE_USES.CUST_ACCT_SITE_ID = sh.send_to_address_id
                         --and sh.send_to_address_id = asd.send_to_address_id(+)
                AND      AR_ARXSGPO_XMLP_PKG.GET_DELIVERY_FLAG(ACCT_SITE1.CUST_ACCT_SITE_ID,sh.customer_id)= :P_PRINT_FLAG
                         --AND SITE_USES.SITE_USE_CODE in ('BILL_TO','STMTS')
                         --AND SITE_USES.STATUS = 'A'
                AND      ACCT_SITE1.PARTY_SITE_ID   = PARTY_SITE1.PARTY_SITE_ID(+)
                AND      PARTY_SITE1.LOCATION_ID    = LOC1.LOCATION_ID(         +)
                AND      LOC1.country               = t1.territory_code (       +)
                AND      sh.remit_to_address_seq_id = REMIT_LOC2.ADDRESS_LOC_SEQ_ID
                AND      REMIT_LOC2.location_id     = LOC2.location_id
                         --AND    sh.remit_to_address_id   = ACCT_SITE2.CUST_ACCT_SITE_ID (+)
                         --AND    ACCT_SITE2.PARTY_SITE_ID = PARTY_SITE2.PARTY_SITE_ID(+)
                         --AND    PARTY_SITE2.LOCATION_ID = LOC2.LOCATION_ID(+)
                AND      LOC2.country                                                                       = t2.territory_code (+)
                AND      sh.request_id                                                                      = :P_REQUEST_ID
                AND      AR_ARXSGPO_XMLP_PKG.GET_DELIVERY_FLAG(ACCT_SITE1.CUST_ACCT_SITE_ID,sh.customer_id) = 'EMAIL'
                         /* and    :report_name is NOT NULL */
                         /*Commented by Madhan for Fusion*/
                         /*AND		PARTY_NAMES.PARTY_ID = PARTY.PARTY_ID*/
                GROUP BY sh.send_to_address_id
                       , sh.customer_id
                       , sh.statement_type
                       , sh.remit_to_address_seq_id
                       , nvl(asd.STATEMENT_DELIVERY_ID,null)
                       , sh.statement_date
                       , sh.bucket1_heading
                       , sh.bucket2_heading
                       , sh.bucket3_heading
                       , sh.bucket4_heading
                       , sh.bucket5_heading
                       , sh.currency_code
                       , sh.monthly_interest_rate
                       , sh.error_no_send_to
                       , sh.error_no_remit_to
                       , sh.error_amount_different
                       , sh.site_use_id
                       , decode(sh.statement_type
                              , 'STMTS',NULL
                              , ' :'
                                ||sh.bill_to_location)
                       , LTRIM(substrb( LOC1.address1,1,50 ))
                       , LTRIM(substrb( LOC1.address2,1,50 ))
                       , LTRIM(substrb( LOC1.address3,1,50 ))
                       , LTRIM(substrb( LOC1.address4,1,50 ))
                       , substrb( LOC1.city,1,30 )
                       , substrb( LOC1.state,1,30 )
                       , substrb( LOC1.postal_code,1,30 )
                       , LOC1.country
                       , substrb( t1.territory_short_name,1,30 )
                       , LTRIM(substrb( LOC2.address1,1,50 ))
                       , LTRIM(substrb( LOC2.address2,1,50 ))
                       , LTRIM(substrb( LOC2.address3,1,50 ))
                       , LTRIM(substrb( LOC2.address4,1,50 ))
                       , substrb( LOC2.city,1,30 )
                       , substrb( LOC2.state,1,30 )
                       , substrb( LOC2.postal_code,1,30 )
                       , LOC2.country
                       , substrb( t2.territory_short_name,1,30 )
                       , c.ACCOUNT_NUMBER
					  , c.ACCOUNT_NAME
                       , PARTY.PARTY_NAME
                       ,
                         /* FUSION INITIATIVE CHANGES BEGIN
                         PARTY.ORGANIZATION_NAME_phonetic, */
                         /*PARTY_NAMES.PERSON_MIDDLE_NAME,*/
                         LOC1.address1
                       , LOC1.address2
                       , LOC1.address3
                       , LOC1.address4
                       , LOC1.city
                       , LOC1.state
                       , LOC1.postal_code
                       , LOC1.province
                       , t1.territory_short_name
                       , LOC2.address1
                       , LOC2.address2
                       , LOC2.address3
                       , LOC2.address4
                       , LOC2.city
                       , LOC2.state
                       , LOC2.postal_code
                       , LOC2.province
                       , t2.territory_short_name
                
                UNION ALL
                
                SELECT
                         MIN(sh.line_cluster_id)                 line_cluster_id
                       , MAX(sh.line_cluster_id)                 max_line_cluster_id
                       , sh.send_to_address_id                   send_to_address_id
                       , sh.send_to_address_id                   STATEMENT_DELIVERY_ID
                       , sh.customer_id                          customer_id
                       , MAX(sh.site_use_id)                     site_use_id
                       , sh.statement_type                       statement_type
                       , sh.remit_to_address_seq_id              remit_to_address_id
                       , To_Char(sh.statement_date,'YYYY-MM-DD') statement_date
                       , sh.bucket1_heading                      bucket1_heading
                       , sh.bucket2_heading                      bucket2_heading
                       , sh.bucket3_heading                      bucket3_heading
                       , sh.bucket4_heading                      bucket4_heading
                       , sh.bucket5_heading                      bucket5_heading
                       , SUM(sh.bucket1)                         bucket1
                       , SUM(sh.bucket2)                         bucket2
                       , SUM(sh.bucket3)                         bucket3
                       , SUM(sh.bucket4)                         bucket4
                       , SUM(sh.bucket5)                         bucket5
                       , SUM(sh.finance_charges)                 finance_charges
                       , SUM(sh.total_amount_due)                total_amount_due
                       , sh.currency_code                        currency_code
                       , sh.monthly_interest_rate                monthly_interest_rate
                       , sh.error_no_send_to                     error_no_send_to
                       , sh.error_no_remit_to                    error_no_remit_to
                       , sh.error_amount_different               error_amount_different
                       ,
                         /*substrb(min(decode(NVL(LOC1.LOCATION_LANGUAGE, :p_base_language),
                         userenv('LANG'), NVL(ACCT_SITE1.translated_customer_name,
                         		SUBSTRB(PARTY.PARTY_NAME,1,50)),
                         SUBSTRB(PARTY.PARTY_NAME,1,50)) )|| decode(sh.statement_type, 'STMTS',
                         NULL, ' :'||sh.bill_to_location),1,50) send_customer_name,*/
                         substrb(MIN(decode(nvl(loc1.location_language, :p_base_language)
                                          , userenv('LANG'), nvl(acct_site1.translated_customer_name, substrb(party.party_name, 1, 50))
                                          , substrb(party.party_name, 1, 50))) , 1, 100) send_customer_name
                       , LTRIM(substrb( LOC1.address1,1,50 ))                            send_address1
                       , LTRIM(substrb( LOC1.address2,1,50 ))                            send_address2
                       , LTRIM(substrb( LOC1.address3,1,50 ))                            send_address3
                       , LTRIM(substrb( LOC1.address4,1,50 ))                            send_address4
                       , substrb( LOC1.city,1,30 )                                       send_city
                       , substrb( LOC1.state,1,30 )                                      send_state
                       , substrb( LOC1.postal_code,1,30 )                                send_postal_code
                       , LOC1.country                                                    send_country
                       , substrb( t1.territory_short_name,1,30 )                         send_country_desc
                       , LTRIM(substrb( LOC2.address1,1,50 ))                            remit_address1
                       , LTRIM(substrb( LOC2.address2,1,50 ))                            remit_address2
                       , LTRIM(substrb( LOC2.address3,1,50 ))                            remit_address3
                       , LTRIM(substrb( LOC2.address4,1,50 ))                            remit_address4
                       , substrb( LOC2.city,1,30 )                                       remit_city
                       , substrb( LOC2.state,1,30 )                                      remit_state
                       , substrb( LOC2.postal_code,1,30 )                                remit_postal_code
                       , LOC2.country                                                    remit_country
                       , substrb( t2.territory_short_name,1,30 )                         remit_country_desc
                       , c.ACCOUNT_NUMBER                                                cust_num
                       , c.ACCOUNT_NAME                                                cust_name
                       , SUBSTRB(PARTY.PARTY_NAME,1,50)                                  send_to_customer_name
                       , MAX(decode(sh.statement_type
                                  , 'STMTS', NULL
                                  , sh.bill_to_location))                                                                                                                                                                                                send_to_bill_to_location
                       , LOC1.address1                                                                                                                                                                                                                   send_to_address1
                       , LOC1.address2                                                                                                                                                                                                                   send_to_address2
                       , LOC1.address3                                                                                                                                                                                                                   send_to_address3
                       , LOC1.address4                                                                                                                                                                                                                   send_to_address4
                       , LOC1.city                                                                                                                                                                                                                       send_to_city
                       , LOC1.state                                                                                                                                                                                                                      send_to_state
                       , LOC1.postal_code                                                                                                                                                                                                                send_to_postal_code
                       , LOC1.province                                                                                                                                                                                                                   send_to_province
                       , t1.territory_short_name                                                                                                                                                                                                         send_to_country_desc
                       , LOC2.address1                                                                                                                                                                                                                   remit_to_address1
                       , LOC2.address2                                                                                                                                                                                                                   remit_to_address2
                       , LOC2.address3                                                                                                                                                                                                                   remit_to_address3
                       , LOC2.address4                                                                                                                                                                                                                   remit_to_address4
                       , LOC2.city                                                                                                                                                                                                                       remit_to_city
                       , LOC2.state                                                                                                                                                                                                                      remit_to_state
                       , LOC2.postal_code                                                                                                                                                                                                                remit_to_postal_code
                       , LOC2.province                                                                                                                                                                                                                   remit_to_province
                       , t2.territory_short_name                                                                                                                                                                                                         remit_to_country_desc
                       , AR_ARXSGPO_XMLP_PKG.bucket_second_headingformula(sh.bucket1_heading, sh.bucket2_heading, sh.bucket3_heading, sh.bucket4_heading, sh.bucket5_heading)                                                                            bucket_second_heading
                       , AR_ARXSGPO_XMLP_PKG.c_calc_percentformula(sh.monthly_interest_rate)                                                                                                                                                             C_CALC_PERCENT
                       , AR_ARXSGPO_XMLP_PKG.c_error_messagesformula(c.ACCOUNT_NUMBER, sh.error_no_send_to, sh.error_no_remit_to, sh.error_amount_different, sh.customer_id)                                                                             C_ERROR_MESSAGES
                       , AR_ARXSGPO_XMLP_PKG.c_remit_to_addressformula(substrb ( LOC2.city , 1 , 30 ), substrb ( LOC2.state , 1 , 30 ), substrb ( LOC2.postal_code , 1 , 30 ), LOC2.country, substrb ( t2.territory_short_name , 1 , 30 ), LOC1.country) c_remit_to_address
                       , AR_ARXSGPO_XMLP_PKG.c_send_to_addressformula(substrb ( LOC1.city , 1 , 30 ), substrb ( LOC1.state , 1 , 30 ), substrb ( LOC1.postal_code , 1 , 30 ), LOC1.country, substrb ( t1.territory_short_name , 1 , 30 ))                c_send_to_address
                       ,
                         /*AR_ARXSGPO_XMLP_PKG.c_send_to_concatenatedformula(SUBSTRB ( PARTY.PARTY_NAME , 1 , 50 ), MAX ( decode ( sh.statement_type , 'STMTS' , NULL , sh.bill_to_location ) ), LOC1.address1, LOC1.address2, LOC1.address3, LOC1.address4, LOC1.city, LOC1.state, LOC1.postal_code, LOC1.province, LOC1.country, t1.territory_short_name) C_send_to_concatenated,*/
                         AR_ARXSGPO_XMLP_PKG.c_remit_to_concatenatedformula(LOC2.address1, LOC2.address2, LOC2.address3, LOC2.address4, LOC2.city, LOC2.state, LOC2.province, LOC2.postal_code, LOC2.country, t2.territory_short_name, LOC1.country) C_remit_to_concatenated
                       , AR_ARXSGPO_XMLP_PKG.c_yearly_interest_p                                                                                                                                                                                     c_yearly_interest
                       , AR_ARXSGPO_XMLP_PKG.c_monthly_interest_p_p                                                                                                                                                                                  c_monthly_interest_p
                       , AR_ARXSGPO_XMLP_PKG.c_no_send_add_p                                                                                                                                                                                         c_no_send_add
                       , AR_ARXSGPO_XMLP_PKG.c_amt_diff_p                                                                                                                                                                                            c_amt_diff
                       , AR_ARXSGPO_XMLP_PKG.c_no_remit_add_p                                                                                                                                                                                        c_no_remit_add
                       ,
                         CASE
                         WHEN
                           sh.statement_type    ='STMTS'
                           OR sh.statement_type = 'BILL_TO'
                         THEN
                           1
                         WHEN
                           sh.statement_type    ='ONACC_UNAPP'
                           OR sh.statement_type = 'SUMMARY'
                         THEN
                           2
                         WHEN
                           sh.statement_type ='STMTS_ONACC_UNAPP'
                         THEN
                           3
                         ELSE
                           9
                         end                                    order_seq
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE1_ID_p   MESSAGE1_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE2_ID_p   MESSAGE2_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE3_ID_p   MESSAGE3_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE4_ID_p   MESSAGE4_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE5_ID_p   MESSAGE5_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE6_ID_p   MESSAGE6_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE7_ID_p   MESSAGE7_ID
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE1_TEXT_p MESSAGE1_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE2_TEXT_p MESSAGE2_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE3_TEXT_p MESSAGE3_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE4_TEXT_p MESSAGE4_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE5_TEXT_p MESSAGE5_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE6_TEXT_p MESSAGE6_TEXT
                       , AR_ARXSGPO_XMLP_PKG.RP_MESSAGE7_TEXT_p MESSAGE7_TEXT
                FROM     ar_statement_headers                   sh
                       , HZ_CUST_ACCOUNTS                       c
                       , HZ_PARTIES                             PARTY
                       , fnd_territories_vl                     t1
                       , fnd_territories_vl                     t2
                       , HZ_LOCATIONS                           LOC1
                       , HZ_PARTY_SITES                         PARTY_SITE1
                       , HZ_LOCATIONS                           LOC2
                       , AR_REMIT_TO_LOCS_ALL                   REMIT_LOC2
                       ,
                         --HZ_PARTY_SITES  PARTY_SITE2,
                         /* FUSION INITIATIVE CHANGES BEGIN
                         	  HZ_CUST_ACCT_SITES ACCT_SITE2,
                         	  HZ_CUST_ACCT_SITES ACCT_SITE1, */
                         --HZ_CUST_ACCT_SITES_ALL ACCT_SITE2,
                         HZ_CUST_ACCT_SITES_ALL ACCT_SITE1
                         --hz_cust_site_uses_all SITE_USES
                         /*,HZ_ADDTNL_PARTY_NAMES PARTY_NAMES */
                         /* FUSION INITIATIVE CHANGES END */
                WHERE    sh.error_no_lines     = 'N'
                AND      sh.customer_id        = c.CUST_ACCOUNT_ID
                AND      c.PARTY_ID            = PARTY.PARTY_ID
                AND      sh.send_to_address_id = ACCT_SITE1.CUST_ACCT_SITE_ID (+)
                         --and SITE_USES.CUST_ACCT_SITE_ID = sh.send_to_address_id
                         --and sh.send_to_address_id = asd.send_to_address_id(+)
                AND      AR_ARXSGPO_XMLP_PKG.GET_DELIVERY_FLAG(ACCT_SITE1.CUST_ACCT_SITE_ID,sh.customer_id)= :P_PRINT_FLAG
                         --AND SITE_USES.SITE_USE_CODE in ('BILL_TO','STMTS')
                         --AND SITE_USES.STATUS = 'A'
                AND      ACCT_SITE1.PARTY_SITE_ID   = PARTY_SITE1.PARTY_SITE_ID(+)
                AND      PARTY_SITE1.LOCATION_ID    = LOC1.LOCATION_ID(         +)
                AND      LOC1.country               = t1.territory_code (       +)
                AND      sh.remit_to_address_seq_id = REMIT_LOC2.ADDRESS_LOC_SEQ_ID
                AND      REMIT_LOC2.location_id     = LOC2.location_id
                         --AND    sh.remit_to_address_id   = ACCT_SITE2.CUST_ACCT_SITE_ID (+)
                         --AND    ACCT_SITE2.PARTY_SITE_ID = PARTY_SITE2.PARTY_SITE_ID(+)
                         --AND    PARTY_SITE2.LOCATION_ID = LOC2.LOCATION_ID(+)
                AND      LOC2.country                                                                       = t2.territory_code (+)
                AND      sh.request_id                                                                      = :P_REQUEST_ID
                AND      AR_ARXSGPO_XMLP_PKG.GET_DELIVERY_FLAG(ACCT_SITE1.CUST_ACCT_SITE_ID,sh.customer_id) = 'PRINT'
                         /* and    :report_name is NOT NULL */
                         /*Commented by Madhan for Fusion*/
                         /*AND		PARTY_NAMES.PARTY_ID = PARTY.PARTY_ID*/
                GROUP BY sh.send_to_address_id
                       , sh.customer_id
                       , sh.statement_type
                       , sh.remit_to_address_seq_id
                       , sh.statement_date
                       , sh.bucket1_heading
                       , sh.bucket2_heading
                       , sh.bucket3_heading
                       , sh.bucket4_heading
                       , sh.bucket5_heading
                       , sh.currency_code
                       , sh.monthly_interest_rate
                       , sh.error_no_send_to
                       , sh.error_no_remit_to
                       , sh.error_amount_different
                       , sh.site_use_id
                       , decode(sh.statement_type
                              , 'STMTS',NULL
                              , ' :'
                                ||sh.bill_to_location)
                       , LTRIM(substrb( LOC1.address1,1,50 ))
                       , LTRIM(substrb( LOC1.address2,1,50 ))
                       , LTRIM(substrb( LOC1.address3,1,50 ))
                       , LTRIM(substrb( LOC1.address4,1,50 ))
                       , substrb( LOC1.city,1,30 )
                       , substrb( LOC1.state,1,30 )
                       , substrb( LOC1.postal_code,1,30 )
                       , LOC1.country
                       , substrb( t1.territory_short_name,1,30 )
                       , LTRIM(substrb( LOC2.address1,1,50 ))
                       , LTRIM(substrb( LOC2.address2,1,50 ))
                       , LTRIM(substrb( LOC2.address3,1,50 ))
                       , LTRIM(substrb( LOC2.address4,1,50 ))
                       , substrb( LOC2.city,1,30 )
                       , substrb( LOC2.state,1,30 )
                       , substrb( LOC2.postal_code,1,30 )
                       , LOC2.country
                       , substrb( t2.territory_short_name,1,30 )
                       , c.ACCOUNT_NUMBER
					   , c.ACCOUNT_NAME
                       , PARTY.PARTY_NAME
                       ,
                         /* FUSION INITIATIVE CHANGES BEGIN
                         PARTY.ORGANIZATION_NAME_phonetic, */
                         /*PARTY_NAMES.PERSON_MIDDLE_NAME,*/
                         LOC1.address1
                       , LOC1.address2
                       , LOC1.address3
                       , LOC1.address4
                       , LOC1.city
                       , LOC1.state
                       , LOC1.postal_code
                       , LOC1.province
                       , t1.territory_short_name
                       , LOC2.address1
                       , LOC2.address2
                       , LOC2.address3
                       , LOC2.address4
                       , LOC2.city
                       , LOC2.state
                       , LOC2.postal_code
                       , LOC2.province
                       , t2.territory_short_name
      )