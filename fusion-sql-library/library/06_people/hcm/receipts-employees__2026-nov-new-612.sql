-- ============================================================
-- REPORT  : Receipts Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : EXM_CARD_PROGRAMS, EXM_CARDS, EXM_CREDIT_CARD_TRXNS, EXM_EXPENSE_REPORTS, EXM_EXPENSES, PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F
-- PARAMS  : :P_DATE_FROM, :P_DATE_TO, :P_EXPENSE_STATUS, :P_MISSING_FLAG, :P_ORG_ID, :P_PERSON_ID, :P_REPORT_NUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 612.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : receipts, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- =============================================
-- REPORT  : Expense Report CC Details - Missing Receipts (Line Level)
-- MODULE  : Financials — Expenses (EXM)
-- TABLES  : EXM_EXPENSE_REPORTS, EXM_EXPENSES,
--           EXM_CREDIT_CARD_TRXNS,
--           EXM_CARDS, EXM_CARD_PROGRAMS,
--           PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F
-- PARAMS  : :P_ORG_ID, :P_DATE_FROM, :P_DATE_TO,
--           :P_PERSON_ID, :P_REPORT_NUM,
--           :P_EXPENSE_STATUS, :P_MISSING_FLAG
-- VERSION : Oracle Fusion 26A
-- REGRESSION: EXM_CORPORATE_CARDS → EXM_CARDS (v2 fix)
-- =============================================

WITH employee_info AS (
  -- Step 1: Employee display name from HCM dated tables
  SELECT
    pf.person_id,
    pf.person_number                               AS employee_number,
    pn.display_name                                AS employee_name
  FROM
    per_all_people_f    pf,
    per_person_names_f  pn
  WHERE
    pn.person_id      = pf.person_id
    AND pn.name_type  = 'DISPLAY'
    AND TRUNC(SYSDATE) BETWEEN TRUNC(pf.effective_start_date)
                           AND TRUNC(pf.effective_end_date)
    AND TRUNC(SYSDATE) BETWEEN TRUNC(pn.effective_start_date)
                           AND TRUNC(pn.effective_end_date)
),

expense_lines AS (
  -- Step 2: Expense header + lines + card details
  --   EXM_CARDS     (+) — outer: cash lines have no card assigned
  --   EXM_CARD_PROGRAMS (+) — outer: cascades from card outer join
  --   EXM_CREDIT_CARD_TRXNS (+) — outer: only CC lines have a trxn record
  SELECT
    -- Report Header columns
    eer.expense_report_id,
    eer.expense_report_num,
    eer.expense_status_code,
    eer.receipts_status_code,
    TO_CHAR(eer.report_submit_date,    'YYYY-MM-DD') AS report_submit_date,
    TO_CHAR(eer.final_approval_date,   'YYYY-MM-DD') AS final_approval_date,
    eer.expense_report_total,
    eer.reimbursement_currency_code                  AS report_currency,
    eer.person_id,
    -- Expense Line columns (all confirmed in EXM_EXPENSES 26A docs)
    ee.expense_id,
    ee.sequence_num,
    ee.expense_source,
    ee.expense_type_category_code,
    ee.expense_category_code,
    ee.merchant_name,
    TO_CHAR(ee.start_date,            'YYYY-MM-DD')  AS expense_date,
    TO_CHAR(ee.receipt_date,          'YYYY-MM-DD')  AS receipt_date,
    ee.receipt_currency_code,
    ee.receipt_amount,
    ee.func_currency_amount,
    ee.reimbursable_amount,
    ee.description                                   AS expense_description,
    ee.justification,
    -- Receipt flags (all confirmed in EXM_EXPENSES 26A docs)
    NVL(ee.receipt_required_flag,         'N')       AS receipt_required_flag,
    NVL(ee.receipt_missing_flag,          'N')       AS receipt_missing_flag,
    NVL(ee.receipt_verified_flag,         'N')       AS receipt_verified_flag,
    NVL(ee.img_receipt_required_flag,     'N')       AS img_receipt_reqd_flag,
    NVL(ee.receipt_missing_dec_req_flag,  'N')       AS missing_decl_reqd_flag,
    NVL(ee.rcpt_missing_threshold_flag,   'N')       AS below_threshold_flag,
    -- Policy flags
    NVL(ee.policy_violated_flag,          'N')       AS policy_violated_flag,
    NVL(ee.policy_shortpay_flag,          'N')       AS policy_shortpay_flag,
    ee.validation_status_code,
    ee.audit_adjustment_reason_code,
    ee.audit_adjustment_reason,
    -- Itemization classification
    CASE
      WHEN ee.itemization_parent_expense_id IS NULL THEN 'STANDALONE'
      WHEN ee.itemization_parent_expense_id = -1    THEN 'ITEMIZED PARENT'
      WHEN ee.itemization_parent_expense_id  > 0    THEN 'ITEMIZED CHILD'
    END                                              AS line_type,
    -- Derived receipt missing reason
    CASE
      WHEN ee.receipt_missing_flag  = 'Y'
       AND ee.receipt_required_flag = 'Y'
       AND NVL(ee.receipt_verified_flag, 'N') = 'N'
      THEN 'MISSING AND UNVERIFIED'
      WHEN ee.receipt_missing_flag  = 'Y'
       AND NVL(ee.receipt_verified_flag, 'N') = 'Y'
      THEN 'MISSING BUT WAIVED BY AUDITOR'
      WHEN ee.receipt_required_flag = 'Y'
       AND NVL(ee.receipt_missing_flag,  'N') = 'N'
       AND NVL(ee.receipt_verified_flag, 'N') = 'N'
      THEN 'REQUIRED - NOT YET SUBMITTED'
      WHEN ee.img_receipt_required_flag = 'Y'
       AND NVL(ee.receipt_verified_flag, 'N') = 'N'
      THEN 'IMAGE RECEIPT MISSING'
      ELSE 'OTHER RECEIPT EXCEPTION'
    END                                              AS receipt_missing_reason,
    -- Card details — MASKED_CC_NUMBER sourced directly from EXM_EXPENSES
    -- (confirmed 26A column — scanned card from receipt)
    NVL(ee.masked_cc_number,          'CASH/NO CARD') AS masked_cc_number,
    -- EXM_CARDS (✅ confirmed correct table — replaces EXM_CORPORATE_CARDS)
    NVL(ec.card_number,               'N/A')          AS card_number_on_file,
    -- EXM_CARD_PROGRAMS — card program name (Visa/Amex/Mastercard)
    NVL(ecp.card_program_name,        'N/A')           AS card_program_name,
    -- EXM_CREDIT_CARD_TRXNS — bank-fed transaction details
    NVL(ecct.merchant_name1,          'N/A')           AS cc_merchant_name,
    TO_CHAR(ecct.transaction_date,   'YYYY-MM-DD')     AS cc_transaction_date,
    NVL(ecct.billed_currency_code,    'N/A')           AS cc_billed_currency,
    NVL(ecct.billed_amount,           0)               AS cc_billed_amount,
    NVL(ecct.posted_currency_code,    'N/A')           AS cc_posted_currency,
    NVL(ecct.posted_amount,           0)               AS cc_posted_amount
  FROM
    exm_expense_reports    eer,
    exm_expenses           ee,
    exm_cards              ec,        -- ✅ correct table (was EXM_CORPORATE_CARDS)
    exm_card_programs      ecp,
    exm_credit_card_trxns  ecct
  WHERE
    -- Mandatory inner join: every expense line belongs to a report
    ee.expense_report_id              = eer.expense_report_id
    -- Outer: cash lines have no card
    AND ec.card_id                (+) = ee.card_id
    -- Outer: cascades from card outer join
    AND ecp.card_program_id       (+) = ec.card_program_id
    -- Outer: only corporate card lines have a CC transaction record
    AND ecct.credit_card_trxn_id  (+) = ee.credit_card_trxn_id
    -- Security context — mandatory
    AND eer.org_id                    = :P_ORG_ID
    -- Date range on report submission
    AND TRUNC(eer.report_submit_date) BETWEEN TO_DATE(:P_DATE_FROM, 'YYYY-MM-DD')
                                          AND TO_DATE(:P_DATE_TO,   'YYYY-MM-DD')
    -- Optional filters
    AND (:P_PERSON_ID      IS NULL OR eer.person_id           = :P_PERSON_ID)
    AND (:P_REPORT_NUM     IS NULL OR eer.expense_report_num  = :P_REPORT_NUM)
    AND (:P_EXPENSE_STATUS IS NULL OR eer.expense_status_code = :P_EXPENSE_STATUS)
    -- Missing receipt filter
    -- :P_MISSING_FLAG = 'Y' → declared missing lines only
    -- :P_MISSING_FLAG = 'A' → all receipt exception types
    AND (
          ( :P_MISSING_FLAG = 'Y'
            AND ee.receipt_missing_flag = 'Y' )
          OR
          ( :P_MISSING_FLAG = 'A'
            AND (
                  ee.receipt_missing_flag     = 'Y'
               OR (   ee.receipt_required_flag   = 'Y'
                  AND NVL(ee.receipt_verified_flag, 'N') = 'N' )
               OR  ee.img_receipt_required_flag = 'Y'
                )
          )
        )
    -- Exclude itemized child lines (parent carries the receipt obligation)
    AND NVL(ee.itemization_parent_expense_id, 0) <> 1
)

-- Final output: join employee name
SELECT
  el.expense_report_num,
  el.expense_status_code,
  el.receipts_status_code,
  el.report_submit_date,
  el.final_approval_date,
  el.expense_report_total,
  el.report_currency,
  ei.employee_number,
  ei.employee_name,
  -- Line detail
  el.expense_id,
  el.sequence_num,
  el.line_type,
  el.expense_source,
  el.expense_type_category_code,
  el.expense_category_code,
  el.expense_date,
  el.receipt_date,
  el.merchant_name,
  el.expense_description,
  el.justification,
  -- Amounts
  el.receipt_currency_code,
  el.receipt_amount,
  el.func_currency_amount,
  el.reimbursable_amount,
  -- Receipt status
  el.receipt_required_flag,
  el.receipt_missing_flag,
  el.receipt_verified_flag,
  el.img_receipt_reqd_flag,
  el.missing_decl_reqd_flag,
  el.below_threshold_flag,
  el.receipt_missing_reason,
  -- Policy
  el.policy_violated_flag,
  el.policy_shortpay_flag,
  el.validation_status_code,
  el.audit_adjustment_reason_code,
  el.audit_adjustment_reason,
  -- Card details
  el.card_program_name,
  el.masked_cc_number,
  el.card_number_on_file,
  -- CC transaction
  el.cc_merchant_name,
  el.cc_transaction_date,
  el.cc_billed_currency,
  el.cc_billed_amount,
  el.cc_posted_currency,
  el.cc_posted_amount
FROM
  expense_lines  el,
  employee_info  ei
WHERE
  ei.person_id (+) = el.person_id
ORDER BY
  el.expense_report_num,
  el.sequence_num;