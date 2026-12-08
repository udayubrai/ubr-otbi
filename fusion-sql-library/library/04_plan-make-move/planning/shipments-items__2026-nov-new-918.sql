-- ============================================================
-- REPORT  : Shipments Items (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGP_SYSTEM_ITEMS_B, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, INV_ORGANIZATION_DEFINITIONS_V, MSC_SR_LOOKUP_VALUES_TL
-- PARAMS  : :P_BRAND, :P_CORP_CUST, :P_CSR, :P_DEPT, :P_DOC_TYPE, :P_DPG, :P_FREIGHT, :P_ITEM, :P_ORG_NAME, :P_SALES_CHANNEL, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 918.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       :xdo_user_name                                   AS USER_nam
     , TO_CHAR(sysdate,'YYYY/MM/DD HH:MM:SS')           AS Rn_Date
     , to_char(:p_schedule_ship_date_from,'MM/DD/YYYY') dis_from
     , to_char(:p_schedule_ship_date_to,'MM/DD/YYYY')   dis_to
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
              AND    organization_id in (:p_org_name)),'All') p_org_name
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
              AND    fvs.value_set_code = 'CSR_CODE'
              AND    (
                       fvvb.value
                       ||' - '
                       ||fvvb.description) in (:p_csr)),'All') AS CSR_P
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
              AND    fvs.value_set_code = 'KCO DPG'
              AND    (
                       fvvb.value
                       ||' - '
                       ||fvvb.description) in (:p_dpg)),'All') AS dpg_P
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
              AND    (
                       fvvb.value
                       ||' - '
                       ||fvvb.description) in (:p_sales_channel)),'All') AS SALES_CHANNEL_P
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
              AND    (
                       fvvb.value
                       ||' - '
                       ||fvvb.description) in (:p_corp_cust)) , 'All') AS CORP_CUSTOMER_P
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
              AND    fvs.value_set_code = 'KCO Formula Brands'
              AND    (
                       fvvb.value
                       ||' - '
                       ||fvvb.description) in (:p_brand)) , 'All') AS Brand_P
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
              AND    fvs.value_set_code = 'GL_COA_DEPT'
              AND    (
                       fvvb.value
                       ||' - '
                       ||fvvb.description) in (:p_dept)) , 'All') AS Dept_P
     , nvl (
       (
              SELECT
                     LISTAGG(distinct sr.meaning , ',') WITHIN GROUP (ORDER BY sr.meaning )
              FROM   msc_sr_lookup_values_tl sr
              where  1              =1
              AND    sr.lookup_type = 'WSH_FREIGHT_CHARGE_TERMS'
              AND    sr.lookup_code in (:p_freight)) , 'All') AS Freight_P
     , nvl (
       (
              SELECT
                     LISTAGG(Document) WITHIN GROUP (ORDER BY Document )
              FROM   (
                            SELECT
                                   'Sales Order' AS Document
                            FROM   DUAL
                            
                            UNION ALL
                            
                            SELECT
                                   'Work Order' AS Document
                            FROM   DUAL
                            
                            UNION ALL
                            
                            SELECT
                                   'Transfer Order' AS Document
                            FROM   DUAL
                            
                            UNION ALL
                            
                            SELECT
                                   'In transit shipment line' AS Document
                            FROM   DUAL )
              where  Document in (:p_doc_type) ) , 'All') AS doc_type_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct item_number, ',') WITHIN GROUP (ORDER BY item_number)
              FROM   egp_system_items_b
              where  MASTER_ORG_ID= ORGANIZATION_ID
              AND    item_number in (:p_item)),'All') AS p_item
from   dual
 -----------