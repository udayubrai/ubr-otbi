-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, FND_LOOKUP_VALUES, HR_ALL_ORGANIZATION_UNITS_VL, HR_ORGANIZATION_V, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, PO_NUM, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_BU, :P_CUST_NAME, :P_CUST_NUM, :P_DUE_DT, :P_END_DATE, :P_INV_CUR, :P_INVOICE_NUM, :P_ST_DATE, :P_TRANS_TYPE, :P_TRX_CL, :P_TRX_ST
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 254.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--Invoice details by store
Select
        a.*                                                                                                                                                                             ,
        (a.Product_Native+a.Service_Native+a.Freight_Native+a.HST_Federal_Native + a.HST_Provincial_Native+ a.GST_Native+a.Sales_tax_Native+a.VAT_tax_Native+a.HST_NATIVE) TOTAL_NATIVE ,
        (a.Product_Func  + a.Service_Func + a.Freight_Func + a.HST_Federal_func + a.HST_Provincial_func+ a.GST_func+a.Sales_Tax_Func+ a.VAT_tax_func +a.HST_func) TOTAL_FUNC
from
        (
                With Bill_to_CUST AS
                        (
                                SELECT
                                        HCA.CUST_ACCOUNT_ID                 ,
                                        HCA.ACCOUNT_NUMBER CUST_ACCT_NUMBER ,
                                        HP.PARTY_NAME                       ,
                                        HCSU.SITE_USE_ID                    ,
                                        HL.CITY                             ,
                                        HL.STATE                            ,
                                        HL.ADDRESS1                         ,
                                        HL.PROVINCE                         ,
                                        HL.POSTAL_CODE                      ,
                                        HL.COUNTRY
                                        /*HCA.CUSTOMER_TYPE CUST_TYPE                   ,
                                        HCA.ACCOUNT_NAME CUST_ACCOUNT                 ,
                                        HP.Party_ID                                   ,
                                        HP.PARTY_NUMBER                               ,
                                        HPS.PARTY_SITE_NUMBER                         ,
                                        HCSU.SITE_USE_ID                              ,
                                        HCSU.CUST_ACCT_SITE_ID                        ,
                                        HPS.PARTY_SITE_ID                             ,
                                        HPS.PARTY_SITE_NAME                           ,
                                        HPS.LOCATION_ID                               ,
                                        HCA.CUSTOMER_CLASS_CODE CUST_CLASS*/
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
                                AND     HPS.LOCATION_ID        = HL.LOCATION_ID ) ,
                        Warehs as
                        (
                                Select
                                        T2.CUSTOMER_TRX_ID ,
                                        ( LISTAGG(T2.Wh_name, ';' ON OVERFLOW TRUNCATE) WITHIN GROUP (ORDER BY T2.CUSTOMER_TRX_ID,T2.Wh_name)) Warehouse_name
                                FROM
                                        (
                                                Select DISTINCT
                                                        RAL.CUSTOMER_TRX_ID CUSTOMER_TRX_ID ,
                                                        HRV.Name Wh_name
                                                FROM
                                                        RA_CUSTOMER_TRX_LINES_ALL RAL ,
                                                        HR_ORGANIZATION_v hrv
                                                WHERE
                                                        1=1
                                                        --and RAL.CUSTOMER_TRX_ID=1002
                                                and     ral.warehouse_id=hrv.organization_id)T2
                                group by
                                        T2.CUSTOMER_TRX_ID) ,
                        Trx_type as
                        (
                                Select
                                        rctt.NAME Trx_type_name  ,
                                        rctt.CUST_TRX_TYPE_SEQ_ID,
                                        rctt.TYPE Trx_type_code
                                        /*rctt.CUST_TRX_TYPE_ID ,
                                        rctt.DESCRIPTION Trx_type_desc ,
                                        ,
                                        DECODE(rctt.ACCOUNTING_AFFECT_FLAG,
                                        'Y','Y','N') ACCOUNTING_AFFECT_FLAG    ,*/
                                from
                                        RA_CUST_TRX_TYPES_ALL rctt) ,
                        PaymentSchedule AS
                        (
                                SELECT
                                        PaymentSchedule.CUSTOMER_TRX_ID      , -- Main Join to RA_CUSTOMER_TRX_ALL
                                        PaymentSchedule.GL_DATE              ,
                                        PaymentSchedule.DUE_DATE             ,
                                        PaymentSchedule.STATUS               ,
                                        PaymentSchedule.AMOUNT_DUE_REMAINING ,
                                        PaymentSchedule.ACCTD_AMOUNT_DUE_REMAINING
                                        /*PaymentSchedule.CLASS                ,
                                        PaymentSchedule.PAYMENT_SCHEDULE_ID  ,
                                        PaymentSchedule.TRX_NUMBER           ,
                                        PaymentSchedule.AMOUNT_DUE_ORIGINAL  ,
                                        --PaymentSchedule.TAX_ORIGINAL                ,
                                        PaymentSchedule.TAX_REMAINING               ,
                                        PaymentSchedule.COLLECTOR_LAST              ,
                                        PaymentSchedule.AMOUNT_LINE_ITEMS_REMAINING ,
                                        PaymentSchedule.FREIGHT_REMAINING
                                        --PaymentSchedule.AMOUNT_LINE_ITEMS_ORIGINAL*/
                                FROM
                                        AR_PAYMENT_SCHEDULES_ALL PaymentSchedule ) ,
                        TRX_CL AS
                        (
                                Select
                                        LOOKUP_CODE ,
                                        MEANING TRX_CLASS
                                from
                                        AR_LOOKUPS
                                Where
                                        LOOKUP_TYPE = 'INV/CM' ) ,
                        TRX_ST AS
                        (
                                Select
                                        LOOKUP_CODE ,
                                        MEANING TRX_STATUS
                                from
                                        AR_LOOKUPS
                                Where
                                        LOOKUP_TYPE = 'INVOICE_TRX_STATUS' ) ,
                        Tax_Detail as
                        (
                                select
                                        customer_trx_id       ,
                                        trx_number            ,
                                        HST_Federal_Native    ,
                                        HST_Provincial_Native ,
                                        GST_Native
                                from
                                        (
                                                Select
                                                        customer_trx_id ,
                                                        trx_number      ,
                                                        description     ,
                                                        sum(tax_amt) tax1
                                                from
                                                        (
                                                                select
                                                                        line.customer_trx_id ,
                                                                        zx.trx_number        ,
                                                                        zx.tax_amt           ,
                                                                        fnd.description
                                                                        /*,zx.tax_line_id
                                                                        ,zx.tax_rate_code
                                                                        ,zx.tax_amt_funcl_curr*/
                                                                from
                                                                        zx_lines zx           ,
                                                                        fnd_lookup_values fnd ,
                                                                        ra_customer_trx_lines_all line
                                                                where
                                                                        1=1
                                                                        --and     zx.tax_line_id in (1902115,1902116,1902117,1902118,1902119)
                                                                and     zx.tax_rate_code=fnd.lookup_code
                                                                and     zx.tax_line_id  =line.tax_line_id
                                                                and     fnd.lookup_type ='MD AR TAX LOOKUP')
                                                group by
                                                        description     ,
                                                        customer_trx_id ,
                                                        trx_number ) pivot ( sum( tax1)
                                for description in ( 'HST Federal Native' HST_Federal_Native     ,
                                                   'HST Provincial Native' HST_Provincial_Native ,
                                                   'GST Native' GST_Native ) ))                  ,
                        Tax_Detail_func as
                        (
                                select
                                        customer_trx_id     ,
                                        trx_number          ,
                                        HST_Federal_Func    ,
                                        HST_Provincial_Func ,
                                        GST_Func
                                from
                                        (
                                                Select
                                                        customer_trx_id ,
                                                        trx_number      ,
                                                        description     ,
                                                        sum(TAX_AMT_FUNCL_CURR) tax_func
                                                from
                                                        (
                                                                select
                                                                        line.customer_trx_id  ,
                                                                        zx.trx_number         ,
                                                                        zx.TAX_AMT_FUNCL_CURR ,
                                                                        fnd.description
                                                                        /*,zx.tax_line_id
                                                                        ,zx.tax_rate_code
                                                                        ,zx.tax_amt_funcl_curr*/
                                                                from
                                                                        zx_lines zx           ,
                                                                        fnd_lookup_values fnd ,
                                                                        ra_customer_trx_lines_all line
                                                                where
                                                                        1=1
                                                                        --and     zx.tax_line_id in (1902115,1902116,1902117,1902118,1902119)
                                                                and     zx.tax_rate_code=fnd.lookup_code
                                                                and     zx.tax_line_id  =line.tax_line_id
                                                                and     fnd.lookup_type ='MD AR TAX LOOKUP')
                                                group by
                                                        description     ,
                                                        customer_trx_id ,
                                                        trx_number ) pivot ( sum( tax_func)
                                for description in ( 'HST Federal Native' HST_Federal_Func     ,
                                                   'HST Provincial Native' HST_Provincial_Func ,
                                                   'GST Native' GST_Func ) ))                  ,
                        Sales_tax_Native as
                        (
                                select
                                        customer_trx_id ,
                                        trx_number      ,
                                        Sales_tax_Native
                                from
                                        (
                                                Select
                                                        customer_trx_id ,
                                                        trx_number      ,
                                                        description     ,
                                                        sum(TAX_AMT) Sales_tax_Native
                                                from
                                                        (
                                                                select
                                                                        line.customer_trx_id ,
                                                                        zx.trx_number        ,
                                                                        zx.TAX_AMT           ,
                                                                        fnd.description
                                                                        /*,zx.tax_line_id
                                                                        ,zx.tax_rate_code
                                                                        ,zx.tax_amt_funcl_curr*/
                                                                from
                                                                        zx_lines zx           ,
                                                                        fnd_lookup_values fnd ,
                                                                        ra_customer_trx_lines_all line
                                                                where
                                                                        1=1
                                                                        --and     zx.tax_line_id in (1902115,1902116,1902117,1902118,1902119)
                                                                and     SUBSTR (zx.tax_rate_code, INSTR(tax_rate_code, 'U', 1))=fnd.lookup_code
                                                                and     zx.tax_line_id                                         =line.tax_line_id
                                                                and     fnd.lookup_type                                        ='MD AR TAX LOOKUP'
                                                                and     fnd.lookup_code                                        ='US TAX')
                                                group by
                                                        description     ,
                                                        customer_trx_id ,
                                                        trx_number ) pivot ( sum( Sales_tax_Native)
                                for description in ( 'Sales Tax Native' Sales_tax_Native ) )) ,
                        Sales_Tax_func as
                        (
                                select
                                        customer_trx_id ,
                                        trx_number      ,
                                        Sales_Tax_Func
                                from
                                        (
                                                Select
                                                        customer_trx_id ,
                                                        trx_number      ,
                                                        description     ,
                                                        sum(TAX_AMT) Sales_tax_func
                                                from
                                                        (
                                                                select
                                                                        line.customer_trx_id ,
                                                                        zx.trx_number        ,
                                                                        zx.TAX_AMT           ,
                                                                        fnd.description
                                                                        /*,zx.tax_line_id
                                                                        ,zx.tax_rate_code
                                                                        ,zx.tax_amt_funcl_curr*/
                                                                from
                                                                        zx_lines zx           ,
                                                                        fnd_lookup_values fnd ,
                                                                        ra_customer_trx_lines_all line
                                                                where
                                                                        1=1
                                                                        ---     and     zx.tax_line_id in (1902115,1902116,1902117,1902118,1902119)
                                                                and     SUBSTR (zx.tax_rate_code, INSTR(tax_rate_code, 'U', 1))=fnd.lookup_code
                                                                and     zx.tax_line_id                                         =line.tax_line_id
                                                                and     fnd.lookup_type                                        ='MD AR TAX LOOKUP'
                                                                and     fnd.lookup_code                                        ='US TAX')
                                                group by
                                                        description     ,
                                                        customer_trx_id ,
                                                        trx_number ) pivot ( sum( Sales_tax_func)
                                for description in ( 'Sales Tax Native' Sales_Tax_Func ) )) ,
                        VAT_tax_Native as
                        (
                                select
                                        customer_trx_id ,
                                        trx_number      ,
                                        VAT_tax_Native
                                from
                                        (
                                                Select
                                                        customer_trx_id ,
                                                        trx_number      ,
                                                        description     ,
                                                        sum(TAX_AMT) VAT_tax_Native
                                                from
                                                        (
                                                                select
                                                                        line.customer_trx_id ,
                                                                        zx.trx_number        ,
                                                                        zx.TAX_AMT           ,
                                                                        fnd.description
                                                                        /*,zx.tax_line_id
                                                                        ,zx.tax_rate_code
                                                                        ,zx.tax_amt_funcl_curr*/
                                                                from
                                                                        zx_lines zx           ,
                                                                        fnd_lookup_values fnd ,
                                                                        ra_customer_trx_lines_all line
                                                                where
                                                                        1=1
                                                                        --and     zx.tax_line_id in (1902115,1902116,1902117,1902118,1902119)
                                                                and     SUBSTR (zx.tax_rate_code, INSTR(tax_rate_code, 'V', 1))=fnd.lookup_code
                                                                and     zx.tax_line_id                                         =line.tax_line_id
                                                                and     fnd.lookup_type                                        ='MD AR TAX LOOKUP'
                                                                and     fnd.lookup_code                                        ='VAT')
                                                group by
                                                        description     ,
                                                        customer_trx_id ,
                                                        trx_number ) pivot ( sum( VAT_tax_Native)
                                for description in ( 'VAT Tax Native' VAT_tax_Native ) )) ,
                        VAT_tax_func as
                        (
                                select
                                        customer_trx_id ,
                                        trx_number      ,
                                        VAT_tax_func
                                from
                                        (
                                                Select
                                                        customer_trx_id ,
                                                        trx_number      ,
                                                        description     ,
                                                        sum(tax_amt_funcl_curr) VAT_tax_func
                                                from
                                                        (
                                                                select
                                                                        line.customer_trx_id  ,
                                                                        zx.trx_number         ,
                                                                        zx.tax_amt_funcl_curr ,
                                                                        fnd.description
                                                                        /*,zx.tax_line_id
                                                                        ,zx.tax_rate_code
                                                                        ,zx.tax_amt_funcl_curr*/
                                                                from
                                                                        zx_lines zx           ,
                                                                        fnd_lookup_values fnd ,
                                                                        ra_customer_trx_lines_all line
                                                                where
                                                                        1=1
                                                                        --and     zx.tax_line_id in (1902115,1902116,1902117,1902118,1902119)
                                                                and     SUBSTR (zx.tax_rate_code, INSTR(tax_rate_code, 'V', 1))=fnd.lookup_code
                                                                and     zx.tax_line_id                                         =line.tax_line_id
                                                                and     fnd.lookup_type                                        ='MD AR TAX LOOKUP'
                                                                and     fnd.lookup_code                                        ='VAT')
                                                group by
                                                        description     ,
                                                        customer_trx_id ,
                                                        trx_number ) pivot ( sum( VAT_tax_func)
                                for description in ( 'VAT Tax Native' VAT_tax_func ) )),
                        PO_NUM as
                        (
                                Select
                                        T3.CUSTOMER_TRX_ID ,
                                        ( LISTAGG(T3.PO, ';' ON OVERFLOW TRUNCATE) WITHIN GROUP (ORDER BY T3.CUSTOMER_TRX_ID,T3.PO)) PO_NUMBER
                                FROM
                                        (
                                                Select DISTINCT
                                                        RAL.CUSTOMER_TRX_ID               ,
                                                        DECODE(RAL.INTERFACE_LINE_CONTEXT ,
                                                                        'Century'         , RAL.INTERFACE_LINE_ATTRIBUTE3,
                                                                                NULL) PO
                                                FROM
                                                        RA_CUSTOMER_TRX_LINES_ALL RAL
                                                --WHERE
                                                --RAL.CUSTOMER_TRX_ID = rct.customer_trx_id
                                        )T3
                                group by
                                        T3.CUSTOMER_TRX_ID)
                        select
                                HRO.NAME BUSINESS_UNIT                                       ,
                                RCT.CUSTOMER_TRX_ID                                          ,
                                RCT.TRX_NUMBER                                               ,
                                RCT.TRX_DATE                                                 ,
                                RCT.CREATION_DATE CREATION_DATE                              ,
                                RCT.INVOICE_CURRENCY_CODE                                    ,
                                --RBA.NAME BATCH_NAME                                          ,
                                --RABS.NAME TRX_SOURCE                                         ,
                                Bill_to_CUST.CUST_ACCT_NUMBER BILL_TO_CUSTOMER_NUMBER        ,
                                Bill_to_CUST.PARTY_NAME BILL_TO_CUSTOMER_NAME                ,
                                NVL(Bill_to_CUST.PROVINCE, Bill_to_CUST.STATE) BILL_TO_STATE ,
                                Bill_to_CUST.ADDRESS1 BILL_TO_ADDRESS                        ,
                                Bill_to_CUST.COUNTRY BILL_TO_COUNTRY                         ,
                                PaymentSchedule.DUE_DATE                                     ,
                                PaymentSchedule.AMOUNT_DUE_REMAINING                         ,
                                PaymentSchedule.ACCTD_AMOUNT_DUE_REMAINING                   ,
                                TRX_CL.TRX_CLASS                                             ,
                                Trx_type.Trx_type_name                                       ,
                                TRX_ST.TRX_STATUS                                            ,
                                Warehs.Warehouse_name                                        ,
                                nvl(
                                (
                                        Select
                                                LISTAGG(T2.SALES_ORDER, ';') WITHIN GROUP (ORDER BY T2.CUSTOMER_TRX_ID,T2.SALES_ORDER) Sales
                                        FROM
                                                (
                                                        Select DISTINCT
                                                                RAL.CUSTOMER_TRX_ID ,
                                                                RAL.SALES_ORDER
                                                        FROM
                                                                RA_CUSTOMER_TRX_LINES_ALL RAL
                                                        WHERE
                                                                RAL.CUSTOMER_TRX_ID = rct.customer_trx_id)T2 ),null) sales_order,
                                NVL(
                                (
                                        select
                                                SUM(NVL(extended_amount,0))
                                        from
                                                ra_customer_trx_lines_all line
                                        where
                                                rct.customer_trx_id = line.customer_trx_id
                                        and     line.line_type      = 'LINE'
                                        --and     line.inventory_item_id is not null
                                ),0) Product_Native ,
                                NVL(
                                (
                                        select
                                                sum(NVL(DECODE (RCT.INVOICE_CURRENCY_CODE ,
                                                                'USD'                     ,line.EXTENDED_AMOUNT ,
                                                                        line.EXTENDED_AMOUNT*RCT.EXCHANGE_RATE),0))
                                        from
                                                ra_customer_trx_lines_all line
                                        where
                                                rct.customer_trx_id = line.customer_trx_id
                                        and     line.line_type      = 'LINE'
                                        --and     line.inventory_item_id is not null
                                ),0) Product_Func ,
                                NVL(
                                (
                                        select
                                                --line.customer_trx_id,
                                                --fnd.meaning,
                                                SUM(NVL(extended_amount,0))
                                        from
                                                ra_customer_trx_lines_all line ,
                                                fnd_lookup_values fnd
                                        where
                                                rct.customer_trx_id = line.customer_trx_id
                                        and     line.line_type      = 'LINE'
                                        and     line.inventory_item_id is null
                                        and     line.INTERFACE_LINE_ATTRIBUTE8 =fnd.lookup_code
                                        and     fnd.lookup_type                ='MD AR VAS LOOKUP' ),0) Service_Native ,
                                NVL(
                                (
                                        select
                                                sum(NVL(DECODE (RCT.INVOICE_CURRENCY_CODE ,
                                                                'USD'                     ,line.EXTENDED_AMOUNT ,
                                                                        line.EXTENDED_AMOUNT*RCT.EXCHANGE_RATE),0))
                                        from
                                                ra_customer_trx_lines_all line ,
                                                fnd_lookup_values fnd
                                        where
                                                rct.customer_trx_id = line.customer_trx_id
                                        and     line.line_type      = 'LINE'
                                        and     line.inventory_item_id is null
                                        and     line.INTERFACE_LINE_ATTRIBUTE8 =fnd.lookup_code
                                        and     fnd.lookup_type                ='MD AR VAS LOOKUP' ),0) Service_Func ,
                                NVL(
                                (
                                        select
                                                SUM(extended_amount)
                                        from
                                                ra_customer_trx_lines_all line
                                        where
                                                rct.customer_trx_id = line.customer_trx_id
                                        and     line.line_type      = 'FREIGHT'),0) Freight_Native ,
                                NVL(
                                (
                                        select
                                                sum(NVL(DECODE (RCT.INVOICE_CURRENCY_CODE ,
                                                                'USD'                     ,line.EXTENDED_AMOUNT ,
                                                                        line.EXTENDED_AMOUNT*RCT.EXCHANGE_RATE),0))
                                        from
                                                ra_customer_trx_lines_all line
                                        where
                                                rct.customer_trx_id = line.customer_trx_id
                                        and     line.line_type      = 'FREIGHT'),0) Freight_Func                             ,
                                NVL(Tax_Detail.HST_Federal_Native,0) HST_Federal_Native                                      ,
                                NVL(Tax_Detail.HST_Provincial_Native,0) HST_Provincial_Native                                ,
                                NVL(Tax_Detail.GST_Native,0) GST_Native                                                      ,
                                NVL(Tax_Detail_func.HST_Federal_func,0) HST_Federal_func                                     ,
                                NVL(Tax_Detail_func.HST_Provincial_func ,0) HST_Provincial_func                              ,
                                NVL(Tax_Detail_func.GST_func,0) GST_func                                                     ,
                                NVL(Sales_tax_func.Sales_Tax_Func,0) Sales_Tax_Func                                          ,
                                NVL(Sales_tax_Native.Sales_tax_Native,0) Sales_tax_Native                                    ,
                                NVL(VAT_tax_Native.VAT_tax_Native,0) VAT_tax_Native                                          ,
                                NVL(VAT_tax_func.VAT_tax_func,0) VAT_tax_func                                                ,
                                (NVL(Tax_Detail.HST_Federal_Native,0)     + NVL(Tax_Detail.HST_Provincial_Native,0) ) HST_NATIVE ,
                                (NVL(Tax_Detail_func.HST_Federal_func ,0) + NVL(Tax_Detail_func.HST_Provincial_func,0) ) HST_func,
                                NVL(RCT.PURCHASE_ORDER ,PO_NUM.PO_NUMBER) PO_NUMBER
                        from
                                ra_customer_trx_all RCT          ,
                                HR_ALL_ORGANIZATION_UNITS_VL HRO ,
                                --RA_BATCHES_ALL RBA               ,
                                --RA_BATCH_SOURCES_ALL RABS        ,
                                Bill_to_CUST                     ,
                                Warehs                           ,
                                Trx_type                         ,
                                PaymentSchedule                  ,
                                TRX_CL                           ,
                                TRX_ST                           ,
                                Tax_Detail                       ,
                                Tax_Detail_func                  ,
                                Sales_tax_func                   ,
                                Sales_tax_Native                 ,
                                VAT_tax_Native                   ,
                                VAT_tax_func                     ,
                                PO_NUM
                        Where
                                1                        =1
                        AND     RCT.ORG_ID               = HRO.ORGANIZATION_ID
                        AND     RCT.CUST_TRX_TYPE_SEQ_ID =Trx_type.CUST_TRX_TYPE_SEQ_ID
                        --AND     RCT.BATCH_ID             =RBA.BATCH_ID(                      +)
                        --AND     RCT.BATCH_SOURCE_SEQ_ID  = RABS.BATCH_SOURCE_SEQ_ID (        +)
                        AND     RCT.BILL_TO_CUSTOMER_ID  = Bill_to_CUST.CUST_ACCOUNT_ID(     +)
                        AND     RCT.BILL_TO_SITE_USE_ID  = Bill_to_CUST.SITE_USE_ID(         +)
                        AND     RCT.customer_trx_id      = Warehs.customer_trx_id(           +)
                        AND     RCT.CUSTOMER_TRX_ID      = PaymentSchedule.CUSTOMER_TRX_ID(  +)
                        AND     Trx_type.Trx_type_code   =TRX_CL.LOOKUP_CODE(                +)
                        AND     PaymentSchedule.STATUS   =TRX_ST.LOOKUP_CODE(                +)
                        AND     RCT.customer_trx_id      = Tax_Detail.customer_trx_id(       +)
                        AND     RCT.customer_trx_id      = Tax_Detail_func.customer_trx_id(  +)
                        AND     RCT.customer_trx_id      = Sales_tax_func.customer_trx_id(   +)
                        AND     RCT.customer_trx_id      = Sales_tax_Native.customer_trx_id( +)
                        AND     RCT.customer_trx_id      = VAT_tax_Native.customer_trx_id(   +)
                        AND     RCT.customer_trx_id      = VAT_tax_func.customer_trx_id(     +)
                        AND     RCT.customer_trx_id      = PO_NUM.customer_trx_id(           +)
                                /*  and     RCT.customer_trx_id                                        in (18001,1002,
                                8247,2043                                         ,
                                2044,13937                                        ,
                                13953,13954                                       ,
                                300000064206731,300000064206770                   ,
                                31001,31002                                       ,
                                31003,300000066105705)*/
                                ---Parameters
                        AND     (
                                        RCT.TRX_NUMBER IN (:P_INVOICE_NUM )
                                OR COALESCE(:P_INVOICE_NUM, NULL) IS NULL )
                                -- AND     ( (:P_INVOICE_NUM) IS NULL  OR ( ( RCT.trx_number) LIKE --('%'||:P_INVOICE_NUM||'%') ) )
                        AND     (
                                        Trx_type.Trx_type_name IN (:P_TRANS_TYPE )
                                OR COALESCE(:P_TRANS_TYPE, NULL) IS NULL )
                        AND     (
                                        TRX_ST.TRX_STATUS IN (:P_TRX_ST )
                                OR COALESCE(:P_TRX_ST, NULL) IS NULL )
                        AND     (
                                        TRX_CL.TRX_CLASS IN (:P_TRX_CL )
                                OR COALESCE(:P_TRX_CL, NULL) IS NULL )
                        AND     RCT.TRX_DATE between :P_ST_Date and :P_END_Date
                        AND     (
                                        Bill_to_CUST.CUST_ACCT_NUMBER IN (:P_CUST_NUM )
                                OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
                        AND     (
                                        Bill_to_CUST.PARTY_NAME IN (:P_CUST_NAME )
                                OR COALESCE(:P_CUST_NAME, NULL) IS NULL )
                       /* AND     (
                                        RABS.NAME IN (:P_TRX_SOUR)
                                OR COALESCE(:P_TRX_SOUR, NULL) IS NULL )*/
                        AND     (
                                        RCT.INVOICE_CURRENCY_CODE IN (:P_INV_CUR )
                                OR COALESCE(:P_INV_CUR, NULL) IS NULL )
                        AND     HRO.NAME                =(:P_BU)
                        AND     PaymentSchedule.DUE_DATE<=NVL(:P_DUE_DT,add_months(sysdate,(12*10)))
                                --AND     rct.trx_number like '1234567891'
                        ORDER BY
                                TRX_Type.Trx_type_code ,
                                RCT.TRX_NUMBER) a