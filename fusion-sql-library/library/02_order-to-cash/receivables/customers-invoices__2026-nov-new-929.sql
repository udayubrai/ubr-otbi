-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_SYSTEM_PARAMETERS_ALL, EGP_SYSTEM_ITEMS_VL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 929.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
         trx.trx_number
       , c.line_number
       , eitem.item_number
       , ar_bpa_utils_pkg.fn_get_line_description(c.customer_trx_line_id) AS line_description
FROM     ra_customer_trx_lines_all                                        c
       , ra_customer_trx_all                                              trx
       , egp_system_items_vl                                              eitem
       , ar_system_parameters_all                                         sysp
	   
where 1=1
AND      trx.customer_trx_id        = c.customer_trx_id
AND      c.inventory_item_id         = eitem.inventory_item_id (+)
AND      c.interface_line_attribute5 != c.interface_line_attribute6
AND      c.org_id                    = sysp.org_id
AND      (
           (
             c.inventory_item_id IS NOT NULL
             AND sysp.item_validation_org_id = eitem.organization_id )
           OR c.inventory_item_id IS NULL )
order by trx.trx_number
       , c.line_number