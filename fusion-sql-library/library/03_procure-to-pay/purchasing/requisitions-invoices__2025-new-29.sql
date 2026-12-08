-- ============================================================
-- REPORT  : Requisitions Invoices (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_PERIODS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V
-- PARAMS  : :P_BU, :P_FROM, :P_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 29@2024-11-18_131442 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : requisitions, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH  Budget_GL AS
  (
    select
      XCB.NAME                  as NAME
      , XB.BUDGET_CCID          as BUDGET_CCID
      , XB.PERIOD_NAME          as PERIOD_NAME
      , nvl(XB.BUDGET_AMOUNT,0) as BUDGET_AMOUNT
      , XBC.SEGMENT_VALUE1      as SEGMENT_VALUE1
      , XBC.SEGMENT_VALUE2      as SEGMENT_VALUE2
      , XBC.SEGMENT_VALUE3      as SEGMENT_VALUE3
      , XBC.SEGMENT_VALUE4      as SEGMENT_VALUE4
      , XBC.SEGMENT_VALUE5      as SEGMENT_VALUE5
      , XBC.SEGMENT_VALUE6      as SEGMENT_VALUE6
    from
      XCC_BUDGET_ACCOUNTS XBC
      , XCC_BALANCES_V XB
      , XCC_CONTROL_BUDGETS XCB
    where
      XCB.CONTROL_BUDGET_ID =XB.CONTROL_BUDGET_ID
    and XB.BUDGET_CCID      =XBC.BUDGET_CODE_COMBINATION_ID
    and XCB.PERIOD_SET_NAME ='SFC Calendar'
    and XCB.STATUS_CODE     ='IN_USE' )
  ,PO AS
  (
    SELECT
      PHA.PO_HEADER_ID
      ,PHA.SEGMENT1 PO_NUM
      ,PRH.REQUISITION_NUMBER
      , PHA.CURRENCY_CODE PO_CURRENCY
      ,PHA.RATE PO_EX_RATE
      , pha.ATTRIBUTE9 PO_LINE_DFF
      ,bg.BUDGET_AMOUNT PO_BUDGET_AMT
      ,bg.NAME PO_BUGET_NAME
      ,PHA.vendor_id
      ,pha.vendor_site_id
      ,aila.invoice_id
    from
      PO_HEADERS_ALL PHA
      , PO_LINES_ALL PLA
      , PO_LINE_LOCATIONS_ALL PLL
      , PO_DISTRIBUTIONS_ALL PDA
      , POR_REQ_DISTRIBUTIONS_ALL PRD
      , POR_REQUISITION_LINES_ALL PRL
      , POR_REQUISITION_HEADERS_ALL PRH
      , GL_CODE_COMBINATIONS GCC
      , Budget_GL bg
      , gl_periods gp
      , ap_invoice_lines_all aila
    where
      1                                    =1
    and gp.PERIOD_NAME                     =bg.PERIOD_NAME(   +)
    and gcc.segment1                       =bg.SEGMENT_VALUE1(+)
    and gcc.segment2                       =bg.SEGMENT_VALUE2(+)
    and gcc.segment3                       =bg.SEGMENT_VALUE3(+)
    and gcc.segment4                       =bg.SEGMENT_VALUE4(+)
    and gcc.segment5                       =bg.SEGMENT_VALUE5(+)
    and gcc.segment6                       =bg.SEGMENT_VALUE6(+)
    AND PRH.REQUISITION_HEADER_ID(       +)=PRL.REQUISITION_HEADER_ID
    and PRL.REQUISITION_LINE_ID(         +)=PRD.REQUISITION_LINE_ID
    and PRD.DISTRIBUTION_ID(             +)=PDA.REQ_DISTRIBUTION_ID
    AND GCC.CODE_COMBINATION_ID            =PDA.CODE_COMBINATION_ID
    and PDA.LINE_LOCATION_ID               =PLL.LINE_LOCATION_ID
    and PDA.PO_HEADER_ID                   =PLL.PO_HEADER_ID
    and PDA.PO_LINE_ID                     =PLL.PO_LINE_ID
    and PLA.PO_HEADER_ID                   =PLL.PO_HEADER_ID
    and PLA.PO_LINE_ID                     =PLL.PO_LINE_ID
    and PLA.PO_HEADER_ID                   =PHA.PO_HEADER_ID
    and PLA.PO_LINE_ID                     =aila.PO_LINE_ID(  +)
    and PLA.PO_HEADER_ID                   =aila.PO_HEADER_ID(+)
    and pha.prc_BU_ID=:p_bu
    and pha.ATTRIBUTE9 is not null
    and trunc(pha.creation_date) between :p_from and :p_to
    and gp.PERIOD_SET_NAME ='SFC Calendar'
    and pha.creation_date between gp.start_date and gp.end_date
    GROUP BY
      PHA.PO_HEADER_ID
      ,PHA.SEGMENT1
      ,PRH.REQUISITION_NUMBER
      ,PHA.CURRENCY_CODE
      ,PHA.RATE
      , bg.BUDGET_AMOUNT
      ,bg.NAME
      ,pha.attribute9
      ,PHA.vendor_id
      ,pha.vendor_site_id
      ,aila.invoice_id )
---MAIN QUERY
select
  FABU.BU_NAME as BU_NAME
  , PO.PO_LINE_DFF
  , PO.PO_BUDGET_AMT
  , PO.PO_CURRENCY
  , PO.PO_EX_RATE
  , PO.REQUISITION_NUMBER
  , PO.PO_NUM          as PO_NUMBER
  , AIA.INVOICE_NUM    as INVOICE_NUM
  , ACA.CHECK_NUMBER   as CHECK_NUMBER
  , AIP.AMOUNT         as PAYMENT_AMOUNT
  , ACA.CHECK_DATE     as CHECK_DATE
  , AIA.INVOICE_AMOUNT as INVOICE_AMOUNT
  , AIA.AMOUNT_PAID    as AMOUNT_PAID
  , AIA.INVOICE_DATE   as INVOICE_DATE
  , PO.PO_BUGET_NAME
  , PSV.SEGMENT1         as VENDOR_NUMBER
  , PSV.VENDOR_NAME      as VENDOR_NAME
  , PSS.VENDOR_SITE_CODE as VENDOR_SITE_CODE
  , PSS.PARTY_SITE_NAME  as PARTY_SITE_NAME
from
  POZ_SUPPLIER_SITES_V PSS
  , POZ_SUPPLIERS_V PSV
  , AP_CHECKS_ALL ACA
  , AP_INVOICE_PAYMENTS_ALL AIP
  , AP_INVOICES_ALL AIA
  , FUN_ALL_BUSINESS_UNITS_V FABU
  , PO
where
  1                                 =1
and FABU.BU_ID(                   +)                   =AIA.ORG_ID
and AIA.INVOICE_ID                  =AIP.INVOICE_ID(+)
and AIA.INVOICE_ID(               +)=PO.invoice_id
and PO.VENDOR_ID                    =PSV.VENDOR_ID
and PO.VENDOR_SITE_ID               =PSS.VENDOR_SITE_ID
and AIP.CHECK_ID                    =ACA.CHECK_ID(+)
and FABU.BU_ID=:p_bu
order by
  PO.PO_NUM
  ,AIA.INVOICE_DATE
  ,ACA.CHECK_NUMBER