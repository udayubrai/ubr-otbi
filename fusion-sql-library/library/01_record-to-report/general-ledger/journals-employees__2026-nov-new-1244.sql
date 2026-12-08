-- ============================================================
-- REPORT  : Journals Employees (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : CE_EXTERNAL_TRANSACTIONS, CE_STATEMENT_LINES, FND_LOOKUP_VALUES_VL, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F, PER_USERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS
-- PARAMS  : :NATURAL_ACCT, :P_LEDGER, :P_NATURAL_ACCT, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1244.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName:HQ Deposit Journal Entries (PR) Report/HQ Deposit Journal Entries (PR) DM
DataSetName: Main DS
Purpose: To get Natural Account Journals entered directly in Oracle General Ledger and 
         from Journals created with Source of Cash Management
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     20/10/26        Murali                Initial Version 1.0
-- ***************************************************************************************
*/
SELECT
    src.je_source_name AS journal_source,
    h.je_category AS journal_category,
    b.name AS external_id,
    h.name AS journal,
    h.period_name AS period,

    CASE
        WHEN b.je_source = 'Cash Management'
        THEN csl.addenda_txt
        ELSE h.description
    END AS memo_main,

    CASE
        WHEN b.je_source = 'Cash Management'
        THEN b.description
        ELSE NULL
    END AS internal_note_compass,

    CASE
        WHEN b.je_source <> 'Cash Management'
        THEN approver_name.display_name
        ELSE NULL
    END AS je_approval_type,

    flv.meaning AS status,

    b.creation_date
        AS date_entered_status,

    approver_person.person_number || ':' ||
        approver_name.display_name AS approvers,

    creater_person.person_number || ':' ||
        creater_name.display_name AS creator_submitter,

    CASE
        WHEN b.je_source <> 'Cash Management'
        THEN TO_CHAR(xal.creation_date, 'MM/DD/YYYY')
        ELSE TO_CHAR(xal.accounting_date, 'MM/DD/YYYY')
    END AS tran_date,

    CASE WHEN NVL(jl.entered_dr, 0) =0 
	     THEN -1*jl.entered_cr
		 ELSE jl.entered_dr END AS Amount
		 
FROM
    gl_je_batches b,
    gl_je_headers h,
    gl_je_lines jl,
    gl_je_sources_b src,
	gl_ledgers led,
    fnd_lookup_values_vl flv,

    per_all_people_f approver_person,
    per_person_names_f approver_name,

    per_users creater_user,
    per_all_people_f creater_person,
    per_person_names_f creater_name,

    gl_import_references gir,
    xla_ae_lines xal,
    xla_ae_headers xah,
    xla_distribution_links xdl,

    ce_statement_lines csl,
    ce_external_transactions cet,

    gl_code_combinations gcc

WHERE
        h.je_batch_id = b.je_batch_id
    AND h.je_header_id = jl.je_header_id

    AND b.je_source = src.je_source_key
	
	AND h.ledger_id = led.ledger_id

    AND jl.code_combination_id = gcc.code_combination_id

    AND gir.je_header_id = jl.je_header_id
    AND gir.je_line_num = jl.je_line_num

    AND xal.gl_sl_link_id = gir.gl_sl_link_id
    AND xal.gl_sl_link_table = gir.gl_sl_link_table

    AND xal.ae_header_id = xah.ae_header_id
    AND xal.application_id = xah.application_id

    AND xal.ae_header_id = xdl.ae_header_id
    AND xal.ae_line_num = xdl.ae_line_num
    AND xal.application_id = xdl.application_id

    AND cet.transaction_id =
        xdl.source_distribution_id_num_1

    AND cet.statement_line_id(+) = csl.statement_line_id

    AND b.approver_employee_id = approver_person.person_id(+)
    AND approver_person.person_id = approver_name.person_id(+)
    AND approver_name.name_type(+) = 'GLOBAL'

    AND b.created_by = creater_user.username
    AND creater_user.person_id = creater_person.person_id(+)
    AND creater_person.person_id = creater_name.person_id(+)
    AND creater_name.name_type(+) = 'GLOBAL'

    AND flv.lookup_type = 'JE_BATCH_APPROVAL_STATUS'
    AND flv.lookup_code = b.approval_status_code

    AND (:P_PERIOD IS NULL
         OR h.period_name = :P_PERIOD)

    AND (:P_LEDGER IS NULL 
	     OR led.name = :P_LEDGER)
		 
	AND (:NATURAL_ACCT IS NULL 
	     OR gcc.segment4= :P_NATURAL_ACCT)	 


ORDER BY
    h.creation_date