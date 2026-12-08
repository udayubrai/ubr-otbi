-- ============================================================
-- REPORT  : Projects Requisitions (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B, FND_CAL_DAY, GL_CODE_COMBINATIONS, PER_ADDRESSES_F, PER_LOCATION_DETAILS_F_TL, PER_LOCATION_DETAILS_F_VL, PJF_PROJ_ELEMENTS_VL, PJF_PROJECTS_ALL_VL, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL
-- PARAMS  : :P_PO_REQUISITION_NO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 802.sql (last saved 2025-07-28)
-- FAMILY  : F296 (variant)
-- TAGS    : projects, requisitions
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
ReportName/DataModelName : Savola PR Budget Checking Report
Module : Procure To Pay
Purpose: Savola PR Budget Checking Report
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author                                       Description
** --   --------       ----------                                    -------------------------------
** 1    12/10/23       Sudheer            Initial Version 1.0
** 2    15/01/24	   Shivani K          Added the Project details and LOC 
***************************************************************************/
WITH
--SHIP TO LOCATION DETAILS FETCHING
LOCATION as
(
  SELECT
    pldftl.LOCATION_DETAILS_ID    AS LOCATION_DETAILS_ID61
    , pldftl.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE69
    , pldftl.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE77
    , pldftl.LANGUAGE
    , pldftl.LOCATION_NAME
    , pldf.LOCATION_DETAILS_ID  AS LOCATION_DETAILS_ID178
    , pldf.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE188
    , pldf.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE198
    , pldf.LOCATION_ID
    , pldf.TELEPHONE_NUMBER_1
    , paf.ADDRESS_ID
    , paf.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
    , paf.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
    , paf.ADDRESS_LINE_1
    , paf.ADDRESS_LINE_2
    , paf.ADDRESS_LINE_3
    , paf.ADDRESS_LINE_4
    , paf.TOWN_OR_CITY
    , paf.COUNTRY
    , paf.POSTAL_CODE
  FROM
    PER_LOCATION_DETAILS_F_VL pldf
    , PER_LOCATION_DETAILS_F_TL pldftl
    , PER_ADDRESSES_F paf
  WHERE
    pldf.LOCATION_DETAILS_ID    = pldftl.LOCATION_DETAILS_ID
  AND pldf.EFFECTIVE_START_DATE = pldftl.EFFECTIVE_START_DATE
  AND pldf.EFFECTIVE_END_DATE   = pldftl.EFFECTIVE_END_DATE
  AND pldf.EFFECTIVE_START_DATE = paf.EFFECTIVE_START_DATE
  AND pldf.EFFECTIVE_END_DATE   = paf.EFFECTIVE_END_DATE
  AND pldf.MAIN_ADDRESS_ID      = paf.ADDRESS_ID
  and LANGUAGE                  = 'US'
  AND (
      sysdate BETWEEN pldf.EFFECTIVE_START_DATE AND pldf.EFFECTIVE_END_DATE)
  AND (
      sysdate BETWEEN pldftl.EFFECTIVE_START_DATE AND pldftl.EFFECTIVE_END_DATE)
  AND (
      sysdate BETWEEN paf.EFFECTIVE_START_DATE AND paf.EFFECTIVE_END_DATE) ) ,
--LEDGER ACCOUNT DETAILS FETCHING
chart_Account as
(
  SELECT
    /*+ qb_name(CodeCombinationPVO) */
    CodeCombination.CHART_OF_ACCOUNTS_ID
    , CodeCombination.CODE_COMBINATION_ID
    , (FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombination.CHART_OF_ACCOUNTS_ID,NULL,CodeCombination.CODE_COMBINATION_ID,'ALL','Y','VALUE')) AS CONCATENATED_SEG
    ,substr((FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombination.CHART_OF_ACCOUNTS_ID,NULL,CodeCombination.CODE_COMBINATION_ID,'ALL','Y','VALUE')),1,17) comb_id
	,CodeCombination.SEGMENT1
	,CodeCombination.SEGMENT2
	,CodeCombination.SEGMENT3
  FROM
    GL_CODE_COMBINATIONS CodeCombination)
--- REQUISITION DETAILS
, REQ_Details AS
(
  Select DISTINCT
    prha.REQUISITION_NUMBER    AS PR_NUMBER
                 , prla.LINE_NUMBER         AS PR_LINE_NUMBER
                 , prda.DISTRIBUTION_NUMBER AS PR_DISTRIBUTION
                 , Item.ITEM_NUMBER         AS ITEM
                 , prla.ITEM_DESCRIPTION    AS DESCRIPTION
                 , (DECODE(prla.ITEM_ID
                 , NULL , DECODE(prla.SUGGESTED_SUPPLIER_ITEM_NUMBER
          , NULL ,(prla.ITEM_DESCRIPTION || '[' || Category.CATEGORY_NAME ||']')
            , (prla.SUGGESTED_SUPPLIER_ITEM_NUMBER || '[' || prla.SUGGESTED_VENDOR_NAME ||']'))
        , Item.ITEM_NUMBER))     AS PRC_ITEM_NUMBER
        , Category.CATEGORY_NAME AS CATEGORY
        , (NVL(
      CASE
      WHEN
        prla.QUANTITY is not null
      THEN
        (prla.QUANTITY * prla.CURRENCY_UNIT_PRICE )
      ELSE
        prla.CURRENCY_AMOUNT
      END, 0))                                                        AS PR_AMOUNT
    , prla.CURRENCY_CODE                                              AS CURRENCY
    , loc.LOCATION_NAME                                               AS DELIVERY_TO_LOCATION
    , TO_CHAR(NEED_BY_DATE,'DD-MON-YY', 'NLS_DATE_LANGUAGE =ENGLISH') AS REQUESTED_DATE
    , ca.CONCATENATED_SEG                                             AS CHARGE_ACCOUNT
    , ca.comb_id
    , prla.CURRENCY_UNIT_PRICE
    , prla.DELIVER_TO_LOCATION_ID
    , prla.DESTINATION_TYPE_CODE
    , prla.ITEM_ID
    , prla.ITEM_SOURCE
    , prla.REQUISITION_LINE_ID AS REQUISITION_LINE_ID1
    , prla.SUGGESTED_SUPPLIER_ITEM_NUMBER
    , prla.SUGGESTED_VENDOR_NAME
    , prla.RATE_TYPE
    , prla.RATE_DATE
    , prla.RATE
    ,(NVL(
      CASE
      WHEN
        prla.QUANTITY is not null
      THEN
        (prla.QUANTITY * prla.CURRENCY_UNIT_PRICE )
      ELSE
        prla.CURRENCY_AMOUNT
      END, 0)) Requested_amount
    --, Item.ITEM_NUMBER       AS I_ITEM_NUMBER
    , to_char(prla.NEED_BY_DATE,'MON-YY', 'NLS_DATE_LANGUAGE =ENGLISH') AS BUDGET_PERIOD
    , prda.BUDGET_DATE budget_date
    , prda.DISTRIBUTION_AMOUNT
    , prda.FUNDS_STATUS
    , prda.CODE_COMBINATION_ID
    , prda.PRIMARY_LEDGER_ID
    , prda.DISTRIBUTION_CURRENCY_AMOUNT
    , prda.DISTRIBUTION_ID
    , prda.DISTRIBUTION_QUANTITY
    , prda.PJC_PROJECT_ID
    , prda.PJC_TASK_ID
    , PPAV.SEGMENT1
    , PPEV.ELEMENT_NUMBER
	, FCD.report_date PJC_EXPENDITURE_ITEM_DATE
	,CA.SEGMENT1||'.'||CA.SEGMENT2 ||'.'||CA.SEGMENT3 PR_SEG
  FROM
    POR_REQ_DISTRIBUTIONS_ALL prda
    , POR_REQUISITION_LINES_ALL prla
    , POR_REQUISITION_HEADERS_ALL prha
    , EGP_CATEGORIES_VL Category
    , EGP_SYSTEM_ITEMS_B Item
    , LOCATION loc
    , chart_Account CA
    , pjf_projects_all_vl PPAV
    , pjf_proj_elements_vl PPEV
    , FND_CAL_DAY FCD
  WHERE
    1                                  =1
  AND prda.REQUISITION_LINE_ID         = prla.REQUISITION_LINE_ID
  AND prla.REQUISITION_HEADER_ID       = prha.REQUISITION_HEADER_ID
  AND prla.CATEGORY_ID                 = Category.CATEGORY_ID
  AND PRDA.PJC_PROJECT_ID              = PPAV.project_id(       +)
  AND PRDA.PJC_TASK_ID                 = PPEV.proj_element_id ( +)
  AND PRDA.PJC_EXPENDITURE_ITEM_DATE   = FCD.report_date(       +)
  AND prla.ITEM_ID                     = Item.INVENTORY_ITEM_ID(+)
  AND prla.DESTINATION_ORGANIZATION_ID = Item.ORGANIZATION_ID(  +)
  AND (
      prha.REQUISITION_NUMBER IN (:P_PO_Requisition_No)
    OR Coalesce(:P_PO_Requisition_No, NULL) IS NULL )
  AND prla.DELIVER_TO_LOCATION_ID = loc.LOCATION_ID(+)
    -- and (
    -- (
    -- loc.LANGUAGE = 'US' )
    -- OR (
    -- loc.LANGUAGE IS NULL ))
  and prda.CODE_COMBINATION_ID = CA.CODE_COMBINATION_ID(+) ) --
-- select * from REQ_Details where PR_NUMBER='PR-IFI-100212' --and PR_LINE_NUMBER= '4'
, Budget_GL AS
(
  SELECT DISTINCT
    gcc.CODE_COMBINATION_ID CCID
    ,gcc.SEGMENT1||'.'||gcc.SEGMENT2 ||'.'||gcc.SEGMENT3 ||'.'||gcc.SEGMENT4 ||'.'||gcc.SEGMENT5 ||gcc.SEGMENT6 ||'.'||gcc.SEGMENT7 ||'.'||gcc.SEGMENT8 ||'.'||gcc.SEGMENT9 Budget_ACC
    ,gcc.SEGMENT1||'.'||gcc.SEGMENT2 ||'.'||gcc.SEGMENT3 AS Budget_SEG
    ,XBA.budget_code_combination_id
    ,XCB.CONTROL_BUDGET_ID
    ,XCB.NAME
    ,XCB.CURRENCY_CODE AS Budget_Currency
    ,upper(XB.PERIOD_NAME)PERIOD_NAME
    ,XB.BUDGET_AMOUNT
    ,XB.FUNDS_AVAILABLE_AMOUNT
    ,XB.OBLIGATION_AMOUNT
    ,XB.APPROVED_OBLIGATION_AMOUNT
    ,(XCC_FUNDS_AVAILABLE_RPT_PKG.getBudgetManager(XCB.BUDGET_MANAGER_ID)) AS BUDGET_MANAGER
    ,XCB.ALLOW_OVERRIDES_FLAG                                              AS OVERRIDER_FLAG
    ,XCB.CUBE_ID
    -- ,XBAC.BALANCE_TYPE_CODE Balance_type
    -- ,XBAC.BURDEN_LINE_FLAG Project_burden
  FROM
    GL_CODE_COMBINATIONS GCC
    ,XCC_BUDGET_ACCOUNTS XBA
    ,xcc_control_budgets XCB
    ,XCC_BALANCES XB
	-- ,REQ_Details RD
    -- ,XCC_BALANCE_ACTIVITIES XBAC
    -- , XCC_TR_HEADERS TransactionHeader
    -- , XCC_TR_LINES TransactionLine
  WHERE
    1=1
  -- AND GCC.CODE_COMBINATION_ID IN
    -- (
      -- SELECT DISTINCT
        -- RD.CODE_COMBINATION_ID
      -- FROM
        -- REQ_Details RD) --=300000004584577
  AND XBA.SEGMENT_VALUE1 = gcc.SEGMENT1
  AND XBA.SEGMENT_VALUE2 = gcc.SEGMENT2
  AND XBA.SEGMENT_VALUE3 = gcc.SEGMENT3
  -- AND XCB.ledger_id IN
    -- (
      -- SELECT DISTINCT
        -- RD.PRIMARY_LEDGER_ID
      -- FROM
        -- REQ_Details RD) --= 300000002844114
  -- and STATUS_CODE          = 'IN_USE'
  AND XB.control_budget_id =XCB.CONTROL_BUDGET_ID
  AND XB.BUDGET_CCID       =XBA.budget_code_combination_id
  -- AND XB.PERIOD_NAME       in    (
      -- SELECT DISTINCT
        -- RD.BUDGET_PERIOD
      -- FROM
        -- REQ_Details RD) 

  )
SELECT DISTINCT
  RD.PR_NUMBER
  ,RD.PR_LINE_NUMBER
  ,RD.PR_DISTRIBUTION
  ,RD.PRC_ITEM_NUMBER AS PR_ITEM
  ,RD.Item
  ,RD.DESCRIPTION
  ,RD.CATEGORY
  ,RD.PR_AMOUNT
  ,RD.CURRENCY
  ,RD.DELIVERY_TO_LOCATION
  ,RD.REQUESTED_DATE
  ,RD.CHARGE_ACCOUNT
  ,NULL              AS Project_burden
  ,RD.SEGMENT1       AS Project_Number
  ,RD.ELEMENT_NUMBER AS TASK_Number
  ,BG.NAME
  ,BG.BUDGET_ACC
  ,NULL           AS BUDGET_DATE
  ,BG.PERIOD_NAME AS BUDGET_Period
  ,BG.BUDGET_AMOUNT
  ,NVL(BG.FUNDS_AVAILABLE_AMOUNT,(BG.BUDGET_AMOUNT-RD.PR_AMOUNT))as Avilable_Amount
  ,NULL                                                          as Future_amount
  ,BG.BUDGET_CURRENCY
  ,RD.RATE_DATE as Conversion_Date
  ,RD.RATE_TYPE as Conversion_Type
  ,RD.RATE      as Conversion_Rate
  ,BG.BUDGET_MANAGER
  ,BG.OVERRIDER_FLAG
  ,NULL AS Balance_type
  ,
  CASE
  WHEN
    RD.PR_AMOUNT > NVL(BG.FUNDS_AVAILABLE_AMOUNT,(BG.BUDGET_AMOUNT-RD.PR_AMOUNT))
  THEN
    'WARNING'
  WHEN
    RD.PR_AMOUNT <= NVL(BG.FUNDS_AVAILABLE_AMOUNT,(BG.BUDGET_AMOUNT-RD.PR_AMOUNT))
  THEN
    'PASS'
  END FUNDS_STATUS
  , RD.PJC_EXPENDITURE_ITEM_DATE
FROM
  REQ_Details RD
  ,Budget_GL BG
WHERE
  1=1
  AND RD.PR_SEG =BG.Budget_SEG
  AND RD.BUDGET_PERIOD =BG.PERIOD_NAME 
  
  order by PR_NUMBER, PR_LINE_NUMBER