-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1230.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       /*+ MATERIALIZE PARALLEL(ct 8) PARALLEL(cdl 8) */
       h.ae_header_id
     , h.po_candidate
     , NVL(ct.inventory_item_id, cd.inventory_item_id) AS inventory_item_id
     , cdl.ae_header_id
	 , ct.transaction_id
FROM
       -- cst_hdr                                         h
     , cst_transactions            ct
     -- , cst_cost_distribution_lines cdl
     -- , cst_cost_distributions      cd
WHERE  
-- ct.transaction_id( +) = h.source_id_int_1
       -- AND    cdl.ae_header_id(  +) = h.ae_header_id
AND    cd.distribution_id(+) = cdl.distribution_id