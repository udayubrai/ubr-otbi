-- ============================================================
-- REPORT  : Tax Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, FUN_ALL_BUSINESS_UNITS_V, POZ_SITE_ASSIGNMENTS_ALL_M, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V, ZX_WHT_TAX_CLASSIFICATION_V, ZX_WITHHOLDING_LINES
-- PARAMS  : :P_BU_ID, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 934.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  FABU.BU_NAME         as BU_NAME
  , AIA.INVOICE_NUM    as INVOICE_NUM
  , AIA.INVOICE_AMOUNT as INVOICE_AMOUNT
  , sum(nvl(AIDA.AMOUNT,0)) wht_amount
  , AIA.INVOICE_DATE          as INVOICE_DATE
  , PSV.VENDOR_NAME           as VENDOR_NAME
  , PSV.SEGMENT1              as VENDOR_NO
  , PSSV.VENDOR_SITE_CODE     as VENDOR_SITE_CODE
  , PSSV.PARTY_SITE_NAME      as PARTY_SITE_NAME
  , AIA.INVOICE_CURRENCY_CODE as INVOICE_CURRENCY_CODE
  , ZWL.TAX_RATE              as I_TAX_RATE
  , ZWL.TAX_RATE_CODE         as I_TAX_RATE_CODE
  , ZWL.TAX_RATE_CODE         as I_TAX_RATE_NAME
  , ZWL.TAX_REGIME_CODE       as I_TAX_REGIME_CODE
  , AIDA.PERIOD_NAME          as I_PERIOD_NAME
  , ZWL.PAYMENT_DATE          as PAYMENT_DATE
  , ACA.CHECK_DATE            as CHECK_DATE
  , wht.PERCENTAGE_RATE Supplier_tax_rate
  , wht.name supplier_tax_CODE
  , (
    case
    when
      ZWL.TAX_RATE_CODE=wht.name
      and ZWL.TAX_RATE =wht.PERCENTAGE_RATE
    then
      'No'
    else
      'Yes'
    end) difference_Y_N
from
  AP_CHECKS_ALL ACA
  , AP_INVOICE_PAYMENTS_ALL AIPA
  , ZX_WITHHOLDING_LINES ZWL
  , AP_INVOICE_DISTRIBUTIONS_ALL AIDA
  , POZ_SUPPLIER_SITES_V PSSV
  , POZ_SUPPLIERS_V PSV
  , FUN_ALL_BUSINESS_UNITS_V FABU
  , AP_INVOICES_ALL AIA
  , (
    select
      PSA.VENDOR_SITE_ID
      , PSA.BU_ID
      , ZWT.NAME as NAME
      , ZRV.TAX_REGIME_CODE
      , ZRV.TAX
      , ZRV.PERCENTAGE_RATE
    from
      ZX_RATES_VL ZRV
      , ZX_WHT_TAX_CLASSIFICATION_V ZWT
      , POZ_SITE_ASSIGNMENTS_ALL_M PSA
    where
      1                 =1
    and PSA.AWT_GROUP_ID=ZWT.GROUP_ID
    and ZWT.NAME        =ZRV.TAX_RATE_CODE)wht
where
  1=1
and (
    ZWL.TAX_RATE_CODE          <>wht.name
  or ZWL.TAX_RATE              <>wht.PERCENTAGE_RATE )
and AIA.VENDOR_SITE_ID         =wht.VENDOR_SITE_ID(+)
and AIA.ORG_ID                 =wht.BU_ID(         +)
and AIA.ORG_ID                 =FABU.BU_ID
and AIA.VENDOR_SITE_ID         =PSSV.VENDOR_SITE_ID
and PSV.VENDOR_ID              =PSSV.VENDOR_ID
and AIA.VENDOR_ID              =PSV.VENDOR_ID
and AIA.INVOICE_ID             =AIDA.INVOICE_ID
and AIDA.INVOICE_ID            =ZWL.TRX_ID
and AIDA.SUMMARY_TAX_LINE_ID   =ZWL.SUMMARY_TAX_LINE_ID
and AIDA.AWT_TAX_RATE_ID       =ZWL.TAX_RATE_ID
and AIDA.DETAIL_TAX_LINE_ID    =ZWL.TAX_LINE_ID
and AIA.INVOICE_ID             =AIPA.INVOICE_ID(+)
and AIPA.CHECK_ID              =ACA.CHECK_ID(   +)
and AIDA.LINE_TYPE_LOOKUP_CODE = 'AWT'
and ZWL.TAX_TYPE_CODE          = 'AWT'
and FABU.BU_ID=:P_BU_ID
and AIDA.PERIOD_NAME =:P_Period
  --and AIA.INVOICE_ID=300000030735218
group by
  FABU.BU_NAME
  , AIA.INVOICE_NUM
  , AIA.INVOICE_AMOUNT
  , AIA.INVOICE_DATE
  , PSV.VENDOR_NAME
  , PSV.SEGMENT1
  , PSSV.VENDOR_SITE_CODE
  , PSSV.PARTY_SITE_NAME
  , AIA.INVOICE_CURRENCY_CODE
  , ZWL.TAX_RATE
  , ZWL.TAX_RATE_CODE
  , ZWL.TAX_REGIME_CODE
  , AIDA.PERIOD_NAME
  , ZWL.PAYMENT_DATE
  , ACA.CHECK_DATE
  ,wht.PERCENTAGE_RATE
  ,wht.name