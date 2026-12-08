-- ============================================================
-- REPORT  : Aging Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_LOOKUP_CODES, AP_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, HZ_PARTIES, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V, ZX_LINES
-- PARAMS  : :P_AS_OF_DATE, :P_BUSINESSUNIT_NAME, :P_INVOICE_STATUS, :P_SUPPLIER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 80.sql (last saved 2025-07-28)
-- FAMILY  : F257 (master)
-- TAGS    : aging, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
ReportName/DataModelName: DPW AP Invoice Aging Report.xdo/DPW AP Invoice Aging DM.xdm
DataSetName: G_SUMMARY
Purpose: To dispaly supplier outstanding balances
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------        -------               ------------------------------
** 1                                        Initial Version
** 2    11-Nov-2021     Venkat V            Changes against INC0094969
***************************************************************************/
SELECT
  TO_CHAR(:p_as_of_date,'DD-Mon-YYYY','nls_date_language=english') p_date
, 'Total Payables Outstanding as of '||
    TO_CHAR(:p_as_of_date,'DD-Mon-YYYY','nls_date_language=english') label
,
   --INVOICE_CURRENCY_CODE CURRENCY_CODE,
   TO_CHAR(SYSDATE,'DD-Mon-YYYY','nls_date_language=english') run_date
, SEGMENT3
, SEGMENT1
, SEGMENT4
, SUPPLIER_NAME
, SUPPLIER_NUMBER
, ---Added by Srujana As per ANZ Business requirement---
  AMOUNT_REMAINING
, invoice_status
, DAYS_PAST_DUE
,
  (
    CASE
      WHEN DAYS_PAST_DUE <1
        THEN AMOUNT_REMAINING
        ELSE 0
    END
  )
  BUCKET_CURRENT
,
  (
    CASE
      WHEN DAYS_PAST_DUE BETWEEN 1 AND 30
        THEN AMOUNT_REMAINING
        ELSE 0
    END
  )
  BUCKET_1_30
,
  (
    CASE
      WHEN DAYS_PAST_DUE BETWEEN 31 AND 60
        THEN AMOUNT_REMAINING
        ELSE 0
    END
  )
  BUCKET_31_60
,
  (
    CASE
      WHEN DAYS_PAST_DUE BETWEEN 61 AND 90
        THEN AMOUNT_REMAINING
        ELSE 0
    END
  )
  BUCKET_61_90
,
  (
    CASE
      WHEN DAYS_PAST_DUE BETWEEN 91 AND 120
        THEN AMOUNT_REMAINING
        ELSE 0
    END
  )
  BUCKET_91_120
,
  (
    CASE
      WHEN DAYS_PAST_DUE BETWEEN 121 AND 180
        THEN AMOUNT_REMAINING
        ELSE 0
    END
  )
  BUCKET_121_180
,
  (
    CASE
      WHEN DAYS_PAST_DUE>180
        THEN AMOUNT_REMAINING
        ELSE 0
    END
  )
  BUCKET_ABOVE_180
,
   --GROSS_AMOUNT
  PAYMENT_SCHED_ID
, GL_CODE_COMB
FROM
  (
    SELECT
      gcc.segment3
    , gcc.segment1
    , gcc.segment4
    , NVL(pozv.vendor_name,hp.party_name)        SUPPLIER_NAME
    , pozv.segment1                              SUPPLIER_NUMBER
    , pozv.vendor_id                             VENDOR_ID
    , i.vendor_site_id                           CONTACT_SITE_ID
    , pozsv.vendor_site_code                     VENDOR_SITE_CODE
    , nvl(pozsv.state,' ')                       VENDOR_STATE
    , nvl(substr(pozsv.city,1,15),' ')           VENDOR_CITY
    , ps.payment_num                             REFERENCE_NUMBER
    , i.vendor_site_id                           ADDRESS_ID
    , nvl(substr(alc.displayed_field,1,20), ' ') INVOICE_TYPE
    ,
       --nvl(substr(i.invoice_type_lookup_code,1,20), ' ') INVOICE_TYPE,
       i.invoice_id                     PAYMENT_SCHED_ID
    , TO_CHAR(ps.due_date,'YYYY-MM-DD') DUE_DATE
    , i.accts_pay_code_combination_id   VENDOR_TRX_ID
    , i.invoice_num                     INVOICE_NUMBER
    , i.invoice_currency_code
    , to_char(i.invoice_date,'DD-MON-RRRR') INVOICE_DATE
    ,
       --ps.amount_remaining,
       --DECODE(i.invoice_currency_code,'AED',ps.amount_remaining,((nvl(ps.amount_remaining,0))*(nvl(i.exchange_rate,1)))) amount_remaining,
      /*(DECODE(i.invoice_currency_code,'AED',i.invoice_amount,ROUND(((nvl(i.invoice_amount,0))*(nvl(i.exchange_rate,1))),2)) -
      NVL((select ROUND(SUM(((NVL(AMOUNT,0)) * (nvl(exchange_rate,1)))),2) from ap_invoice_payments_all
      where invoice_id = i.invoice_id
      AND trunc(ACCOUNTING_DATE) <= :p_as_of_date),0)) amount_remaining,*/
      /*(DECODE(i.invoice_currency_code,'AED',i.invoice_amount,ROUND(((nvl(i.invoice_amount,0))*(nvl(i.exchange_rate,1))),2)) -
      NVL((SELECT
      DECODE(aia.invoice_currency_code,'AED',NVL(aia.amount_paid,0), ROUND(((NVL(aia.amount_paid,0)) * (nvl(aia.exchange_rate,1))),2))
      FROM
      (
      select max(aip.accounting_date), ai.INVOICE_CURRENCY_CODE,ai.INVOICE_AMOUNT,ai.AMOUNT_PAID, ai.exchange_rate
      from ap_invoice_payments_all aip, ap_invoices_all ai
      where aip.invoice_id = ai.invoice_id
      and aip.reversal_flag is null
      and ai.invoice_id = i.invoice_id
      and trunc(aip.accounting_date) <= :p_as_of_date
      group by ai.INVOICE_CURRENCY_CODE,ai.INVOICE_AMOUNT,ai.AMOUNT_PAID,ai.exchange_rate
      ) aia),0)) amount_remaining,*/
      -- below block was commented against INC0094969
      /* ((nvl((select sum(nvl(amount,0))
      from ap_invoice_lines_all
      where invoice_id= i.invoice_id -- 300000048493100
      and line_type_lookup_code <> 'PREPAY'),0)-nvl((nvl((select sum(nvl(aipa.AMOUNT_INV_CURR,0))
      from ap_invoice_payments_all aipa
      where nvl(aipa.reversal_flag,'N') != 'Y'
      and aipa.invoice_id = i.invoice_id
      and trunc(aipa.accounting_date) <=(:p_as_of_date)),0)+nvl((select  (-1)*(sum(nvl((ail.amount+nvl(zl.tax_amt,0)),0))) amt
      from ap_invoice_lines_all ail,zx_lines zl
      where ail.line_type_lookup_code = 'PREPAY'
      AND ail.amount < 0
      AND NVL(ail.discarded_flag,'N') <> 'Y'
      and ail.invoice_id=i.invoice_id
      and AIL.invoice_id=ZL.trx_id(+)
      and AIL.line_number=ZL.trx_line_number(+)
      and ZL.application_id(+) = 200
      and ZL.entity_code(+) = 'AP_INVOICES'),0)),0))*(nvl(i.exchange_rate,1))) amount_remaining, */
      /* Added below block against INC0094969 */
      ((nvl(
             (
               select
                 sum(nvl(amount,0))
               from
                 ap_invoice_distributions_all
               where
                 invoice_id                 = i.invoice_id
                 and line_type_lookup_code <> 'PREPAY'
                 and trunc(accounting_date)<=(:p_as_of_date)
            )
            ,0)-nvl((nvl(
                          (
                            select
                              sum(nvl(aipa.AMOUNT_INV_CURR,0))
                            from
                              ap_invoice_payments_all aipa
                            where
                              nvl(aipa.reversal_flag,'N')     != 'Y'
                              and aipa.invoice_id              = i.invoice_id
                              and trunc(aipa.accounting_date) <=(:p_as_of_date)
                         )
                         ,0)+nvl(
                                  (
                                    select
                                      (-1)*(sum(nvl((ail.amount+nvl(zl.tax_amt,0)),0))) amt
                                    from
                                      ap_invoice_lines_all ail
                                    , zx_lines             zl
                                    where
                                      ail.line_type_lookup_code        = 'PREPAY'
                                      AND ail.amount                   < 0
                                      AND NVL(ail.discarded_flag,'N') <> 'Y'
                                      and ail.invoice_id               =i.invoice_id
                                      and AIL.invoice_id               =ZL.trx_id(+)
                                      and AIL.line_number              =ZL.trx_line_number(+)
                                      and ZL.application_id(+)         = 200
                                      and ZL.entity_code(+)            = 'AP_INVOICES'
                                 )
                                 ,0)),0))*(nvl(i.exchange_rate,1))) amount_remaining
    ,
       -- changes ended for INC0094969
      ps.gross_amount
    , i.APPROVAL_STATUS                                                                                                                                        invoice_status
    , ceil(to_date(to_char(:p_as_of_date,'DD-MON-RRRR'),'DD-MON-RRRR') - ps.due_date)                                                                          DAYS_PAST_DUE
    , nvl(i.exchange_rate, 1)                                                                                                                                  EXCHANGE_RATE
    , fnd_flex_xml_publisher_apis.process_kff_combination_1('ACCT', 'GL', 'GL#', gcc.chart_of_accounts_id, NULL, gcc.code_combination_id, 'ALL', 'Y', 'VALUE') gl_code_comb
    FROM
      ap_payment_schedules_all ps
    , ap_invoices_all          i
    , hz_parties               hp
    , poz_suppliers_v          pozv
    ,
       --ap_poz_site_addr_assignment_v pozsv
      poz_supplier_sites_v     pozsv
    , ap_lookup_codes          alc
    , gl_code_combinations     gcc
    , fun_all_business_units_v fabuv
    WHERE
      1                                   =1
      AND i.invoice_id                    = ps.invoice_id
      AND i.approval_status              != 'ORA_DRAFT'
      AND i.party_id                      = hp.party_id
      AND i.vendor_id                     = pozv.vendor_id(+)
      AND i.vendor_site_id                = pozsv.vendor_site_id (+)
      AND i.accts_pay_code_combination_id = gcc.code_combination_id
      -- AND     i.cancelled_date IS NULL    -- cancelled_date  commented against INC0094969
      --AND     (nvl(ps.amount_remaining, 0) * nvl(i.exchange_rate,1))  != 0
      --AND nvl(i.payment_status_flag,'N') in ('N','P')
      AND alc.lookup_type = 'INVOICE TYPE'
      AND alc.lookup_code = i.invoice_type_lookup_code
      and i.org_id        =fabuv.bu_id
      and fabuv.bu_name   = Nvl(:P_BUSINESSUNIT_NAME, fabuv.bu_name)
     /*  and EXISTS
      (
        SELECT
          1
        FROM
          (
            SELECT distinct
              pr.role_id
            , pr.role_name
            , role.ACTIVE_FLAG
            , BU.BU_ID
            FROM
              fusion.FUN_ALL_BUSINESS_UNITS_V    bu
            , fusion.FUN_USER_ROLE_DATA_ASGNMNTS role
            , fusion.per_users                   pu
            , fusion.per_roles_dn_vl             pr
            WHERE
              role.org_id             = bu.bu_id
              AND pu.USER_GUID        = role.USER_GUID
              and role.ACTIVE_FLAG    ='Y'
              AND pu.USER_GUID        = FND_GLOBAL.USER_GUID --FILTERING WITH CURRENT USER
              AND pr.ROLE_COMMON_NAME = role.ROLE_NAME
              and bu.BU_ID            = fabuv.bu_id ---Refer the BU_ID from Transaction
          )
                               fuda
        , fnd_lookup_values_vl flv
        where
          to_char(fuda.ROLE_ID) = flv.lookup_code --Role id
          AND flv.enabled_flag  = 'Y'
          AND flv.lookup_type   = 'DPWBIP_FIN_AP'
          AND fuda.BU_ID        = fabuv.bu_id ---Refer the BU_ID from Transaction
      ) */
      --AND trunc(i.invoice_date) <= :p_as_of_date
      --AND trunc(i.gl_date) <= :p_as_of_date
      --AND pozv.segment1 = '10054'
      /*  AND i.org_id in (SELECT DISTINCT BU_ID
      FROM FUN_ALL_BUSINESS_UNITS_V FABU,
      FUN_USER_ROLE_DATA_ASGNMNTS FUR,
      PER_USERS PU
      WHERE FABU.BU_ID = FUR.ORG_ID
      AND FUR.USER_GUID = PU.USER_GUID
      AND PU.USER_GUID = FND_GLOBAL.USER_GUID) */
      AND exists
      (
        select
          1
        from
          ap_invoice_distributions_all aid
        where
          trunc(aid.accounting_date) <= (:p_as_of_date)
          and aid.invoice_id          = i.invoice_id
          and aid.CANCELLATION_FLAG   ='N'
      ) -- CANCELLATION_FLAG Added against INC0094969
  )
WHERE
  1=1
  AND
  (
    SUPPLIER_NAME IN (:p_supplier_name)
    OR least(:p_supplier_name) IS NULL
  )
  and
  (
    (
      :p_invoice_status in ('YES')
      and ap_invoices_pkg.get_posting_status (PAYMENT_SCHED_ID)='Y'
    )
    OR
    (
      :p_invoice_status in ('NO')
      and invoice_status <> 'APPROVED'
    )
  )
  AND amount_remaining<>0 -- Added against INC0094969
ORDER BY
  SUPPLIER_NAME
, SUPPLIER_NUMBER
, INVOICE_NUMBER