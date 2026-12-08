-- ============================================================
-- REPORT  : Payments Unapplied (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AP_INVOICES_ALL, GL_CODE_COMBINATIONS, HZ_PARTIES, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 3.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, unapplied
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  xdl.*
  -- xal.GL_SL_LINK_TABLE, count(xal.GL_SL_LINK_TABLE)  cnt
  -- EVENT_TYPE_CODE, count(EVENT_TYPE_CODE)
from
  xla_ae_headers xah
, xla_ae_lines   xal
, gl_code_combinations     gcc
, xla_distribution_links       xdl
where
  xah.ledger_id            = 300000033806593
  AND xah.je_category_name = 'Purchase Invoices'
  and xah.EVENT_TYPE_CODE IN ('PREPAYMENT UNAPPLIED'
                            ,'PREPAYMENT VALIDATED'
                            , 'PREPAYMENT APPLIED')
  AND xal.ae_header_id          = xah.ae_header_id
  AND xal.code_combination_id   = gcc.code_combination_id
  AND xdl.ae_header_id                 = xah.ae_header_id
  AND xal.accounting_class_code = 'LIABILITY'
  and gcc.segment1='200'
  and gcc.segment2='230010'
  -- group by  xal.GL_SL_LINK_TABLE
  -- EVENT_TYPE_CODE
order by
  XAH.ae_header_id
  /*   in
  (
  select
  ledger_id
  from
  gl_ledgers
  where
  name = 'COHU US USD PL'
  ) */
  
  
  select 
  aia.*
  
  from  ap_invoices_all          aia
  , hz_parties               supp
  where 1=1
   AND aia.party_id = supp.party_id
  and party_name ='ACOUSTICAL MATERIAL SERVICES'
  and invoice_id= 300000181205808