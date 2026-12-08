-- ============================================================
-- REPORT  : Accounting Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, GL_CODE_COMBINATIONS, GL_FISCAL_DAY_V, HR_OPERATING_UNITS, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_ACCT_NUMBER, :P_CATEGORY, :P_DESTINATION_TYPE, :P_FISCAL_MONTH, :P_FISCAL_YEAR, :P_ITEM_NUMBER, :P_PO_NUMBER, :P_SUPPLIER_NAME, :P_WAREHOUSE_CODE, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1223.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : accounting, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       :xdo_user_name                         AS USER_nam
     , TO_CHAR(sysdate,'YYYY/MM/DD HH24:MM:SS') AS Rn_Date
     , nvl(
       (
              SELECT
                     LISTAGG (distinct fiscal_year_number, ',') within group (order by fiscal_year_number)
              FROM   gl_fiscal_day_v
              where  fiscal_year_number in (:p_fiscal_year) ),'All' ) AS fiscal_year
     , NVL(
       (
              SELECT
                     LISTAGG(distinct m, ',') WITHIN GROUP (ORDER BY ord)
              FROM   (
                              SELECT
                                       SUBSTR(fiscal_period_name, 1, 3) AS m
                                     , MIN(fiscal_period_start_date)    AS ord
                              FROM     gl_fiscal_day_v
                              WHERE    UPPER(fiscal_period_name) NOT LIKE 'ADJ%'
                              AND      SUBSTR(fiscal_period_name, 1, 3) IN (:p_fiscal_month)
                              GROUP BY SUBSTR(fiscal_period_name, 1, 3) ) ), 'All') AS fiscal_month
     , nvl(
       (
              SELECT
                     LISTAGG(distinct VENDOR_NAME , ',') WITHIN GROUP (ORDER BY VENDOR_NAME )
              FROM   POZ_SUPPLIERS_V
              where  VENDOR_NAME in (:p_supplier_name)),'All') AS supplier_name
     , nvl(
       (
              SELECT
                     LISTAGG(distinct item_number , ',') WITHIN GROUP (ORDER BY item_number )
              FROM   EGP_SYSTEM_ITEMS_VL
              where  item_number in (:p_item_number)),'All') AS item_number
     , nvl(
       (
              SELECT
                     LISTAGG(distinct ORGANIZATION_CODE , ',') WITHIN GROUP (ORDER BY ORGANIZATION_CODE )
              FROM   INV_ORG_PARAMETERS
              where  ORGANIZATION_CODE in (:p_warehouse_code)),'All') AS warehouse_code
     , nvl(
       (
              SELECT
                     LISTAGG(distinct segment1 , ',') WITHIN GROUP (ORDER BY segment1 )
              FROM   PO_HEADERS_ALL
              where  segment1 in (:p_po_number)),'All') AS po_number
     , nvl(
       (
              SELECT
                     LISTAGG(distinct CATEGORY_NAME , ',') WITHIN GROUP (ORDER BY CATEGORY_NAME )
              from   EGP_ITEM_CATEGORIES  eic
                   , EGP_CATEGORY_SETS_TL ecst
                   , EGP_CATEGORIES_TL    ect
              WHERE  1                      = 1
              AND    ecst.CATEGORY_SET_ID   = eic.CATEGORY_SET_ID
              AND    ecst.LANGUAGE          = USERENV('LANG')
              AND    ect.CATEGORY_ID        = eic.CATEGORY_ID
              AND    ect.LANGUAGE           = USERENV('LANG')
              AND    ecst.CATEGORY_SET_NAME = 'Enterprise Product Catalog'
              AND    CATEGORY_NAME in (:p_category)),'All') AS po_category
     , nvl(
       (
              SELECT
                     LISTAGG(distinct SEGMENT3 , ',') WITHIN GROUP (ORDER BY SEGMENT3 )
              FROM   GL_CODE_COMBINATIONS
              where  SEGMENT3 in (:p_acct_number)),'All') AS acct_number
     , nvl(
       (
              SELECT
                     LISTAGG(distinct NAME , ',') WITHIN GROUP (ORDER BY NAME )
              FROM   HR_OPERATING_UNITS
              where  NAME in (:p_warehouse_code)),'All') AS organization
     , nvl(
       (
              SELECT
                     LISTAGG(distinct destination_type_code , ',') WITHIN GROUP (ORDER BY destination_type_code )
              FROM   po_line_locations_all
              where  destination_type_code in (:p_destination_type)),'All') AS destination_type_code
from   Dual