-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, AP_TERMS, FND_LOOKUP_VALUES_VL, HZ_PARTIES, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V
-- PARAMS  : :P_AS_OF_DATE, :P_BU_ID, :P_SUPPLIER_NO_FROM, :P_SUPPLIER_NO_TO, :P_TRANSACTION_SOURCE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 528.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH asod 
     AS (SELECT to_date(substr(:p_as_of_date,1,10),'YYYY-MM-DD') dte from dual),
	 payments
     AS (SELECT invoice_id,
                SUM(Nvl(amount_inv_curr, amount)) payment_amount
         FROM   ap_invoice_payments_all aipa,
				asod
         WHERE  1 = 1
                AND aipa.accounting_date > asod.dte + 1      
         GROUP  BY invoice_id),
     inv_pp
     AS (SELECT invoice_id,
                -1 * SUM(amount) pp_amount
         FROM   ap_invoice_distributions_all,
				asod
         WHERE  1 = 1
                AND line_type_lookup_code = 'PREPAY'
                AND prepay_distribution_id IS NOT NULL
                AND accounting_date > asod.dte + 1
         GROUP  BY invoice_id),     
	 trxns 
	 AS (SELECT ai.invoice_id,
       Nvl(pv.segment1, hp.party_number)                       AS supplier_no,
       Nvl(pv.vendor_name, hp.party_name)                      AS supplier_name,
       pssv.vendor_site_code                                   AS
       vendor_site_code,
       ai.wfapproval_status                                    ap_status,
       flv.lookup_code                                         AS
       transaction_source_code,
       flv.meaning                                             AS
       transaction_source,
       ai.invoice_num                                          AS transaction_no
       ,
       To_char(ai.invoice_date, 'yyyy-MM-dd')                  AS
       transaction_date,
       ai.invoice_currency_code                                AS currency,
       ai.invoice_type_lookup_code,
       Round(ai.invoice_amount, 2)                             AS invoice_amount
       ,
       ai.pay_group_lookup_code                                AS
       pay_group_lookup_code,
       ai.exchange_rate                                        AS exchange_rate,
	   decode(pv.vendor_type_lookup_code,
                       'INTERNAL SUPPLIER',
                       'Internal',
                       'External') AS i_or_e,
	   to_char(ai.gl_date,'yyyy-MM-dd') AS txn_date,
	   aps.due_date,
	   at.name AS pay_term,
	   Ceil(asod.dte - aps.due_date) date_diff,

       CASE
         WHEN invoice_type_lookup_code = 'PREPAYMENT' THEN
          Nvl(aps.amount_remaining, 0) + ( Nvl(pmt.payment_amount, 0) )
         ELSE ( Nvl(aps.amount_remaining, 0) +  Nvl(pmt.payment_amount, 0)  +  Nvl(pp_amount, 0) )
       END
       balance_amount_enter_num,
       ( CASE
           WHEN invoice_type_lookup_code = 'PREPAYMENT' THEN
            Nvl(aps.amount_remaining, 0) +  Nvl(pmt.payment_amount, 0) 
           ELSE ( Nvl(aps.amount_remaining, 0) +  Nvl(pmt.payment_amount, 0)  + Nvl(pp_amount, 0) )
         END ) * Nvl(ai.exchange_rate, 1) 
       balance_amount_account
	   
FROM   ap_invoices_all ai,
       poz_suppliers_v pv,
       poz_supplier_sites_v pssv,
       hz_parties hp,
       fnd_lookup_values_vl flv,
       ap_terms at,
       (SELECT invoice_id,
               Sum(amount_remaining) amount_remaining,
               Min(due_date)         due_date
        FROM   ap_payment_schedules_all
        GROUP  BY invoice_id) aps,
       payments pmt,
       inv_pp,       
	   asod
WHERE  1 = 1
       AND ai.vendor_id = pv.vendor_id(+)
       AND ai.vendor_site_id = pssv.vendor_site_id(+)
       AND ai.party_id = hp.party_id(+)
       AND ai.invoice_type_lookup_code = flv.lookup_code
       AND flv.lookup_type = 'INVOICE TYPE'
       AND flv.lookup_code IN ( 'STANDARD', 'DEBIT', 'CREDIT', 'PAYMENT REQUEST'
                                ,'AWT', 'PREPAYMENT' )
       AND ai.invoice_id = aps.invoice_id
       AND ai.wfapproval_status IN ( 'WFAPPROVED', 'NOT REQUIRED',
                                     'MANUALLY APPROVED'
                                   )
	   AND ((ai.invoice_type_lookup_code <> 'PREPAYMENT' AND ai.approval_status = 'APPROVED') 
				OR (ai.invoice_type_lookup_code = 'PREPAYMENT'))
       AND ai.terms_id = at.term_id(+)
       AND ai.invoice_id = pmt.invoice_id (+)
       AND ai.invoice_id = inv_pp.invoice_id (+)      
       AND ai.org_id = :p_bu_id
       AND ai.gl_date < asod.dte + 1
	   AND (ai.invoice_type_lookup_code IN (:p_transaction_source) OR least(:p_transaction_source) IS NULL)
	   )

SELECT t.supplier_no,
       t.supplier_no AS supplier_no_sum,
       t.ap_status,
       t.supplier_name,
       t.vendor_site_code,
       t.transaction_source,
       t.transaction_source_code,
       t.transaction_no,
       t.transaction_date,
       t.currency,
       t.invoice_amount,
       t.pay_group_lookup_code,
       t.exchange_rate,
       t.balance_amount_enter_num	balance_amount_enter,
       t.balance_amount_enter_num,       
       t.balance_amount_account,
       t.i_or_e,
       t.txn_date,       
       t.due_date,
       t.date_diff,
	   t.pay_term,
       
       (CASE WHEN t.date_diff < 0 THEN t.balance_amount_account
         ELSE NULL END) AS current_over_due,
       (CASE WHEN t.date_diff >= 0 AND t.date_diff < 31 THEN t.balance_amount_account
         ELSE NULL END) AS one_month_over_due,
       (CASE WHEN t.date_diff >= 31 AND t.date_diff < 61 THEN t.balance_amount_account
         ELSE NULL END) AS two_month_over_due,
	   (CASE WHEN t.date_diff >= 61 AND t.date_diff < 91 THEN t.balance_amount_account
         ELSE NULL END) AS three_month_over_due,
       (CASE WHEN t.date_diff >= 91 THEN t.balance_amount_account
         ELSE NULL END) AS over_three_month_over_due,       
       
	   (CASE WHEN t.date_diff >= 91 AND t.date_diff < 181 THEN t.balance_amount_account
         ELSE NULL END) AS half_year_over_due,
       (CASE WHEN t.date_diff >= 181 AND t.date_diff < 361 THEN t.balance_amount_account
         ELSE NULL END) AS one_year_over_due,
       (CASE WHEN t.date_diff >= 361 AND t.date_diff < 721 THEN t.balance_amount_account
         ELSE NULL END) AS two_year_over_due,
       (CASE WHEN t.date_diff >= 721 THEN t.balance_amount_account 
		 ELSE NULL END) AS over_two_year_over_due       
FROM
		trxns t 
WHERE 	1 = 1
AND (t.supplier_no >= :p_supplier_no_from OR :p_supplier_no_from IS NULL)
AND (t.supplier_no <= :p_supplier_no_to OR :p_supplier_no_to IS NULL)	
AND t.balance_amount_account <> 0
ORDER BY t.supplier_no,
         t.transaction_no