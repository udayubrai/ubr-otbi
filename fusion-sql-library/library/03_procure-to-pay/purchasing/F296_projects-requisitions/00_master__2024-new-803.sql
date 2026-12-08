-- ============================================================
-- REPORT  : Projects Requisitions (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B, FND_CAL_DAY, GL_CODE_COMBINATIONS, PER_ADDRESSES_F, PER_LOCATION_DETAILS_F_TL, PER_LOCATION_DETAILS_F_VL, PJF_PROJ_ELEMENTS_VL, PJF_PROJECTS_ALL_VL, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 803.sql (last saved 2025-07-28)
-- FAMILY  : F296 (master)
-- TAGS    : projects, requisitions
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
  -- AND (
      -- prha.REQUISITION_NUMBER IN (:P_PO_Requisition_No)
    -- OR Coalesce(:P_PO_Requisition_No, NULL) IS NULL )
  AND prla.DELIVER_TO_LOCATION_ID = loc.LOCATION_ID(+)
    -- and (
    -- (
    -- loc.LANGUAGE = 'US' )
    -- OR (
    -- loc.LANGUAGE IS NULL ))
  and prda.CODE_COMBINATION_ID = CA.CODE_COMBINATION_ID(+) 
  and prha.REQUISITION_NUMBER='PR-IFI-100449'