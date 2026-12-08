-- ============================================================
-- REPORT  : Suppliers Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ALL_ORGANIZATION_UNITS, PER_PERSON_NAMES_F, PER_USERS, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_AP_LEGAL_ENTITY_NAME, :P_BUSINESS_UNIT_NAME, :P_LEGAL_ENTITY_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 23.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       :xdo_user_name AS USER_nam
     , NVL(
       (
              SELECT
                     ppn.display_name
              FROM   per_users          pu
                   , per_person_names_f ppn
              WHERE  pu.person_id  = ppn.person_id
              AND    ppn.name_type = 'GLOBAL'
              AND    TRUNC(SYSDATE) BETWEEN ppn.effective_start_date AND ppn.effective_end_date
              AND    UPPER(pu.username) = UPPER(:XDO_USER_NAME) ),:XDO_USER_NAME) run_by
     , TO_CHAR(sysdate,'MM/DD/YYYY HH:MM:SS')                                     AS RUN_Date
     , nvl(
       (
              SELECT
                     LISTAGG(distinct VENDOR_NAME , ',') WITHIN GROUP (ORDER BY VENDOR_NAME )
              FROM   POZ_SUPPLIERS_V
              where  VENDOR_NAME in (:P_SUPPLIER_NAME)),'All') AS SUPPLIER_NAME_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct segment1 , ',') WITHIN GROUP (ORDER BY segment1 )
              FROM   POZ_SUPPLIERS_V
              where  segment1 in (:P_SUPPLIER_NUMBER)),'All') AS SUPPLIER_NUMBER_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct VENDOR_TYPE_LOOKUP_CODE , ',') WITHIN GROUP (ORDER BY VENDOR_TYPE_LOOKUP_CODE )
              FROM   POZ_SUPPLIERS_V
              where  VENDOR_TYPE_LOOKUP_CODE in (:P_SUPPLIER_TYPE)),'All') AS SUPPLIER_TYPE_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct NAME , ',') WITHIN GROUP (ORDER BY NAME )
              FROM   HR_ALL_ORGANIZATION_UNITS
              where  ORGANIZATION_ID in (:P_BUSINESS_UNIT_NAME)
              AND    TRUNC(SYSDATE) BETWEEN EFFECTIVE_START_DATE AND EFFECTIVE_END_DATE ),'All') AS BUSINESS_UNIT_NAME_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct NAME , ',') WITHIN GROUP (ORDER BY NAME )
              FROM   XLE_ENTITY_PROFILES
              where  LEGAL_ENTITY_ID in (:P_LEGAL_ENTITY_NAME)),'All') AS LEGAL_ENTITY_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct NAME , ',') WITHIN GROUP (ORDER BY NAME )
              FROM   XLE_ENTITY_PROFILES
              where  LEGAL_ENTITY_ID in (:P_AP_LEGAL_ENTITY_NAME)),'All') AS AP_LEGAL_ENTITY_P
     , (
              SELECT
                     UPPER(REGEXP_SUBSTR(INSTANCE_NAME, '[^-]+$'))
              FROM   (
                            SELECT
                                   SUBSTR( EXTERNAL_VIRTUAL_HOST, INSTR(EXTERNAL_VIRTUAL_HOST, '://') + 3, INSTR( SUBSTR( EXTERNAL_VIRTUAL_HOST, INSTR(EXTERNAL_VIRTUAL_HOST, '://') + 3 ), '.' ) - 1 ) AS INSTANCE_NAME
                            FROM   FUSION.ASK_DEPLOYED_DOMAINS
                            WHERE  DEPLOYED_DOMAIN_NAME = 'FADomain' ) ) AS INSTANCE_NAME_P
from   Dual