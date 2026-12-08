-- ============================================================
-- REPORT  : Suppliers (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :SUPPLIERNAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 399.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select regexp_substr(:SupplierName,'[^,]+', 1, level) 
                     from dual
                     connect by level <= regexp_count(:SupplierName,'[^,]+')
					 
					 
					 