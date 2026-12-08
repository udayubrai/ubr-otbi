-- ============================================================
-- REPORT  : Employees Adjustments (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_ADDITIONS_TL, FA_ADDITIONS_VL, FA_ADJUSTMENTS, FA_ASSET_HISTORY, FA_BOOK_CONTROLS, FA_BOOKS, FA_CATEGORIES_B, FA_DEPRN_DETAIL, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, FA_LOCATIONS, FA_METHODS, FA_RETIREMENTS, FA_TRANSACTION_HEADERS, GL_CODE_COMBINATIONS, PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F
-- PARAMS  : :P_BOOK_TYPE, :P_CATEGORY, :P_CREATION_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 603.sql (last saved 2025-07-28)
-- FAMILY  : F010 (variant)
-- TAGS    : employees, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/***************************************************************************
ReportName/DataModelName : SFC FA Register details
Module : Fixed Assets
Purpose: SFC FA Register details
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    2/11/23       Venkata           Initial Version 1.0
***************************************************************************/
WITH TAB_ACCT_FILTER AS
     (
            SELECT distinct
                   AD1.ASSET_ID
            FROM
                   FA_ADDITIONS_B          AD1
                 , GL_CODE_COMBINATIONS    DHCC
                 , FA_DISTRIBUTION_HISTORY DH
                 , FA_ASSET_HISTORY        FAH
            WHERE
                   1                            =1
                   AND DH.ASSET_ID              = AD1.ASSET_ID
                   AND FAH.ASSET_ID             = AD1.ASSET_ID
         
     )
	     , REINSTATEMENT as
     (
            select
                   fr.COST_RETIRED
                 , fr.ASSET_ID ASSET_ID_RET
                 , fr.book_type_code
            from
                   fa_retirements         fr
                 , fa_transaction_headers fth
            where
                   1                              =1
                   AND fth.book_type_code         = fr.book_type_code
                   AND FTH.ASSET_ID               = fr.ASSET_ID
                   AND fth.transaction_type_code ='REINSTATEMENT'
                   AND fth.transaction_type_code  ='PARTIAL RETIREMENT'
     )
	    , ADJUSTMENT as
(select 
* from(
select distinct 
       fb.ASSET_ID          ASSET_ID_ADJ
     , fb.ADJUSTMENT_AMOUNT ADJUSTED_COST
     , fb.book_type_code
	 ,fb.LAST_UPDATE_DATE
	 , FSB.asset_number
       ,ROW_NUMBER() over(partition by fb.asset_id, fb.book_type_code order by fb.LAST_UPDATE_DATE desc)row_num 
from
       FA_ADJUSTMENTS         FB,
	   FA_ADDITIONS_B FSB
where
       1=1
       AND FB.SOURCE_TYPE_CODE          ='ADJUSTMENT'
	   and FSB.asset_id = FB.asset_id
	   )
	   where row_num=1
)
 -- ,DEPRN as
     -- (
	   -- select distinct 
       -- nvl(DS.ORIGINAL_COST,0) DEPRN_RESERVE1
     -- , DS.ASSET_ID
     -- , DS.BOOK_TYPE_CODE
	 -- fth.*
-- from
       -- fa_transaction_headers fth,
	   -- FA_BOOKS DS
-- where
       -- 1=1
       -- and fth.asset_id =   DS.asset_id   
       -- AND fth.book_type_code         = DS.book_type_code	   
       -- AND fth.transaction_type_code in ('FULL RETIREMENT'
                                       -- ,'PARTIAL RETIREMENT')
									 -- -  and ds.asset_id=	8061
       -- AND NOT EXists
       -- (
              -- select
                     -- 1
              -- from
                     -- fa_transaction_headers fth1
              -- where
                     -- 1                              =1
                     -- AND fth1.transaction_type_code = 'REINSTATEMENT'
                     -- AND fth1.asset_id              =FTH.ASSET_ID
					 -- )
	   -- )



 ,DEPRN AS
(
SELECT
     sum(nvl(b.deprn_amount,0))DEPRN_RESERVE1
	 , FAB.Asset_id
	,DS.BOOK_TYPE_CODE
FROM
    fa_methods         dip
    , fa_books           fb
    , fa_deprn_summary   ds
    , fa_additions_b     fab
    , fa_deprn_detail    b
    , fa_deprn_periods   fdp
	,FA_BOOK_CONTROLS fbc
WHERE
    1 = 1
    AND dip.method_id = fb.method_id
	AND fb.asset_id = ds.asset_id
	AND fb.asset_id = fab.asset_id
	AND fb.asset_id = b.asset_id
    AND fdp.period_counter = ds.period_counter
    AND fdp.book_type_code = ds.book_type_code
	AND fdp.period_counter = b.period_counter
    AND fdp.book_type_code = b.book_type_code	
    AND ds.deprn_source_code = 'DEPRN'
    AND b.deprn_source_code = 'D'
	AND fb.date_ineffective IS NULL
	AND fbc.book_type_code = fb.book_type_code
	AND fbc.book_type_code = b.book_type_code
	  AND FDP.CALENDAR_PERIOD_OPEN_DATE <=:P_CREATION_DATE
    AND EXISTS (
        SELECT
            1
        FROM
            fa_distribution_history fdh,
			gl_code_combinations gcc
        WHERE
            fdh.asset_id = fab.asset_id
            AND fdh.distribution_id = b.distribution_id
            AND fdh.date_ineffective IS NULL
			AND fdh.code_combination_id = gcc.code_combination_id
    )
	group by
FAB.Asset_id
	,DS.BOOK_TYPE_CODE
	)
   , TAB_BKS AS
     (
            SELECT distinct
                   BOOKS.ASSET_ID ASSET_ID_BKS
                 , BC.BOOK_CLASS
                 , BOOKS.BOOK_TYPE_CODE                          BOOK_TYPE_CODE_BKS
                 , to_char(BOOKS.DATE_PLACED_IN_SERVICE,'DD/MON/YYYY') DEPRN_START_DATE
                 , METH.METHOD_CODE                              DEPRN_METHOD_CODE
                 , METH.LIFE_IN_MONTHS                           LIFE_HELD_IN_1ST_YEAR1
                 , TO_CHAR(TRUNC(METH.LIFE_IN_MONTHS/12) + (MOD(METH.LIFE_IN_MONTHS,12)/100)) LIFE_HELD_IN_1ST_YEAR 
                 , BOOKS.SALVAGE_VALUE                                                        SALVAGE_VALUE1
                 , BOOKS.ORIGINAL_COST                                                                 COST1
                 -- , (BOOKS.COST - DPERN_Val.DEPRN_RESERVE1 - nvl(DS.IMPAIRMENT_RESERVE,0))             NET_BOOK_VALUE1
				  ,(select nvl(DES.DEPRN_RESERVE,0)DEPRN_RESERVE from FA_DEPRN_SUMMARY DES 
				   where 1=1 
						 and BOOKS.ASSET_ID = DES.ASSET_ID
						 and BOOKS.BOOK_TYPE_CODE = DES.BOOK_TYPE_CODE
						 and DES.DEPRN_SOURCE_CODE ='BOOKS')TOTAL_DPES
            FROM
                   FA_BOOKS         BOOKS
                 , FA_BOOK_CONTROLS BC
                 , FA_DEPRN_SUMMARY DS
                 , FA_METHODS       METH
				 -- , DEPRN DPERN_Val
                 , (
                          SELECT
                                 TAB_DS1.ASSET_ID
                               , TAB_DS1.BOOK_TYPE_CODE
                               , TAB_DS1.PERIOD_END_PC
                               , TAB_DS_FDP.FISCAL_YEAR
                          FROM
                                 (
                                          SELECT
                                                   DS1.ASSET_ID
                                                 , DS1.BOOK_TYPE_CODE
                                                 , max(DS1.PERIOD_COUNTER)PERIOD_END_PC
                                          FROM
                                                   (
                                                          SELECT
                                                                 BOOK_CLASS
                                                          FROM
                                                                 FA_BOOK_CONTROLS
                                                          WHERE
                                                                 1=1
                                                              
                                                   )
                                                                    BC_CLASS
                                                 , FA_BOOK_CONTROLS BC1
                                                 , FA_ADDITIONS_B   AD1
                                                 , FA_DEPRN_SUMMARY DS1
                                          WHERE
                                                   1                     =1
                                                   AND DS1.ASSET_ID      = AD1.ASSET_ID
                                                   AND DS1.BOOK_TYPE_CODE= BC1.BOOK_TYPE_CODE
                                          GROUP BY
                                                   DS1.ASSET_ID
                                                 , DS1.BOOK_TYPE_CODE
                                 )
                                                  TAB_DS1
                               , FA_DEPRN_PERIODS TAB_DS_FDP
                          WHERE
                                 1                             =1
                                 AND TAB_DS_FDP.PERIOD_COUNTER = TAB_DS1.PERIOD_END_PC
                                 AND TAB_DS_FDP.BOOK_TYPE_CODE = TAB_DS1.BOOK_TYPE_CODE
                   )
                   TAB_DS
            WHERE
                   1                                =1
				   -- And DPERN_Val.ASSET_ID(+)  = BOOKS.ASSET_ID
				   -- AND DPERN_Val.BOOK_TYPE_CODE(+)            = BOOKS.BOOK_TYPE_CODE
                   AND BOOKS.ASSET_ID               = TAB_DS.ASSET_ID
                   AND BOOKS.date_ineffective IS NULL
                   AND BOOKS.BOOK_TYPE_CODE         = TAB_DS.BOOK_TYPE_CODE
                   AND BC.BOOK_TYPE_CODE            = TAB_DS.BOOK_TYPE_CODE
                   AND DS.ASSET_ID                  = BOOKS.ASSET_ID
                   AND DS.BOOK_TYPE_CODE            = BOOKS.BOOK_TYPE_CODE
                   AND DS.PERIOD_COUNTER            = TAB_DS.PERIOD_END_PC 
                   AND METH.METHOD_ID               = BOOKS.METHOD_ID
				   -- and books.asset_id=2008
     )
   , TAB_AD AS
     (
            select distinct
                   AD.ASSET_ID
                 , AD.ASSET_NUMBER
                 , ADTL.DESCRIPTION
                 , to_char(AD.CREATION_DATE,'DD/MON/YYYY')CREATION_DATE
                 , AD.TAG_NUMBER
                 , AD.SERIAL_NUMBER
                 , AD.MODEL_NUMBER
                 , AD.CURRENT_UNITS
                 , AD.PARENT_ASSET_ID
                 , AD.ASSET_KEY_CCID
                 , AD.NEW_USED
                 , FAH1.ASSET_TYPE
                 , AD.IN_USE_FLAG
                 , AD.OWNED_LEASED
                 , AD.PROPERTY_TYPE_CODE
                 , AD.PROPERTY_1245_1250_CODE
                 , AD.INVENTORIAL
                 , FAH1.BOOK_TYPE_CODE
                 , fcb.segment1 MAJOR_Category
                 , fcb.segment2 Minor_Category
                 , fab.ATTRIBUTE_CATEGORY_CODE
            from
                   FA_ADDITIONS_TL  ADTL
                 , FA_ADDITIONS_B   AD
                 , FA_ASSET_HISTORY FAH1
                 , FA_CATEGORIES_B  fcb
                 , fa_additions_vl  fab
                 , TAB_ACCT_FILTER  ACCT_FILTER
            where
                   1                   =1
                   AND AD.ASSET_ID     = ACCT_FILTER.ASSET_ID
                   AND ADTL.ASSET_ID   = AD.ASSET_ID
                   AND ADTL.LANGUAGE   = userenv('LANG')
                   AND FAH1.ASSET_ID   = AD.ASSET_ID
                   AND fcb.category_id = AD.asset_category_id
                   AND AD.asset_id     = fab.asset_id
                   AND FAH1.BOOK_TYPE_CODE IN (DECODE(:P_BOOK_TYPE,null,FAH1.BOOK_TYPE_CODE,:P_BOOK_TYPE))
                   AND
                   (
                          Fab.ATTRIBUTE_CATEGORY_CODE IN (:P_CATEGORY)
                          OR Coalesce(:P_CATEGORY, NULL) IS NULL
                   )
     )
   , TAB_DIST AS
     (
            SELECT Distinct
                   DH.ASSET_ID       ASSET_ID_DIST
                 , DH.BOOK_TYPE_CODE BOOK_TYPE_CODE_DIST
                 , EMP.PERSON_ID     PERSION_ID
                 , EMP.PERSON_NUMBER EMPLOYEE_NUMBER
                 , PPNF.FULL_NAME    EMPLOYEE_NAME
                 , DH.UNITS_ASSIGNED UNITS
                 , LOC.SEGMENT1      Country
                 , LOC.SEGMENT2      City
                 , LOC.SEGMENT3      Building
                 , LOC.SEGMENT4      Floor1
                 , DHCC.SEGMENT2     Cost_Center
                 , DHCC.SEGMENT3     MAIN_ACC
                 , DHCC.SEGMENT6     PROJECT
                 , DHCC.SEGMENT5     CATEGORY
                 , DHCC.SEGMENT4     BRAND
                 , DHCC.SEGMENT7     MARKET_CHANNEL
            FROM
                   FA_LOCATIONS            LOC
                 , GL_CODE_COMBINATIONS    DHCC
                 , PER_ALL_PEOPLE_F        EMP
                 , PER_PERSON_NAMES_F      PPNF
                 , FA_DISTRIBUTION_HISTORY DH
                 , TAB_ACCT_FILTER         ACCT_FILTER
            WHERE
                   DH.CODE_COMBINATION_ID = DHCC.CODE_COMBINATION_ID
                   AND DH.ASSIGNED_TO     = EMP.PERSON_ID(+)
                   AND TRUNC(DH.DATE_EFFECTIVE) BETWEEN EMP.EFFECTIVE_START_DATE(+) AND NVL(EMP.EFFECTIVE_END_DATE(+),SYSDATE)
                   AND TRUNC(DH.DATE_EFFECTIVE) BETWEEN PPNF.EFFECTIVE_START_DATE(+) AND NVL(PPNF.EFFECTIVE_END_DATE(+),SYSDATE)
                   AND PPNF.PERSON_ID(+)         = DH.ASSIGNED_TO
                   AND PPNF.NAME_TYPE(+)         = 'GLOBAL'
                   AND DH.LOCATION_ID            = LOC.LOCATION_ID(+)
                   AND DH.date_ineffective IS NULL
                   AND DH.ASSET_ID               =ACCT_FILTER.ASSET_ID
     )
SELECT distinct 
         AD.ASSET_ID ASSET_ID_MASTER
       , AD.ATTRIBUTE_CATEGORY_CODE "ASSETS CATEGORY CODE"
       , AD.MAJOR_Category
       , AD.Minor_Category
       , AD.ASSET_NUMBER
       , AD.DESCRIPTION
       , AD.CREATION_DATE
       , nvl(
              (
                     select
                            ASSET_NUMBER
                     from
                            FA_ADDITIONS_B
                     where
                            ASSET_ID = P_AD.ASSET_ID
             )
             ,AD.ASSET_NUMBER)PARENT_ASSET_NUMBER
       , nvl(
              (
                     select distinct
                            DESCRIPTION
                     from
                            FA_ADDITIONS_TL
                     where
                            ASSET_ID = P_AD.ASSET_ID
             )
             ,AD.DESCRIPTION)PARENT_ASSET_DESC
       , AD.TAG_NUMBER
       , AD.MODEL_NUMBER
       , AD.SERIAL_NUMBER
       , AD.BOOK_TYPE_CODE
       , BKS.DEPRN_START_DATE
	   ,(((nvl(ADJ.ADJUSTED_COST,0)) + (nvl(BKS.COST1,0)))- nvl((RET.COST_RETIRED),0)) COST1
       -- , BKS.COST1
       -- , BKS.NET_BOOK_VALUE1
       , BKS.DEPRN_METHOD_CODE
       , BKS.SALVAGE_VALUE1
	   ,(((nvl(ADJ.ADJUSTED_COST,0)) + (nvl(BKS.COST1,0)))- nvl((RET.COST_RETIRED),0)) - (nvl(DEP.DEPRN_RESERVE1,0) + nvl(BKS.TOTAL_DPES,0)) NET_BOOK_VALUE1
       , (nvl(DEP.DEPRN_RESERVE1,0) + nvl(BKS.TOTAL_DPES,0))DEPRN_RESERVE1
       , BKS.LIFE_HELD_IN_1ST_YEAR
       , BKS.LIFE_HELD_IN_1ST_YEAR1
       , DIST.EMPLOYEE_NUMBER
       , DIST.EMPLOYEE_NAME
       , DIST.UNITS
       , DIST.Cost_Center
       , DIST.MAIN_ACC
       , DIST.PROJECT
       , DIST.CATEGORY
       , DIST.BRAND
       , DIST.MARKET_CHANNEL
       , DIST.BOOK_TYPE_CODE_DIST
       , DIST.Country
       , DIST.City
       , DIST.Building
       , DIST.Floor1
	   ,(nvl(DEP.DEPRN_RESERVE1,0)) DEPRN_RESERVE1_new
	   , nvl(BKS.TOTAL_DPES,0) TOTAL_DPES
	   -- , nvl(ADJ.ADJUSTED_COST,0)ADJUSTED_COST
	   , nvl(RET.COST_RETIRED,0)COST_RETIRED
       , nvl(:P_CATEGORY,'All') Cat
FROM
         FA_ADDITIONS_B P_AD
        , FA_ADDITIONS_TL P_ADTL
        , TAB_AD   AD
       , TAB_BKS  BKS
       , TAB_DIST DIST
	   , DEPRN  DEP
	   , ADJUSTMENT       ADJ
	   , REINSTATEMENT    RET
WHERE
         1                      =1
         AND P_AD.ASSET_ID(+)   = AD.PARENT_ASSET_ID
         AND P_ADTL.ASSET_ID(+) = AD.PARENT_ASSET_ID
         AND P_ADTL.LANGUAGE(+) = userenv('LANG')
         AND BKS.ASSET_ID_BKS = AD.asset_id
         AND BKS.ASSET_ID_BKS = AD.asset_id
         AND DIST.BOOK_TYPE_CODE_DIST(+) = ad.BOOK_TYPE_CODE
         AND BKS.BOOK_TYPE_CODE_BKS(+)   = ad.BOOK_TYPE_CODE
         AND DIST.ASSET_ID_DIST(+)       = AD.asset_id
		 AND DEP.BOOK_TYPE_CODE(+)   = ad.BOOK_TYPE_CODE
         AND DEP.ASSET_ID(+)       = AD.asset_id
		 AND ADJ.ASSET_ID_ADJ(+)         = AD.asset_id
         AND ADJ.BOOK_TYPE_CODE(+) = ad.BOOK_TYPE_CODE
		 AND RET.ASSET_ID_RET(+)         = AD.asset_id
         AND RET.BOOK_TYPE_CODE(+) = ad.BOOK_TYPE_CODE
         -- AND AD.asset_number =497820


 ORDER BY
      to_number(ASSET_NUMBER)
	  
	  
	  --2928.34
	  --0