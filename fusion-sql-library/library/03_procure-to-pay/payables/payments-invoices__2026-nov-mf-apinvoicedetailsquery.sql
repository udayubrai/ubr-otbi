-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_HOLDS_ALL, AP_INV_APRVL_HIST_ALL, AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_LOOKUP_CODES, AP_LOOKUP_VALUES, AP_PAYMENT_SCHEDULES_ALL, AP_TERMS_TL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL, FND_LOOKUP_VALUES, GL_CODE_COMBINATIONS, GL_DAILY_RATES, HR_ALL_ORGANIZATION_UNITS, HZ_PARTIES, PER_USERS, PO_HEADERS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS, XLE_FIRSTPARTY_INFORMATION_V
-- PARAMS  : :P_ACCOUNT, :P_BRAND, :P_COMPANY, :P_GL_FROM_DATE, :P_GL_TO_DATE, :P_INVOICE_FROM_DATE, :P_INVOICE_TO_DATE, :P_PAID_STATUS, :P_VENDORNAME, :P_VENDORNUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/MF-APInvoiceDetailsQuery_+.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    creation_date,
    source,
    supplier_name,
    supplier_number,
    vendor_site_code,
    le_name,
    invoice_num,
    invoice_amount,
    invoice_type,
    NULL           invoice_description,-- new
    invoice_date,
    payment_term,
    NULL           terms_date, -- new
    holds,
    invoice_status validation_status,
    approval_status,
    period,
    approver,
    accounting_status,
    paid_status,
    payment_date,
    payment_number,
    NULL           payment_amount, -- new
    invoice_line_number,
    line_amount,
    inv_line_desc,
    distribution_line_number,
    NULL           distribution_amount, -- new
    NULL           accouting_date, -- new
    NULL           distribution_desc, -- new
    inv_dist_seg1  company_details,
    inv_dist_seg2  account_details,
    inv_dist_seg3  brand_details
FROM
    (
        SELECT --DISTINCT
            bu.name                                                                             bu_name,
            xle.name                                                                            le_name,
            hz.party_name                                                                       supplier_name,
            ps.segment1                                                                         supplier_number,
            pss.vendor_site_code,
            aia.invoice_num,
            alc.displayed_field                                                                 invoice_type,
            to_char(aia.invoice_date, 'MM/DD/YYYY')                                             invoice_date,
            aia.doc_sequence_value                                                              voucher_num,
            aia.description,
            alv.meaning                                                                         approval_status,
            decode(aia.payment_status_flag, 'Y', 'Paid', 'N', 'Unpaid',
                   'P', 'Partially Paid')                                                       paid_status,
            decode((
                SELECT
                    1
                FROM
                    ap_holds_all aha
                WHERE
                        aha.invoice_id = aia.invoice_id
                    AND aha.release_lookup_code IS NULL
                    AND ROWNUM < 2
            ), 1, 'Y', 'N')                                                                     holds,
            aia.invoice_currency_code,
            to_char(aia.creation_date, 'MM/DD/YYYY')                                            creation_date,
            aia.created_by,
            (
                SELECT
                    dtl.file_name
                FROM
                    fnd_attached_documents fad,
                    fnd_documents_tl       dtl
                WHERE
                        1 = 1
                    AND fad.document_id = dtl.document_id
                    AND to_char(aia.invoice_id) = fad.pk1_value
                    AND ROWNUM = 1
            )                                                                                   attachemnts,
            aia.source,
            ( aia.invoice_num
              || '.'
              || aila.line_number )                                                               invoice_line_number ----Issue#7569
              ,
            gcc.segment1                                                                        inv_dist_seg1,
            gcc.segment2                                                                        inv_dist_seg2,
            gcc.segment3                                                                        inv_dist_seg3,
            gcc.segment4                                                                        inv_dist_seg4,
            gcc.segment5                                                                        inv_dist_seg5,
            gcc.segment6                                                                        inv_dist_seg6,
            gcc.segment7                                                                        inv_dist_seg7,
            gcc.segment8                                                                        inv_dist_seg8,
            gcc.segment9                                                                        inv_dist_seg9,
            ( gcc.segment1
              || '.'
              || gcc.segment2
              || '.'
              || gcc.segment3
              || '.'
              || gcc.segment4
              || '.'
              || gcc.segment5
              || '.'
              || gcc.segment6 )                                                                   AS gl_account,
            aia.taxation_country,
            aia.exchange_rate                                                                   conversion_rate,
            CASE
                WHEN aia.invoice_currency_code = 'USD' THEN
                    aia.invoice_amount
                ELSE
                    round((aia.invoice_amount * nvl((
                        SELECT
                            gdr.conversion_rate
                        FROM
                            gl_daily_rates gdr
                        WHERE
                                gdr.from_currency = aia.invoice_currency_code
                            AND gdr.to_currency = 'USD'
                            AND gdr.conversion_type = 'Corporate'
                            AND gdr.conversion_date = aia.invoice_date
                    ), 1)),
                          2)
            END                                                                                 AS "invoice_amt_USD",
            to_char(apsa.DUE_DATE, 'MM/DD/YYYY')                                                due_date,
            (
                SELECT
                    LISTAGG(to_char(aca2.check_date, 'MM/DD/YYYY'),
                            ',')
                FROM
                    ap_invoice_payments_all pmt2,
                    ap_checks_all           aca2
                WHERE
                        pmt2.invoice_id = aia.invoice_id
                    AND aca2.check_id = pmt2.check_id
                    AND ( pmt2.reversal_flag = 'N'
                          OR pmt2.reversal_flag IS NULL )
                    AND aca2.status_lookup_code != 'VOIDED'
                GROUP BY
                    pmt2.invoice_id
            )                                                                                   payment_date,
            (
                SELECT
                    LISTAGG(aca2.check_number,
                            ',')
                FROM
                    ap_invoice_payments_all pmt2,
                    ap_checks_all           aca2
                WHERE
                        pmt2.invoice_id = aia.invoice_id
                    AND aca2.check_id = pmt2.check_id
                    AND ( pmt2.reversal_flag = 'N'
                          OR pmt2.reversal_flag IS NULL )
                    AND aca2.status_lookup_code != 'VOIDED'
                GROUP BY
                    pmt2.invoice_id
            )                                                                                   payment_number,
            pmt.period_name                                                                     period,
            aia.payment_status_flag,
            aia.invoice_amount,
            nvl(aia.amount_paid, 0)                                                             amount_paid,
            ap_invoices_pkg.get_posting_status(aia.invoice_id)                                  posting_status,
            pss.vendor_site_id,
            NULL                                                                                receipt_num,
            aila.accounting_date,
            aida.distribution_line_number,
            aila.description                                                                    inv_line_desc,
            aida.description                                                                    distribution_desc,
            (
                SELECT
                    ptv.name
                FROM
                    ap_terms_tl ptv
                WHERE
                        ptv.term_id = aia.terms_id
                    AND ptv.language = 'US'
                    AND ROWNUM = 1
            )                                                                                   payment_term,
            NULL                                                                                payment_date_old,
            NULL                                                                                payment_number_old,
            (
                SELECT
                    meaning
                FROM
                    ap_lookup_values
                WHERE
                        lookup_type = 'NLS TRANSLATION'
                    AND view_application_id = 200
                    AND lookup_code = aia.validation_request_id
            )                                                                                   request_id,
            (
                SELECT
                    meaning
                FROM
                    ap_lookup_values
                WHERE
                        lookup_type = 'NLS TRANSLATION'
                    AND view_application_id = 200
                    AND lookup_code = aia.cancelled_date
            )                                                                                   cancelled_date,
            NULL                                                                                cancelled_by,
            (
                SELECT
                    meaning
                FROM
                    ap_lookup_values
                WHERE
                        lookup_type = 'INVOICE MATCH OPTION'
                    AND view_application_id = 200
                    AND lookup_code = aia.match_option
            )                                                                                   match_option,
            (
                SELECT
                    puser.description
                FROM
                    per_users puser
                WHERE
                        puser.person_id = (
                        SELECT
                            appr.approver_id
                        FROM
                            ap_inv_aprvl_hist_all appr
                        WHERE
                                appr.invoice_id = aia.invoice_id
                            AND appr.iteration = (
                                SELECT
                                    MAX(iteration)
                                FROM
                                    ap_inv_aprvl_hist_all
                                WHERE
                                    invoice_id = aia.invoice_id
                            )
                            AND ROWNUM = 1
                    )
                    AND puser.active_flag = 'Y'
                    AND sysdate BETWEEN puser.start_date AND nvl(puser.end_date, sysdate + 1)
            )                                                                                   approver,
            (
                SELECT
                    alm.meaning
                FROM
                    ap_lookup_values alm
                WHERE
                        alm.lookup_type = 'INVOICE STATUS'
                    AND alm.lookup_code = (
                        CASE
                            WHEN aia.validation_request_id IS NOT NULL
                                 AND ap_invoices_utility_pkg.get_approval_status(aia.invoice_id, aia.invoice_amount, aia.payment_status_flag
                                 , aia.invoice_type_lookup_code) <> 'NEVER APPROVED' THEN
                                ap_invoices_utility_pkg.get_approval_status(aia.invoice_id, aia.invoice_amount, aia.payment_status_flag,
                                aia.invoice_type_lookup_code)
                            ELSE
                                CASE
                                    WHEN aia.cancelled_date IS NOT NULL THEN
                                        'CANCELLED'
                                    ELSE
                                        decode(ap_invoices_pkg.get_posting_status(aia.invoice_id), 'D', 'UNPAID', ap_invoices_pkg.get_posting_status
                                        (aia.invoice_id))
                                END
                        END
                    )
            )                                                                                   invoice_status,
            poh.segment1                                                                        po_number,
            NULL                                                                                gl_posted_date,
            NULL                                                                                prepayment_status,
            NULL                                                                                prepayment_type,
            NULL                                                                                applied_prepayment,
            NULL                                                                                invoice_group,
            ap_invoices_utility_pkg.get_accounting_status(aia.invoice_id)                       accounting_status,
            aia.pay_group_lookup_code                                                           pay_group,
            aia.doc_category_code                                                               document_category,
            aia.doc_sequence_value                                                              voucher_number,
            aia.funds_status                                                                    fund_status,
            NULL                                                                                asignee,
            aia.routing_attribute1                                                              routing_attribute1,
            aia.routing_attribute2                                                              routing_attribute2,
            aia.routing_attribute3                                                              routing_attribute3,
            aia.routing_attribute4                                                              routing_attribute4,
            aia.routing_attribute4                                                              routing_attribute5,
            NULL                                                                                details,
            esi.item_number,
            esi.description                                                                     item_description,
            pol.line_num                                                                        po_line_number,
            plla.shipment_num                                                                   po_schedule_number,
            buy.display_name                                                                    buyer,
            aia.gl_date,
            (
                SELECT
                    meaning
                FROM
                    fnd_lookup_values
                WHERE
                        lookup_type = 'IBY_PURPOSE_CODE'
                    AND lookup_code = aia.payment_reason_code
                    AND enabled_flag = 'Y'
            )                                                                                   payment_reason_code,
            ipm.payment_method_name,
            iba.bank_account_name,
            iba.bank_account_num,
            aia.last_updated_by,
            loc.location_name,
            ( AIA.INVOICE_AMOUNT - NVL(AIA.AMOUNT_PAID, 0) )                                    amount_unpaid,
            papf.person_number                                                                  employee_number,
            panf.full_name                                                                      emp_name,
            aia.invoice_received_date,
            aia.earliest_settlement_date                                                        settlement_date,
            nvl(aia.invoice_amount, 0) - ( ap_invoices_pkg.get_prepaid_amount(aia.invoice_id) ) prepay_avai_amount,
            aila.amount                                                                         line_amount
        FROM
            ap_invoices_all aia,
            ap_invoice_lines_all         aila,
            ap_invoice_distributions_all aida,
            AP_PAYMENT_SCHEDULES_ALL     apsa,
            xle_firstparty_information_v xle,
            po_lines_all                 pol,
            po_headers_all               poh,
            hr_all_organization_units    bu,
            poz_suppliers                ps,
            poz_supplier_sites_v         pss,
            hz_parties                   hz,
            gl_code_combinations         gcc,
            gl_code_combinations         gcc2,
            ap_lookup_codes              alc,
            ap_lookup_values             alv,
            (
                SELECT
                    aipa.invoice_id,
                    aca.check_date   payment_date,
                    aipa.amount      amount,
                    aipa.payment_num,
                    aipa.accounting_date,
                    aipa.period_name,
                    aipa.posted_flag,
                    aca.payment_method_code,
                    aca.creation_date,
                    aca.check_number payment_number
                FROM
                    ap_invoice_payments_all aipa,
                    ap_checks_all           aca
                WHERE
                    aca.check_id(+) = aipa.check_id
                    AND aca.status_lookup_code(+) != 'VOIDED'
                    AND ( aipa.reversal_flag = 'N'
                      OR aipa.reversal_flag IS NULL )
            )                            pmt,
            po_line_locations_all        plla,
            egp_system_items_vl          esi,
            po_buyers_val_v              buy,
            iby_payment_methods_tl       ipm,
            iby_ext_bank_accounts        iba,
            hr_locations_all             loc,
            per_users                    pus,
            per_all_people_f             papf,
            per_person_names_f_v         panf
        WHERE
            aia.invoice_id = aila.invoice_id
            AND aia.invoice_id = aida.invoice_id
            AND aila.invoice_id = aida.invoice_id
            AND aila.line_number = aida.invoice_line_number
            AND aida.reversal_flag = 'N'
            AND aia.invoice_id = apsa.invoice_id(+)
            AND aia.legal_entity_id = xle.legal_entity_id
            AND aila.po_header_id = pol.po_header_id(+)
            AND aila.po_line_id = pol.po_line_id(+)
            AND pol.po_header_id = poh.po_header_id(+)
            AND aia.org_id = bu.organization_id --and bu.name in nvl(:p_business_unit, bu.name)
            AND aia.vendor_id = ps.vendor_id
            AND ps.segment1 IN nvl(:p_vendornum, ps.segment1)
            AND aia.vendor_id = pss.vendor_id
            AND aia.vendor_site_id = pss.vendor_site_id
            AND hz.party_id = ps.party_id
            AND hz.party_name IN nvl(:p_vendorname, hz.party_name)
            AND aida.dist_code_combination_id = gcc.code_combination_id(+)
            AND gcc.segment1(+) = nvl(:p_company, gcc.segment1)----Added as part of Issue#7569 
            AND gcc.segment2(+) = nvl(:p_account, gcc.segment2)--Added as part of Issue#7569
            AND gcc.segment3(+) = nvl(:p_brand, gcc.segment3)	--Added as part of Issue#7569																											  
            AND aila.def_acctg_accrual_ccid = gcc2.code_combination_id(+)
            AND aia.invoice_type_lookup_code = alc.lookup_code
            AND alc.lookup_type = 'INVOICE TYPE'
            AND aia.WFAPPROVAL_STATUS = alv.lookup_code(+)
            AND alv.lookup_type(+) = 'AP_WFAPPROVAL_STATUS'
            AND alv.enabled_flag(+) = 'Y'
            AND aia.invoice_id = pmt.invoice_id(+)
            AND pol.po_line_id = plla.po_line_id(+)
            AND plla.ship_to_organization_id = esi.organization_id(+)
            AND pol.item_id = esi.inventory_item_id(+)
            AND poh.agent_id = buy.person_id(+)
            AND apsa.payment_method_code = ipm.payment_method_code(+)
            AND apsa.external_bank_account_id = iba.ext_bank_account_id(+)
            AND aila.ship_to_location_id = loc.location_id(+)
            AND aia.created_by = pus.username(+)
            AND pus.active_flag(+) = 'Y'
            AND sysdate BETWEEN pus.start_date(+) AND nvl(pus.end_date(+), sysdate + 1)
            AND pus.person_id = papf.person_id(+)
            AND sysdate BETWEEN papf.effective_start_date(+) AND nvl(papf.effective_end_date(+), sysdate + 1)
            AND papf.person_id = panf.person_id(+)
            AND sysdate BETWEEN panf.effective_start_date(+) AND nvl(panf.effective_end_date(+), sysdate + 1)
            AND aia.payment_status_flag IN nvl(:p_paid_status, aia.payment_status_flag)
            AND ( aida.posted_flag IS NULL
                  OR aida.posted_flag = 'N' )
            AND trunc(aia.invoice_date) BETWEEN nvl(:p_invoice_from_date, TO_DATE('01-01-1900', 'MM-dd-YYYY')) AND nvl(:p_invoice_to_date
            , TO_DATE('12-31-4712', 'MM-dd-YYYY'))
            AND trunc(aia.gl_date) BETWEEN nvl(:p_gl_from_date, TO_DATE('01-01-1900', 'MM-dd-YYYY')) AND nvl(:p_gl_to_date, TO_DATE('12-31-4712'
            , 'MM-dd-YYYY'))
    )
ORDER BY
    invoice_date DESC,
    invoice_num,
    invoice_line_number,
    distribution_line_number