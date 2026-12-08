-- ============================================================
-- REPORT  : Receipts Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, IEX_LOOKUPS_V, PER_PERSON_NAMES_F_V, PER_USERS, RA_BATCH_SOURCES_ALL, RA_CM_REQUESTS_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, XLE_ENTITY_PROFILES
-- PARAMS  : :BINDREQUESTID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 45.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        bu.bu_name ORG_NAME
            , RaCmRequestsAll.CUSTOMER_TRX_ID
            , RaCustomerTrxAll.DOC_SEQUENCE_VALUE
            , RaCustomerTrxAll.TRX_NUMBER
            , RaCustomerTrxAll.TRX_DATE
            , RaCmRequestsAll.REQUEST_ID
            , BillToParty.PARTY_NAME BILL_TO_NAME
            , BillToParty.PARTY_NUMBER BILL_TO_NUMBER
            , CustomerAccountSiteUsePEO.LOCATION BILL_TO_SITE
            , ShipToParty.PARTY_NAME SHIP_TO_NAME
            , PartySitePEOShipTo.PARTY_SITE_NUMBER SHIP_TO_SITE
            , RaCustomerTrxAll.INVOICE_CURRENCY_CODE
            , RaCustomerTrxAll.exchange_date EXCHANGE_DATE
            , RaCustomerTrxAll.exchange_rate EXCHANGE_RATE
            , RaCustomerTrxAll.exchange_rate_type EXCHANGE_RATE_TYPE
            , RaCustomerTrxAll.PURCHASE_ORDER
            , RaCustomerTrxAll.PURCHASE_ORDER_DATE
            , RaCustomerTrxAll.COMPLETE_FLAG
            , DECODE(RaCustomerTrxAll.printing_count
              , NULL, 'No'
                      , 'Yes') TH_PRINTED
            , RaCustomerTrxAll.TRX_NUMBER CREDIT_MEMO_NUMBER
            , DECODE(NVL(Receipt.RECEIPT_COUNT,0)
              ,0,'No'
                      ,'Yes') RECEIPTS_EXISTS
      , (
                SELECT
                        DECODE(COUNT(*)
                              ,0,'No'
                                      ,'Yes')
                FROM
                        AR_RECEIVABLE_APPLICATIONS_ALL ar_reciev
                WHERE
                        ar_reciev.APPLICATION_TYPE        ='CM'
                AND     ar_reciev.Applied_Customer_Trx_Id =RaCmRequestsAll.Customer_Trx_ID ) TH_CREDITED
            , BillToPartySales.PARTY_NAME    AS PRIMARY_SALES_REP_NAME
            , BillToPartySales.email_address AS PRIMARY_SALES_REP_EMAIL
            , RaBatchSourcesAll.NAME         AS BATCH_SOURCE_NAME
            , RaCustTrxTypesAll.NAME         AS TRANSACTION_TYPE_NAME
            , sp.default_country Country_code
            , DECODE(NVL(Ajustment.ADJUSTMENT_COUNT,0)
              ,0,'No'
                      ,'Yes') ADJUSMENTS_EXISTS
      , RaCmRequestsAll.TERMS_SEQUENCE_NUMBER TH_TERMS_SEQUENCE_NUMBER
      , RaCmRequestsAll.CREATION_DATE DISPUTE_CREATION_DATE
      , (
                SELECT
                        DISPUTE_SECTION_LOOKUP.MEANING
                FROM
                        IEX_LOOKUPS_V DISPUTE_SECTION_LOOKUP
                WHERE
                        DISPUTE_SECTION_LOOKUP.LOOKUP_TYPE = 'IEX_DISPUTED_SECTION'
                AND     DISPUTE_SECTION_LOOKUP.LOOKUP_CODE = RaCmRequestsAll.DISPUTE_SECTION_CODE ) DISPUTE_SECTION_CODE
      , (
                SELECT
                        MEANING
                FROM
                        AR_LOOKUPS
                WHERE
                        NVL(ENABLED_FLAG, 'Y') = 'Y'
                AND     TRUNC(SYSDATE) BETWEEN NVL(START_DATE_ACTIVE, TRUNC(SYSDATE))
                AND     NVL(END_DATE_ACTIVE, TRUNC(SYSDATE))
                AND     LOOKUP_TYPE    = 'CREDIT_MEMO_REASON'
                AND     LOOKUP_CODE(+) = RaCmRequestsAll.CM_REASON_CODE ) AS DISPUTE_REASON_CODE
      , (
                SELECT
                        MEANING
                FROM
                        IEX_LOOKUPS_V
                WHERE
                        NVL(ENABLED_FLAG, 'Y') = 'Y'
                AND     TRUNC(SYSDATE) BETWEEN NVL(START_DATE_ACTIVE, TRUNC(SYSDATE))
                AND     NVL(END_DATE_ACTIVE, TRUNC(SYSDATE))
                AND     LOOKUP_TYPE    = 'ORA_IEX_DISPUTE_TYPE_CODE'
                AND     LOOKUP_CODE(+) = RaCmRequestsAll.DISPUTE_TYPE_CODE ) AS DISPUTE_TYPE
      , (
                SELECT
                        MEANING
                FROM
                        IEX_LOOKUPS_V
                WHERE
                        NVL(ENABLED_FLAG, 'Y') = 'Y'
                AND     TRUNC(SYSDATE) BETWEEN NVL(START_DATE_ACTIVE, TRUNC(SYSDATE))
                AND     NVL(END_DATE_ACTIVE, TRUNC(SYSDATE))
                AND     LOOKUP_TYPE    = 'ORA_IEX_REBILL_GROUP_CODE'
                AND     LOOKUP_CODE(+) = RaCmRequestsAll.REBILL_GROUP_CODE ) AS REBILL_GROUP
      , ABS(RaCmRequestsAll.TOTAL_AMOUNT) INVOICE_REQ_DISP_AMT
      , RaCmRequestsAll.REBILL_NUMBER REBILL_NUM
      , (
                SELECT
                        Display_Name
                FROM
                        Per_Person_Names_F_V pn
                      , per_users ps
                WHERE
                        pn.Person_Id = ps.Person_Id
                AND     ps.username  = RaCmRequestsAll.CREATED_BY ) COLLECTOR_NAME
      , RaCmRequestsAll.COMMENTS TH_COMMENTS
      , RaCmRequestsAll.INTERNAL_COMMENT INTERNAL_COMMENTS
      , Receipt.RECEIPT_NUMBERS
      , Receipt.RECEIPT_COUNT
      , NVL(Receipt.SUM_OF_RECEIPTS,0) SUM_OF_RECEIPTS
      , Ajustment.ADJUSTMENT_NUMBERS
      , Ajustment.ADJUSTMENT_COUNT
      , NVL(Ajustment.SUM_OF_ADJUSTMENTS,0) SUM_OF_ADJUSTMENTS
      , RaCustomerTrxAll.INTERFACE_HEADER_CONTEXT
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE1
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE2
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE3
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE4
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE5
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE6
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE7
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE8
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE9
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE10
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE11
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE12
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE13
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE14
      , RaCustomerTrxAll.INTERFACE_HEADER_ATTRIBUTE15
FROM
        HZ_PARTIES BillToParty
      , HZ_CUST_ACCOUNTS BillToCustomerAccount
      , RA_CM_REQUESTS_ALL RaCmRequestsAll
      , RA_CUSTOMER_TRX_ALL RaCustomerTrxAll
      , HZ_PARTIES ShipToParty
      , GL_LEDGERS ledger
      , HZ_CUST_SITE_USES_ALL CustomerAccountSiteUsePEO
      , HZ_PARTY_SITE_USES PartySiteUsePEOShipTo
      , HZ_PARTY_SITES PartySitePEOShipTo
      , RA_CUST_TRX_TYPES_ALL RaCustTrxTypesAll
      , XLE_ENTITY_PROFILES XleEntityProfiles
      , RA_BATCH_SOURCES_ALL RaBatchSourcesAll
      , JTF_RS_SALESREPS ResourceSalesrepPEO
      , (
                SELECT
                        (listagg(AD.ADJUSTMENT_NUMBER,', ') within GROUP ( ORDER BY AD.ADJUSTMENT_NUMBER)) AS ADJUSTMENT_NUMBERS
                      , COUNT(AD.ADJUSTMENT_NUMBER) ADJUSTMENT_COUNT
                      , SUM(AD.amount) SUM_OF_ADJUSTMENTS
                      , AD.CUSTOMER_TRX_ID
                FROM
                        AR_ADJUSTMENTS_ALL AD
                WHERE
                        AD.ADJUSTMENT_TYPE<>'C'
                AND     AD.STATUS         ='A'
                GROUP BY
                        AD.CUSTOMER_TRX_ID ) Ajustment
      , (
                SELECT
                        listagg(CR.RECEIPT_NUMBER,', ') within GROUP ( ORDER BY CR.RECEIPT_NUMBER) AS RECEIPT_NUMBERS
                      , COUNT(CR.RECEIPT_NUMBER) RECEIPT_COUNT
                      , SUM(APP.AMOUNT_APPLIED) SUM_OF_RECEIPTS
                      , APP.APPLIED_CUSTOMER_TRX_ID
                FROM
                        AR_CASH_RECEIPTS_ALL CR
                      , AR_PAYMENT_SCHEDULES_ALL PS
                      , AR_RECEIVABLE_APPLICATIONS_ALL APP
                      , AR_CASH_RECEIPT_HISTORY_ALL CRH
                WHERE
                        APP.STATUS                      = 'APP'
                AND     APP.APPLICATION_TYPE            ='CASH'
                AND     APP.CASH_RECEIPT_ID             = CR.CASH_RECEIPT_ID
                AND     APP.APPLIED_PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
                AND     CR.CASH_RECEIPT_ID              = CRH.CASH_RECEIPT_ID
                AND     CRH.CURRENT_RECORD_FLAG         = 'Y'
                GROUP BY
                        APP.APPLIED_CUSTOMER_TRX_ID ) Receipt
      , (
                SELECT
                        rct.customer_trx_id
                      , hp.party_name
                      , hp.email_address
                FROM
                        HZ_PARTIES hp
                      , jtf_rs_salesreps jrs
                      , ra_customer_trx_all rct
                WHERE
                        hp.party_id(             +) = jrs.resource_id
                AND     jrs.resource_salesrep_id(+) =rct.PRIMARY_RESOURCE_SALESREP_ID
                AND     jrs.status                  ='A' ) BillToPartySales
      , ar_system_parameters_all sp
      , FUN_ALL_BUSINESS_UNITS_V bu
WHERE
        RaCustomerTrxAll.customer_trx_id      =RaCmRequestsAll.customer_trx_id
AND     RaCustomerTrxAll.SHIP_TO_PARTY_ID     = ShipToParty.PARTY_ID(+)
AND     BillToCustomerAccount.cust_account_id = RaCustomerTrxAll.bill_to_customer_id
AND     BillToParty.party_id                  =BillToCustomerAccount.party_id
AND     RaCustomerTrxAll.set_of_books_id      = ledger.ledger_id
AND     bu.bu_id                              = RaCmRequestsAll.org_id
AND     RaCmRequestsAll.request_id =:bindRequestId
AND     CustomerAccountSiteUsePEO.SITE_USE_ID( +) = RaCustomerTrxAll.PAYING_SITE_USE_ID
AND     PartySitePEOShipTo.Party_Site_id(      +) = PartySiteUsePEOShipTo.Party_Site_Id
AND     RaCustTrxTypesAll.CUST_TRX_TYPE_SEQ_ID(+) = RaCustomerTrxAll.CUST_TRX_TYPE_SEQ_ID
AND     RaCustomerTrxAll.Legal_Entity_id          = XleEntityProfiles.Legal_Entity_id
AND     RaBatchSourcesAll.BATCH_SOURCE_SEQ_ID(   +)  = RaCustomerTrxAll.BATCH_SOURCE_SEQ_ID
AND     ResourceSalesrepPEO.RESOURCE_SALESREP_ID(+)  = RaCustomerTrxAll.PRIMARY_RESOURCE_SALESREP_ID
AND     BillToPartySales.customer_trx_id(        +)  = RaCmRequestsAll.Customer_Trx_ID
AND     Ajustment.customer_trx_id(               +)  = RaCmRequestsAll.Customer_Trx_ID
AND     Receipt.APPLIED_CUSTOMER_TRX_ID(         +)  = RaCmRequestsAll.CUSTOMER_TRX_ID
AND     PartySiteUsePEOShipTo.Party_Site_Use_Id( +)  = RaCustomerTrxAll.Ship_To_Party_Site_Use_Id
AND     sp.org_id                                    = RaCustomerTrxAll.org_id