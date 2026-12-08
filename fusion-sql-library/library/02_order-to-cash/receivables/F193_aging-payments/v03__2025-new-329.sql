-- ============================================================
-- REPORT  : Employees Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FND_TERRITORIES_VL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_TERMS_LINES_DISCOUNTS, RA_TERMS_VL, XLE_ENTITY_PROFILES, XLE_JURISDICTIONS_VL, XLE_REGISTRATIONS
-- PARAMS  : :P_AS_OF_DATE, :P_BU_NAME, :P_CUST_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 329@2025-02-17_145155 (last saved 2025-07-28)
-- FAMILY  : F193 (variant)
-- TAGS    : employees, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
REPORTNAME/DATAMODELNAME: Combe Customer Statement
PURPOSE: Combe Customer Statement
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR              DESCRIPTION
** --   --------        ------------       -------------------------------
** 1    01/11/2024      K Shivani           INITIAL VERSION
**************************************************************************
*/
WITH ADDRESS_SET AS
        (
                select
                        "FND_SETID_SETS_VL"."SET_ID"                 as "SET_ID"
                      , "FND_SETID_SETS_VL"."SET_CODE"               as "SET_CODE"
                      , "FND_SETID_SETS_VL"."SET_NAME"               as "SET_NAME"
                      , "FND_SETID_ASSIGNMENTS"."DETERMINANT_VALUE"  as "DETERMINANT_VALUE"
                      , "FUN_ALL_BUSINESS_UNITS_V_1"."BU_NAME"       as "BU_NAME"
                      , "HZ_CUST_ACCT_SITES_ALL"."CUST_ACCT_SITE_ID" as "CUST_ACCT_SITE_ID"
                      , "HZ_CUST_ACCT_SITES_ALL"."CUST_ACCOUNT_ID"   as "CUST_ACCOUNT_ID"
                      , "HZ_CUST_ACCT_SITES_ALL"."PARTY_SITE_ID"     as "PARTY_SITE_ID"
                from
                        "FUSION"."HZ_CUST_ACCT_SITES_ALL" "HZ_CUST_ACCT_SITES_ALL"
                      , "FUSION"."FUN_ALL_BUSINESS_UNITS_V" "FUN_ALL_BUSINESS_UNITS_V_1"
                      , "FUSION"."FND_SETID_ASSIGNMENTS" "FND_SETID_ASSIGNMENTS"
                      , "FUSION"."FND_SETID_SETS_VL" "FND_SETID_SETS_VL"
                where
                        "FND_SETID_ASSIGNMENTS"."SET_ID"               ="FND_SETID_SETS_VL"."SET_ID"
                and     "FND_SETID_ASSIGNMENTS"."DETERMINANT_VALUE"    ="FUN_ALL_BUSINESS_UNITS_V_1"."BU_ID"
                and     "FND_SETID_SETS_VL"."SET_ID"                   ="HZ_CUST_ACCT_SITES_ALL"."SET_ID"
                and     "FND_SETID_ASSIGNMENTS"."DETERMINANT_TYPE"     ='BU'
                and     "FND_SETID_ASSIGNMENTS"."REFERENCE_GROUP_NAME" ='HZ_CUSTOMER_ACCOUNT_SITE'
                AND     (
                                (
                                        FUN_ALL_BUSINESS_UNITS_V_1.bu_name ) IN (:P_BU_NAME)
                                OR COALESCE (:P_BU_NAME,NULL) IS NULL ))
      , BILL_TO AS
        (
                SELECT
                        HCAS.CUST_ACCOUNT_ID
                      , HCSU.SITE_USE_ID
                      , HZP.PARTY_NAME         AS PARTY_NAME
                      , HCA.ACCOUNT_NUMBER     AS ACCOUNT_NUMBER
                      , HCSU.LOCATION          AS BILL_SITE_LOC
                      , A_BILL_LOC.ADDRESS1    BILL_TO_ADDRESS1
                      , A_BILL_LOC.ADDRESS2    BILL_TO_ADDRESS2
                      , A_BILL_LOC.ADDRESS3    BILL_TO_ADDRESS3
                      , A_BILL_LOC.ADDRESS4    BILL_TO_ADDRESS4
                      , A_BILL_LOC.CITY        BILL_TO_CITY
                      , A_BILL_LOC.STATE       BILL_TO_STATE
                      , A_BILL_LOC.PROVINCE    BILL_TO_PROVINCE
                      , A_BILL_LOC.POSTAL_CODE BILL_TO_POSTAL_CODE
                      , A_BILL_LOC.COUNTRY     BILL_TO_COUNTRY
                      , A_BILL_LOC.COUNTY      BILL_TO_COUNTY
                FROM
                        HZ_CUST_SITE_USES_ALL  HCSU
                      , HZ_CUST_ACCT_SITES_ALL HCAS
                      , HZ_CUST_ACCOUNTS       HCA
                      , HZ_PARTIES             HZP
                      , HZ_PARTY_SITES         HPS
                      , HZ_LOCATIONS           A_BILL_LOC
                      , ADDRESS_SET            ADDS
                WHERE
                        1                      = 1
                AND     HZP.PARTY_TYPE         = 'ORGANIZATION'
                AND     HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
                AND     HCAS.CUST_ACCOUNT_ID   = HCA.CUST_ACCOUNT_ID
                AND     HZP.PARTY_ID           = HCA.PARTY_ID
                AND     HZP.PARTY_ID           = HPS.PARTY_ID
                AND     HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
                AND     A_BILL_LOC.LOCATION_ID = HPS.LOCATION_ID
                and     HCSU.SITE_USE_CODE     ='BILL_TO'
                AND     HCSU.Primary_flag      ='Y'
                AND     HCA.CUST_ACCOUNT_ID    = ADDS.CUST_ACCOUNT_ID
                AND     HCAS.CUST_ACCT_SITE_ID = ADDS.CUST_ACCT_SITE_ID)
      , SHIP_TO AS
        (
                SELECT
                        HZP.PARTY_ID
                      , HPSU.PARTY_SITE_USE_ID
                      , HZP.PARTY_NAME     AS PARTY_NAME
                      , HCA.ACCOUNT_NUMBER AS SHIP_ACCT_NUM
                      , HPS.PARTY_SITE_NAME
                      , HPS.PARTY_SITE_NUMBER AS SHIP_SITE_NUM
                      , HCSU.LOCATION         AS SHIP_SITE_LOC
                      , HPS.PARTY_SITE_ID
                      , HCAS.ATTRIBUTE1
                      , A_SHIP_LOC.ADDRESS1
                      , A_SHIP_LOC.ADDRESS2
                      , A_SHIP_LOC.ADDRESS3
                      , A_SHIP_LOC.ADDRESS4
                      , A_SHIP_LOC.CITY
                      , A_SHIP_LOC.POSTAL_CODE
                      , A_SHIP_LOC.COUNTRY
                      , A_SHIP_LOC.COUNTY
                      , A_SHIP_LOC.STATE
                      , A_SHIP_LOC.PROVINCE
                      , HCAS.CUST_ACCOUNT_ID
                FROM
                        HZ_PARTIES             HZP
                      , HZ_PARTY_SITES         HPS
                      , HZ_PARTY_SITE_USES     HPSU
                      , HZ_CUST_ACCOUNTS       HCA
                      , HZ_CUST_ACCT_SITES_ALL HCAS
                      , HZ_CUST_SITE_USES_ALL  HCSU
                      , HZ_LOCATIONS           A_SHIP_LOC
                      , ADDRESS_SET            ADDS
                WHERE
                        HZP.PARTY_TYPE         = 'ORGANIZATION'
                AND     HZP.PARTY_ID           = HPS.PARTY_ID
                AND     HZP.PARTY_ID           = HCA.PARTY_ID
                AND     HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
                AND     HCAS.CUST_ACCOUNT_ID   = HCA.CUST_ACCOUNT_ID
                AND     HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
                AND     HPS.PARTY_SITE_ID      = HPSU.PARTY_SITE_ID
                AND     HPSU.SITE_USE_TYPE     = HCSU.SITE_USE_CODE
                AND     A_SHIP_LOC.LOCATION_ID = HPS.LOCATION_ID
                and     HCSU.SITE_USE_CODE     ='SHIP_TO'
                AND     HCSU.Primary_flag      ='Y'
                AND     HCA.CUST_ACCOUNT_ID    = ADDS.CUST_ACCOUNT_ID
                AND     HCAS.CUST_ACCT_SITE_ID = ADDS.CUST_ACCT_SITE_ID)
      , Discount as
        (
                SELECT
                        NVL(DISCOUNT_PERCENT,0) DISCOUNT_PERCENT
                      , TERM_ID
                FROM
                        RA_TERMS_LINES_DISCOUNTS )
      , LEGAL_ENTITY AS
        (
                SELECT
                        xep.NAME
                      , xjv.registration_code_le registration_code
                      , xr.registration_number
                      , hl.address1
                      , hl.address2
                      , hl.address3
                      , hl.address4
                      , hl.city
                      , hl.postal_code
                      , hl.state
                      , hl.province
                      , hl.country
                      , hl.county
                      , ftv.territory_short_name
                      , ftv.description
                      , xep.legal_entity_id
                FROM
                        xle_registrations    xr
                      , xle_jurisdictions_vl xjv
                      , hz_locations         hl
                      , fnd_territories_vl   ftv
                      , xle_entity_profiles  xep
                WHERE
                        1 = 1
                        -- AND xep.legal_entity_id = :legal_entity_id
                AND     xr.source_table     = 'XLE_ENTITY_PROFILES'
                AND     xr.source_id        = xep.legal_entity_id
                AND     xjv.jurisdiction_id = xr.jurisdiction_id
                AND     hl.location_id      = xr.location_id
                AND     ftv.territory_code  = hl.country
                AND     SYSDATE BETWEEN NVL (xr.effective_from, SYSDATE - 1)
                AND     NVL (xr.effective_to, SYSDATE                   + 1)
                ORDER BY
                        xep.NAME)
SELECT
        CASE
        WHEN
                ds.DISCOUNT_PERCENT>0
        THEN
                (Main.balance* (ds.DISCOUNT_PERCENT/100))
        else
                0
        end discount
      , main.*
FROM
        (
                SELECT
                        NULL                                                       AS custom_invoice
                      , NULL                                                       AS vat_number
                      , BILL_TO.BILL_TO_ADDRESS1                                   AS bill_to_address
                      , BILL_TO.BILL_TO_CITY                                       AS bill_to_city_name
                      , BILL_TO.BILL_TO_STATE                                      AS bill_to_state_code
                      , BILL_TO.BILL_TO_COUNTRY                                    AS bill_to_country_code
                      , BILL_TO.BILL_TO_POSTAL_CODE                                AS bill_to_zip_code
                      , NULL                                                       AS vat_reg_no
                      , SHIP_TO.PARTY_NAME                                         AS ship_to_customer_name
                      , SHIP_TO.ADDRESS1                                           AS ship_to_address
                      , SHIP_TO.COUNTRY                                            AS ship_to_country_code
                      , SHIP_TO.POSTAL_CODE                                        AS ship_to_zip_code
                      , cust_acct.account_number                                   AS corporate_customer_id
                      , TO_CHAR(sysdate,'MM/DD/YYYY','NLS_DATE_LANGUAGE =ENGLISH') AS statement_date
                      , PS.TRX_DATE                                                AS invoice_date
                      , PS.TRX_NUMBER                                              AS invoice_number
                      , PS.DUE_DATE                                                AS due_date
                      , (
                                SELECT
                                        purchase_order
                                FROM
                                        ra_customer_trx_all trx
                                where
                                        trx.customer_trx_id = PS.CUSTOMER_TRX_ID) AS po
                      , (ps.amount_due_original - nvl(
                        (
                                SELECT
                                        SUM (NVL (ara.amount_applied, 0))
                                FROM
                                        ar_receivable_applications_all ara
                                WHERE
                                        1                               =1
                                AND     ara.applied_customer_trx_id     = ps.customer_trx_id
                                AND     ara.applied_payment_schedule_id = ps.payment_schedule_id
                                AND     (
                                                (
                                                        ara.REVERSAL_GL_DATE is Null)
                                                OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                                AND     TRUNC (ara.gl_date) <= :P_AS_OF_DATE ),0) + nvl(
                        (
                                SELECT
                                        SUM (NVL (ara.amount_applied, 0))
                                FROM
                                        ar_receivable_applications_all ara
                                WHERE
                                        1                       =1
                                AND     ara.customer_trx_id     = ps.customer_trx_id
                                AND     ara.payment_schedule_id = ps.payment_schedule_id
                                AND     (
                                                (
                                                        ara.REVERSAL_GL_DATE is Null)
                                                OR TRUNC(ara.reversal_GL_DATE) > :P_AS_OF_DATE)
                                AND     TRUNC (ara.gl_date) <= :P_AS_OF_DATE ),0) + NVL(
                        (
                                SELECT
                                        sum(nvl(aaa.amount,0))
                                FROM
                                        ar_adjustments_all aaa
                                WHERE
                                        aaa.payment_schedule_id = ps.payment_schedule_id
                                AND     aaa.postable            = 'Y'
                                AND     aaa.gl_date             <= :P_AS_OF_DATE ),0) ) AS balance-- is this AR invoice amount or Amt due remain
                      , PS.INVOICE_CURRENCY_CODE                                        AS currency
                      , fub.bu_name
                      , party.party_name
                      , TO_DATE(TRUNC(:P_AS_OF_DATE))-PS.DUE_DATE due_days
                      , rtv.NAME
                      , ps.customer_id
                      , ps.term_id
                      , LED.NAME                                                    AS LEGAL_ENTITY_NAME
                      , REPLACE(REPLACE(LED.address1 , CHR(13), ' '), CHR(10), ' ') AS LE_address1
                        --, LED.address1    AS LE_address1
                      , LED.city        AS LE_CITY
                      , LED.state       AS LE_STATE
                      , LED.POSTAL_CODE AS LE_POSTAL_CODE
                      , LED.country     AS LE_COUNTRY
                        -- ,REPLACE(LED.address1,CHR(10),' ')||' | '||LED.city||' | '||LED.state||' | '||LED.POSTAL_CODE as LE_ADDRESS
                FROM
                        ar_payment_schedules_all ps
                      , ra_cust_trx_types_all    rct
                      , hz_cust_accounts         cust_acct
                      , RA_TERMS_VL              RTV
                      , hz_parties               party
                        -- , hz_party_sites partysite
                        -- , hz_locations location
                      , fun_all_business_units_v fub
                      , SHIP_TO
                      , BILL_TO
                      , LEGAL_ENTITY LED
                WHERE
                        1          =1
                AND     ps.gl_date <=(:P_AS_OF_DATE) --- need as per GL date or Trx Date
                AND     ps.class NOT IN ('PMT'
                                       , 'CM'
                                       , 'DM')
                AND     ps.cust_trx_type_seq_id = rct.cust_trx_type_seq_id
                AND     ps.customer_id          = cust_acct.cust_account_id
                AND     cust_acct.party_id      = party.party_id
                AND     fub.bu_id               = ps.org_id
                AND     ps.customer_id          = BILL_TO.cust_account_id(+)
                AND     ps.customer_id          = SHIP_TO.cust_account_id(+)
                AND     PS.term_id              = RTV.term_id(+)
                AND     PS.LEGAL_ENTITY_ID      = LED.LEGAL_ENTITY_ID(+)
				AND PS.TRX_NUMBER='1111000016'
                        -- and cust_acct.ACCOUNT_NUMBER='<ACCOUNT_NUMBER>'
                AND     (
                                (
                                        fub.bu_name ) IN (:P_BU_NAME)
                                OR COALESCE (:P_BU_NAME,NULL) IS NULL )
                AND     (
                                (
                                        cust_acct.account_number||'-'||party.party_name ) IN (:P_CUST_NUMBER)
                                OR COALESCE (:P_CUST_NUMBER,NULL) IS NULL )
                
                -- AND (
                -- (
                -- party.party_name ) IN (:P_CUST_NAME)
                -- OR COALESCE (:P_CUST_NAME,NULL) IS NULL )
        ) Main
      , Discount DS
where
        Main.term_id=ds.TERM_ID(+)
AND     Main.balance!=0
order BY
                        MAIN.invoice_date 