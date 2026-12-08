-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_BU_NAME, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 699.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select COUNT(*) FROM (SELECT
    (
        SELECT
            xle.name
        FROM
            xle_firstparty_information_v xle
        WHERE
            xle.legal_entity_id = trx.legal_entity_id
    )                                                                                                                                                                                                                       legal_entity_name,
    /*(
        SELECT
            fabu.bu_name
        FROM
            fun_all_business_units_v fabu
        WHERE
            fabu.bu_id = trx.org_id
			)*/
     fabu.bu_name                                                                                                                                                                                                           business_unit,
    to_char(trx.trx_date, 'MM/DD/YYYY')                                                                                                                                                                                     trx_date,
    gp.period_name                                                                                                                                                                                                          period,
    --rctta.type,
	rctta.NAME as "type",
    trx.trx_number                                                                                                                                                                                                          document_number,
    ---decode(trx.complete_flag, 'Y', 'Completed') 
    CASE
        WHEN nvl(apsa.amount_applied, 0) = 0                        THEN
            'Not Paid'
        WHEN nvl(apsa.amount_applied, 0) < apsa.amount_due_original THEN
            'Partially Paid'
        WHEN nvl(apsa.amount_applied, 0) = apsa.amount_due_original THEN
            'Fully Paid'
        ELSE
            'Partially Paid'
    END                                                                                                                                                                                                                     payment_status,
    hca.account_number                                                                                                                                                                                                      customer_number,
    hp.party_name                                                                                                                                                                                                           customer_name,
    SUM(trx_line.extended_amount)                                                                                                                                                                                           amount,
    trx.invoice_currency_code                                                                                                                                                                                               currency,
	--apsa.amount_due_original amount_paid	,
    nvl(apsa.amount_applied, 0)                                                                                                                                                                                             amount_paid,
    ( nvl(apsa.amount_due_original, 0) + nvl((- 1 * apsa.amount_applied), 0) + nvl(apsa.amount_credited, 0) + nvl(apsa.amount_adjusted,
    0) + nvl(apsa.discount_remaining, 0) + nvl(apsa.receivables_charges_remaining, 0) ) amount_remaining
FROM
    ra_customer_trx_all       trx,
    ra_cust_trx_types_all     rctta,
    hz_parties                hp,
    hz_cust_accounts          hca,
    ra_customer_trx_lines_all trx_line,
    gl_periods                gp,
    ar_payment_schedules_all  apsa,
	fun_all_business_units_v fabu
WHERE
        1 = 1
    AND trx.cust_trx_type_seq_id = rctta.cust_trx_type_seq_id
    --AND trx.ship_to_party_id = hp.party_id (+)
    AND trx.bill_to_customer_id = hca.cust_account_id
	 AND hp.party_id = hca.party_id
    AND trx.customer_trx_id = trx_line.customer_trx_id
    --AND trx_line.line_type = 'LINE'
    AND trx.org_id = trx_line.org_id
    --AND trx.complete_flag = 'N'
    AND trx.trx_date BETWEEN gp.start_date AND gp.end_date
    AND gp.period_name = nvl(:p_period_name, gp.period_name)
    AND trx.customer_trx_id = apsa.customer_trx_id(+)
	AND trx.org_id = fabu.bu_id
	AND (fabu.bu_name IN ( :p_bu_name )
		OR least(:p_bu_name) IS NULL )
GROUP BY
    fabu.bu_name,
    to_char(trx.trx_date, 'MM/DD/YYYY'),
    gp.period_name,
    rctta.type,
	rctta.NAME,
    trx.trx_number,
    trx.complete_flag,
    hca.account_number,
    hp.party_name,
    trx.legal_entity_id,
    trx.org_id,
    trx.invoice_currency_code,
    ( nvl(apsa.amount_due_original, 0) + nvl((- 1 * apsa.amount_applied), 0) + nvl(apsa.amount_credited, 0) + nvl(apsa.amount_adjusted,
    0) + nvl(apsa.discount_remaining, 0) + nvl(apsa.receivables_charges_remaining, 0) ),
    nvl(apsa.amount_applied, 0),
    CASE
            WHEN nvl(apsa.amount_applied, 0) = 0                        THEN
                'Not Paid'
            WHEN nvl(apsa.amount_applied, 0) < apsa.amount_due_original THEN
                'Partially Paid'
            WHEN nvl(apsa.amount_applied, 0) = apsa.amount_due_original THEN
                'Fully Paid'
            ELSE
                'Partially Paid'
    END
	
	order by hca.account_number
       ,trx.trx_number)