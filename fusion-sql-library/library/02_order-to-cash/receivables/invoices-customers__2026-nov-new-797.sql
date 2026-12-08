-- ============================================================
-- REPORT  : Invoices Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 797.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : invoices, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         -- , MIN(RCT.TRX_DATE)                       INVOICE_DATE
         MIN(RCT.TRX_NUMBER) INVOICE_NUMBER
         -- , SUM(RL.QUANTITY_INVOICED)               QUANTITY_INVOICED
       , RL.QUANTITY_INVOICED      QUANTITY_INVOICED
       , SUM(RL.extended_amount)   extended_amount
FROM     RA_CUSTOMER_TRX_ALL       RCT
       , RA_CUSTOMER_TRX_LINES_ALL RL
WHERE    RCT.CUSTOMER_TRX_ID = RL.CUSTOMER_TRX_ID
AND      RCT.COMPLETE_FLAG   = 'Y'
AND      RCT.TRX_CLASS IN ('INV'
                         , 'CM'
                         , 'ONACC')
AND      RL.LINE_TYPE = 'LINE'
AND      RL.INTERFACE_LINE_ATTRIBUTE5 IS NOT NULL
AND      RCT.trx_number='400053'
GROUP BY 
       RL.QUANTITY_INVOICED
         -- HAVING   count(DLA2.INVENTORY_ITEM_ID) >1
         -- GROUP BY DHA2.ORDER_NUMBER
         -- , RL2.QUANTITY_INVOICED
         -- , DLA2.INVENTORY_ITEM_ID