-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, FND_LOOKUP_VALUES, FND_LOOKUP_VALUES_TL, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES, IBY_PAYMENTS_ALL, PO_HEADERS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BU, :P_IN_AS_OF_DATE, :P_INV_TYPE, :P_LE, :P_ORDER_BY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 674.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- +------------------------------------------------------------------------------------------------ +
-- |                      Copyright (c) 2024 Automus  All rights reserved                            |
-- |                                                                                                 |
-- +------------------------------------------------------------------------------------------------ +
-- |Project Name    : Verra Mobility                                                                 |
-- |Data Model Name : VERRA Open AP Invoice on As Of Date DM                                         |
-- |            ---------------                                                                      |
-- |                                                                                                 |
-- |Version  Date        Author                Remarks                                               |
-- |-------- ----------- --------------------- ----------------------------------------------------- |
-- |1.0      29-01-2025  Prinal Randhe  		Baselined Version                            		 |
-- |2.0      16-04-2026  Uday Bhaskar  		Added Approval status, Due date                   		 |
-- +------------------------------------------------------------------------------------------------ +
WITH STATUS AS 
     (
            SELECT
                   FLVT.MEANING
                 , FLVT.LOOKUP_CODE
                 , FLVT.LANGUAGE
                 , FLVT.LOOKUP_TYPE
                 , FLVT.VIEW_APPLICATION_ID
                 , FLVT.SET_ID
            FROM   FND_LOOKUP_VALUES_TL FLVT
            WHERE  FLVT.LOOKUP_TYPE         = 'AP_WFAPPROVAL_STATUS'
            AND    FLVT.VIEW_APPLICATION_ID = 200
            AND    FLVT.SET_ID              = 0
            AND    FLVT.LANGUAGE            = 'US' )
select
       main.*
FROM   (
                SELECT
                         INTY.MEANING                            INVOICE_TYPE
                       , POZ.SEGMENT1                            SUPPLIER_NUMBER
                       , NVL(Hz.PARTY_NAME, HP1.PARTY_NAME)      SUPPLIER
                       , POZSITE.VENDOR_SITE_CODE                SITE
                       , xep.name                                legal_entity
                       , BU.BU_NAME                              BUSINESS_UNIT
                       , TO_CHAR(AIA.INVOICE_DATE, 'yyyy-mm-dd') INV_DATE
                       , -->(DD-MMM-YYYY)->DESIGN SPECT
                         AIA.INVOICE_NUM
                       , AIA.INVOICE_AMOUNT
                       ,
                         --  ( aia.invoice_amount - aia.amount_paid )                             ,
                         (
                           CASE
                           WHEN
                             AIA.INVOICE_AMOUNT <> 0
                           THEN
                             ( AIA.INVOICE_AMOUNT - NVL(AIA.AMOUNT_PAID, 0) )
                           ELSE
                             0
                           END )                   "UNPAID AMOUNT"
                       , AIA.INVOICE_CURRENCY_CODE CURRENCY
                       , AIA.DESCRIPTION           INVOICE_DESCRIPTION
                       , PHA.SEGMENT1              IDENTIFY_PO
                       , (
                                SELECT
                                       MAX(TO_CHAR(PD.PAYMENT_DATE, 'yyyy-mm-dd'))
                                FROM   AP_INVOICES_ALL         AIA1
                                     , AP_INVOICE_PAYMENTS_ALL APS
                                     , AP_CHECKS_ALL           ACA
                                     , IBY_PAYMENTS_ALL        PD
                                WHERE  AIA1.PAYMENT_STATUS_FLAG = 'P'
                                AND    AIA1.INVOICE_ID          = APS.INVOICE_ID
                                AND    APS.CHECK_ID             = ACA.CHECK_ID
                                AND    ACA.PAYMENT_ID           = PD.PAYMENT_ID
                                AND    AIA1.INVOICE_ID          = AIA.INVOICE_ID ) PAYMENT_DATE
                       , AIA.WFAPPROVAL_STATUS
                       ,  TO_CHAR(AIPA.DUE_DATE, 'yyyy-mm-dd') DUE_DATE
					   , status.MEANING 
                FROM     AP_INVOICES_ALL          AIA
                       , POZ_SUPPLIERS            POZ
                       , POZ_SUPPLIER_SITES_ALL_M POZSITE
                       , HZ_PARTIES               HZ
                       , FUN_ALL_BUSINESS_UNITS_V BU
                       , PO_HEADERS_ALL           PHA
                       , hz_parties               hp1
                       , FND_LOOKUP_VALUES        INTY
                       , xle_entity_profiles      xep
                       , AP_PAYMENT_SCHEDULES_ALL AIPA
                       , STATUS
                         /*(
                         SELECT
                         AIA.INVOICE_ID PAY_ID,
                         (
                         CASE
                         WHEN AIA.PAYMENT_STATUS_FLAG = 'P' THEN
                         MAX(TO_CHAR(PD.PAYMENT_DATE, 'DD-MON-YYYY', 'NLS_DATE_LANGUAGE=English'))
                         ELSE
                         ' '
                         END
                         )              PAY_DATE
                         --AIA.INVOICE_NUM
                         FROM
                         AP_INVOICES_ALL         AIA,
                         AP_INVOICE_PAYMENTS_ALL APS,
                         AP_CHECKS_ALL           ACA,
                         IBY_PAYMENTS_ALL        PD
                         WHERE
                         1 = 1
                         AND AIA.INVOICE_ID = APS.INVOICE_ID (+)
                         AND APS.CHECK_ID = ACA.CHECK_ID (+)
                         AND ACA.PAYMENT_ID = PD.PAYMENT_ID (+)
                         			--and aia.invoice_num in ('2157459_1','20012025001')
                         GROUP BY
                         AIA.INVOICE_ID,
                         PD.PAYMENT_DATE,
                         AIA.PAYMENT_STATUS_FLAG
                         )                        PAY */
                WHERE    1                  = 1
                AND      AIA.INVOICE_ID     = AIPA.INVOICE_ID (      +)
                AND      AIA.VENDOR_ID      = POZ.VENDOR_ID(         +)
                and      AIA.PARTY_ID       = HP1.PARTY_ID (         +)
                AND      POZ.PARTY_ID       = HZ.PARTY_ID(           +)
                AND      AIA.VENDOR_SITE_ID = POZSITE.VENDOR_SITE_ID(+)
                AND      AIA.ORG_ID         = BU.BU_ID
                AND      AIA.PO_HEADER_ID   = PHA.PO_HEADER_ID (+)
                         --AND AIA.INVOICE_TYPE_LOOKUP_CODE IN ( 'CREDIT', 'STANDARD' )
                AND      AIA.PAYMENT_STATUS_FLAG      <> 'Y'
                AND      AIA.INVOICE_TYPE_LOOKUP_CODE = INTY.LOOKUP_CODE
                AND      INTY.LOOKUP_TYPE             = 'INVOICE TYPE'
                AND      INTY.LANGUAGE                = USERENV('lang')
                and      aia.LEGAL_ENTITY_ID          =xep.LEGAL_ENTITY_ID
                         -- AND AIA.INVOICE_ID = PAY.PAY_ID
                AND      TRUNC(AIA.INVOICE_DATE) <= TRUNC(NVL(:P_IN_AS_OF_DATE, AIA.INVOICE_DATE))
                AND      AIA.WFAPPROVAL_STATUS   =status.LOOKUP_CODE(+)
                         --   AND AIA.INVOICE_NUM IN ( '2003' )
                         --and inty.meaning='Payment request'
                         --AND aia.invoice_num IN ('CAD-ATS-WIRE-1002','BT-9088-101','CAD-ATS-OSC-1003')
                ORDER BY (
                           CASE
                           WHEN
                             :p_order_by in ('Invoice_Type')
                           THEN
                             INTY.MEANING
                           WHEN
                             :p_order_by in ('Supplier')
                           THEN
                             NVL(upper(Hz.PARTY_NAME), upper(HP1.PARTY_NAME))
                           WHEN
                             :p_order_by in ('Date')
                           THEN
                             TO_CHAR(AIA.INVOICE_DATE, 'yyyy-mm-dd' )
                           END ) )main
where  1=1
       --parameters
and    (
         main.INVOICE_TYPE in ( :p_inv_type )
         or LEAST(:p_inv_type) is null )
and    (
         main.BUSINESS_UNIT in (:p_bu)
         or least(:p_bu) is null)
and    (
         main.legal_entity in (:p_le)
         or least(:p_le) is null)
       /*
       	parameter query
       	select
       to_char(:P_in_AS_OF_DATE,'yyyy-mm-dd')  as PDATE
       from dual
       	
       	*/