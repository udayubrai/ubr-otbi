-- ============================================================
-- REPORT  : Banks Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, AR_REMIT_TO_LOCS_ALL, FND_LOOKUP_VALUES, FND_TERRITORIES_VL, HZ_CUST_ACCOUNTS, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, IEX_DUNNING_TRANSACTIONS, IEX_DUNNINGS, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLE_ENTITY_PROFILES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 312.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : banks, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:Collections Send Dunning Letters/Collections Send Dunning Letters Data Model
DataSetName: q_payment_history
Purpose:To get debit memo details
************************************************************************
Change History:
** Ver   Date           Author             Description
** --   --------        -------            -------------------------------
** 1     3-10-22        Shivani            added bank details	
**************************************************************************
*/
SELECT distinct
                idt.dunning_id                                         dunning_id1
              , ct.trx_number                                          invoice_number
              , hca.account_number                                     accountnumber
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
              , to_char(trunc(ct.TRX_DATE),'MM/DD/YYYY')               invoice_date
              , rctla.sales_order
              , ct.TRX_CLASS
              , (trunc(sysdate)-trunc(ar.due_date)) current_sysdate
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_NAME') Bank_name
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_ADDRESS1') BANK_ADDRESS1
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_ADDRESS2') BANK_ADDRESS2
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_CITY') BANK_CITY
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_STATE') BANK_STATE
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_ZIPCODE') BANK_ZIPCODE
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_SWIFT_BIC') BANK_SWIFT_BIC
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_ACCOUNT_NAME') BANK_ACCOUNT_NAME
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='ABA_WIRE') ABA_WIRE
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='ABA_ACH') ABA_ACH
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_ACCOUNT_NUMBER') BANK_ACCOUNT_NUMBER
              , (
                       select
                              DESCRIPTION
                       from   fnd_lookup_values
                       where  lookup_type='INV_PRINT_BANK'
                       and    lookup_code='BANK_ACCOUNT_REFERENCE') BANK_ACCOUNT_REFERENCE
              , (
                       select
                              meaning
                       from   fnd_lookup_values
                       where  lookup_type='VLS_COLL_LETTERS'
                       and    lookup_code='COLL_MAN') EMAIL_AR
              , (
                       select
                              Tag
                       from   fnd_lookup_values
                       where  lookup_type='VLS_COLL_LETTERS'
                       and    lookup_code='COLL_MAN') AR_MANAGER
              , (
                       select
                              meaning
                       from   fnd_lookup_values
                       where  lookup_type='VLS_COLL_LETTERS'
                       and    lookup_code='CONT') EMAIL_CR
              , (
                       select
                              Tag
                       from   fnd_lookup_values
                       where  lookup_type='VLS_COLL_LETTERS'
                       and    lookup_code='CONT') COLLECTION
              , ct.customer_trx_id
              , ar.customer_id            cust
FROM            iex_dunnings              ied
              , HZ_LOCATIONS              LOC2
              , AR_REMIT_TO_LOCS_ALL      REMIT_LOC2
              , iex_dunning_transactions  idt
              , ar_payment_schedules_all  ar
              , ra_customer_trx_all       ct
              , hz_cust_site_uses_all     hcsa
              , hz_cust_accounts          hca
              , fnd_territories_vl        t2
              , XLE_ENTITY_PROFILES       xle
              , ra_customer_trx_lines_all rctla
WHERE           ied.dunning_id             = idt.dunning_id
and             idt.payment_schedule_id    = ar.payment_schedule_id
and             ar.customer_trx_id         = ct.customer_trx_id
and             ct.bill_to_site_use_id     = hcsa.site_use_id
and             ct.remit_to_address_seq_id = REMIT_LOC2.ADDRESS_LOC_SEQ_ID
and             REMIT_LOC2.location_id     = LOC2.location_id(  +)
and             LOC2.country               = t2.territory_code (+)
AND             ar.customer_id             = HCA.CUST_ACCOUNT_ID
AND             ct.legal_entity_id         = xle.legal_entity_id
and             ct.CUSTOMER_TRX_ID         =rctla.CUSTOMER_TRX_ID
and             rctla.line_type            ='LINE'
                -- and ct.TRX_CLASS='ONACC'
                -- and ct.trx_number='2001'
                --order by ct.TRX_DATE