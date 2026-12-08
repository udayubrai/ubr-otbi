-- ============================================================
-- REPORT  : Onhand Subledger (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ALL_COST_TRANSACTIONS_V, CST_ATTR_ONHAND_VALUATIONS, CST_B_COSTED_ATTR_ONHAND_V, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, CST_COST_ORG_BOOKS, CST_COST_ORGS_V, CST_VAL_STRUCTURES_B, CST_VAL_UNITS_B, EGO_ITEM_EFF_B, EGP_CATEGORIES_TL, EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_TL, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, GL_CODE, GL_CODE_COMBINATIONS, GL_LEDGERS, HR_ORGANIZATION_UNITS_F_TL, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, INV_UNITS_OF_MEASURE_VL, XLA_EVENT_TYPES_TL, XLA_MAPPING_SET_VALUES, XLA_MAPPING_SETS_VL
-- PARAMS  : :P_COST_BOOK_ID, :P_COST_ORG_ID, :P_COST_SUMMARIZATION, :P_FROM_CATEGORY, :P_FROM_ITEM, :P_FROM_VAL_UNIT_CODE, :P_INCLUDE_NEGATIVE_QTY, :P_INCLUDE_ZERO_COST, :P_ITEM_TYPE, :P_PERIOD_NAME, :P_TO_CATEGORY, :P_TO_ITEM, :P_TO_VAL_UNIT_CODE, :P_UNACCOUNTED_ONLY, :P_VALUATION_STRUCTURE_TYPE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 344@2025-02-19_210957 (last saved 2025-07-28)
-- FAMILY  : F355 (master)
-- TAGS    : onhand, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH qty AS
  (
    SELECT
      caov.cost_org_id
      , caov.cost_book_id
      , caov.val_unit_id
      , caov.inventory_item_id
      , caov.period_name
      ,
      CASE
        caov.cost_method_code
      WHEN
        'STANDARD'
      THEN
        caov.standard_cost
      WHEN
        'PERPETUAL_AVERAGE'
      THEN
        caov.perp_average_cost
      WHEN
        'ACTUAL'
      THEN
        caov.vu_unit_cost
      WHEN
        'PERIODIC_AVERAGE'
      THEN
        caov.periodic_avg_cost
      ELSE
        NULL
      END total_unit_cost
      ,
      CASE
        nvl(caov1.cost_method_code,'NULL')
      WHEN
        'STANDARD'
      THEN
        caov1.standard_cost
      WHEN
        'PERPETUAL_AVERAGE'
      THEN
        caov1.perp_average_cost
      WHEN
        'ACTUAL'
      THEN
        caov1.vu_unit_cost
      WHEN
        'PERIODIC_AVERAGE'
      THEN
        caov1.periodic_avg_cost
      WHEN
        'NULL'
      THEN
        0
      ELSE
        NULL
      END prior_per_total_unit_cost
                                  , MAX(caov.inventory_org_id) inventory_org_id
                                  , MAX(caov.uom_code) uom_code
                                  , SUM(caov.quantity_onhand) quantity_onhand
                                  , SUM(caov.starting_quantity) starting_quantity
                                  , SUM(caov.new_receipt_quantity) new_receipt_quantity
                                  , SUM(caov.new_issue_quantity) new_issue_quantity
                                  , SUM(caov.quantity_onhand * DECODE(caov.cost_method_code
                                  , 'PERPETUAL_AVERAGE', caov.perp_average_cost
          , 'ACTUAL'              , caov.vu_unit_cost
            , 'STANDARD'          , caov.standard_cost
              , 'PERIODIC_AVERAGE', caov.PERIODIC_AVG_COST)) AS current_period_inv_val
      , SUM(caov1.quantity_onhand * DECODE(caov1.cost_method_code
                                  , 'PERPETUAL_AVERAGE', caov1.perp_average_cost
          , 'ACTUAL'              , caov1.vu_unit_cost
            , 'STANDARD'          , caov1.standard_cost
              , 'PERIODIC_AVERAGE', caov1.PERIODIC_AVG_COST)) AS prior_period_inv_val
      , SUM(caov.quantity_onhand * DECODE(caov.cost_method_code
                                  , 'PERPETUAL_AVERAGE', caov.perp_average_cost
          , 'ACTUAL'              , caov.vu_unit_cost
            , 'STANDARD'          , caov.standard_cost
              , 'PERIODIC_AVERAGE', caov.PERIODIC_AVG_COST) - NVL(caov1.quantity_onhand * DECODE(caov1.cost_method_code
        , 'PERPETUAL_AVERAGE'     , caov1.perp_average_cost
          , 'ACTUAL'              , caov1.vu_unit_cost
            , 'STANDARD'          , caov1.standard_cost
              , 'PERIODIC_AVERAGE', caov1.PERIODIC_AVG_COST), 0)) AS net_activity
      , SUM((caov.amount      + caov.writeoff_amount )-(NVL(caov1.amount + caov1.writeoff_amount,0))) costed_amount
      , SUM((caov.acctd_amount+caov.acctd_writeoff_amount)-NVL((caov1.acctd_amount+caov1.acctd_writeoff_amount),0)) acctd_amount
      , SUM(((( caov.amount   + caov.writeoff_amount ) - NVL((caov1.amount + caov1.writeoff_amount), 0)) - (( caov.acctd_amount + caov.acctd_writeoff_amount + caov.excl_from_acctg_amount + caov.excl_from_acctg_wo_amount) - NVL((caov1.acctd_amount + caov1.acctd_writeoff_amount + caov1.excl_from_acctg_amount + caov1.excl_from_acctg_wo_amount), 0)))) AS unacctd_amount
    FROM
      cst_attr_onhand_valuations caov
      , cst_attr_onhand_valuations caov1
    WHERE
      caov.cost_org_id =   :p_cost_org_id
    AND caov.cost_book_id =:p_cost_book_id
    AND caov.period_name =:p_period_name
    AND caov.prior_valuation_id = caov1.valuation_id (+)
    AND caov.cost_org_id        = caov1.cost_org_id ( +)
    AND caov.cost_book_id       = caov1.cost_book_id (+)
    GROUP BY
      caov.cost_org_id
      , caov.cost_book_id
      , caov.val_unit_id
      , caov.inventory_item_id
      , caov.period_name
      ,
      CASE
        caov.cost_method_code
      WHEN
        'STANDARD'
      THEN
        caov.standard_cost
      WHEN
        'PERPETUAL_AVERAGE'
      THEN
        caov.perp_average_cost
      WHEN
        'ACTUAL'
      THEN
        caov.vu_unit_cost
      WHEN
        'PERIODIC_AVERAGE'
      THEN
        caov.periodic_avg_cost
      ELSE
        NULL
      END
      ,
      CASE
        nvl(caov1.cost_method_code,'NULL')
      WHEN
        'STANDARD'
      THEN
        caov1.standard_cost
      WHEN
        'PERPETUAL_AVERAGE'
      THEN
        caov1.perp_average_cost
      WHEN
        'ACTUAL'
      THEN
        caov1.vu_unit_cost
      WHEN
        'PERIODIC_AVERAGE'
      THEN
        caov1.periodic_avg_cost
      WHEN
        'NULL'
      THEN
        0
      ELSE
        NULL
      END )
  ,ec AS
  (
    SELECT
      eic.inventory_item_id
      , eic.category_id
      , eic.organization_id
      , ecv.category_name
      , ecv.category_code
    FROM
      egp_item_categories eic
      , egp_default_category_sets edc
      , egp_categories_vl ecv
    WHERE
      eic.category_set_id      = edc.category_set_id
    AND edc.functional_area_id = 5
    AND eic.category_id        = ecv.category_id )
  , org AS
  (
    SELECT
      /*+ materialize */
      hou.organization_id
      , hou.name organization_name
    FROM
      hr_organization_units_f_tl hou
    WHERE
      trunc(sysdate) BETWEEN hou.effective_start_date AND hou.effective_end_date
    AND language = userenv('LANG') )
  ,ITEM_EFF AS
  (
    SELECT
      EFF.inventory_item_id
      , EFF.organization_id
      , EFF.ATTRIBUTE_CHAR1 AS COUNTRY
    FROM
      EGO_ITEM_EFF_B EFF
    WHERE
      UPPER(EFF.CONTEXT_CODE)='CMB_TARIFF_DETAILS'
    and EFF.ACD_TYPE         ='PROD')
  , oh_asofdate AS
  (
    SELECT
      v.cost_org_id
      , v.cost_book_id
      , v.val_unit_id
      , v.inventory_item_id
      , inventory_org_id
      -- , v.subinventory_code subinventory_code
      --, SUM(ioqd.primary_transaction_quantity)          quantity --SR510944 Manish SR537299
      , sum(v.quantity) quantity --SR656285 Manish Match the CST report
      -- , v.LOCATOR_ID             ---Added by pv
    FROM
      --cst_costed_attr_onhand_v v
      cst_B_costed_attr_onhand_v v
      --INV_ONHAND_QUANTITIES_DETAIL ioqd --SR510944 Manish
      , cst_cost_org_books ccob
    WHERE
      1                =1
    and v.cost_org_id  = ccob.cost_org_id
    and v.cost_book_id = ccob.cost_book_id
      --and ioqd.inventory_item_id = v.inventory_item_id
      --and ioqd.ORGANIZATION_ID = v.inventory_org_id
      --AND (ioqd.LOCATOR_ID = V.LOCATOR_ID OR COALESCE(ioqd.LOCATOR_ID , V.LOCATOR_ID) IS NULL) --SR510944 Manish
      --AND v.subinventory_code = ioqd.subinventory_code
    and ccob.primary_book_flag = 'Y'
    and sysdate between nvl(ccob.from_date,sysdate)
    and nvl(ccob.to_date,sysdate)
      -- and trunc(nvl(:p_as_of_date,SYSDATE)) BETWEEN v.snapshot_date AND (v.eff_to_date - 1)
    and SYSDATE BETWEEN v.snapshot_date AND (
        v.eff_to_date - 1 )
    GROUP BY
      v.cost_org_id
      , v.cost_book_id
      , v.val_unit_id
      , v.inventory_item_id
      , v.inventory_org_id
      -- , v.subinventory_code
      -- , v.LOCATOR_ID ---Added by pv
  )
  , cstmap
  /* Deterive code combinations defined at each xla mapping rule. Derive correct values for consistency as for each rule input is either ID (cohu custom ) or code (Oracle seeded). */
  as
  (
    select
      xmsv.mapping_set_id xmsv_set_id
      , xmsv.mapping_set_code xmsv_set_code
      , xmpsv.INPUT_VALUE_CONSTANT1
      , xmpsv.INPUT_VALUE_CONSTANT2
      , xmsv.NUM_INPUTS num_inputs
      ,
      CASE
      WHEN
        ( xmsv.mapping_set_code = 'CST_RECEIVING_INSPECTION' )
        OR (
          xmsv.mapping_set_code = 'CST_INVENTORY_VALUATION' )
      THEN
        (
          select
            to_char(iop.organization_id)
          from
            inv_org_parameters iop
          where
            iop.organization_code = xmpsv.INPUT_VALUE_CONSTANT1 )
      ELSE
        CASE
          INPUT_VALUE_CONSTANT1
        when
          null
        then
          null
        ELSE
          INPUT_VALUE_CONSTANT1
        END
      END inventory_org_id
      ,
      CASE
        xmsv.mapping_set_code
      WHEN
        'COHUEXPSUB'
      THEN
        (
          select
            iop.organization_code
          from
            inv_org_parameters iop
          where
            to_char(iop.organization_id) = xmpsv.INPUT_VALUE_CONSTANT1 )
      ELSE
        CASE
          INPUT_VALUE_CONSTANT1
        when
          null
        then
          null
        ELSE
          INPUT_VALUE_CONSTANT1
        END
      END inventory_org_code
      , xmpsv.INPUT_VALUE_CONSTANT2 subinventory_code
      , xmpsv.VALUE_CODE_COMBINATION_ID code_combination_id
    from
      XLA_MAPPING_SET_VALUES xmpsv
      , xla_mapping_sets_vl xmsv
    where
      1=1
    and xmsv.mapping_set_code in ('COHUEXPSUB'
                                 ,'CST_INVENTORY_VALUATION'
                                 ,'CST_RECEIVING_INSPECTION')
    and xmsv.mapping_set_code = xmpsv.mapping_set_code )
  , invasstexp
  /* determine xla mapping set based certain values like subinventory type and asset or expense subinventory */
  as
  (
    select
      iop.organization_code
      , to_char(iop.organization_id) inventory_org_id
      , isi.secondary_inventory_name subinventory_code
      , isi.asset_inventory
      /*  COHU specific cost validation
      All EXPESNE subinventoires are validated at subinventory level
      All ASSET subinventoires are validated at inventory org level except 61 series which is at subinventory level
      */
      ,
      CASE
        isi.SUBINVENTORY_TYPE
      when
        '2'
      then
        'CST_RECEIVING_INSPECTION' -- Receiving type
      when
        '1'
      then -- Storage type
        CASE
          isi.asset_inventory
        when
          2
        then
          'COHUEXPSUB'
        when
          1
        then
          'CST_INVENTORY_VALUATION'
        END
      END mapping_set_code
    from
      inv_org_parameters iop
      , inv_secondary_inventories isi
    where
      1                     =1
    and iop.organization_id = isi.organization_id)
  , mapper
  /* Derive mapper which can be directly used in main report.
  Mapping rule values may have wild card (*) or specific values or combination of them.  Different logic derived to segregate them
  (1)  Union1 derives all those where specific values are defined
  (2)  Union2 derives all those where  only wild card (*) defined
  (3)  Union3 derives all those where combinaiton of wild card(*) and specific values deifned
  (e.g. for Union3  Out of 9 subinventories, 3 have specific values but remaining 6 have to be derived based on wild card definition
  */
  as
  (
    select
      invasstexp.inventory_org_id inventory_org_id
      , invasstexp.organization_code organization_code
      -- , invasstexp.subinventory_code subinventory_code
      , cstmap.inventory_org_id m_inventory_org_id
      , cstmap.inventory_org_code m_organization_code
      , cstmap.subinventory_code m_subinventory_code
      , invasstexp.mapping_set_code mapping_set_code
      , cstmap.INPUT_VALUE_CONSTANT1
      , cstmap.INPUT_VALUE_CONSTANT2
      , cstmap.Code_combination_id
    from
      invasstexp invasstexp
      , cstmap cstmap
    where
      1                              =1
    and invasstexp.inventory_org_id  = cstmap.inventory_org_id
    and invasstexp.subinventory_code = cstmap.subinventory_code
    and invasstexp.mapping_set_code  = cstmap.xmsv_set_code
    
    UNION
    
    select
      invasstexp.inventory_org_id inventory_org_id
      , invasstexp.organization_code organization_code
      -- , invasstexp.subinventory_code subinventory_code
      , cstmap.inventory_org_id m_inventory_org_id
      , cstmap.inventory_org_code m_organization_code
      , cstmap.subinventory_code m_subinventory_code
      , invasstexp.mapping_set_code mapping_set_code
      , cstmap.INPUT_VALUE_CONSTANT1
      , cstmap.INPUT_VALUE_CONSTANT2
      , cstmap.Code_combination_id
    from
      invasstexp invasstexp
      , cstmap cstmap
    where
      1                              =1
    and invasstexp.inventory_org_id  = cstmap.inventory_org_id
    and invasstexp.mapping_set_code  = cstmap.xmsv_set_code
    and cstmap.INPUT_VALUE_CONSTANT2 = '*'
      /* include only wild card record and there should not be any other specific values defined for given mapping set code and input value constant1 (inv org)*/
    and 0 =
      (
        select
          nvl(count(*),0)
        from
          XLA_MAPPING_SET_VALUES xmsv2
        where
          1                             =1
        and xmsv2.mapping_set_code      = invasstexp.mapping_set_code
        and xmsv2.INPUT_VALUE_CONSTANT1 = invasstexp.organization_code
        and xmsv2.INPUT_VALUE_CONSTANT2 != '*' )
    
    UNION
    
    select
      invasstexp.inventory_org_id inventory_org_id
      , invasstexp.organization_code organization_code
      -- , invasstexp.subinventory_code subinventory_code
      , cstmap.inventory_org_id m_inventory_org_id
      , cstmap.inventory_org_code m_organization_code
      , cstmap.subinventory_code m_subinventory_code
      , invasstexp.mapping_set_code mapping_set_code
      , cstmap.INPUT_VALUE_CONSTANT1
      , cstmap.INPUT_VALUE_CONSTANT2
      , cstmap.Code_combination_id
    from
      invasstexp invasstexp
      , cstmap cstmap
    where
      1                                                          =1
    and invasstexp.inventory_org_id                              = cstmap.inventory_org_id(+)
    and invasstexp.mapping_set_code                              = cstmap.xmsv_set_code(   +)
    and cstmap.INPUT_VALUE_CONSTANT2(                         +) = '*'
      /* Consider wild card entry as well as spcific values. Exclude all those which are derived in UNION1 */
    and 0 !=
      (
        select
          nvl(count(*),0)
        from
          XLA_MAPPING_SET_VALUES xmsv2
        where
          1                             =1
        and xmsv2.mapping_set_code      = invasstexp.mapping_set_code
        and xmsv2.INPUT_VALUE_CONSTANT1 = invasstexp.organization_code
        and xmsv2.INPUT_VALUE_CONSTANT2 != '*' )
    and invasstexp.subinventory_code not in
      (
        select
          INPUT_VALUE_CONSTANT2
        from
          XLA_MAPPING_SET_VALUES xmsv2
        where
          1                             =1
        and xmsv2.mapping_set_code      = invasstexp.mapping_set_code
        and xmsv2.INPUT_VALUE_CONSTANT1 = invasstexp.organization_code
        and xmsv2.INPUT_VALUE_CONSTANT2 != '*' ) )
		,Item_category as(SELECT 
      ect.category_name
		   ,ECT.DESCRIPTION
		   ,eic.inventory_item_id
	       ,eic.organization_id
        FROM
            egp_item_categories    eic,
            egp_categories_tl      ect,
            egp_category_sets_tl   ecs
			-- EGP_SYSTEM_ITEMS_VL item
        WHERE
            1 = 1
            -- AND item.inventory_item_id = eic.inventory_item_id
            -- AND item.organization_id =   eic.organization_id
            AND ect.category_id = eic.category_id
            AND eic.category_set_id = ecs.category_set_id
            AND ecs.category_set_name = 'Inventory Catalog'
            AND ect.language = 'US'
            AND ecs.language = 'US'
            -- AND ROWNUM = 1
			)
			,GL_CODE AS(
			 SELECT DISTINCT
              EventTypeTranslationPEO.APPLICATION_ID     AS APPLICATION_ID1
              , EventTypeTranslationPEO.LANGUAGE         AS LANGUAGE1
              , EventTypeTranslationPEO.ENTITY_CODE      AS ENTITY_CODE1
              , EventTypeTranslationPEO.EVENT_CLASS_CODE AS EVENT_CLASS_CODE1
              , EventTypeTranslationPEO.EVENT_TYPE_CODE
              -- , CostDistributionLinesPEO.DISTRIBUTION_LINE_ID AS DISTRIBUTION_LINE_ID1
              , CostDistributionLinesPEO.ACCOUNTING_LINE_TYPE
              , CostDistributionLinesPEO.SLA_CODE_COMBINATION_ID
              -- , CostAllTransactionsVPEO.TRANSACTION_ID    AS TRANSACTION_ID1
              , CostAllTransactionsVPEO.COST_ORG_ID       AS COST_ORG_ID2
              , CostAllTransactionsVPEO.COST_BOOK_ID      AS COST_BOOK_ID2
              , CostAllTransactionsVPEO.INVENTORY_ITEM_ID AS INVENTORY_ITEM_ID1
              , CostAllTransactionsVPEO.ITEM_ORGANIZATION_ID
              , GlLedgers.CHART_OF_ACCOUNTS_ID
			  ,gcc.SEGMENT1
			  ,gcc.SEGMENT2
			  ,gcc.SEGMENT4
            FROM
              CST_ALL_COST_TRANSACTIONS_V CostAllTransactionsVPEO
              , CST_COST_DISTRIBUTIONS CostDistributionsPEO
              , CST_COST_DISTRIBUTION_LINES CostDistributionLinesPEO
              , CST_COST_ORG_BOOKS CostOrgBookPEO
              , CST_COST_ORGS_V CostOrganizationVPEO
              , XLA_EVENT_TYPES_TL EventTypeTranslationPEO
              , GL_LEDGERS GlLedgers
			  ,GL_code_combinations GCC
            WHERE
              (
                CostAllTransactionsVPEO.TRANSACTION_ID = CostDistributionsPEO.TRANSACTION_ID(+)
              AND (
                  DECODE(CostAllTransactionsVPEO.source_table
                    , 'CST_ACCTG_ONLY_TXNS','INVOICE_PRICE_CLEARING'
                      , 'Z')) = (DECODE(costdistributionspeo.event_class_Code
                  , 'INVOICE_PRICE_CLEARING','INVOICE_PRICE_CLEARING'
                    , 'Z'))
              AND CostDistributionsPEO.DISTRIBUTION_ID  = CostDistributionLinesPEO.DISTRIBUTION_ID(+)
              AND CostAllTransactionsVPEO.COST_ORG_ID   = CostOrgBookPEO.COST_ORG_ID(              +)
              AND CostAllTransactionsVPEO.COST_BOOK_ID  = CostOrgBookPEO.COST_BOOK_ID(             +)
              AND CostOrgBookPEO.COST_ORG_ID            = CostOrganizationVPEO.COST_ORG_ID
              AND CostDistributionsPEO.EVENT_TYPE_CODE  = EventTypeTranslationPEO.EVENT_TYPE_CODE( +)
              AND CostDistributionsPEO.ENTITY_CODE      = EventTypeTranslationPEO.ENTITY_CODE(     +)
              AND CostDistributionsPEO.EVENT_CLASS_CODE = EventTypeTranslationPEO.EVENT_CLASS_CODE(+)
              AND CostOrgBookPEO.LEDGER_ID              = GlLedgers.LEDGER_ID(                     +)
              AND (
                  SYSDATE BETWEEN CostOrganizationVPEO.EFFECTIVE_START_DATE AND CostOrganizationVPEO.EFFECTIVE_END_DATE)
				  AND  CostDistributionLinesPEO.ACCOUNTING_LINE_TYPE='INVENTORY_VALUATION'
				  AND EventTypeTranslationPEO.EVENT_TYPE_CODE IN ('ACCOUNT_ALIAS_RECEIPT', 'WIP_PRODUCT_COMPLETION')
				  AND GlLedgers.CHART_OF_ACCOUNTS_ID    = GCC.CHART_OF_ACCOUNTS_ID(              +)
                  AND CostDistributionLinesPEO.SLA_CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID(              +)
				  AND EventTypeTranslationPEO.LANGUAGE='US'
				  -- AND GlLedgers.CHART_OF_ACCOUNTS_ID=5001
				 AND CostAllTransactionsVPEO.COST_ORG_ID = :p_cost_org_id
				 AND CostAllTransactionsVPEO.COST_BOOK_ID = :p_cost_book_id
				  
				 )
			
			)
SELECT
  /*+ leading(qty) USE_HASH(amt) */
  vu.val_unit_code val_unit_code_8
  , esi.item_number item_number_8
  , esi.description description_8
  ,
  /*Added this as part of Bug# 35381965*/
  iuom.unit_of_measure uom_code_8
  , ec.category_name category_name_8
  , qty.quantity_onhand quantity_onhand_8
  , qty.starting_quantity starting_quantity_8
  , qty.new_receipt_quantity new_receipt_quantity_8
  , qty.new_issue_quantity new_issue_quantity_8
  , 'All' cost_element_code_8
  , qty.total_unit_cost unit_cost_8
  , SUM(qty.current_period_inv_val) curr_inv_val_8
  , SUM(qty.prior_period_inv_val) prior_inv_val_8
  , SUM(qty.net_activity) net_activity_8
  , SUM(qty.costed_amount) period_costed_amount_8
  , SUM(qty.acctd_amount) period_acctd_amount_8
  , SUM(qty.unacctd_amount) unacctd_amount_8
  -- ,co.organization_name cost_org_name ---added on 20240924
  ,GC.SEGMENT1 legal_entity          ---added on 20240924
  ,GC.SEGMENT2 account               ---added on 20240924
  ,GC.SEGMENT4 product               ---added on 20240924
  ,
  CASE
  WHEN
    esi.item_type IS NOT NULL
  THEN
    (
      SELECT
        meaning
      from
        fnd_lookups
      where
        lookup_type   = 'EGP_ITEM_TYPE'
      and lookup_code = esi.item_type)
  ELSE
    NULL
  END AS item_type ---added on 20240924
  ,EFF.COUNTRY     ---added on 20240924
  -- ,gl_flexfields_pkg.get_description_sql (gcc.chart_of_accounts_id, 2, gcc.segment2) account_desc
  ,IC.DESCRIPTION ---added on 20250217
FROM
  qty
  ,
  --    cst_cost_org_parameters ccop,
  egp_system_items_vl esi
  ,
  /*Replaced egp_system_items_b_v with egp_system_items_vl as part of Bug# 35381965*/
  cst_val_structures_b vs
  , cst_val_units_b vu
  , ec
  , inv_units_of_measure_vl iuom
  -- ,org co                   ---added on 20240924
  -- ,cst_cost_org_books cob   ---added on 20240924
  -- ,cst_cost_books_b cb      ---added on 20240924
  -- ,gl_code_combinations gcc ---added on 20240924
  ,ITEM_EFF EFF ---added on 20240924
  -- , mapper mp               ---added on 20240928
  , oh_asofdate oh ---added on 20240928
  ,Item_category IC ---added on 20250217
  ,GL_CODE GC
WHERE
  --       qty.cost_org_id = ccop.cost_org_id
  --    AND
  qty.inventory_org_id = esi.organization_id (+)
  /*Replaced inner join with outer join as part of Bug# 35381965*/
AND qty.inventory_item_id = esi.inventory_item_id (+)
  /*Replaced inner join with outer join as part of Bug# 35381965*/
AND iuom.uom_code = qty.uom_code
AND (
    :p_item_type IS NULL
  OR esi.item_type =:p_item_type )
AND vs.val_structure_id        = vu.val_structure_id
AND vs.val_structure_type_code = DECODE(:p_valuation_structure_type
                ,'CONSIGNED','CONSIGNED'
      ,'EXPENSE','EXPENSE'
        ,'ASSET')
AND qty.val_unit_id       = vu.val_unit_id
AND qty.inventory_item_id = ec.inventory_item_id (+)
AND qty.inventory_org_id  = ec.organization_id (  +)
  -- AND co.organization_id                       = qty.cost_org_id         ---added on 20240924
  -- AND co.organization_id                       = cob.cost_org_id         ---added on 20240924
  -- AND cb.cost_book_id                          = qty.cost_book_id        ---added on 20240924
  -- AND cob.cost_book_id                         = cb.cost_book_id         ---added on 20240924
  -- AND cob.ledger_id                            = gl.ledger_id (                          +)       ---added on 20240924
  -- and gl.CHART_OF_ACCOUNTS_ID(                                        +)=gcc.CHART_OF_ACCOUNTS_ID ---added on 20240924
and esi.inventory_item_id =eff.inventory_item_id(+) ---added on 20240924
AND esi.inventory_item_id = ic.inventory_item_id(+)---added on 20250217
AND esi.organization_id =   ic.organization_id(+)---added on 20250217
AND GC.INVENTORY_ITEM_ID1        (  +)= ESI.INVENTORY_ITEM_ID
AND GC.ITEM_ORGANIZATION_ID  (+)  = ESI.organization_id
      




AND (
    (
      nvl(:p_include_negative_qty,'Y') = 'Y' )
  OR (
      :p_include_negative_qty = 'N'
    AND qty.quantity_onhand   > 0 )
  OR (
      :p_include_negative_qty = 'NEGATIVE_ONLY'
    AND qty.quantity_onhand   < 0 ) )
  --AND ( ( nvl(:p_include_negative_qty,'Y') = 'Y' ) OR (
  --    :p_include_negative_qty = 'N'
  --    AND qty.quantity_onhand > 0
  --)
  --                                          OR (
  --    :p_include_negative_qty = 'NEG_ONLY'
  --    AND qty.quantity_onhand < 0
  --) )
AND (
    (
      NVL(:p_include_zero_cost, 'Y') = 'Y' )
  OR (
      :p_include_zero_cost = 'N'
    AND (
        abs(qty.total_unit_cost)            > 0
      OR abs(qty.prior_per_total_unit_cost) > 0 )
      /* Fix for bug 35698287 */
    ) )
AND (
    (
      nvl(:p_unaccounted_only,'N') = 'N' )
  OR (
      :p_unaccounted_only  = 'Y'
    AND qty.unacctd_amount <> 0 ) )
AND (
    (
      :p_from_item IS NULL )
  OR esi.item_number BETWEEN nvl(:p_from_item,esi.item_number)
  AND nvl(:p_to_item,esi.item_number) )
AND (
    (
      :p_from_val_unit_code IS NULL )
  OR vu.val_unit_code BETWEEN nvl(:p_from_val_unit_code,vu.val_unit_code)
  AND nvl(:p_to_val_unit_code,vu.val_unit_code) )
AND (
    (
      :p_from_category IS NULL )
  OR ec.category_name BETWEEN nvl(:p_from_category,ec.category_name)
  AND nvl(:p_to_category,ec.category_name) )
AND nvl(:p_cost_summarization,'Y') = 'Y'
AND oh.inventory_org_id            = esi.organization_id   ---added on 20240928
AND oh.inventory_org_id            = qty.inventory_org_id  ---added on 20240928
AND oh.inventory_item_id           = esi.inventory_item_id ---added on 20240928
AND oh.cost_org_id                 = qty.cost_org_id       ---added on 20240928
AND oh.val_unit_id                 = vu.val_unit_id        ---added on 20240928
AND oh.cost_book_id                = qty.cost_book_id      ---added on 20240928
  -- AND oh.inventory_org_id            = mp.inventory_org_id(    +) ---added on 20240928
  -- AND oh.subinventory_code           = mp.subinventory_code(   +) ---added on 20240928
  -- AND mp.code_combination_id         = gcc.code_combination_id(+) ---added on 20240928
  -- AND gcc.SEGMENT2='115511'
GROUP BY
  vu.val_unit_code
  , esi.item_number
  , esi.description
  ,
  /*Added this as part of Bug# 35381965*/
  ec.category_name
  , iuom.unit_of_measure
  , qty.quantity_onhand
  , qty.starting_quantity
  , qty.new_receipt_quantity
  , qty.new_issue_quantity
  , 'All'
  , qty.total_unit_cost
  -- ,co.organization_name ---added on 20240924
  ,GC.SEGMENT1        ---added on 20240924
  ,GC.SEGMENT2        ---added on 20240924
  ,GC.SEGMENT4        ---added on 20240924
  ,esi.item_type ---added on 20240924
  ,EFF.COUNTRY   ---added on 20240924
  ,IC.DESCRIPTION ---added on 20250217
  -- ,gl_flexfields_pkg.get_description_sql (gcc.chart_of_accounts_id, 2, gcc.segment2)
ORDER BY
  vu.val_unit_code
  , ec.category_name
  , esi.item_number