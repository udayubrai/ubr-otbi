-- ============================================================
-- REPORT  : Payments Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : HR_ALL_ORGANIZATION_UNITS, IBY_EXT_PARTY_PMT_MTHDS, POZ_APPROVAL_HISTORY, POZ_SUPPLIERS, POZ_SUPPLIERS_V
-- PARAMS  : :P_APPROVAL_STATUS, :P_BUSINESS_UNIT_NAME, :P_PAYMENT_METHOD, :P_SUBSIDIARY_NAME, :P_SUPPLIER_CREATED_BY_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :P_SUPPLIER_TYPE, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1272.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, accounting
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
                     LISTAGG(distinct ACTION_CODE , ',') WITHIN GROUP (ORDER BY ACTION_CODE )
              FROM   POZ_APPROVAL_HISTORY
              where  ACTION_CODE in (:P_APPROVAL_STATUS)),'All') AS APPROVAL_STATUS_P
    
     , nvl(
       (
              SELECT
                     LISTAGG(distinct CREATED_BY , ',') WITHIN GROUP (ORDER BY CREATED_BY )
              FROM   POZ_SUPPLIERS_V
              where  CREATED_BY in (:P_SUPPLIER_CREATED_BY_NAME)),'All') AS SUPPLIER_CREATED_BY_NAME_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct PAYMENT_METHOD_CODE , ',') WITHIN GROUP (ORDER BY PAYMENT_METHOD_CODE )
              FROM   IBY_EXT_PARTY_PMT_MTHDS
              where  PAYMENT_METHOD_CODE in (:P_PAYMENT_METHOD)),'All') AS P_PAYMENT_METHOD
			    , nvl(
       (
              SELECT
                     LISTAGG(distinct ATTRIBUTE1 , ',') WITHIN GROUP (ORDER BY ATTRIBUTE1 )
              FROM   POZ_SUPPLIERS
              where  ATTRIBUTE1 in (:P_SUBSIDIARY_NAME)),'All') AS SUBSIDIARY_NAME_P
			       , nvl(
       (
              SELECT
                     LISTAGG(distinct NAME , ',') WITHIN GROUP (ORDER BY NAME )
              FROM   HR_ALL_ORGANIZATION_UNITS
              where  ORGANIZATION_ID in (:P_BUSINESS_UNIT_NAME)),'All') AS BUSINESS_UNIT_NAME_P
from   Dual