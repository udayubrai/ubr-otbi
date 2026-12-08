-- ============================================================
-- REPORT  : Bank Statements Payments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1112.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : bank-statements, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Upload the latest code in GIT and Create PR for Cust STATEMENT

While we have successfully implemented this logic dynamically using SQL for AR Invoices and Customer Statements, we have encountered a structural limitation with the Separate Remittance Advice (SRA). Unlike the AR modules, the SRA utilizes a predefined, hardcoded Oracle Payments Java engine to extract its data model. As a result, we do not have the option to inject a custom SQL query to fetch the instance type dynamically.
