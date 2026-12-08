-- ============================================================
-- REPORT  : Adjustments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_ORDER_CHARGE_COMPONENTS, DOO_ORDER_CHARGES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 357.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       docc.HEADER_CURRENCY_UNIT_PRICE
     , docc.HEADER_CURRENCY_EXT_AMOUNT
     , doc.parent_entity_id
from   doo_order_Charges           doc
     , doo_order_charge_components docc
where  1                             =1
and    docc.order_charge_id          = doc.order_charge_id
and    docc.PRICE_ELEMENT_CODE       = 'QP_CUSTOM_ADJUSTMENT'
AND    docc.PRICE_ELEMENT_USAGE_CODE = 'PRICE_ADJUSTMENT'
AND    doc.CHARGE_DEFINITION_CODE    ='QP_SALE_PRICE'
AND doc.parent_entity_id=300000050841391


<?format-currency:sum(current-group()//EXTENDED_PRICE);xdoxslt:get_variable($_XDOCTX, 'CurCode')?>
<?format-currency:sum(current-group()//FREIGHT_AMT);xdoxslt:get_variable($_XDOCTX, 'CurCode')?>
<?format-currency:sum(current-group()//DUTY_AMT);xdoxslt:get_variable($_XDOCTX, 'CurCode')?>

<?format-currency:sum(current-group()//EXTENDED_PRICE) + sum(current-group()//FREIGHT_AMT) + sum(current-group()//DUTY_AMT);xdoxslt:get_variable($_XDOCTX, 'CurCode')?>

<?format-currency:DIST_PRICE;xdoxslt:get_variable($_XDOCTX, 'CurCode');'true'?>
<?format-currency:NET_PRICE;xdoxslt:get_variable($_XDOCTX, 'CurCode');'true'?>
<?format-currency:DIST_PRICE;CURRENCY;'true'?>