-- ============================================================
-- REPORT  : Flexfields Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_COST_ELEMENTS_VL, CST_INV_TRANSACTIONS, CST_RESOURCE_TRANSACTIONS, CST_TRANSACTIONS, CST_TXN_DISTRIBUTIONS_GT, CST_WO_COST_VARIANCES, CST_WORK_ORDER_COSTS, CST_WORK_ORDER_OPERATIONS, CST_WORK_ORDERS, EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_VL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_SYSTEM_ITEMS_B, HR_ALL_ORGANIZATION_UNITS_F_VL, HZ_REF_ENTITIES, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 192@2024-10-18_181929 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields, items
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
	  --, CST_COST_ELEMENTS_VL g		-- commented on 1-Oct, Purvesh
	  --, CST_PAC_USER_ADJ_HEADERS j	-- Purvesh 27-6-24
      , HZ_REF_ENTITIES h
      , SVC_REF_ENTITIES i
    WHERE
      1                          = 1
    AND k.distribution_line_id   = a.distribution_line_id
    AND a.distribution_id        = b.distribution_id
    AND b.transaction_id         = c.transaction_id (+)
	--	AND c.transaction_id         = j.transaction_id 		--Purvesh 27-6-24
    AND c.cst_inv_transaction_id = d.cst_inv_transaction_id (+)
    AND d.inventory_org_id       = e.organization_id
    AND e.organization_code      = h.extn_attribute_char007
    AND b.event_type_code        = i.extn_attribute_char006  --event type
    AND a.accounting_line_type   = i.extn_attribute_char007  --accounting line type
    AND h.extn_attribute_char006 = i.extn_attribute_char008  --account rule
    AND h.ATTRIBUTE_CATEGORY     = 'SLAAccountDetail_c'
    AND i.ATTRIBUTE_CATEGORY     = 'SLAEventDetail_c'
    AND h.extn_attribute_char009 IS NULL				-- cost category
    AND d.work_center_id  = f.work_center_id(+)		
	--  AND a.cost_element_id = g.cost_element_id(+)		-- commented on 1-Oct, Purvesh

-- commented on 1-Oct, Purvesh
/*    AND 1 = (	
        CASE
        WHEN
          h.extn_attribute_char008 IS NULL
        THEN
          1
        WHEN
          d.subinventory_code = h.extn_attribute_char008  -- subinventory code (not used)
        THEN
          1
        END ) */
		
	AND 1 = (
        CASE
        WHEN
          h.extn_attribute_char010 IS NULL
        THEN
          1
        WHEN
          f.work_center_code = h.extn_attribute_char010  -- work center
        THEN
          1
        END )

-- commented on 1-Oct, Purvesh
/*    AND 1 = (
        CASE
        WHEN
          h.extn_attribute_char011 IS NULL
        THEN
          1
        WHEN
          g.cost_element_code = h.extn_attribute_char011  -- cost element
        THEN
          1
        END ) */
		
    AND 1 = (
        CASE
        WHEN
          h.EXTN_ATTRIBUTE_CHAR001 IS NULL
        THEN
          1
        WHEN
          k.txn_source_ref_doc_number = h.EXTN_ATTRIBUTE_CHAR001  --account alias
        THEN
          1
        END )

-- commented on 1-Oct, Purvesh
/*   AND 1 = (
        CASE
        WHEN
          h.EXTN_ATTRIBUTE_CHAR001 IS NULL
        THEN
          1
        WHEN
          k.txn_source_ref_doc_number = h.extn_attribute_char001  --account alias
        THEN
          1
        END ) */
    
    UNION ALL
    ------------------Below query for COGS and Cost Adjustment-------------------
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
	  --, CST_TRANSACTIONS f					--Purvesh 27-6-24
	  --, CST_PAC_USER_ADJ_HEADERS g			--Purvesh 27-6-24
      , HZ_REF_ENTITIES h
      , SVC_REF_ENTITIES i
      --, CST_XLA_CST_CATEGORIES_V j		-- commented on 1-Oct, Purvesh
      , (
        SELECT
          D.category_code
          , B.inventory_item_id
          , B.organization_id inv_org_id
        FROM
          EGP_SYSTEM_ITEMS_B B
          , EGP_ITEM_CAT_ASSIGNMENTS C
          , EGP_CATEGORIES_VL D
          , EGP_CATEGORY_SETS_VL E
        WHERE
          1                     = 1
        AND C.inventory_item_id = B.inventory_item_id
        AND C.organization_id   = B.organization_id
        AND C.category_id       = D.category_id
        AND C.category_set_id   = E.category_set_id
        AND E.category_set_name = 'Inventory and Costing Catalog')j
    WHERE
      1                          = 1
    AND k.distribution_line_id   = a.distribution_line_id
    AND a.distribution_id        = b.distribution_id
	--AND b.transaction_id		 = f.transaction_id			--Purvesh 27-6-24
	--AND f.transaction_id		 = g.transaction_id			--Purvesh 27-6-24
    AND k.inventory_org_name     = e.name
    AND k.item_number            = c.item_number
    AND e.organization_id        = c.organization_id
    AND e.organization_id        = d.organization_id
    AND e.organization_id        = j.inv_org_id(+)
    AND c.inventory_item_id      = j.inventory_item_id(+)
    AND d.organization_code      = h.extn_attribute_char007
    AND b.event_type_code        = i.extn_attribute_char006  --event type
    AND a.accounting_line_type   = i.extn_attribute_char007  --accounting line type
    AND h.extn_attribute_char006 = i.extn_attribute_char008  --account rule
    AND h.ATTRIBUTE_CATEGORY     = 'SLAAccountDetail_c'
    AND i.ATTRIBUTE_CATEGORY     = 'SLAEventDetail_c'

-- commented on 1-Oct, Purvesh
/*    AND 1                        = (
        CASE
        WHEN
          j.category_code LIKE h.extn_attribute_char009||'%'
        THEN
          1
        WHEN
          j.category_code = h.extn_attribute_char009  -- cost category
        THEN
          1
        WHEN
          j.category_code IS NULL
        AND h.extn_attribute_char009 IS NOT NULL
        THEN
          1
        END ) */
		
    AND h.extn_attribute_char008 IS NULL  -- subinventory code (not used)
    AND h.extn_attribute_char010 IS NULL  -- work center
    AND h.extn_attribute_char011 IS NULL  -- cost element
    AND 1 = (
        CASE
        WHEN
          a.accounting_line_type     = 'OFFSET'
        AND i.extn_attribute_char006 in 
		('PERIODIC_COST_VALUE_ADJUSTMENT', 'PRIOR_PERIOD_COST_OVERRIDE')
--		AND g.ADJUSTMENT_REASON_CODE = h.extn_attribute_char013  
--		cost adjustment reason code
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
--		AND i.extn_attribute_char006 in ('PERIODIC_COST_VALUE_ADJUSTMENT', 'PRIOR_PERIOD_COST_OVERRIDE', 'PERIODIC_COST_VARIANCE_ADJ')
--		above condition added and commented by Purvesh on 1-Oct-24
        AND j.category_code      LIKE h.extn_attribute_char009||'%'
        AND h.extn_attribute_char009 IS NOT NULL
        THEN
          1
/*      WHEN
          i.extn_attribute_char006 = 'WORK_ORDER_VARIANCE'
		AND i.extn_attribute_char007 = 'JOB_CLOSE_VARIANCE'
        THEN
          1	  	*/		--commented by Purvesh on 10-Oct-24 to prevent account string duplication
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
    AND b.event_type_code           = NVL(i.extn_attribute_char006, b.event_type_code)  --event type
    AND a.accounting_line_type      = i.extn_attribute_char007  						--accounting line type
    AND h.extn_attribute_char006    = i.extn_attribute_char008							--account rule
    AND h.ATTRIBUTE_CATEGORY        = 'SLAAccountDetail_c'
    AND i.ATTRIBUTE_CATEGORY        = 'SLAEventDetail_c'
    AND c.work_center_id            = f.work_center_id( +)
    AND a.cost_element_id           = g.cost_element_id(+)
    AND 1                           = (
        CASE
        WHEN
          h.extn_attribute_char010 IS NULL    -- work center
        THEN
          1
        WHEN
          f.work_center_code = h.extn_attribute_char010  -- work center
        THEN
          1
        END )
    AND 1 = (
        CASE
        WHEN
          h.extn_attribute_char011 IS NULL    -- cost element
        THEN
          1
        WHEN
          g.cost_element_code = h.extn_attribute_char011  -- cost element
        THEN
          1
        END ) 
		
    UNION ALL		--Purvesh 10-Oct-2024
    ------------------Below query for WO Variance-------------------
	SELECT
      a.distribution_line_id
	  , h.extn_attribute_char012 account
    FROM
      CST_TXN_DISTRIBUTIONS_GT k
	  , CST_COST_DISTRIBUTION_LINES a
      , CST_COST_DISTRIBUTIONS b
      , CST_WORK_ORDER_COSTS c
      , cst_wo_cost_variances d
      , INV_ORG_PARAMETERS e
      , WIS_WORK_CENTERS_VL f
      , CST_WORK_ORDER_OPERATIONS g
      , CST_WORK_ORDERS j
      , HZ_REF_ENTITIES h
      , SVC_REF_ENTITIES i
    WHERE
      1                          = 1
    AND k.distribution_line_id   =  a.distribution_line_id
    AND a.distribution_id        =  b.distribution_id
    AND d.distribution_id        =  b.distribution_id
    AND c.transaction_id         =  b.transaction_id
    AND d.CST_WORK_ORDER_ID  	 =  c.CST_WORK_ORDER_ID 
    AND g.CST_WORK_ORDER_ID  	 =  c.CST_WORK_ORDER_ID 
    AND j.CST_WORK_ORDER_ID   	 =  c.CST_WORK_ORDER_ID 
    AND g.CST_WORK_ORDER_OPERATION_ID 	=  c.CST_WORK_ORDER_OPERATION_ID 
    AND j.INVENTORY_ORGANIZATION_ID     =  e.organization_id
    AND e.organization_code      =  h.extn_attribute_char007
    AND b.event_type_code        =  i.extn_attribute_char006  --event type
    AND a.accounting_line_type   =  i.extn_attribute_char007  --accounting line type
    AND h.extn_attribute_char006 =  i.extn_attribute_char008  --account rule
    AND h.ATTRIBUTE_CATEGORY     =  'SLAAccountDetail_c'
    AND i.ATTRIBUTE_CATEGORY     =  'SLAEventDetail_c'
    AND g.work_center_id  = f.work_center_id --(+)	
    AND c.cost_element_id = d.cost_element_id 
    AND c.cost_element_id = a.cost_element_id 

	AND 1 = (
        CASE
        WHEN          h.extn_attribute_char010 IS NULL
        THEN          1
        WHEN          f.work_center_code = h.extn_attribute_char010  -- work center
        THEN          1
        END ) 	
)
SELECT
  cost_org_name
  , cost_book_code
  , inventory_org
  , transaction_number  
  , cost_status
  , accounting_status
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
  , currency  
  --, NVL(account,c_account)account
  , c_account account
  , transaction_date
  , cost_date
  , accounted_date
FROM
  (
    SELECT
      a.cost_org_name
      , a.cost_book_code
      , a.inventory_org_name		as inventory_org
      , a.transaction_number	  
      , a.costing_status 			as cost_status
      , a.accounting_status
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
      , a.accounted_currency_code as currency	  
      , a.transaction_account as account
      , (
        SELECT 	
          b.account
		  --Listagg(b.account,'~')			-- Added on 5SEP24 to handle multiple values, Uday
											-- commented on 11-Oct-24, Purvesh
        FROM
          get_account b
        WHERE
          b.distribution_line_id = a.distribution_line_id
		AND rownum = 1) c_account			-- Added on 11-Oct-24, Purvesh
      , a.transaction_date
      , a.cost_date
      , a.accounting_date         as accounted_date
    FROM
      cst_txn_distributions_gt a )