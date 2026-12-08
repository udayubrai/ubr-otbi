-- ============================================================
-- REPORT  : Invoices (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 1005.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
In Oracle Fusion, the "Validated" and "Accounted" flags in AP (Accounts Payable) invoices can be found in the following columns:

The "Validation Status" column in the "Invoice Actions" section of the invoice header indicates whether the invoice has been validated or not. A value of "Validated" indicates that the invoice has been validated.

The "Accounting Status" column in the "Invoice Actions" section of the invoice header indicates whether the invoice has been accounted or not. A value of "Accounted" indicates that the invoice has been accounted.

The "Validated" and "Accounted" columns can also be found in the "Invoice Lines" section of the invoice. These columns indicate whether each individual invoice line has been validated and accounted, respectively.

To view these columns in an AP invoice query, you can include the following fields/flags in your query:

Validation Status: "Validation Status" field in the "Invoice Actions" section
Accounting Status: "Accounting Status" field in the "Invoice Actions" section
Validated: "Validated" field in the "Invoice Lines" section
Accounted: "Accounted" field in the "Invoice Lines" section
You can use these fields to filter and sort your AP invoice query based on whether an invoice or invoice line has been validated or accounted.




