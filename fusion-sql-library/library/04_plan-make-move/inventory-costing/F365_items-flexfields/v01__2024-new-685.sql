-- ============================================================
-- REPORT  : Items Flexfields (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_COST_ELEMENTS_VL, CST_INV_TRANSACTIONS, CST_RESOURCE_TRANSACTIONS, CST_TRANSACTIONS, CST_TXN_DISTRIBUTIONS_GT, EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_VL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_SYSTEM_ITEMS_B, HR_ALL_ORGANIZATION_UNITS_F_VL, HZ_REF_ENTITIES, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 685.sql (last saved 2025-07-28)
-- FAMILY  : F365 (variant)
-- TAGS    : items, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH get_account AS
  (
    SELECT
      a.distribution_line_id
      , h.extn_attribute_char012 account
    FROM
      CST_TXN_DISTRIBUTIONS_GT k
      , CST_COST_DISTRIBUTION_LINES a
      , CST_COST_DISTRIBUTIONS b
      , CST_TRANSACTIONS c
      , CST_INV_TRANSACTIONS d
      , INV_ORG_PARAMETERS e
      , WIS_WORK_CENTERS_VL f
      , CST_COST_ELEMENTS_VL g
      , HZ_REF_ENTITIES h
      , SVC_REF_ENTITIES i
    WHERE
      1                          = 1
    AND k.distribution_line_id   = a.distribution_line_id
    AND a.distribution_id        = b.distribution_id
    AND b.transaction_id         = c.transaction_id
    AND c.cst_inv_transaction_id = d.cst_inv_transaction_id
    AND d.inventory_org_id       = e.organization_id
    AND e.organization_code      = h.extn_attribute_char007
    AND b.event_type_code        = i.extn_attribute_char006
    AND a.accounting_line_type   = i.extn_attribute_char007
    AND h.extn_attribute_char006 = i.extn_attribute_char008
    AND h.ATTRIBUTE_CATEGORY     = 'SLAAccountDetail_c'
    AND i.ATTRIBUTE_CATEGORY     = 'SLAEventDetail_c'
    AND h.extn_attribute_char009 IS NULL
    AND d.work_center_id  = f.work_center_id( +)
    AND a.cost_element_id = g.cost_element_id(+)
    AND 1                 = (
        CASE
        WHEN
          h.extn_attribute_char010 IS NULL
        THEN
          1
        WHEN
          f.work_center_code = h.extn_attribute_char010
        THEN
          1
        END )
    AND 1 = (
        CASE
        WHEN
          h.extn_attribute_char008 IS NULL
        THEN
          1
        WHEN
          h.extn_attribute_char008 = d.subinventory_code
        THEN
          1
        END )
    AND 1 = (
        CASE
        WHEN
          h.extn_attribute_char011 IS NULL
        THEN
          1
        WHEN
          h.extn_attribute_char011 = g.cost_element_code
        THEN
          1
        END )
    AND 1 = (
        CASE
        WHEN
          h.extn_attribute_char013 IS NULL
        THEN
          1
        WHEN
          h.extn_attribute_char013 = k.txn_source_ref_doc_number
        THEN
          1
        END )
    AND 1 = (
        CASE
        WHEN
          h.extn_attribute_char013 IS NULL
        THEN
          1
        WHEN
          h.extn_attribute_char013 = k.txn_source_ref_doc_number
        THEN
          1
        END )
    
    UNION ALL
    ------------------Below query for COGS and cost adjustment-------------------
    SELECT
      a.distribution_line_id
      , h.extn_attribute_char012 account
    FROM
      CST_TXN_DISTRIBUTIONS_GT k
      , CST_COST_DISTRIBUTION_LINES a
      , CST_COST_DISTRIBUTIONS b
      , EGP_SYSTEM_ITEMS_B c
      , INV_ORG_PARAMETERS d
      , HR_ALL_ORGANIZATION_UNITS_F_VL e
      , HZ_REF_ENTITIES h
      , SVC_REF_ENTITIES i
      --, CST_XLA_CST_CATEGORIES_V j
      , (
        SELECT
          d.category_code
          , b.inventory_item_id
          , b.organization_id inv_org_id
        FROM
          EGP_SYSTEM_ITEMS_B B
          , EGP_ITEM_CAT_ASSIGNMENTS C
          , EGP_CATEGORIES_VL D
          , EGP_CATEGORY_SETS_VL E
        WHERE
          1                     = 1
        AND c.inventory_item_id = b.inventory_item_id
        AND c.organization_id   = b.organization_id
        AND c.category_id       = d.category_id
        AND c.category_set_id   = e.category_set_id
        AND E.category_set_name = 'Inventory and Costing Catalog' )j
    WHERE
      1                          = 1
    AND k.distribution_line_id   = a.distribution_line_id
    AND a.distribution_id        = b.distribution_id
    AND k.inventory_org_name     = e.name
    AND k.item_number            = c.item_number
    AND e.organization_id        = c.organization_id
    AND e.organization_id        = d.organization_id
    AND e.organization_id        = j.inv_org_id(       +)
    AND c.inventory_item_id      = j.inventory_item_id(+)
    AND d.organization_code      = h.extn_attribute_char007
    AND b.event_type_code        = i.extn_attribute_char006
    AND a.accounting_line_type   = i.extn_attribute_char007
    AND h.extn_attribute_char006 = i.extn_attribute_char008
    AND h.ATTRIBUTE_CATEGORY     = 'SLAAccountDetail_c'
    AND i.ATTRIBUTE_CATEGORY     = 'SLAEventDetail_c'
    AND 1                        = (
        CASE
        WHEN
          j.category_code LIKE h.extn_attribute_char009||'%'
        THEN
          1
        WHEN
          h.extn_attribute_char009 = j.category_code
        THEN
          1
        WHEN
          j.category_code IS NULL
        AND h.extn_attribute_char009 IS NOT NULL
        THEN
          1
        END )
    AND h.extn_attribute_char008 IS NULL
    AND h.extn_attribute_char010 IS NULL
    AND h.extn_attribute_char011 IS NULL
    AND 1 = (
        CASE
        WHEN
          a.accounting_line_type     = 'OFFSET'
        AND i.extn_attribute_char006 = 'PERIODIC_COST_VALUE_ADJUSTMENT'
        AND h.extn_attribute_char009 IS NULL
        THEN
          1
        WHEN
          a.accounting_line_type     = 'COST_VARIANCE'
        AND i.extn_attribute_char006 = 'PERIODIC_COST_VARIANCE_ADJ'
        AND h.extn_attribute_char009 IS NULL
        THEN
          1
        WHEN
          a.accounting_line_type <> 'OFFSET'
        AND j.category_code      LIKE h.extn_attribute_char009||'%'
        AND h.extn_attribute_char009 IS NOT NULL
        THEN
          1
        WHEN
          b.event_type_code = 'WORK_ORDER_VARIANCE'
        THEN
          1
        END)
    
    UNION ALL
    ------------------Below query for WO resource-------------------
    SELECT
      a.distribution_line_id
      , h.extn_attribute_char012 account
    FROM
      CST_TXN_DISTRIBUTIONS_GT k
      , CST_COST_DISTRIBUTION_LINES a
      , CST_COST_DISTRIBUTIONS b
      , CST_RESOURCE_TRANSACTIONS c
      , INV_ORG_PARAMETERS e
      , WIS_WORK_CENTERS_VL f
      , CST_COST_ELEMENTS_VL g
      , HZ_REF_ENTITIES h
      , SVC_REF_ENTITIES i
    WHERE
      1                             = 1
    AND k.distribution_line_id      = a.distribution_line_id
    AND a.distribution_id           = b.distribution_id
    AND b.transaction_id            = c.resource_transaction_id
    AND c.inventory_organization_id = e.organization_id
    AND e.organization_code         = h.extn_attribute_char007
    AND b.event_type_code           = NVL(i.extn_attribute_char006, b.event_type_code)
    AND a.accounting_line_type      = i.extn_attribute_char007
    AND h.extn_attribute_char006    = i.extn_attribute_char008
    AND h.ATTRIBUTE_CATEGORY        = 'SLAAccountDetail_c'
    AND i.ATTRIBUTE_CATEGORY        = 'SLAEventDetail_c'
    AND c.work_center_id            = f.work_center_id( +)
    AND a.cost_element_id           = g.cost_element_id(+)
    AND 1                           = (
        CASE
        WHEN
          h.extn_attribute_char010 IS NULL
        THEN
          1
        WHEN
          f.work_center_code = h.extn_attribute_char010
        THEN
          1
        END )
    AND 1 = (
        CASE
        WHEN
          h.extn_attribute_char011 IS NULL
        THEN
          1
        WHEN
          h.extn_attribute_char011 = g.cost_element_code
        THEN
          1
        END ) )
SELECT
  cost_org_name
  , cost_book_code
  , cost_status
  , accounting_status
  , transaction_number
  , cost_transaction_type
  , event_type_code
  , ref_doc_type
  , reference_number
  , item_number
  , resource_name
  , accounting_line_type
  , side
  , cost_element_type
  , ledger_amount
  , NVL(account,c_account)account
  -- , c_account account
  , transaction_date
  , cost_date
  , accounted_date
  , inventory_org
  , currency
FROM
  (
    SELECT
      a.cost_org_name
      , a.cost_book_code
      , a.costing_status as cost_status
      , a.accounting_status
      , a.transaction_number
      , a.transaction_type          as cost_transaction_type
      , a.event_type                as event_type_code
      , a.TXN_SOURCE_REF_DOC_TYPE   as ref_doc_type
      , a.TXN_SOURCE_REF_DOC_NUMBER as reference_number
      , a.item_number
      , a.resource_name as resource_name
      , a.accounting_line_type
      , a.dr_cr_sign          as side
      , a.cost_element_code   as cost_element_type
      , a.accounted_amount    as ledger_amount
      , a.transaction_account as account
      , (
        SELECT
          b.account
        FROM
          get_account b
        WHERE
          b.distribution_line_id = a.distribution_line_id)c_account
      , a.transaction_date
      , a.cost_date
      , a.accounting_date         as accounted_date
      , a.inventory_org_name      as inventory_org
      , a.accounted_currency_code as currency
    FROM
      cst_txn_distributions_gt a )