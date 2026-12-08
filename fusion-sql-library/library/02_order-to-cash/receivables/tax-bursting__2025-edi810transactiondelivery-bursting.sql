-- ============================================================
-- REPORT  : Tax Bursting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_INVOICE_COUNT_TERMS_V, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_REMIT_TO_LOCS_ALL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_TERMS, RA_TERMS_LINES, ZX_PARTY_TAX_PROFILE
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/EDI810TransactionDelivery_Bursting.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, bursting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  1                AS KEY
  , 'Invoice Print Template' AS TEMPLATE
  , 'en-us' LOCALE
  , 'pdf' OUTPUT_FORMAT
  , 'FTP' DEL_CHANNEL
  , 'Invoice Print Template'||'_'||SYSTIMESTAMP OUTPUT_NAME
  , 'Test'PARAMETER1
  , null PARAMETER2
  , null PARAMETER3
  , '/Outbound/Cleo' PARAMETER4
  , 'XXCMB_EDI810'||' '||(SYSTIMESTAMP)PARAMETER5
  , 'true' PARAMETER6
FROM
  ar_invoice_count_terms_v t_count
  , ar_payment_schedules_all ps
  , ra_terms_lines tl
  , ra_terms t
  , ra_cust_trx_types_all types
  , ra_batch_sources_all batch
  , ra_customer_trx_all trx
  , hz_cust_accounts b_bill
  , hz_parties b_bill_party
  , hz_cust_acct_sites_all a_bill
  , hz_party_sites a_bill_ps
  , hz_locations a_bill_loc
  , hz_parties b_ship_party
  , hz_party_sites a_ship_ps
  , hz_locations a_ship_loc
  , ar_remit_to_locs_all a_remit
  , hz_locations a_remit_loc
  , hz_cust_site_uses_all u_bill
  , hz_party_site_uses u_ship
  , ar_lookups reason_lookup
  , zx_party_tax_profilE tax
WHERE  trx.batch_source_seq_id                        = batch.batch_source_seq_id

AND trx.term_id                                    = tl.term_id(+)
AND trx.term_id                                    = t.term_id( +)
AND trx.customer_trx_id                            = PS.CUSTOMER_TRX_ID
  /*AND NVL(ps.terms_sequence_number,
  NVL(tl.sequence_num,0))             = NVL(tl.sequence_num,
  NVL(ps.terms_sequence_number,0))*/
AND reason_lookup.lookup_type(+)                                                                                               = 'CREDIT_MEMO_REASON'
AND reason_lookup.lookup_code(+)                                                                                               = trx.reason_code
AND nvl(trx.term_id, -1)                                                                                                       = t_count.term_id
AND trx.bill_to_customer_id                                                                                                    = b_bill.cust_account_id
ANd b_bill.party_id                                                                                                            = b_bill_party.party_id
AND trx.ship_to_party_id                                                                                                       = b_ship_party.party_id(+)
AND trx.bill_to_site_use_id                                                                                                    = u_bill.site_use_id
AND trx.ship_to_party_site_use_id                                                                                              = u_ship.party_site_use_id(                                                               +)
AND u_bill.cust_acct_site_id                                                                                                   = a_bill.cust_acct_site_id(                                                               +)
AND a_bill.party_site_id                                                                                                       = a_bill_ps.party_site_id(                                                                +)
AND a_bill_loc.location_id(                                                                                                 +)                                                               = a_bill_ps.location_id
AND u_ship.party_site_id                                                                                                       = a_ship_ps.party_site_id(                                 +)
AND a_ship_loc.location_id(                                                                                                 +)                                 = a_ship_ps.location_id
AND trx.remit_to_address_seq_id                                                                                                = a_remit.address_loc_seq_id(+)
AND a_remit.location_id                                                                                                        = a_remit_loc.location_id(   +)
AND tax.party_id(                                                                                                           +) = b_bill_party.party_id
AND tax.party_type_code(                                                                                                    +) = 'THIRD_PARTY'
AND b_bill.ATTRIBUTE14 = '810' -- Added on 7th-Jan-2025

UNION

  SELECT
  1                AS KEY
  , 'Invoice Print Template' AS TEMPLATE
  , 'en-us' LOCALE
  , 'pdf' OUTPUT_FORMAT
  , 'FTP' DEL_CHANNEL
  , 'Invoice Print Template'||'_'||SYSTIMESTAMP OUTPUT_NAME
  , 'Test'PARAMETER1
  , null PARAMETER2
  , null PARAMETER3
  , '/Outbound/Cleo' PARAMETER4
  , 'XXCMB_EDI810'||' '||(SYSTIMESTAMP)PARAMETER5
  , 'true' PARAMETER6 
  FROM
  ar_invoice_count_terms_v t_count
  , ar_payment_schedules_all ps
  , ra_terms t
  , ra_cust_trx_types_all types
  , ra_batch_sources_all batch
  , ra_customer_trx_all trx
  , hz_cust_accounts b_bill
  , hz_parties b_bill_party
  , hz_cust_acct_sites_all a_bill
  , hz_party_sites a_bill_ps
  , hz_locations a_bill_loc
  , hz_parties b_ship_party
  , hz_party_sites a_ship_ps
  , hz_locations a_ship_loc
  , ar_remit_to_locs_all a_remit
  , hz_locations a_remit_loc
  , hz_cust_site_uses_all u_bill
  , hz_party_site_uses u_ship
  , ar_lookups reason_lookup
  , zx_party_tax_profilE tax
WHERE trx.batch_source_seq_id                                                                                                                                     = batch.batch_source_seq_id
AND trx.term_id                                                                                                                                                 = t.term_id(+)
AND reason_lookup.lookup_type(                                  +)                                                                                              = 'CREDIT_MEMO_REASON'
AND reason_lookup.lookup_code(                                  +)                                                                                              = trx.reason_code
AND nvl(trx.term_id, -1)                                                                                                                                        = t_count.term_id
AND trx.bill_to_customer_id                                                                                                                                     = b_bill.cust_account_id
ANd b_bill.party_id                                                                                                                                             = b_bill_party.party_id
AND trx.ship_to_party_id                                                                                                                                        = b_ship_party.party_id(+)
AND trx.bill_to_site_use_id                                                                                                                                     = u_bill.site_use_id
AND trx.ship_to_party_site_use_id                                                                                                                               = u_ship.party_site_use_id(                                                               +)
AND u_bill.cust_acct_site_id                                                                                                                                    = a_bill.cust_acct_site_id(                                                               +)
AND a_bill.party_site_id                                                                                                                                        = a_bill_ps.party_site_id(                                                                +)
AND a_bill_loc.location_id(                                                                                                                                  +)  = a_bill_ps.location_id
AND u_ship.party_site_id                                                                                                                                        = a_ship_ps.party_site_id(                                 +)
AND a_ship_loc.location_id(                                                                                                                                  +)                                 = a_ship_ps.location_id
AND trx.remit_to_address_seq_id                                                                                                                                 = a_remit.address_loc_seq_id(+)
AND a_remit.location_id                                                                                                                                         = a_remit_loc.location_id(   +)
AND tax.party_id(                                                                                                                                            +) = b_bill_party.party_id
AND tax.party_type_code(                                                                                                                                     +) = 'THIRD_PARTY'
AND b_bill.ATTRIBUTE14 = '810' -- Added on 7th-Jan-2025