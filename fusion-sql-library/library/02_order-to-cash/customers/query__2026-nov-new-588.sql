-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CONTACT_POINTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 588.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT hcp.contact_point_type,
       hcp.email_address,
       hcp.owner_table_name,
       hcp.owner_table_id,
       hcp.primary_flag,
       hcp.status
FROM   hz_contact_points hcp
WHERE  1=1 --hcp.owner_table_id = 300000004060085
-- AND    hcp.owner_table_name = 'HZ_CUST_ACCOUNTS'
AND    hcp.contact_point_type = 'EMAIL'
AND    hcp.status = 'A'