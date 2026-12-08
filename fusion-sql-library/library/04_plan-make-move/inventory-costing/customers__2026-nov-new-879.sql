-- ============================================================
-- REPORT  : Customers (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : FND_VS_VALUE_SETS, FND_VS_VALUES_VL, INV_ORGANIZATION_DEFINITIONS_V
-- PARAMS  : :P_CORP_CUSTOMER, :P_INV_ORG, :P_SALES_CHANNEL, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 879.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       :xdo_user_name                         AS USER_nam
     , TO_CHAR(sysdate,'YYYY/MM/DD HH:MM:SS') AS Rn_Date
     , nvl (
       (
              SELECT
                     LISTAGG(distinct fvvb.value
                     ||'-'
                     ||fvvb.description, ',') WITHIN GROUP (ORDER BY fvvb.value
                     ||'-'
                     ||fvvb.description)
              FROM   fnd_vs_value_sets fvs
                   , fnd_vs_values_vl  fvvb
              where  1                  =1
              AND    fvs.value_set_id   = fvvb.value_set_id
              AND    fvs.value_set_code = 'CORPORATE_CUSTOMER'
              AND    fvvb.value in (:P_CORP_CUSTOMER)) , 'All') AS CORP_CUSTOMER_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct fvvb.value
                     ||'-'
                     ||fvvb.description, ',') WITHIN GROUP (ORDER BY fvvb.value
                     ||'-'
                     ||fvvb.description)
              FROM   fnd_vs_value_sets fvs
                   , fnd_vs_values_vl  fvvb
              where  1                  =1
              AND    fvs.value_set_id   = fvvb.value_set_id
              AND    fvs.value_set_code = 'SALES_CHANNEL'
              AND    fvvb.value in (:P_SALES_CHANNEL)),'All') AS SALES_CHANNEL_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct organization_code
                     ||'-'
                     ||organization_name, ',') WITHIN GROUP (ORDER BY organization_code
                     ||'-'
                     ||organization_name)
              FROM   INV_ORGANIZATION_DEFINITIONS_V
              where  1               =1
              AND    organization_id !=MASTER_ORGANIZATION_ID
              AND    organization_id in (:P_INV_ORG)),'All') AS INV_ORG_P
from   Dual