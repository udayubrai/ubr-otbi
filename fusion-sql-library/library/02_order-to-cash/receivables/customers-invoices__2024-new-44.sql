-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_LOOKUPS, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_PARTIES, IEX_LOOKUPS_V, RA_CM_REQUESTS_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :BINDREQUESTID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 44.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        RaCmRequestsAll.ORG_ID
      , RaCmRequestsAll.REQUEST_ID
      , RaCmRequestsAll.CUSTOMER_TRX_ID
      , ABS(RaCmRequestsAll.TOTAL_AMOUNT) INVOICE_REQ_DISP_AMT
      , TransactionHeaderEO.TRX_NUMBER
      , TransactionHeaderEO.BILL_TO_CUSTOMER_ID
      , TransactionHeaderEO.INVOICE_CURRENCY_CODE
      , CustomerAccountPEO.ACCOUNT_NUMBER
      , PartyPEO1.PARTY_NAME BILL_TO_NAME
      , PartyPEO1.PARTY_NUMBER BILL_TO_NUMBER
      , (
                SELECT
                        MEANING
                FROM
                        AR_LOOKUPS
                WHERE
                        LOOKUP_TYPE='CREDIT_MEMO_REASON'
                AND     LOOKUP_CODE=RaCmRequestsAll.CM_REASON_CODE) AS DISPUTE_REASON_CODE
      , bu.bu_name ORG_NAME
      , PartyPEO1.PARTY_NAME SHIP_TO_NAME
      , (
                SELECT
                        MEANING
                FROM
                        IEX_LOOKUPS_V
                WHERE
                        LOOKUP_TYPE                       = 'ORA_IEX_DISPUTE_TYPE_CODE'
                AND     RaCmRequestsAll.dispute_type_code = lookup_code) AS DISPUTE_TYPE
      , (
                SELECT
                        TransactionHeaderEO.TRX_NUMBER
                FROM
                        RA_CM_REQUESTS_ALL RaCmRequestsAll
                      , RA_CUSTOMER_TRX_ALL TransactionHeaderEO
                WHERE
                        RaCmRequestsAll.REQUEST_ID=:bindRequestId
                and     TransactionHeaderEO.customer_trx_id = RaCmRequestsAll.CM_CUSTOMER_TRX_ID) as CREDIT_MEMO_NUMBER
FROM
        RA_CM_REQUESTS_ALL RaCmRequestsAll
      , RA_CUSTOMER_TRX_ALL TransactionHeaderEO
      , HZ_PARTIES PartyPEO1
      , HZ_CUST_ACCOUNTS CustomerAccountPEO
      , FUN_ALL_BUSINESS_UNITS_V bu
WHERE
        RaCmRequestsAll.REQUEST_ID=:bindRequestId
AND     RaCmRequestsAll.CUSTOMER_TRX_ID   =TransactionHeaderEO.CUSTOMER_TRX_ID
AND     PartyPEO1.party_id                =CustomerAccountPEO.party_id
AND     CustomerAccountPEO.cust_account_id=TransactionHeaderEO.bill_to_customer_id
AND     PartyPEO1.party_id                =CustomerAccountPEO.party_id
AND     bu.bu_id                          =RaCmRequestsAll.org_id