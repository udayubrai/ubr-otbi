-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, AR_REMIT_TO_LOCS_ALL, FND_TERRITORIES_VL, HZ_CUST_ACCOUNTS, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, IEX_DUNNING_TRANSACTIONS, IEX_DUNNINGS, RA_CUSTOMER_TRX_ALL, XLE_ENTITY_PROFILES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 542.sql (last saved 2026-11-25)
-- FAMILY  : F184 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   Collections Send Dunning Letters Data Model	  -q_payment_history       				  	|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 20 Nov 2025    		| Uday Bhasker      | Added Cust Bank Account Name 		 				 			|
*===========================================================================================================*
*/
SELECT
  idt.dunning_id                                           dunning_id1
  , ct.trx_number                                          invoice_number
  , hca.account_number                                     accountnumber
  , hca.ACCOUNT_NAME                                     accountname-- Added on 20-Nov-2025
  
  , hcsa.location                                          billto
  , to_char((ar.due_date),'MM/DD/YYYY')                    original_due_date
  , (ar.amount_due_original)                               original_amount_due
  , (ar.amount_due_remaining)                              amount_due_remaining
  , ar.invoice_currency_code                               currency
  , nvl(ied.financial_charge,0)                            finance_charges
  , LOC2.location_id                                       location_id
  , LOC2.address1                                          remit_to_address1
  , LOC2.address2                                          remit_to_address2
  , LOC2.address3                                          remit_to_address3
  , LOC2.address4                                          remit_to_address4
  , LOC2.city                                              remit_to_city
  , LOC2.state                                             remit_to_state
  , LOC2.postal_code                                       remit_to_postal_code
  , LOC2.province                                          remit_to_province
  , t2.territory_short_name                                remit_to_country_desc
  , TO_CHAR(ct.last_update_date,'YYYY-MM-DD"T"HH24:MI:SS') last_update_date
  , ct.last_updated_by                                     last_updated_by
  , TO_CHAR(ct.creation_date,'YYYY-MM-DD"T"HH24:MI:SS')    creation_date
  , ct.created_by                                          created_by
  , ct.last_update_login                                   last_update_login
  , xle.name                                               legal_entity_name
  , ar.cash_receipt_id
FROM iex_dunnings                                          ied
  , HZ_LOCATIONS                                           LOC2
  , AR_REMIT_TO_LOCS_ALL                                   REMIT_LOC2
  , iex_dunning_transactions                               idt
  , ar_payment_schedules_all                               ar
  , ra_customer_trx_all                                    ct
  , hz_cust_site_uses_all                                  hcsa
  , hz_cust_accounts                                       hca
  , fnd_territories_vl                                     t2
  , XLE_ENTITY_PROFILES                                    xle
WHERE ied.dunning_id           = idt.dunning_id
and idt.payment_schedule_id    = ar.payment_schedule_id
and ar.customer_trx_id         = ct.customer_trx_id
and ct.bill_to_site_use_id     = hcsa.site_use_id
and ct.remit_to_address_seq_id = REMIT_LOC2.ADDRESS_LOC_SEQ_ID
and REMIT_LOC2.location_id     = LOC2.location_id(  +)
and LOC2.country               = t2.territory_code (+)
AND ar.customer_id             = HCA.CUST_ACCOUNT_ID
AND ct.legal_entity_id         = xle.legal_entity_id
order by 2
  ,ar.due_date