-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 146.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 select
   count(distinct organization_id) org, context_code
 FROM
   EGO_ITEM_EFF_B e
 WHERE
   1                                 =1
   and e.category_code               = 'MD_Finished_Goods'
   -- and UPPER(e.context_code) like ( '%DIMENSION%' ) 
   AND implementation_date IS NOT NULL
   -- AND organization_id               = :p_morg
   AND acd_type = 'PROD'
   AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
   group by context_code
   
   
    select
   organization_id, count(context_code)
 FROM
   EGO_ITEM_EFF_B e
 WHERE
   1                                 =1
   and e.category_code               = 'MD_Finished_Goods'
   -- and UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS' ) 
   AND implementation_date IS NOT NULL
   -- AND organization_id               = :p_morg
   AND acd_type = 'PROD'
   AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
   group by organization_id