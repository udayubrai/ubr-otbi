-- ============================================================
-- REPORT  : Accounting Adjustments (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_ADJUSTMENTS, FA_BOOK_CONTROLS, FA_BOOKS, FA_DEPRN_DETAIL, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, FA_METHODS, FA_RETIREMENTS, FA_TRANSACTION_HEADERS, FND_VS_TYPED_VALUES_VL, GL_CODE_COMBINATIONS
-- PARAMS  : :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 649.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PO_DETAILS AS
  (
    SELECT
      LISTAGG(FAP.CREATION_DATE, '/') WITHIN GROUP(ORDER BY FAP.ASSET_ID) CREATION_DATE
      , LISTAGG(FAP.PO_NUMBER, '/') WITHIN GROUP(ORDER BY FAP.ASSET_ID) PO_NUMBER
      , listagg(FAP.vendor_name, '/') within GROUP(ORDER BY FAP.asset_id) vendor_name
      , listagg(FAP.INVOICE_NUMBER, '/') within GROUP(ORDER BY FAP.asset_id) max_transaction_number
      , FAP.ASSET_ID
    FROM
      (
        SELECT DISTINCT
          FAI.PO_NUMBER
          , FAI.ASSET_ID
          , FAI.CREATION_DATE
          , FAI.VENDOR_NAME
          , fai.INVOICE_NUMBER
        FROM
          FA_ASSET_INVOICES FAI
          -- ,PO_HEADERS_ALL PHA
          -- , poz_suppliers_V POV
        WHERE
          1=1 )FAP
    where
      1=1
    GROUP BY
      FAP.asset_id)
  , GL_Code AS
  (
    SELECT
      /*+ qb_name(AccountBIVO) */
      GCC.CODE_COMBINATION_ID    AS s_g_0
        , GCC.CHART_OF_ACCOUNTS_ID AS s_g_1
        , (decode(GCC.CHART_OF_ACCOUNTS_ID
        ,2001,GCC.SEGMENT1
          ,null)) AS GL_BALANCING_
        , (decode(GCC.CHART_OF_ACCOUNTS_ID
        ,2001,'Company SN_JP_Ledger'
          ,null))                                                                                                                                                                                                                                             AS GL_BALANCING_c
      , GCC.segment2 || '.' || GCC.segment3 || '.' || GCC.segment4 || '.' || GCC.segment5 || '.' || GCC.segment6 || '.' || GCC.segment7 || '.' || GCC.segment8 || '.' || GCC.segment9 || '.' || GCC.segment10 || '.' || GCC.segment11 || '.' || GCC.segment12 AS dep_expense_acct
      , GCC.SEGMENT1
      ,GCC.SEGMENT10
      ,GCC.SEGMENT11
      ,GCC.SEGMENT12
      ,GCC.SEGMENT2
      ,GCC.SEGMENT3
      ,GCC.SEGMENT4
      ,GCC.SEGMENT5
      ,GCC.SEGMENT6
      ,GCC.SEGMENT7
      ,GCC.SEGMENT8
      ,GCC.SEGMENT9
    FROM
      GL_CODE_COMBINATIONS GCC)
  , Company AS
  (
    SELECT
      ValueSetTypedValuePEO.DESCRIPTION
      , ValueSetTypedValuePEO.VALUE
      , ValueSetTypedValuePEO.VALUE_SET_CODE
    FROM
      FND_VS_TYPED_VALUES_VL ValueSetTypedValuePEO
    WHERE
      ValueSetTypedValuePEO.VALUE_SET_CODE in ('Company SN_JP_Ledger') )
  , REINSTATEMENT as
  (
    select
      fr.COST_RETIRED
      , fr.ASSET_ID ASSET_ID_RET
      , fr.book_type_code
      , fr.date_retired
    from
      fa_retirements fr
      , fa_transaction_headers fth
    where
      1                                           =1
    AND fth.book_type_code                        = fr.book_type_code
    AND FTH.ASSET_ID                              = fr.ASSET_ID
    AND fth.transaction_type_code                 IN ('REINSTATEMENT', 'PARTIAL RETIREMENT')
    -- AND fth.transaction_type_code                 ='PARTIAL RETIREMENT'
    AND trunc(fth.transaction_date_entered, 'mm') <= to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN') )
  , ADJUSTMENT as
  (
    select
      *
    from
      (
        select distinct
          fb.ASSET_ID ASSET_ID_ADJ
          , fb.ADJUSTMENT_AMOUNT ADJUSTED_COST
          , fb.book_type_code
          ,fb.LAST_UPDATE_DATE
          , FSB.asset_number
          ,ROW_NUMBER() over
                             (
                               partition by fb.asset_id
                                 , fb.book_type_code
                               order by fb.LAST_UPDATE_DATE desc
                             )
          row_num
        from
          FA_ADJUSTMENTS FB
          , FA_ADDITIONS_B FSB
        where
          1                     =1
        AND FB.SOURCE_TYPE_CODE ='ADJUSTMENT'
        and FSB.asset_id        = FB.asset_id )
    where
      row_num=1 )
  , TAB_BKS AS
     (
            SELECT distinct
                   BOOKS.ASSET_ID ASSET_ID_BKS
                 -- , BC.BOOK_CLASS
                 , BOOKS.BOOK_TYPE_CODE                                                       BOOK_TYPE_CODE_BKS
                 ,to_char(books.DATE_PLACED_IN_SERVICE,'dd-mm-yyyy')DEPRN_START_DATE
                 , METH.METHOD_CODE                                                           DEPRN_METHOD_CODE
                 , METH.LIFE_IN_MONTHS                                                        LIFE_HELD_IN_1ST_YEAR1
                 , TO_CHAR(TRUNC(METH.LIFE_IN_MONTHS/12) + (MOD(METH.LIFE_IN_MONTHS,12)/100)) LIFE_HELD_IN_1ST_YEAR
                 , BOOKS.SALVAGE_VALUE                                                        SALVAGE_VALUE1
                 , BOOKS.ORIGINAL_COST                                                        COST1
                 , (nvl(BOOKS.COST,0) - nvl(DS.DEPRN_RESERVE,0)) NET_BOOK_VALUE1
              /*    , (select (deprn_amount - DEPRN_ADJUSTMENT_AMOUNT)deprn_amount from fa_deprn_detail where 1=1
				       AND BOOKS.asset_id               = asset_id
                   AND BOOKS.book_type_code         = book_type_code
                   AND DS.period_counter            = period_counter
				   and deprn_amount<>0)deprn_amount */
				  ,(select nvl(DES.DEPRN_RESERVE,0)DEPRN_RESERVE from FA_DEPRN_SUMMARY DES 
				   where 1=1 
						 and BOOKS.ASSET_ID = DES.ASSET_ID
						 and BOOKS.BOOK_TYPE_CODE = DES.BOOK_TYPE_CODE
						 and DES.DEPRN_SOURCE_CODE ='BOOKS')TOTAL_DPES
				-- ,(select distinct 
					-- sum(case when fth.transaction_type_code ='FULL RETIREMENT' then 0
					-- else nvl(DES.DEPRN_RESERVE,0)
					-- end) DEPRN_RESERVE
			-- from FA_DEPRN_SUMMARY DES ,
			-- fa_transaction_headers fth
				   -- where 1=1 
						 -- and BOOKS.ASSET_ID = DES.ASSET_ID
					       -- and fth.asset_id =   BOOKS.asset_id   
							-- AND fth.book_type_code         = BOOKS.book_type_code	   
						 -- and BOOKS.BOOK_TYPE_CODE = DES.BOOK_TYPE_CODE
						 -- and DES.DEPRN_SOURCE_CODE ='BOOKS')TOTAL_DPES		 
            FROM
                   FA_BOOKS         BOOKS
                 , FA_BOOK_CONTROLS BC
                 , FA_DEPRN_SUMMARY DS
                 , FA_METHODS       METH
                 , fa_deprn_detail  B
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
                                                                 -- BOOK_TYPE_CODE = :BOOK_CODE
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
                   AND BOOKS.ASSET_ID               = TAB_DS.ASSET_ID
                   AND BOOKS.date_ineffective IS NULL
                   AND BOOKS.BOOK_TYPE_CODE         = TAB_DS.BOOK_TYPE_CODE
                   AND BC.BOOK_TYPE_CODE            = TAB_DS.BOOK_TYPE_CODE
                   AND DS.ASSET_ID                  = BOOKS.ASSET_ID
                   AND DS.BOOK_TYPE_CODE            = BOOKS.BOOK_TYPE_CODE
                   AND DS.PERIOD_COUNTER            = TAB_DS.PERIOD_END_PC -- The last available period counter prior to PERIOD_PCD
                   AND METH.METHOD_ID               = BOOKS.METHOD_ID
                   AND BOOKS.asset_id               = b.asset_id
                   AND BOOKS.book_type_code         = b.book_type_code
                   AND DS.period_counter            = b.period_counter
				   -- and b.deprn_amount <>0
     )
	 ,DEPRN AS
      (
        SELECT
          sum(nvl(b.deprn_amount,0))DEPRN_RESERVE1
          , FAB.Asset_id
          , DS.BOOK_TYPE_CODE
        FROM
          fa_methods dip
          , fa_books fb
          , fa_deprn_summary ds
          , fa_additions_b fab
          , fa_deprn_detail b
          , fa_deprn_periods fdp
          , FA_BOOK_CONTROLS fbc
        WHERE
          1                      = 1
        AND dip.method_id        = fb.method_id
        AND fb.asset_id          = ds.asset_id
        AND fb.asset_id          = fab.asset_id
        AND fb.asset_id          = b.asset_id
        AND fdp.period_counter   = ds.period_counter
        AND fdp.book_type_code   = ds.book_type_code
        AND fdp.period_counter   = b.period_counter
        AND fdp.book_type_code   = b.book_type_code
        AND ds.deprn_source_code = 'DEPRN'
        AND b.deprn_source_code  = 'D'
        AND fb.date_ineffective IS NULL
        AND fbc.book_type_code            = fb.book_type_code
        AND fbc.book_type_code            = b.book_type_code
        -- AND FDP.CALENDAR_PERIOD_OPEN_DATE <=:P_CREATION_DATE
        AND EXISTS
          (
            SELECT
              1
            FROM
              fa_distribution_history fdh
              , gl_code_combinations gcc
            WHERE
              fdh.asset_id          = fab.asset_id
            AND fdh.distribution_id = b.distribution_id
            AND fdh.date_ineffective IS NULL
            AND fdh.code_combination_id = gcc.code_combination_id )
        group by
          FAB.Asset_id
          ,DS.BOOK_TYPE_CODE )
Select * from TAB_BKS