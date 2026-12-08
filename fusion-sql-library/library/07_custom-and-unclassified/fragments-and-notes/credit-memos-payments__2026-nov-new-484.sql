-- ============================================================
-- REPORT  : Credit Memos Payments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 484.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : credit-memos, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<?xdofx:if (AMOUNT_DUE > 0 and TRANSACTION = 'Payment') then 'Invoice' 
else
if (AMOUNT_DUE <> 0 and TRANSACTION = 'Refund') then 'Credit Memo'
else
if (AMOUNT_DUE < 0 and TRANSACTION = 'Invoice') then 'Credit Memo'
else
if (AMOUNT_DUE > 0 and TRANSACTION = 'Credit Memo') then 'Invoice'
else
if (AMOUNT_DUE > 0 and TRANSACTION = 'Adjustment') then 'Invoice'
else
TRANSACTION1
end if?>