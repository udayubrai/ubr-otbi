-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_INV_TRANSACTIONS, CST_LAYER_COSTS, CST_TRANSACTIONS, CST_VAL_UNITS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 965.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         cost_book_id
       , external_system_ref_id
       , round( sum(material_cost), 5 ) material_cost
       , round( sum(resource_cost), 5 ) resource_cost
       , round( sum(other_cost), 5 )    other_cost
       , round( sum(unit_cost), 5 )     unit_cost
FROM     (
                  SELECT
                           clc.cost_book_id
                         , cit.external_system_ref_id
                         ,
                           CASE
                           WHEN
                             clc.cost_element_id = 300000004301163
                           THEN
                             SUM(unit_cost)
                           ELSE
                             0
                           END material_cost
                         ,
                           CASE
                           WHEN
                             clc.cost_element_id = 300000004301165
                           THEN
                             SUM(unit_cost)
                           ELSE
                             0
                           END resource_cost
                         ,
                           CASE
                           WHEN
                             clc.cost_element_id NOT IN ( 300000004301163
                                                        , 300000004301165 )
                           THEN
                             SUM(unit_cost)
                           ELSE
                             0
                           END                  other_cost
                         , SUM(unit_cost)       unit_cost
                  FROM     cst_layer_costs      clc
                         , cst_transactions     ct
                         , cst_inv_transactions cit
                         , cst_val_units_vl     vub
                  WHERE    1 = 1
                           --AND cit.external_system_ref_id = imt.transaction_id
                  AND      cit.external_system_reference = 'FUSION'
                  AND      ct.cst_inv_transaction_id     = cit.cst_inv_transaction_id
                  AND      clc.transaction_id            = ct.transaction_id
                  AND      clc.val_unit_id               = vub.val_unit_id
                  AND      clc.cost_book_id IN ( 300000064549505 )--300000004301144 )--,300000064549505)
                  GROUP BY clc.cost_book_id
                         , cit.external_system_ref_id
                         , clc.cost_element_id )
WHERE    1 = 1
         --AND external_system_ref_id = 10268059
GROUP BY cost_book_id
       ,
        external_system_ref_id