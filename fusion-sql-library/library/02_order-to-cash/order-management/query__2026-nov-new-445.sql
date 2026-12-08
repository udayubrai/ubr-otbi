-- ============================================================
-- REPORT  : Query (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_ORDER_CHARGE_COMPONENTS, DOO_ORDER_CHARGES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 445.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select docc.*, doc.CHARGE_DEFINITION_CODE 
       -- docc.HEADER_CURRENCY_UNIT_PRICE
     -- , docc.HEADER_CURRENCY_EXT_AMOUNT
     -- , doc.parent_entity_id
from   doo_order_Charges           doc
     , doo_order_charge_components docc
where  1                             =1
and    docc.order_charge_id          = doc.order_charge_id
-- and    docc.PRICE_ELEMENT_CODE       = 'QP_LIST_PRICE'
-- AND    docc.PRICE_ELEMENT_USAGE_CODE = 'LIST_PRICE'
-- AND    doc.CHARGE_DEFINITION_CODE    ='QP_SALE_PRICE'
AND    doc.parent_entity_id          = 300000054369888