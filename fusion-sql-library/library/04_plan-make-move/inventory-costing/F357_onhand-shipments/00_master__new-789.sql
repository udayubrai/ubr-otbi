-- ============================================================
-- REPORT  : Onhand Shipments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COSTED_INTR_BIP_V, CST_PERIOD_STATUSES, CST_TRADE_EVENTS, EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_B, EGP_SYSTEM_ITEMS_VL, FND_DF_CONTEXTS_B, FND_DF_SEGMENTS_VL, FND_EF_CATEGORY_CONTEXTS, GL_CODE_COMBINATIONS, INV_ORG_NAME, INV_ORG_PARAMETERS, WSH_NEW_DELIVERIES, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL
-- PARAMS  : :P_AS_OF_DATE, :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_ITEM, :P_LEDGER_NAME, :P_REMOVE_ZERO, :P_SOURCE_DOC_NUMBER, :P_TXN_OP, :P_VALUE_BASIS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 789.sql (last saved 2025-07-28)
-- FAMILY  : F357 (master)
-- TAGS    : onhand, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Header
****************************************************************************************
Report Name: CST019 Cohu Intransit Valuation Report
Changes:
__________________________________________________________________
Ver. Date          DESCRIPTION          by                        Ticket#       Requester
__________________________________________________________________
1.0  04-Mar-22 Creation of report     Stefan Kassovic   SR545109 Doug Hobson
1.1 27-Jul-22 Missing SHIP-REF   Stefan Kassovic   SR794907 Doug Hobson
__________________________________________________________________
****************************************************************************************
*/
with attr_mapping as
  (
    SELECT
      /*+ MATERIALIZE FULL PARALLEL(35) */
      EFCC.CATEGORY_CODE Item_Class_Code
    , FDS.CONTEXT_CODE   Attribute_Group_Internal_Name
    , FDS.NAME           Attribute_Name
    , FDS.COLUMN_NAME    Attribute_Database_Column
    , FDS.ENABLED_FLAG "Attribute Enabled Flag"
    , FDS.DEFAULT_VALUE "Default Value"
    , FDS.Value_Set_ID "Value Set ID"
    , FDCB.MULTIROW_FLAG "Multi Row Flag"
    FROM
      FND_EF_CATEGORY_CONTEXTS EFCC
    , FND_DF_SEGMENTS_VL       FDS
    , FND_DF_CONTEXTS_B        FDCB
    where
      1                                   =1
      and EFCC.DESCRIPTIVE_FLEXFIELD_CODE ='EGO_ITEM_EFF'
      and fds.DESCRIPTIVE_FLEXFIELD_CODE  = 'EGO_ITEM_EFF'
      and FDCB.DESCRIPTIVE_FLEXFIELD_CODE ='EGO_ITEM_EFF'
      and FDS.ENABLED_FLAG                ='Y'
      and fdcb.enabled_flag               = 'Y'
      and fds.context_code                = FDCB.context_code
      and FDS.CONTEXT_CODE(+)             = EFCC.CONTEXT_CODE
      and FDS.name                        = 'Cohu Product Line' --interested only in Product line
    order by
      EFCC.category_code
  )
, ClassIntersection as
  (
    select
      /*+ MATERIALIZE FULL PARALLEL(35) */
      distinct EICSa.Item_Class_Code SearchClasses
    , EICSa.Item_Class_id            SearchClassID
    from
      EGP_ITEM_CLASSES_B EICSa
    where
      1=1
  )
, ItemsByClass as
  (
    select
      /*+ MATERIALIZE FULL PARALLEL(35) */
      ESIf.Inventory_Item_id  ItemSelected
    , ESIf.Organization_id    OrgID
    , ClInc.SearchClasses     ClassName
    , ESIf.Item_Number        ItemNumber
    , ESIf.ORGANIZATION_CODE  OrganizationCode
    , ESIf.DESCRIPTION        DESCRIPTION
    , ESIf.CURRENT_PHASE_CODE LifeCycle
    from
      ClassIntersection   ClInc
    , EGP_SYSTEM_ITEMS_VL ESIf
    where
      ESIf.ITEM_CATALOG_GROUP_ID = ClInc.SearchClassID
      and esif.language          ='US'
      and ESIf.ORGANIZATION_CODE = 'GIM'
  )
, EFFCopy as
  (
    select distinct
      /*+ MATERIALIZE FULL PARALLEL(35) */
      Row_number() over (partition by EGOEFF.inventory_item_id, EGOEFF.organization_id, EGOEFF.CATEGORY_CODE, EGOEFF.CONTEXT_CODE order by
                         EGOEFF.eff_line_id desc) RowNumber
    , EGOEFF.inventory_item_id
    , EGOEFF.organization_id
    , EGOEFF.Context_code
    , EGOEFF.Category_code
    , EGOEFF.IMPLEMENTATION_DATE
    , EGOEFF.VERSION_START_DATE
    , EGOEFF.VERSION_END_DATE
    , EGOEFF.ATTRIBUTE_CHAR1
    , EGOEFF.ATTRIBUTE_CHAR2
    , EGOEFF.ATTRIBUTE_CHAR3
    , EGOEFF.ATTRIBUTE_CHAR4
    , EGOEFF.ATTRIBUTE_CHAR5
    , EGOEFF.ATTRIBUTE_CHAR6
    , EGOEFF.ATTRIBUTE_CHAR7
    , EGOEFF.ATTRIBUTE_CHAR8
    , EGOEFF.ATTRIBUTE_CHAR9
    , EGOEFF.ATTRIBUTE_CHAR10
    , EGOEFF.ATTRIBUTE_CHAR11
    , EGOEFF.ATTRIBUTE_CHAR12
    , EGOEFF.ATTRIBUTE_CHAR13
    , EGOEFF.ATTRIBUTE_CHAR14
    , EGOEFF.ATTRIBUTE_CHAR15
    , EGOEFF.ATTRIBUTE_CHAR16
    , EGOEFF.ATTRIBUTE_CHAR17
    , EGOEFF.ATTRIBUTE_CHAR18
    , EGOEFF.ATTRIBUTE_CHAR19
    , EGOEFF.ATTRIBUTE_NUMBER1
    , EGOEFF.ATTRIBUTE_NUMBER2
    , EGOEFF.ATTRIBUTE_NUMBER3
    , EGOEFF.ATTRIBUTE_NUMBER4
    , EGOEFF.ATTRIBUTE_NUMBER5
    , EGOEFF.ATTRIBUTE_NUMBER6
    , EGOEFF.ATTRIBUTE_NUMBER7
    , EGOEFF.ATTRIBUTE_NUMBER8
    , EGOEFF.ATTRIBUTE_NUMBER9
    , EGOEFF.ATTRIBUTE_DATE1
    , EGOEFF.ATTRIBUTE_DATE2
    , EGOEFF.ATTRIBUTE_DATE3
    , EGOEFF.ATTRIBUTE_DATE4
    from
      EGO_ITEM_EFF_B EGOEFF
    , ItemsByClass   ITBC
    where
      EGOEFF.inventory_item_id = ITBC.ItemSelected
      and EGOEFF.ACD_TYPE      = 'PROD'
      and
      (
        EGOEFF.organization_id    = ITBC.OrgID
        or EGOEFF.organization_id =
        (
          select
            master_organization_id
          from
            inv_org_parameters
          fetch first 1 rows only
        )
      )
      --AND SYSDATE BETWEEN Nvl(EGOEFF.VERSION_START_DATE, SYSDATE - 1)
      --AND Nvl(EGOEFF.VERSION_END_DATE, SYSDATE + 10)
      AND EGOEFF.IMPLEMENTATION_DATE IS NOT NULL
  )
, EFFUpstream as
  (
    select distinct
      /*+ MATERIALIZE FULL PARALLEL(35) */
      ECOP.Organization_ID   Organization_ID
    , ECOP.inventory_item_id inventory_item_id
    , ECOP.context_code      context_code
    , ATM.ATTRIBUTE_NAME     BOMATATTR
    , ATM."Multi Row Flag" "Multi Row Flag"
    , ECOP.RowNumber RowNumber
    ,
      (
        case ATM.Attribute_Name
          when 'Cohu Product Line'
            then 'ProdLine'
            else 'noval'
        end
      )
      FieldCode
    ,
      (
        case atm.Attribute_database_column
          when 'ATTRIBUTE_CHAR1'
            then ECOP.ATTRIBUTE_CHAR1
          when 'ATTRIBUTE_CHAR2'
            then ECOP.ATTRIBUTE_CHAR2
          when 'ATTRIBUTE_CHAR3'
            then ECOP.ATTRIBUTE_CHAR3
          when 'ATTRIBUTE_CHAR4'
            then ECOP.ATTRIBUTE_CHAR4
          when 'ATTRIBUTE_CHAR5'
            then ECOP.ATTRIBUTE_CHAR5
          when 'ATTRIBUTE_CHAR6'
            then ECOP.ATTRIBUTE_CHAR6
          when 'ATTRIBUTE_CHAR7'
            then ECOP.ATTRIBUTE_CHAR7
          when 'ATTRIBUTE_CHAR8'
            then ECOP.ATTRIBUTE_CHAR8
          when 'ATTRIBUTE_CHAR9'
            then ECOP.ATTRIBUTE_CHAR9
          when 'ATTRIBUTE_CHAR10'
            then ECOP.ATTRIBUTE_CHAR10
          when 'ATTRIBUTE_CHAR11'
            then ECOP.ATTRIBUTE_CHAR11
          when 'ATTRIBUTE_CHAR12'
            then ECOP.ATTRIBUTE_CHAR12
          when 'ATTRIBUTE_CHAR13'
            then ECOP.ATTRIBUTE_CHAR13
          when 'ATTRIBUTE_CHAR14'
            then ECOP.ATTRIBUTE_CHAR14
          when 'ATTRIBUTE_CHAR15'
            then ECOP.ATTRIBUTE_CHAR15
          when 'ATTRIBUTE_CHAR16'
            then ECOP.ATTRIBUTE_CHAR16
          when 'ATTRIBUTE_CHAR17'
            then ECOP.ATTRIBUTE_CHAR17
          when 'ATTRIBUTE_CHAR18'
            then ECOP.ATTRIBUTE_CHAR18
          when 'ATTRIBUTE_CHAR19'
            then ECOP.ATTRIBUTE_CHAR19
          when 'ATTRIBUTE_NUMBER1'
            then cast(ECOP.ATTRIBUTE_NUMBER1 as varchar(150))
          when 'ATTRIBUTE_NUMBER2'
            then cast(ECOP.ATTRIBUTE_NUMBER2 as varchar(150))
          when 'ATTRIBUTE_NUMBER3'
            then cast(ECOP.ATTRIBUTE_NUMBER3 as varchar(150))
          when 'ATTRIBUTE_NUMBER4'
            then cast(ECOP.ATTRIBUTE_NUMBER4 as varchar(150))
          when 'ATTRIBUTE_NUMBER5'
            then cast(ECOP.ATTRIBUTE_NUMBER5 as varchar(150))
          when 'ATTRIBUTE_NUMBER6'
            then cast(ECOP.ATTRIBUTE_NUMBER6 as varchar(150))
          when 'ATTRIBUTE_NUMBER7'
            then cast(ECOP.ATTRIBUTE_NUMBER7 as varchar(150))
          when 'ATTRIBUTE_NUMBER8'
            then cast(ECOP.ATTRIBUTE_NUMBER8 as varchar(150))
          when 'ATTRIBUTE_NUMBER9'
            then cast(ECOP.ATTRIBUTE_NUMBER9 as varchar(150))
          when 'ATTRIBUTE_DATE1'
            then cast(ECOP.ATTRIBUTE_DATE1 as varchar(150))
          when 'ATTRIBUTE_DATE2'
            then cast(ECOP.ATTRIBUTE_DATE2 as varchar(150))
          when 'ATTRIBUTE_DATE3'
            then cast(ECOP.ATTRIBUTE_DATE3 as varchar(150))
          when 'ATTRIBUTE_DATE4'
            then cast(ECOP.ATTRIBUTE_DATE4 as varchar(150))
            else null
        end
      )
      BOMATValue
    from
      EFFCopy      ECOP
    , attr_mapping ATM
    where
      ECOP.CONTEXT_CODE = atm.Attribute_Group_Internal_Name
      and
      (
        (
          ECOP.RowNumber           = 1
          and atm."Multi Row Flag" = 'N'
        )
        or atm."Multi Row Flag" = 'Y'
      )
  )
, BOMAttributePivot as
  (
    select   *
    from
      (
        select
          Organization_id
        , inventory_item_id
        , FinalValue
        , FieldCode
        from
          (
            select
              Organization_id
            , inventory_item_id
            , listagg (BOMATValue, '|') within group (order by BOMATValue) FinalValue
            , FieldCode
            from
              EFFUpstream
            group by
              Organization_id
            , inventory_item_id
            , FieldCode
          )
      )
      Pivot ( max(FinalValue) for FieldCode in ( 'ProdLine' as ProdLine
                                              , 'noval'     as NoValue ) )
  )
, ItemsByAttribute as
  (
    select
      /*+ MATERIALIZE */
      /*+ PARALLEL(8) */
      distinct ITBA.ItemSelected                                         ItemSelected
    , ITBA.ClassName                                                     ClassName
    , ITBA.OrgID                                                         OrgID
    , ITBA.ItemNumber                                                    ItemNumber
    , ITBA.OrganizationCode                                              OrganizationCode
    , REPLACE(REPLACE(ITBA.DESCRIPTION , CHR(13), ' '), CHR(10), ' ') AS DESCRIPTION
    , ITBA.LifeCycle                                                     LifeCycle
    , EIEBa.ProdLine                                                     ProdLine
    from
      ItemsByClass      ITBA
    , BOMAttributePivot EIEBa
    where
      ITBA.itemSelected = EIEBa.Inventory_item_id(+)
  )
, TO_LIST AS
  (
    Select
      txn_source_ref_doc_number
    , sum(value)
    from
      (
        SELECT
          --concat(v.txn_source_ref_doc_type, v.txn_source_ref_doc_number) AS shipment_info,
           v.txn_source_ref_doc_number
        , v.ONHAND_VALUE AS value
        from
          CST_COSTED_INTR_BIP_V v
        , wsh_new_deliveries    wshn
        , cst_period_statuses   cp
        where
          1=1
          AND NVL(:p_as_of_date, sysdate) BETWEEN cp.start_date AND cp.end_date
          AND v.cost_org_id  IN (:p_cost_org_id)
          AND v.cost_book_id IN (:p_cost_book_id)
          AND v.txn_source_doc_number = wshn.delivery_id(+)
          AND v.cost_org_id           = cp.cost_org_id
          AND v.cost_book_id          = cp.cost_book_id
          AND NVL(:p_as_of_date, sysdate) BETWEEN v.snapshot_date AND v.eff_to_date
          and
          (
            v.ledger_name in(:p_ledger_name)
            or COALESCE(:p_ledger_name,NULL)is null
          )
          AND
          (
            v.item_number IN (:p_item)
            OR coalesce(:p_item, NULL) IS NULL
          )
          AND
          (
            :p_source_doc_number is null
            or v.txn_source_doc_number = :p_source_doc_number
          )
          AND
          (
            (
              (
                :p_value_basis ='Accounted'
              )
              AND
              (
                v.accounted_flag = 'F'
              )
            )
            OR
            (
              :p_value_basis = 'Costed'
            )
          )
          AND DECODE(:p_txn_op
                     , 'N', DECODE(SIGN(ABS(v.onhand_value/DECODE(nvl(v.onhand_quantity, 0)
                                                                  , 0, 1
                                                                  , v.onhand_quantity)))
                                   , 1, 1
                                   , 0)
                     , 1) = 1
      )
    Where
      1=1
    group by
      txn_source_ref_doc_number
    Having
      ABS(SUM(Value)) >=
        (
          case :P_remove_zero
            when 'N'
              then 0.01
              else 0
          end
        )
  )
, cstmap
  /* Deterive code combinations defined at each xla mapping rule. Derive correct values for consistency as for each rule input is either ID (cohu custom ) or code (Oracle seeded). */
  as
  (
    select
      xmsv.mapping_set_id   xmsv_set_id
    , xmsv.mapping_set_code xmsv_set_code
    , xmpsv.INPUT_VALUE_CONSTANT1
    , xmpsv.INPUT_VALUE_CONSTANT2
    , xmsv.NUM_INPUTS num_inputs
    , CASE
        WHEN (
            xmsv.mapping_set_code = 'CST_TRADE_INTRANSIT_VALUATION'
          )
          THEN
          (
            select
              to_char(iop.organization_id)
            from
              inv_org_parameters iop
            where
              iop.organization_code = xmpsv.INPUT_VALUE_CONSTANT1
          )
          ELSE
          CASE INPUT_VALUE_CONSTANT1
            when null
              then null
              ELSE INPUT_VALUE_CONSTANT1
          END
      END inventory_org_id
    , CASE xmsv.mapping_set_code
        WHEN 'CST_TRADE_INTRANSIT_VALUATION'
          THEN
          (
            select
              iop.organization_code
            from
              inv_org_parameters iop
            where
              to_char(iop.organization_id) = xmpsv.INPUT_VALUE_CONSTANT1
          )
          ELSE
          CASE INPUT_VALUE_CONSTANT1
            when null
              then null
              ELSE INPUT_VALUE_CONSTANT1
          END
      END                             inventory_org_code
    , xmpsv.INPUT_VALUE_CONSTANT2     subinventory_code
    , xmpsv.VALUE_CODE_COMBINATION_ID code_combination_id
    from
      XLA_MAPPING_SET_VALUES xmpsv
    , xla_mapping_sets_vl    xmsv
    where
      1=1
      and xmsv.mapping_set_code in ('CST_TRADE_INTRANSIT_VALUATION')
      -- 'COHUEXPSUB'
      -- ,'CST_INVENTORY_VALUATION'
      -- ,'CST_RECEIVING_INSPECTION'
      and xmsv.mapping_set_code          = xmpsv.mapping_set_code
      and xmpsv.VALUE_CODE_COMBINATION_ID=12040
  )
-- MAIN
select
  ledger_name
, segment1            ENTITY
, segment2            ACCOUNT
, segment3            COST_CENTER
, segment5            INTERCOMPANY
, ROUND(sum(value),2) Functional_amount
, functional_currency
from
  (
    Select
      CCIB.shipment_info
    , CCIB.item_number
    , CCIB.description
    , CCIB.inv_org_name
    , CCIB.source_Org
    , CCIB.destination_Org
    , actual_ship_date
    , aged
    , quantity
    , uom_code
    , expense_transaction_flag
    , cost_element_code
    , unit_cost
    , value
    , CCIB.txn_source_doc_type
    , CCIB.txn_source_doc_number
    , CCIB.txn_source_ref_doc_type
    , CCIB.txn_source_ref_doc_number
    , segment1
    , segment2
    , segment3
    , segment5
    , ledger_name
    , functional_currency
      -- , PL.ProdLine
    from
      (
        SELECT
          v.ledger_name                                                  AS ledger_name
        , v.cost_org_name                                                AS cost_org_name
        , v.cost_book_code                                               AS cost_book_code
        , v.transaction_flow_type                                           transaction_flow_type
        , v.txn_source_doc_type                                          AS txn_source_doc_type
        , v.txn_source_doc_number                                        AS txn_source_doc_number
        , v.txn_source_ref_doc_type                                      AS txn_source_ref_doc_type
        , v.txn_source_ref_doc_number                                    AS txn_source_ref_doc_number
        , v.inv_org_name                                                 AS inv_org_name
        , v.transfer_org_name                                            AS transfer_org_name
        , v.item_number                                                  AS item_number
        , concat(v.txn_source_ref_doc_type, v.txn_source_ref_doc_number) AS shipment_info
        , NULL                                                           as event_type_code
        , v.ONHAND_QUANTITY                                              AS QUANTITY
        , v.onhand_value/DECODE(nvl(v.onhand_quantity, 0)
                                , 0, 1
                                , v.onhand_quantity)    unit_cost
        , v.ONHAND_VALUE                             AS value
        , v.functional_currency
        , v.cost_element_id
        , v.cost_element_code
        , v.cost_element_type
        , cp.period_name AS accounting_period
        , v.inventory_item_id
        , v.description
        , v.category_code
        , v.category_name
        , v.category_set_name
        , v.uom_code
        , DECODE(v.expense_transaction_flag
                 ,'Y','EXPENSE'
                 ,'N','ASSET'
                 ,'CONSIGNED')    expense_transaction_flag
        , v.COST_METHOD_CODE   AS cost_method
        , v.accounted_flag
        , (
            select
              iop.organization_code
            from
              inv_org_parameters iop
            where
              iop.organization_id =
              (
                select
                  CTE.prior_inventory_org_ID
                from
                  CST_TRADE_EVENTS CTE
                where
                  1                                   =1
                  AND rownum                          =1
                  AND CTE.txn_source_doc_type         = v.txn_source_ref_doc_type
                  AND CTE.txn_source_doc_number       = v.txn_source_ref_doc_number
                  AND CTE.OWNERSHIP_CHANGE_DOC_TYPE   = v.txn_source_doc_type
                  AND CTE.OWNERSHIP_CHANGE_DOC_NUMBER = v.txn_source_doc_number
                  --AND CTE.inventory_item_id = v.inventory_item_id
                  --AND CTE.INVENTORY_ORG_ID = v.inventory_org_id
                  AND CTE.TRANSACTION_TYPE = 'INTRANSIT_RECEIPT'
              )
          )
          Source_Org
        , (
            select
              iop.organization_code
            from
              inv_org_parameters iop
            where
              iop.organization_id =
              (
                select
                  CTE.successor_inv_org_ID
                from
                  CST_TRADE_EVENTS CTE
                where
                  1                                   =1
                  AND rownum                          =1
                  AND CTE.txn_source_doc_type         = v.txn_source_ref_doc_type
                  AND CTE.txn_source_doc_number       = v.txn_source_ref_doc_number
                  AND CTE.OWNERSHIP_CHANGE_DOC_TYPE   = v.txn_source_doc_type
                  AND CTE.OWNERSHIP_CHANGE_DOC_NUMBER = v.txn_source_doc_number
                  --AND CTE.inventory_item_id = v.inventory_item_id
                  --AND CTE.SUCCESSOR_INV_ORG_ID = v.inventory_org_id
                  AND CTE.TRANSACTION_TYPE = 'INTRANSIT_ISSUE'
              )
          )
          Destination_Org
        , wshn.delivery_id
        , wshn.ship_to_party_id as wshn_ship_to_party_id
        , wshn.actual_ship_date
        , to_date(trunc(:p_as_of_date)) - wshn.actual_ship_date aged
          -- , INVENTORY_ORG_ID
          -- , code_combination_id
        , gcc.segment1
        , gcc.segment2
        , gcc.segment3
        , gcc.segment5
        from
          CST_COSTED_INTR_BIP_V v
        , wsh_new_deliveries    wshn
        , cst_period_statuses   cp
        , cstmap
        , gl_code_combinations gcc
        where
          1=1
          AND NVL(:p_as_of_date, sysdate) BETWEEN cp.start_date AND cp.end_date
          AND v.cost_org_id  IN (:p_cost_org_id)
          AND v.cost_book_id IN (:p_cost_book_id)
          and
          (
            v.ledger_name in(:p_ledger_name)
            or COALESCE(:p_ledger_name,NULL)is null
          )
          AND v.txn_source_doc_number = wshn.delivery_id(+)
          AND v.cost_org_id           = cp.cost_org_id
          AND v.cost_book_id          = cp.cost_book_id
          AND NVL(:p_as_of_date, sysdate) BETWEEN v.snapshot_date AND v.eff_to_date
          AND cstmap.INVENTORY_ORG_ID(+) = v.INVENTORY_ORG_ID
          and cstmap.code_combination_id = gcc.code_combination_id
          and
          (
            v.item_number IN (:p_item)
            OR coalesce(:p_item, NULL) IS NULL
          )
          AND
          (
            :p_source_doc_number is null
            or v.txn_source_doc_number = :p_source_doc_number
          )
          AND
          (
            (
              (
                :p_value_basis ='Accounted'
              )
              AND
              (
                v.accounted_flag = 'F'
              )
            )
            OR
            (
              :p_value_basis = 'Costed'
            )
          )
          AND DECODE(:p_txn_op
                     , 'N', DECODE(SIGN(ABS(v.onhand_value/DECODE(nvl(v.onhand_quantity, 0)
                                                                  , 0, 1
                                                                  , v.onhand_quantity)))
                                   , 1, 1
                                   , 0)
                     , 1) = 1
      )
      CCIB
      -- , ItemsByAttribute PL
    , TO_LIST TL
    Where
      1 =1
      -- and pl.itemselected                = ccib.inventory_item_id
      and CCIB.txn_source_ref_doc_number = TL.txn_source_ref_doc_number
  )
where
  1=1
group by
  ledger_name
, segment1
, segment2
, segment3
, segment5
, functional_currency