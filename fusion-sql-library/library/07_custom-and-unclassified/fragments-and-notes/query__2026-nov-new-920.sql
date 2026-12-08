-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_VS_VALUE_SETS, FND_VS_VALUES_VL
-- PARAMS  : :P_BRAND
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 920.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       vb.value
       ||' - '
       ||                vb.description
FROM   fnd_vs_value_sets vs
     , fnd_vs_values_vl  vb
WHERE  1                 = 1
AND    vs.value_set_id   = vb.value_set_id
AND    vb.enabled_flag   = 'Y'
AND    vs.value_set_code = 'KCO Formula Brands'
--------------
SELECT
       LISTAGG(distinct fvvb.value
       ||' - '
       ||fvvb.description, ',') WITHIN GROUP (ORDER BY fvvb.value
       ||'-'
       ||fvvb.description) Val
FROM   fnd_vs_value_sets   fvs
     , fnd_vs_values_vl    fvvb
where  1                  =1
AND    fvs.value_set_id   = fvvb.value_set_id
AND    fvvb.enabled_flag  = 'Y'
AND    fvs.value_set_code = 'KCO Formula Brands'
AND    fvvb.value
       ||' - '
       ||fvvb.description in (:p_brand)