-- ============================================================
-- REPORT  : Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_FREIGHT_COST_TYPES, WSH_FREIGHT_COSTS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 47.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  A.*
  , INSURANCE_COST+Handling_Costs+Miscellaneous+Freight_Charges Total_Charges
FROM
  (
    SELECT
      (
        SELECT
          UNIT_AMOUNT
        FROM
          wsh_freight_costs wfc
          , wsh_freight_cost_types wfct
        where
          wfc.freight_cost_type_id = wfct.freight_cost_type_id
        and wfc.delivery_detail_id is null
        AND FREIGHT_COST_TYPE_CODE= 'INSURANCE'
        AND WND.DELIVERY_ID       =wfc.delivery_id ) INSURANCE_COST
      , (
        SELECT
          UNIT_AMOUNT
        FROM
          wsh_freight_costs wfc
          , wsh_freight_cost_types wfct
        where
          wfc.freight_cost_type_id = wfct.freight_cost_type_id
        and wfc.delivery_detail_id is null
        AND FREIGHT_COST_TYPE_CODE= 'HANDLING'
        AND WND.DELIVERY_ID       =wfc.delivery_id ) Handling_Costs
      , (
        SELECT
          UNIT_AMOUNT
        FROM
          wsh_freight_costs wfc
          , wsh_freight_cost_types wfct
        where
          wfc.freight_cost_type_id = wfct.freight_cost_type_id
        and wfc.delivery_detail_id is null
        AND FREIGHT_COST_TYPE_CODE= 'ADMINISTRATION'
        AND WND.DELIVERY_ID       =wfc.delivery_id ) Miscellaneous
      , (
        SELECT
          UNIT_AMOUNT
        FROM
          wsh_freight_costs wfc
          , wsh_freight_cost_types wfct
        where
          wfc.freight_cost_type_id = wfct.freight_cost_type_id
        and wfc.delivery_detail_id is null
        AND FREIGHT_COST_TYPE_CODE= 'FREIGHT'
        AND WND.DELIVERY_ID       =wfc.delivery_id) Freight_Charges
      , WND.DELIVERY_ID
    FROM
      WSH_NEW_DELIVERIES WND )A