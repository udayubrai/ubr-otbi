-- ============================================================
-- REPORT  : Suppliers Accounting (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ALL_ORGANIZATION_UNITS, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT_NAME, :P_LEGAL_ENTITY_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 1287.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       :xdo_user_name                         AS USER_nam
     , TO_CHAR(sysdate,'YYYY/MM/DD HH:MM:SS') AS Rn_Date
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
              where  NAME in (:P_BUSINESS_UNIT_NAME)
              AND    TRUNC(SYSDATE) BETWEEN EFFECTIVE_START_DATE AND EFFECTIVE_END_DATE ),'All') AS BUSINESS_UNIT_NAME_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct NAME , ',') WITHIN GROUP (ORDER BY NAME )
              FROM   XLE_ENTITY_PROFILES
              where  NAME in (:P_LEGAL_ENTITY_NAME)),'All') AS LEGAL_ENTITY_P
from   Dual