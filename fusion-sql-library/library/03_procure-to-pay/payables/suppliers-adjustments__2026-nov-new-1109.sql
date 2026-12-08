-- ============================================================
-- REPORT  : Suppliers Adjustments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BUSINESS_UNIT_NAME, :P_LEGAL_ENTITY_NAME, :P_PERIOD_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1109.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- BPAs with Open Quantities- Open Qty Active BPAs- Active BPA
select
       :xdo_user_name                         AS USER_name
     , TO_CHAR(sysdate,'mm-dd-yyyy HH:MM:SS') AS Rn_Date
     , nvl (
       (
              SELECT
                     LISTAGG(distinct bu_name , ',') WITHIN GROUP (ORDER BY bu_name )
              FROM   FUN_ALL_BUSINESS_UNITS_V
              where  1 =1
              AND    bu_name in (:p_business_unit_name)) , 'All') AS pm_business_unit_name
     , nvl(
       (
              SELECT
                     LISTAGG(distinct VENDOR_NAME , ',') WITHIN GROUP (ORDER BY VENDOR_NAME )
              FROM   poz_suppliers_v
              where  1 = 1
              and    VENDOR_NAME in (:p_supplier_name)),'All') AS pm_supplier_name
     , nvl(
       (
              SELECT
                     LISTAGG(distinct segment1 , ',') WITHIN GROUP (ORDER BY segment1 )
              FROM   poz_suppliers_v
              where  1 = 1
              and    segment1 in (:p_supplier_number)),'All') AS pm_supplier_number
     , nvl(
       (
              SELECT
                     LISTAGG(distinct name , ',') WITHIN GROUP (ORDER BY name )
              FROM   xle_entity_profiles xep
                   , ap_invoices_all     aia
              where  1 = 1
              and    name in (:p_legal_entity_name)),'All') AS pm_legal_entity_name
     , nvl(
       (
              SELECT
                     LISTAGG(distinct period_name , ',') WITHIN GROUP (ORDER BY period_name )
              FROM   gl_periods gp
              where  1                     = 1
              AND    PERIOD_SET_NAME       ='CORPORATE'
              AND    ADJUSTMENT_PERIOD_FLAG='N'
              and    period_name in (:p_period_name)),'All') AS pm_period_name
from   Dual