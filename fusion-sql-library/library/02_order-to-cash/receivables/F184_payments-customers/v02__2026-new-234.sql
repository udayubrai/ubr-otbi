-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, AR_REMIT_TO_LOCS_ALL, FND_TERRITORIES_VL, HZ_CUST_ACCOUNTS, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, IEX_DUNNING_TRANSACTIONS, IEX_DUNNINGS, RA_CUSTOMER_TRX_ALL, XLE_ENTITY_PROFILES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 234.sql (last saved 2026-11-13)
-- FAMILY  : F184 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  , LOC2.address1            remit_to_address1
  , LOC2.address2            remit_to_address2
  , LOC2.address3            remit_to_address3
  , LOC2.address4            remit_to_address4
  , LOC2.city                remit_to_city
  , LOC2.state               remit_to_state
FROM iex_dunnings            ied
  , HZ_LOCATIONS             LOC2
  , AR_REMIT_TO_LOCS_ALL     REMIT_LOC2
  , iex_dunning_transactions idt
  , ar_payment_schedules_all ar
  , ra_customer_trx_all      ct
  , hz_cust_site_uses_all    hcsa
  , hz_cust_accounts         hca
  , fnd_territories_vl       t2
  , XLE_ENTITY_PROFILES      xle
WHERE ied.dunning_id        = idt.dunning_id
and idt.payment_schedule_id = ar.payment_schedule_id
and ar.customer_trx_id      = ct.customer_trx_id
and ct.bill_to_site_use_id  = hcsa.site_use_id