-- ============================================================
-- REPORT  : Receipts Shipments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ALL_COST_TRANSACTIONS_V, CST_INV_TRANSACTIONS, CST_LAYER_COSTS, CST_VAL_UNITS_VL, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : :P_FROM_TRX_DATE, :P_ITEM_NUM, :P_TO_TRX_DATE, :P_TRX_CATEGORY, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 49.sql (last saved 2025-07-28)
-- FAMILY  : F382 (master)
-- TAGS    : receipts, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        *
from
        (
                with layercost as
                        (
                                select
                                        transaction_id
                                      , sum(unit_cost) unit_cost
                                from
                                        CST_LAYER_COSTS
                                where
                                        1 =1
                                        --    and transaction_id = rec_trxn_id
                                        --    and dep_trxn_id    = 0
                                group by
                                        transaction_id)
                SELECT
                        item.item_number
                      ,
                        -- CT.BASE_TXN_ACTION_ID                ,
                        -- CT.BASE_TXN_SOURCE_TYPE_ID           ,
                        --CT.BASE_TXN_TYPE_ID                  ,
                        ctt.BaseTxnTypeId
                      , ctt.BaseTxnTypeName
                      ,
                        case
                        when
                                cit.EXTERNAL_SYSTEM_REFERENCE = 'FUSION'
                        then
                                TO_NUMBER(cit.EXTERNAL_SYSTEM_REF_ID)
                        else
                                to_number(null)
                        end inv_txn_id
                      , CT.INVENTORY_ITEM_ID
                      , CT.QUANTITY
                      , CT.TRANSACTION_DATE
                      , CT.TRANSACTION_ID
                      , CT.TXN_SOURCE_DOC_NUMBER
                      , CT.TXN_SOURCE_DOC_TYPE
                      , CT.TXN_SOURCE_REF_DOC_NUMBER
                      , CT.TXN_SOURCE_REF_DOC_TYPE
                      , CT.VAL_UNIT_ID
                      , CT.Cost_Transaction_type cst_trx_type
                      , lc.UNIT_COST
                      , cvu.VAL_UNIT_CODE VAL_UNIT_CODE
                      ,
                        case
                        when
                                ctt.BaseTxnTypeId in (21,33
                                                   ,34,35
                                                   ,52,53
                                                   ,6,62
                                                   ,7)
                                and ctt.BaseTxnSourceTypeId !=0
                        then
                                'Issues/Shipments'
                        when
                                ctt.BaseTxnTypeId in (12,15
                                                   ,18,29
                                                   ,3,50
                                                   ,54,61)
                                and ctt.BaseTxnSourceTypeId !=0
                        then
                                'Receipts'
                        when
                                ctt.BaseTxnTypeId in (1,17
                                                   ,2,31
                                                   ,32,4
                                                   ,41,42
                                                   ,43,44
                                                   ,5,51
                                                   ,63,64
                                                   ,70,71
                                                   ,8,9
                                                   ,98,99)
                                and ctt.BaseTxnSourceTypeId !=0
                        then
                                'Adjustments'
                        else
                                'Others'
                        end type
                      , cit.subinventory_code subinv_code
                      , cit.TRANSFER_SUBINVENTORY_CODE Xfer_Subinv_code
                FROM
                        Inv_org_parameters iop
                      , CST_ALL_COST_TRANSACTIONS_V CT
                      , cst_inv_transactions cit
                      , layercost lc
                      , CST_VAL_UNITs_vl cvu
                      , egp_system_items_vl item
                      , (
                                SELECT
                                        csttrxtypes.BASE_TXN_ACTION_ID      AS BaseTxnActionId
                                      , csttrxtypes.BASE_TXN_SOURCE_TYPE_ID AS BaseTxnSourceTypeId
                                      , csttrxtypes.BASE_TXN_TYPE_ID        AS BaseTxnTypeId
                                      , csttrxtypes.BASE_TXN_TYPE_NAME      AS BaseTxnTypeName
                                FROM
                                        CST_ALL_TXN_TYPES_V csttrxtypes) ctt
                WHERE
                        1 =1
                        --and item.item_number = '7208600'
                and     CT.TRANSACTION_ID          = lc.TRANSACTION_ID(+)
                AND     CT.VAL_UNIT_ID             = cvu.VAL_UNIT_ID(  +)
                and     ct.inventory_item_id       = item.inventory_item_id
                and     ct.inventory_org_id        = item.organization_id(       +)
                AND     CT.BASE_TXN_TYPE_ID        = CTT.BaseTxnTypeId(          +)
                AND     CT.BASE_TXN_SOURCE_TYPE_ID = CTT.BaseTxnSourceTypeId(    +)
                AND     CT.BASE_TXN_ACTION_ID      = CTT.BaseTxnActionId(        +)
                and     ct.cst_inv_transaction_id  = cit.cst_inv_transaction_id (+)
                AND     trunc(CT.TRANSACTION_DATE) between nvl(:p_from_trx_date,trunc(ct.transaction_date))
                and     nvl(:p_to_trx_date,trunc(ct.transaction_date))
                and     ct.inventory_org_id = iop.organization_id (+)
                AND     (
                                iop.organization_code IN (:p_warehouse )
                        OR coalesce(:p_warehouse, NULL) IS NULL )
                AND     (
                                :P_item_num IS NULL
                        OR (
                                        UPPER( item.item_number) LIKE UPPER('%'
                                        ||      :P_item_num
                                        ||      '%') ) )
                        /* Trx category  1 (issues/shipments)  2 (receipts)  3 (Adjustments) 4 (Others) */
                AND     (
                                (
                                        (
                                                (
                                                        1     IN (:p_trx_category) )
                                        AND ctt.BaseTxnTypeId in (21,33
                                                               ,34,35
                                                               ,52,53
                                                               ,6,62
                                                               ,7)
                                        AND ctt.BaseTxnSourceTypeId  !=0
                                        AND CT.Cost_Transaction_type = 'ISSUE'))
                        OR (
                                        (
                                                2     IN (:p_trx_category) )
                                AND ctt.BaseTxnTypeId in (12,15
                                                       ,18,29
                                                       ,3,50
                                                       ,54,61)
                                AND ctt.BaseTxnSourceTypeId  !=0
                                AND CT.Cost_Transaction_type = 'RECEIPT')
                        OR (
                                        (
                                                3     IN (:p_trx_category) )
                                AND ctt.BaseTxnTypeId in (1,17
                                                       ,2,31
                                                       ,32,4
                                                       ,41,42
                                                       ,43,44
                                                       ,5,51
                                                       ,63,64
                                                       ,70,71
                                                       ,8,9
                                                       ,98,99)
                                AND ctt.BaseTxnSourceTypeId !=0 )
                        OR (
                                        (
                                                4     IN (:p_trx_category) )
                                AND ctt.BaseTxnTypeId in (1004,36
                                                       ,37,40
                                                       ,45,46
                                                       ,47,48
                                                       ,49,65
                                                       ,66,67
                                                       ,74,75
                                                       ,79,82
                                                       ,83,84
                                                       ,85,92
                                                       ,97))
                        OR coalesce(:p_trx_category, NULL) IS NULL )
                Order by
                        ct.Transaction_date )