-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_COLLECTORS, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIPT_METHODS, AR_SYSTEM_PARAMETERS_ALL, EGP_SYSTEM_ITEMS_VL, HR_ALL_ORGANIZATION_UNITS_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_RULES, RA_SALESREPS, RA_TERMS_VL
-- PARAMS  : :P_BU, :P_CUST_NAME, :P_CUST_NUM, :P_DUE_DT, :P_END_DATE, :P_INVOICE_NUM, :P_OPEN_REC, :P_ST_DATE, :P_TRANS_TYPE, :P_TRX_CL, :P_TRX_ST
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 126.sql (last saved 2025-07-28)
-- FAMILY  : F168 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Trx_type as
        (
                Select
                        rctt.CUST_TRX_TYPE_ID         ,
                        rctt.NAME Trx_type_name       ,
                        rctt.DESCRIPTION Trx_type_desc,
                        rctt.TYPE                     ,
                        rctt.ACCOUNTING_AFFECT_FLAG   ,
                        rctt.CUST_TRX_TYPE_SEQ_ID
                from
                        RA_CUST_TRX_TYPES_ALL rctt),
        PaymentSchedule AS
        (
                SELECT
        PaymentSchedule.CUSTOMER_TRX_ID             , -- Main Join to RA_CUSTOMER_TRX_ALL
        PaymentSchedule.GL_DATE                     ,
        PaymentSchedule.DUE_DATE                    ,
        PaymentSchedule.CLASS                       ,
        PaymentSchedule.PAYMENT_SCHEDULE_ID         ,
        PaymentSchedule.STATUS AS                   ,
        PaymentSchedule.TRX_NUMBER                  ,
        PaymentSchedule.AMOUNT_DUE_REMAINING        ,
        PaymentSchedule.AMOUNT_DUE_ORIGINAL         ,
        --PaymentSchedule.TAX_ORIGINAL                ,
        PaymentSchedule.TAX_REMAINING               ,
        PaymentSchedule.COLLECTOR_LAST              ,
        PaymentSchedule.AMOUNT_LINE_ITEMS_REMAINING ,
        PaymentSchedule.FREIGHT_REMAINING           
        --PaymentSchedule.AMOUNT_LINE_ITEMS_ORIGINAL
FROM
        AR_PAYMENT_SCHEDULES_ALL PaymentSchedule ),
        TRX_CL AS
        (
                Select
                        LOOKUP_CODE,
                        MEANING TRX_CLASS
                from
                        AR_LOOKUPS
                Where
                        LOOKUP_TYPE = 'INV/CM' ),
        TRX_ST AS
        (
                Select
                        LOOKUP_CODE,
                        MEANING TRX_STATUS
                from
                        AR_LOOKUPS
                Where
                        LOOKUP_TYPE = 'INVOICE_TRX_STATUS' ) ,
        Bill_to_CUST AS
        (
                SELECT
                        HCA.CUST_ACCOUNT_ID                 ,
                        HCA.ACCOUNT_NUMBER CUST_ACCT_NUMBER ,
                        HCA.CUSTOMER_CLASS_CODE CUST_CLASS  ,
                        HCA.CUSTOMER_TYPE CUST_TYPE         ,
                        HCA.ACCOUNT_NAME CUST_ACCOUNT       ,
                        HP.Party_ID                         ,
                        HP.PARTY_NAME                       ,
                        HP.PARTY_NUMBER                     ,
                        HCSU.SITE_USE_ID                    ,
                        HCSU.CUST_ACCT_SITE_ID              ,
                        HPS.PARTY_SITE_ID                   ,
                        HPS.PARTY_SITE_NAME                 ,
                        HPS.LOCATION_ID                     ,
                        HL.CITY                             ,
                        HPS.PARTY_SITE_NUMBER               ,
                        HL.STATE                            ,
                        HL.ADDRESS1                         ,
                        HL.PROVINCE                         ,
                        HL.POSTAL_CODE                      ,
                        HL.COUNTRY
                FROM
                        HZ_CUST_ACCOUNTS HCA        ,
                        HZ_CUST_SITE_USES_ALL HCSU  ,
                        HZ_CUST_ACCT_SITES_ALL HCAS ,
                        HZ_PARTY_SITES HPS          ,
                        HZ_LOCATIONS HL             ,
                        HZ_PARTIES HP
                WHERE
                        HCA.PARTY_ID = HP.PARTY_ID
                        --AND HCA.ACCOUNT_NUMBER ='<ACCOUNT_NUMBER>'
                AND     HCA.CUST_ACCOUNT_ID    =HCAS.CUST_ACCOUNT_ID
                and     HCSU.CUST_ACCT_SITE_ID = HCAS.CUST_ACCT_SITE_ID
                AND     HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
                AND     HPS.LOCATION_ID        = HL.LOCATION_ID ),
        Ship_to_Cust as
        (
                Select
                        HP.PARTY_ID                        ,
                        HP.PARTY_NAME SHIP_TO_CUSTOMER_NAME,
                        HPSU.party_SITE_USE_ID             ,
                        HL.ADDRESS1                        ,
                        HL.CITY                            ,
                        HPS.PARTY_SITE_NUMBER              ,
                        HL.STATE                           ,
                        HL.PROVINCE                        ,
                        HL.POSTAL_CODE                     ,
                        HL.COUNTRY
                FROM
                        /* HZ_CUST_ACCOUNTS HCA        ,
                        HZ_CUST_SITE_USES_ALL HCSU  ,
                        HZ_CUST_ACCT_SITES_ALL HCAS ,*/
                        HZ_PARTY_SITE_USES HPSU ,
                        HZ_PARTY_SITES HPS      ,
                        HZ_LOCATIONS HL         ,
                        HZ_PARTIES HP
                WHERE
                        HPSU.PARTY_SITE_ID                        = HPS.PARTY_SITE_ID(+)
                AND     HL.LOCATION_ID(                        +) = HPS.LOCATION_ID ),
        Item_Num as
        (
                SELECT
                        eg.INVENTORY_ITEM_ID        ,
                        rctl.CUSTOMER_TRX_line_ID   ,
                        sysp.item_validation_org_id ,
                        eg.ITEM_NUMBER
                FROM
                        EGP_SYSTEM_ITEMS_VL EG        ,
                        ra_customer_trx_lines_all rctl,
                        ar_system_parameters_all sysp
                where
                        rctl.org_id = sysp.org_id
                and     (
                                (
                                        rctl.inventory_item_id is not null
                                and sysp.item_validation_org_id = eg.organization_id)
                        or rctl.inventory_item_id is null))
SELECT
        --XLE.NAME Legal_Entity_Name ,
        HRO.NAME BUSINESS_UNIT     ,
        RCT.CUSTOMER_TRX_ID        ,
        RCT.TRX_NUMBER             ,
        TRX_CL.TRX_CLASS           ,
        RABS.NAME TRX_SOURCE       ,
        RCT.COMPLETE_FLAG Complete ,
        RCT.TRX_DATE TRX_DATE      ,
        --To_Char(GL_DIST_DATE.GL_DATE,'YYYY-MM-DD')
        TRX_ST.TRX_STATUS                                                           ,
        RCT.WAYBILL_NUMBER Billing_Num                                              ,
        RCT.CREATION_DATE CREATION_DATE                                             ,
        RCT.SET_OF_BOOKS_ID                                                         ,
        DECODE(RCTL.INTERFACE_LINE_CONTEXT                                          ,
                        'Century'                                                   ,RCTL.INTERFACE_LINE_ATTRIBUTE2,
                                NULL) PO_NUMBER                                     ,
        Trx_type.ACCOUNTING_AFFECT_FLAG OPEN_RECEIVABLE                             ,
        RCT.PREVIOUS_CUSTOMER_TRX_ID                                                ,
        RCT.COMMENTS                                                                ,
        RCT.INVOICE_CURRENCY_CODE                                                   ,
        RCT.LEGAL_ENTITY_ID                                                         ,
        RCT.SOURCE_DOCUMENT_TYPE                                                    ,
        RAR.NAME INVOICING_RULE                                                     ,
        RAS.NAME PRIMARY_SALESPERSON                                                ,
        ARRM.NAME RECEIPT_METHOD                                                    ,
        RCT1.TRX_NUMBER CROSS_REF_NUMBER                                            ,
        Trx_type.Trx_type_name                                                      ,
        Trx_type.Trx_type_desc                                                      ,
        RTV.NAME Term_Name                                                          ,
        RTV.DESCRIPTION Term_Desc                                                   ,
        PaymentSchedule.DUE_DATE DUE_DATE                                           ,
        PaymentSchedule.AMOUNT_DUE_REMAINING                                        ,
        PaymentSchedule.AMOUNT_LINE_ITEMS_REMAINING                                 ,
        PaymentSchedule.FREIGHT_REMAINING                                           ,
        PaymentSchedule.TAX_REMAINING                                               ,
        PaymentSchedule.AMOUNT_DUE_ORIGINAL                                         ,
        ARC.NAME Collector                                                          ,
        RCTL.LINE_NUMBER                                                            ,
        RCTL.CUSTOMER_TRX_LINE_ID                                                   ,
        RCTL.LINE_TYPE                                                              ,
        RCTL.INVENTORY_ITEM_ID                                                      ,
        RCTL.DESCRIPTION                                                            ,
        Item_Num.ITEM_NUMBER                                                        ,
        RCTL.QUANTITY_INVOICED                                                      ,
        RCTL.UOM_CODE                                                               ,
        RCTL.UNIT_SELLING_PRICE                                                     ,
        RCTL.EXTENDED_AMOUNT                                                        ,
        DECODE (RCT.INVOICE_CURRENCY_CODE                                           ,
                        'USD'                                                       ,RCTL.EXTENDED_AMOUNT,
                                RCTL.EXTENDED_AMOUNT*RCT.EXCHANGE_RATE) ACCTD_AMOUNT, --Func Currency
        RCTL.TAX_RATE                                                               ,
        Bill_to_CUST.CUST_ACCT_NUMBER BILL_TO_CUSTOMER_NUMBER                       ,
        Bill_to_CUST.PARTY_NAME BILL_TO_CUSTOMER_NAME                               ,
        Bill_to_CUST.CITY BILL_TO_CITY                                              ,
        NVL(Bill_to_CUST.PROVINCE, Bill_to_CUST.STATE) BILL_TO_STATE                ,
        Bill_to_CUST.ADDRESS1 BILL_TO_ADDRESS                                       ,
        Bill_to_CUST.COUNTRY BILL_TO_COUNTRY                                        ,
        Bill_to_CUST.POSTAL_CODE BILL_TO_POSTAL_CODE                                ,
        Ship_to_Cust.SHIP_TO_CUSTOMER_NAME                                          ,
        Ship_to_Cust.ADDRESS1 SHIP_TO_ADDRESS                                       ,
        Ship_to_Cust.CITY SHIP_TO_CITY                                              ,
        NVL(Ship_to_Cust.PROVINCE, Ship_to_Cust.STATE ) SHIP_TO_STATE               ,
        Ship_to_Cust.COUNTRY SHIP_TO_COUNTRY                                        ,
        Ship_to_Cust.POSTAL_CODE SHIP_TO_POSTAL_CODE
FROM
        RA_CUSTOMER_TRX_ALL RCT         ,
        RA_CUSTOMER_TRX_LINES_ALL RCTL  ,
        RA_TERMS_VL RTV                 ,
        HR_ALL_ORGANIZATION_UNITS_VL HRO,
        --XLE_ENTITY_PROFILES XLE        ,
        Trx_type                  ,
        PaymentSchedule           ,
        RA_BATCH_SOURCES_ALL RABS ,
        RA_RULES RAR              ,
        RA_SALESREPS RAS          ,
        AR_RECEIPT_METHODS ARRM   ,
        RA_CUSTOMER_TRX_ALL RCT1  ,
        AR_COLLECTORS ARC         ,
        TRX_CL                    ,
        TRX_ST                    ,
        Bill_to_CUST              ,
        Ship_to_Cust              ,
        Item_Num
WHERE
        RCT.CUSTOMER_TRX_ID =RCTL.CUSTOMER_TRX_ID
        --AND     RCT.LEGAL_ENTITY_ID             =XLE.LEGAL_ENTITY_ID
AND     RCT.ORG_ID                      = HRO.ORGANIZATION_ID
AND     RCT.CUST_TRX_TYPE_SEQ_ID        =Trx_type.CUST_TRX_TYPE_SEQ_ID
AND     RCT.TERM_ID                     =RTV.TERM_ID(                     +)
AND     RCT.CUSTOMER_TRX_ID             = PaymentSchedule.CUSTOMER_TRX_ID(+)
AND     RCT.BATCH_SOURCE_SEQ_ID         = RABS.BATCH_SOURCE_SEQ_ID (      +)
AND     RCT.INVOICING_RULE_ID           = RAR.RULE_ID (                   +)
AND     RCT.PRIMARY_RESOURCE_SALESREP_ID= RAS.RESOURCE_SALESREP_ID(       +)
AND     RCT.RECEIPT_METHOD_ID           = ARRM.RECEIPT_METHOD_ID(         +)
AND     RCT.RELATED_CUSTOMER_TRX_ID     = RCT1.CUSTOMER_TRX_ID(           +)
AND     PaymentSchedule.COLLECTOR_LAST  = ARC.COLLECTOR_ID (              +)
AND     Trx_type.TYPE                   =TRX_CL.LOOKUP_CODE(              +)
AND     PaymentSchedule.STATUS          =TRX_ST.LOOKUP_CODE(              +)
AND     RCT.BILL_TO_CUSTOMER_ID         = Bill_to_CUST.CUST_ACCOUNT_ID(   +)
AND     RCT.BILL_TO_SITE_USE_ID         = Bill_to_CUST.SITE_USE_ID(       +)
AND     RCT.ship_to_party_id            = Ship_to_Cust.PARTY_ID (         +)
AND     RCT.ship_to_party_site_use_id   = Ship_to_Cust.party_SITE_USE_ID( +)
AND     RCTL.INVENTORY_ITEM_ID          =ITEM_NUM.INVENTORY_ITEM_ID(      +)
and     RCTL.CUSTOMER_TRX_LINE_ID       =ITEM_NUM.CUSTOMER_TRX_LINE_ID(   +)
        ---Parameters
AND     (
                RCT.TRX_NUMBER IN (:P_INVOICE_NUM )
        OR COALESCE(:P_INVOICE_NUM, NULL) IS NULL )
AND     Trx_type.TYPE IN (:P_TRANS_TYPE)
AND     RCT.TRX_DATE between :P_ST_Date and :P_END_Date
AND     (
                Bill_to_CUST.CUST_ACCT_NUMBER IN (:P_CUST_NUM )
        OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
AND     (
                Bill_to_CUST.PARTY_NAME IN (:P_CUST_NAME )
        OR COALESCE(:P_CUST_NAME, NULL) IS NULL )
AND     (
                Trx_type.ACCOUNTING_AFFECT_FLAG IN (:P_OPEN_REC )
        OR COALESCE(:P_OPEN_REC, NULL) IS NULL )
AND     TRX_CL.TRX_CLASS  in NVL(:P_TRX_CL,TRX_CL.TRX_CLASS)
AND     TRX_ST.TRX_STATUS in NVL(:P_TRX_ST,TRX_ST.TRX_STATUS)
AND     HRO.NAME                =(:P_BU)
AND     PaymentSchedule.DUE_DATE<=:P_DUE_DT
        --AND     RACT.ship_to_party_contact_id =  RACO_SHIP_PARTY.party_id (+)
        --AND     rct.trx_number like '1234567891'
ORDER BY
        RCT.TRX_NUMBER