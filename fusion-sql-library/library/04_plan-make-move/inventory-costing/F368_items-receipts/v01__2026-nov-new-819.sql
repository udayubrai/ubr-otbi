-- ============================================================
-- REPORT  : Items Receipts (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_GENERIC_DISPOSITIONS, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_TYPES_TL
-- PARAMS  : :P_ITEM, :P_LOT, :P_ORG_NAME, :P_ORGCODE, :P_REASON_DESC, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO, :P_SUBINV, :P_TRXTYPE, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 819.sql (last saved 2026-11-25)
-- FAMILY  : F368 (variant)
-- TAGS    : items, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       :xdo_user_name                         AS USER_nam
     , TO_CHAR(sysdate,'YYYY/MM/DD HH:MM:SS') AS Rn_Date
     , nvl (
       (
              SELECT
                     LISTAGG(distinct organization_code, ',') WITHIN GROUP (ORDER BY organization_code)
              FROM   inv_org_parameters
              where  organization_code in (:p_orgcode)) , 'All') AS porgcode
     , nvl(
       (
              SELECT
                     LISTAGG(distinct subinventory_code, ',') WITHIN GROUP (ORDER BY subinventory_code)
              FROM   inv_material_txns
              where  subinventory_code in (:p_subinv)),'All') AS psubinv
     , nvl(
       (
              SELECT
                     LISTAGG(distinct item_number, ',') WITHIN GROUP (ORDER BY item_number)
              FROM   egp_system_items_v
              where  item_number in (:p_item)),'All') AS pitem
     , nvl(
       (
              SELECT
                     LISTAGG(distinct SEGMENT1 , ',') WITHIN GROUP (ORDER BY SEGMENT1 )
              FROM   INV_GENERIC_DISPOSITIONS
              where  SEGMENT1 in (:p_reason_Desc)),'All') AS preason
     , nvl(
       (
              SELECT
                     LISTAGG(distinct DESCRIPTION, ',') WITHIN GROUP (ORDER BY DESCRIPTION)
              FROM   INV_GENERIC_DISPOSITIONS
              where  DESCRIPTION in (:p_reason_Desc)),'All') AS preasonDesc
     , nvl(
       (
              SELECT
                     LISTAGG(distinct transaction_type_name , ',') WITHIN GROUP (ORDER BY transaction_type_name )
              FROM   inv_transaction_types_tl
              where  transaction_type_name in (:p_trxtype)
              AND    transaction_type_name IN ( 'Account Alias Issue'
                                              , 'Account Alias Receipt' )),'All') AS ptrxtype
     , nvl(:p_lot,'All')                                                          AS plot
from   Dual
-- parm1
-----------------------
select
       nvl (
       (
              SELECT
                     LISTAGG(distinct organization_code, ',') WITHIN GROUP (ORDER BY organization_code)
              FROM   inv_org_parameters
              where  organization_code in (:p_org_name)) , 'All') Organization_code1
     , nvl(
       (
              SELECT
                     LISTAGG(distinct item_number, ',') WITHIN GROUP (ORDER BY item_number)
              FROM   egp_system_items_v
              where  item_number in (:p_item)),'All') item_number1
     , nvl(
       (
              SELECT
                     LISTAGG(distinct transaction_type_name , ',') WITHIN GROUP (ORDER BY transaction_type_name )
              FROM   inv_transaction_types_tl
              where  transaction_type_name in (:p_trxtype)
              AND    transaction_type_name IN ( 'Account Alias Issue'
                                              , 'Account Alias Receipt' )),'All') item_number1
     , to_char(:P_SCHEDULE_SHIP_DATE_FROM,'YYYY/MM/DD')                           from_date
     , to_char(:P_SCHEDULE_SHIP_DATE_TO,'YYYY/MM/DD')                             TO_date
from   dual
where  1=1