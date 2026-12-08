-- ============================================================
-- REPORT  : Tax Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_SYSTEM_PARAMETERS_ALL, EGP_SYSTEM_ITEMS_VL, FND_TERRITORIES_TL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITE_USES, HZ_PARTY_SITES, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLE_FIRSTPARTY_INFORMATION_V, ZX_LINES, ZX_PARTY_TAX_PROFILE, ZX_RATES_VL
-- PARAMS  : :P_BU_NAME, :P_CUSTOMER_NAME, :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 799.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName: VAT SALES REGISTER REPORT
DataSetName: MAIN
Purpose:  VAT SALES REGISTER REPORT
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------        ------------       -------------------------------
** 1    25/03/2024      K.Shivani           Initial Version
**************************************************************************
*/
WITH VAT_Number AS
  (
    SELECT
      PartyTaxProfile.PARTY_ID
      , to_number(PartyTaxProfile.REP_REGISTRATION_NUMBER) REGISTRATION_NUMBER
    FROM
      ZX_PARTY_TAX_PROFILE PartyTaxProfile
    WHERE
      1                                 =1
    AND PartyTaxProfile.PARTY_TYPE_CODE = 'THIRD_PARTY')
  ,BILL_TO AS
  (
    SELECT
      HCAS.CUST_ACCOUNT_ID
      , HCSU.SITE_USE_ID
      , HZP.PARTY_NAME     AS PARTY_NAME
      , HCA.ACCOUNT_NUMBER AS ACCOUNT_NUMBER
      , HCSU.LOCATION      AS BILL_SITE_LOC
      , A_BILL_LOC.ADDRESS1 BILL_TO_ADDRESS1
      , A_BILL_LOC.ADDRESS2 BILL_TO_ADDRESS2
      , A_BILL_LOC.ADDRESS3 BILL_TO_ADDRESS3
      , A_BILL_LOC.ADDRESS4 BILL_TO_ADDRESS4
      , A_BILL_LOC.CITY BILL_TO_CITY
      , A_BILL_LOC.STATE BILL_TO_STATE
      , A_BILL_LOC.PROVINCE BILL_TO_PROVINCE
      , A_BILL_LOC.POSTAL_CODE BILL_TO_POSTAL_CODE
      , A_BILL_LOC.COUNTRY BILL_TO_COUNTRY
      , A_BILL_LOC.COUNTY BILL_TO_COUNTY
      ,HZ_FORMAT_PUB.FORMAT_ADDRESS(A_BILL_LOC.LOCATION_ID)FORMATTED_BILL_TO_ADDRESS
      ,HCA.ATTRIBUTE2 CUSTOMER_CATEGORY
      ,HCA.CUSTOMER_TYPE
      , VN.REGISTRATION_NUMBER AS VAT_Number
      ,FND.TERRITORY_SHORT_NAME COUNTRY_FULL_NAME
    FROM
      HZ_CUST_SITE_USES_ALL HCSU
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_CUST_ACCOUNTS HCA
      , HZ_PARTIES HZP
      , HZ_PARTY_SITES HPS
      , HZ_LOCATIONS A_BILL_LOC
      ,VAT_Number VN
      ,FND_TERRITORIES_TL FND
    WHERE
      1                        = 1
    AND HZP.PARTY_TYPE         = 'ORGANIZATION'
    AND HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
    AND HCAS.CUST_ACCOUNT_ID   = HCA.CUST_ACCOUNT_ID
    AND HZP.PARTY_ID           = HCA.PARTY_ID
    AND HZP.PARTY_ID           = HPS.PARTY_ID
    AND HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
    AND A_BILL_LOC.LOCATION_ID = HPS.LOCATION_ID
    AND HCSU.SITE_USE_CODE     ='BILL_TO'
    AND HCA.STATUS             = 'A'
    AND HCAS.STATUS            = 'A'
    AND HCSU.STATUS            = 'A'
    AND HZP.PARTY_ID           = VN.PARTY_ID(      +)
    AND A_BILL_LOC.COUNTRY     =FND.TERRITORY_CODE(+)
    AND FND.LANGUAGE           = 'US')
  , SHIP_TO AS
  (
    SELECT
      HZP.PARTY_ID
      , HPSU.PARTY_SITE_USE_ID
      , HZP.PARTY_NAME     AS PARTY_NAME
      , HCA.ACCOUNT_NUMBER AS SHIP_ACCT_NUM
      , HPS.PARTY_SITE_NAME
      , HPS.PARTY_SITE_NUMBER AS SHIP_SITE_NUM
      , HCSU.LOCATION         AS SHIP_SITE_LOC
      , HPS.PARTY_SITE_ID
      , HCAS.ATTRIBUTE1
      , A_SHIP_LOC.ADDRESS1
      , A_SHIP_LOC.ADDRESS2
      , A_SHIP_LOC.ADDRESS3
      , A_SHIP_LOC.ADDRESS4
      , A_SHIP_LOC.CITY
      , A_SHIP_LOC.POSTAL_CODE
      , A_SHIP_LOC.COUNTRY
      , A_SHIP_LOC.COUNTY
      , A_SHIP_LOC.STATE
      , A_SHIP_LOC.PROVINCE
      ,HCA.ATTRIBUTE6 TONNAGE_TAX_CLASS
      ,HCA.CUSTOMER_CLASS_CODE CUSTOMER_CLASS
      ,HZ_FORMAT_PUB.FORMAT_ADDRESS(A_SHIP_LOC.LOCATION_ID) FORMATTED_SHIP_TO_ADDRESS
      ,FND.TERRITORY_SHORT_NAME COUNTRY_FULL_NAME
    FROM
      HZ_PARTIES HZP
      , HZ_PARTY_SITES HPS
      , HZ_PARTY_SITE_USES HPSU
      , HZ_CUST_ACCOUNTS HCA
      , HZ_CUST_ACCT_SITES_ALL HCAS
      , HZ_CUST_SITE_USES_ALL HCSU
      , HZ_LOCATIONS A_SHIP_LOC
      , FND_TERRITORIES_TL FND
    WHERE
      HZP.PARTY_TYPE           = 'ORGANIZATION'
    AND HZP.PARTY_ID           = HPS.PARTY_ID
    AND HZP.PARTY_ID           = HCA.PARTY_ID
    AND HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
    AND HCAS.CUST_ACCOUNT_ID   = HCA.CUST_ACCOUNT_ID
    AND HCAS.CUST_ACCT_SITE_ID = HCSU.CUST_ACCT_SITE_ID
    AND HPS.PARTY_SITE_ID      = HPSU.PARTY_SITE_ID
    AND HPSU.SITE_USE_TYPE     = HCSU.SITE_USE_CODE
    AND A_SHIP_LOC.LOCATION_ID = HPS.LOCATION_ID
    AND HCSU.SITE_USE_CODE     ='SHIP_TO'
    AND HCA.STATUS             = 'A'
    AND HCAS.STATUS            = 'A'
    AND HCSU.STATUS            = 'A'
    AND A_SHIP_LOC.COUNTRY     =FND.TERRITORY_CODE(+)
    AND FND.LANGUAGE           = 'US' )
  ,Revenue as
  (
    select
      REVENUE_ACCOUNT_CODE
      ,SUM(ACCTD_AMOUNT)REV_ACCTD_AMOUNT
      -- ,MAX(GL_DATE)GL_DATE
      ,customer_trx_line_id
    from
      (
        select
          ( gcc.segment1 ||'.' ||gcc.segment2 ||'.' ||gcc.segment3 ||'.' ||gcc.segment4 ||'.' ||gcc.segment5 ||'.' ||gcc.segment6 ||'.' ||gcc.segment7 ||'.' ||gcc.segment8)REVENUE_ACCOUNT_CODE
          ,rctg.ACCTD_AMOUNT
          ,rctg.customer_trx_line_id
          , rctg.customer_trx_id
          ,rctg.GL_DATE
        from
          gl_code_combinations gcc
          ,ra_cust_trx_line_gl_dist_all rctg
        WHERE
          1                          =1
        AND rctg.code_combination_id = gcc.code_combination_id
        AND RCTG.ACCOUNT_CLASS       ='REV' )
    GROUP BY
      REVENUE_ACCOUNT_CODE
      ,customer_trx_line_id
      -- ,GL_DATE 
	  )
      ,TAX AS
  (
    select
      TAX_ACCOUNT_CODE
      ,SUM(ACCTD_AMOUNT)TAX_ACCTD_AMOUNT
      ,customer_trx_line_id
	  -- ,customer_trx_id
    from
      (
        select
          ( gcc.segment1 ||'.' ||gcc.segment2 ||'.' ||gcc.segment3 ||'.' ||gcc.segment4 ||'.' ||gcc.segment5 ||'.' ||gcc.segment6 ||'.' ||gcc.segment7 ||'.' ||gcc.segment8)TAX_ACCOUNT_CODE
          ,rctg.ACCTD_AMOUNT
          ,rctg.customer_trx_line_id
          , rctg.customer_trx_id
        from
          gl_code_combinations gcc
          ,ra_cust_trx_line_gl_dist_all rctg
		  -- , ra_customer_Trx_Lines_all    line
        WHERE
          1                          =1
        AND rctg.code_combination_id = gcc.code_combination_id
		-- and line.customer_trx_line_id = rctg.customer_trx_line_id
        AND RCTG.ACCOUNT_CLASS       ='TAX' )
    GROUP BY
      TAX_ACCOUNT_CODE
      ,customer_trx_line_id
-- ,customer_trx_id	
  )
select 
OPERATING_UNIT
,LEGAL_ENTITY
,CUSTOMER_NUMBER
,CUSTOMER_NAME
,BILL_TO_ADDRESS
,SHIP_TO_ADDRESS
,CUSTOMER_BILL_TO_COUNTRY
,CUSTOMER_CATEGORY
,CUSTOMER_REGISTRATION_STATUS
,CUSTOMER_VATIN
,CUSTOMER_TYPE
,GCC_NON_GCC
,SUPPLY_CLASSIFICATION
,TRANSACTION_CLASS
,TRANSACTION_NUMBER
,TRANSACTION_TYPE
,TRANSACTION_DATE
, TO_CHAR(GL_DATE,'DD-MM-YYYY','NLS_DATE_LANGUAGE =ENGLISH')GL_DATE
,REF_TRANSACTION_NUMBER
,REF_TRANSACTION_DATE
,CUSTOMER_CLASSIFICATION
,TRANSACTION_LINE_NUMBER
,ITEM_NUMBER
,LINE_DESCRIPTION
,LINE_AMOUNT_INVOICE_CURRENCY
,LINE_AMOUNT_FUNCTIONAL_CURRENCY
,REVENUE_LIABILITY_ACCOUNT
,EXCHANGE_RATE
,VAT_RATE_NAME
,TAX_CLASSIFICATION_CODE
,TAX_LIABILITY_ACCOUNT_CODE
,VAT_PERCENT
,VAT_AMOUNT_INVOICE_CURRENCY
,VAT_AMOUNT_FUNCTIONAL_CURRENCY
,TOTAL_LINE_AMOUNT_INVOICE_CURRENCY
,INVOICE_CURRENCY
,TOTAL_LINE_AMOUNT_FUNCTIONAL_CURRENCY
,TOTAL_INVOICE_VALUE

from(
SELECT 
  FUB.BU_NAME AS OPERATING_UNIT
  ,(
    SELECT
      XLE.NAME
    FROM
      XLE_FIRSTPARTY_INFORMATION_V XLE
    WHERE
      XLE.LEGAL_ENTITY_ID = TRX.LEGAL_ENTITY_ID) AS LEGAL_ENTITY
  , BILL_TO.ACCOUNT_NUMBER                       AS CUSTOMER_NUMBER
  ,BILL_TO.PARTY_NAME                            AS CUSTOMER_NAME
  ,BILL_TO.FORMATTED_BILL_TO_ADDRESS             AS BILL_TO_ADDRESS
  ,SHIP_TO.FORMATTED_SHIP_TO_ADDRESS             AS SHIP_TO_ADDRESS
  ,BILL_TO.BILL_TO_COUNTRY                       AS CUSTOMER_BILL_TO_COUNTRY
  ,BILL_TO.CUSTOMER_CATEGORY                     AS CUSTOMER_CATEGORY
  ,
  CASE
  WHEN
    BILL_TO.VAT_Number IS NOT NULL
  THEN
    'Yes'
  ELSE
    'No'
  END                 AS CUSTOMER_REGISTRATION_STATUS
          ,BILL_TO.VAT_Number AS CUSTOMER_VATIN
          ,DECODE(BILL_TO.CUSTOMER_TYPE
          ,'I','INTERNAL'
      ,'R','EXTERNAL') AS CUSTOMER_TYPE
  ,
  CASE
  WHEN
    UPPER(BILL_TO.COUNTRY_FULL_NAME) IN('SAUDI ARABIA'
                                        ,'UNITED ARAB EMIRATES'
                                        ,'KUWAIT'
                                        ,'QATAR'
                                        ,'BAHRAIN'
                                        ,'OMAN')
  THEN
    'GCC'
  ELSE
    'Non-GCC '
  END AS GCC_NON_GCC
  ,
  CASE
  WHEN
    UPPER(SHIP_TO.COUNTRY_FULL_NAME) ='SAUDI ARABIA'
  THEN
    'Domestic'
  ELSE
    'Export'
  END                                                                    AS SUPPLY_CLASSIFICATION
  ,TRX.TRX_CLASS                                                         AS TRANSACTION_CLASS
  ,TRX.TRX_NUMBER                                                        AS TRANSACTION_NUMBER
  ,RT.NAME                                                               AS TRANSACTION_TYPE
  , TO_CHAR(TRX.TRX_DATE,'DD-MM-YYYY','NLS_DATE_LANGUAGE =ENGLISH')      AS TRANSACTION_DATE
  -- , TO_CHAR(REV.GL_DATE ,'DD-MM-YYYY','NLS_DATE_LANGUAGE =ENGLISH')      AS GL_DATE
  ,ORIG_TRX.TRX_NUMBER                                                   AS REF_TRANSACTION_NUMBER
  ,TO_CHAR(ORIG_TRX.TRX_DATE ,'DD-MM-YYYY','NLS_DATE_LANGUAGE =ENGLISH') AS REF_TRANSACTION_DATE
  ,NULL                                                                  AS CUSTOMER_CLASSIFICATION
  ,RCTLA.LINE_NUMBER                                                     AS TRANSACTION_LINE_NUMBER
  ,ESIV.ITEM_NUMBER                                                      AS ITEM_NUMBER
  ,ESIV.DESCRIPTION                                                      AS LINE_DESCRIPTION
  ,RCTLA.EXTENDED_AMOUNT                                                 AS LINE_AMOUNT_INVOICE_CURRENCY
  ,(RCTLA.EXTENDED_AMOUNT*nvl(TRX.EXCHANGE_RATE,1))                      AS LINE_AMOUNT_FUNCTIONAL_CURRENCY
  ,REV.REVENUE_ACCOUNT_CODE                                              AS REVENUE_LIABILITY_ACCOUNT
  ,NVL(TRX.EXCHANGE_RATE,1)                                              AS EXCHANGE_RATE
  ,ZRV.TAX_RATE_CODE                                                     AS VAT_RATE_NAME
  ,RCTLA.TAX_CLASSIFICATION_CODE                                         AS TAX_CLASSIFICATION_CODE
  ,TAX_ACC.TAX_ACCOUNT_CODE                                              AS TAX_LIABILITY_ACCOUNT_CODE
  ,ZRV.PERCENTAGE_RATE                                                   AS VAT_PERCENT
  , nvl(TAX_ACC.TAX_ACCTD_AMOUNT,0)                                      AS VAT_AMOUNT_INVOICE_CURRENCY
  , nvl(TAX_ACC.TAX_ACCTD_AMOUNT,0) *ZX.TAX_CURRENCY_CONVERSION_RATE     AS VAT_AMOUNT_FUNCTIONAL_CURRENCY
  ,NVL(rev.REV_ACCTD_AMOUNT ,0)                                          AS TOTAL_LINE_AMOUNT_INVOICE_CURRENCY
  ,TRX.INVOICE_CURRENCY_CODE                                             AS INVOICE_CURRENCY
  ,(NVL(rev.REV_ACCTD_AMOUNT ,0)     *nvl(TRX.EXCHANGE_RATE,1))          AS TOTAL_LINE_AMOUNT_FUNCTIONAL_CURRENCY
  ,SUM((NVL((rev.REV_ACCTD_AMOUNT),0)+nvl(TAX_ACC.TAX_ACCTD_AMOUNT,0))) OVER
                                                                      (
                                                                        PARTITION BY TRX.TRX_NUMBER
                                                                      )
  AS TOTAL_INVOICE_VALUE
  ,
(
  SELECT
   rctd.gl_date 
  FROM
    ra_cust_trx_line_gl_dist_all rctd
  WHERE
    TRX.CUSTOMER_TRX_ID = rctd.CUSTOMER_TRX_ID
  AND ROWNUM            = 1 ) GL_DATE
	
FROM
  RA_CUSTOMER_TRX_ALL TRX
  , RA_CUSTOMER_TRX_LINES_ALL RCTLA
  , RA_CUSTOMER_TRX_LINES_ALL TAX
  , EGP_SYSTEM_ITEMS_VL ESIV
  , AR_SYSTEM_PARAMETERS_ALL SYSPARAM
  , SHIP_TO
  , BILL_TO
  , RA_CUST_TRX_TYPES_ALL RT
  , ZX_LINES ZX
  , ZX_RATES_VL ZRV
  , FUN_ALL_BUSINESS_UNITS_V FUB
  ,RA_CUSTOMER_TRX_ALL ORIG_TRX
  ,Revenue REV
  ,TAX TAX_ACC
WHERE
  1                                  =1
AND TRX.CUSTOMER_TRX_ID              = RCTLA.CUSTOMER_TRX_ID
AND RCTLA.LINE_TYPE                  ='LINE'
AND RCTLA.INVENTORY_ITEM_ID          = ESIV.INVENTORY_ITEM_ID
AND SYSPARAM .ITEM_VALIDATION_ORG_ID = ESIV.ORGANIZATION_ID
AND SYSPARAM.ORG_ID                  =RCTLA.ORG_ID
AND TRX.SHIP_TO_PARTY_ID             = SHIP_TO.PARTY_ID(         +)
AND TRX.SHIP_TO_PARTY_SITE_USE_ID    = SHIP_TO.PARTY_SITE_USE_ID(+)
AND TRX.BILL_TO_CUSTOMER_ID          = BILL_TO.CUST_ACCOUNT_ID(  +)
AND TRX.BILL_TO_SITE_USE_ID          = BILL_TO.SITE_USE_ID(      +)
AND TRX.CUST_TRX_TYPE_SEQ_ID         = RT.CUST_TRX_TYPE_SEQ_ID
-- AND TRX.TRX_NUMBER                   ='24101000112'
AND ZX.TRX_ID                        = TRX.CUSTOMER_TRX_ID(        +)
AND ZX.TRX_LINE_ID                   = RCTLA.CUSTOMER_TRX_LINE_ID( +)
AND TRX.CUSTOMER_TRX_ID              = RCTLA.CUSTOMER_TRX_ID
AND ZRV.TAX_RATE_ID                  = ZX.TAX_RATE_ID(+)
AND TRX.ORG_ID                       = FUB.BU_ID
AND TRX.PREVIOUS_CUSTOMER_TRX_ID     =ORIG_TRX.CUSTOMER_TRX_ID(    +)
AND RCTLA.CUSTOMER_TRX_LINE_ID       =REV.CUSTOMER_TRX_LINE_ID(    +)
AND TAX.CUSTOMER_TRX_LINE_ID              =TAX_ACC.CUSTOMER_TRX_LINE_ID(+)
AND RCTLA.CUSTOMER_TRX_LINE_ID                                  = TAX.LINK_TO_CUST_TRX_LINE_ID(+)
AND TAX.LINE_TYPE(                                            +)='TAX'
)
where 1=1
AND (
    (
      OPERATING_UNIT ) IN (:P_bu_name)
  OR COALESCE (:P_bu_name,NULL) IS NULL )
AND (
    (
      CUSTOMER_NAME ) IN (:P_Customer_Name)
  OR COALESCE (:P_Customer_Name,NULL) IS NULL )
AND (
    (
      TRUNC(GL_DATE) ) BETWEEN NVL(:P_FROM_DATE, TRUNC(GL_DATE))
  AND NVL(:P_TO_DATE, TRUNC(GL_DATE)) )
ORDER BY
 TRANSACTION_NUMBER
  ,TRANSACTION_LINE_NUMBER