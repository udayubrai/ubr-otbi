-- ============================================================
-- REPORT  : Accounting Bank Statements (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_ADDITIONS_VL, FA_ADJUSTMENTS, FA_ASSET_HISTORY, FA_ASSET_INVOICES, FA_BOOK_CONTROLS, FA_BOOKS, FA_CATEGORY_BOOKS, FA_CONVENTION_TYPES, FA_DEPRN_DETAIL, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, FA_LOCATIONS, FA_METHODS, FA_RETIREMENTS, FA_TRANSACTION_HEADERS, FND_VS_TYPED_VALUES_VL, GL_CODE, GL_CODE_COMBINATIONS, PO_DETAILS, PO_NUMBER
-- PARAMS  : :ASSET_NUMBER_FROM, :ASSET_NUMBER_TO, :P_ASSET_BOOK_TYPE, :P_CATEGORY, :P_COMPANY, :P_FROM_DATE_PS, :P_PERIOD_NAME, :P_RETIRED_FLAG, :P_TO_DATE_PS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 653.sql (last saved 2025-07-28)
-- FAMILY  : F013 (master)
-- TAGS    : accounting, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PO_DETAILS AS
  (
    SELECT
      NUll AS CREATION_DATE
      , LISTAGG(FAP.PO_NUMBER, '/') WITHIN GROUP(ORDER BY FAP.ASSET_ID) PO_NUMBER
      , listagg(FAP.vendor_name, '/') within GROUP(ORDER BY FAP.asset_id) vendor_name
      , listagg(FAP.INVOICE_NUMBER, '/') within GROUP(ORDER BY FAP.asset_id) max_transaction_number
      , FAP.ASSET_ID
    FROM
      (
        SELECT 
          FAI.PO_NUMBER
          , FAI.ASSET_ID
          , TO_CHAR(FAI.CREATION_DATE,'DD-Mon-YYYY', 'nls_date_language=english') CREATION_DATE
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
                 /* , (select (deprn_amount - DEPRN_ADJUSTMENT_AMOUNT)deprn_amount from fa_deprn_detail where 1=1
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
SELECT
  *
FROM
  (
    SELECT
      *
    FROM
      (
        SELECT
          fa.attribute3                 AS LEGACY_ASSET_ID
          , fa.asset_number             AS ASSET_NUMBER
          , fa.description              AS ASSET_DESCRIPTION
          , fa.asset_type               AS ASSET_TYPE
          , fa.attribute_category_code  AS attribute_category_code
          , fa.attribute2               AS DEPARTMENT
          , gcc_KEY.segment4            AS PRODUCT_SUBCATEGORY_CODE
          , FA.manufacturer_name        AS MANUFACTURER
          , FA.model_number             AS MODEL
          , FA.serial_number            AS SERIAL_NUM
          , FA.tag_number               AS TAG_NUMBER
          , fdh.units_assigned          AS units_assigned
          , fb.date_placed_in_service   AS date_placed_in_service
          , fct.prorate_convention_code AS prorate_convention_code
          , fb.prorate_date             AS prorate_date
          , mth.life_in_months          AS life_in_months
          , mth.method_code             AS method_code
          , fb.salvage_value            AS salvage_value
          , fb.percent_salvage_value    AS percent_salvage_value
          , fb.original_cost            AS original_cost
          , fds.ytd_deprn               AS ytd_deprn
          , DR.DEPRN_RESERVE1                  AS ACCUMULATED_DEPRECIATION
          , fds.impairment_reserve      AS impairment_reserve
          , PD.CREATION_DATE            AS CREATION_DATE
          , PD.PO_NUMBER                AS PO_NUMBER
          , PD.vendor_name              AS vendor_name
          , PD.max_transaction_number   AS max_transaction_number
          -- , GC.dep_expense_acct         AS dep_expense_acct
          , CN.DESCRIPTION              AS company
          , CN.Value                    AS company_code
          , (
            CASE
            WHEN
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1) > mth.life_in_months
            THEN
              mth.life_in_months
            ELSE
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1)
            END) AS depreciated_months
          , (mth.life_in_months - (
            CASE
            WHEN
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1) > mth.life_in_months
            THEN
              mth.life_in_months
            ELSE
              (months_between(to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN'), to_date(to_char(fb.prorate_date, 'Mon-yyyy'), 'Mon-yyyy')) + 1)
            END))                                  AS remain_months
          , ( fb.cost + nvl((RET.COST_RETIRED),0)) AS current_cost
          , NULL                                   AS CURRENT_MONTH_DEPRECIATION
          , ((((nvl(ADJ.ADJUSTED_COST,0)) + (nvl(BKS.COST1,0)))- nvl((RET.COST_RETIRED),0)) - fds.deprn_reserve - fds.impairment_reserve) net_book_value
          , RET.date_retired                    AS date_retired
          , nvl(RET.COST_RETIRED,0) AS cost_retired
          , (
            SELECT
              CC.segment1||'.' ||CC.segment2 || '.' || CC.segment3 || '.' || CC.segment4 || '.' || CC.segment5 || '.' || CC.segment6 || '.' || CC.segment7 || '.' || CC.segment8 || '.' || CC.segment9 || '.' || CC.segment10 || '.' || CC.segment11 || '.' || CC.segment12
            FROM
              fa_asset_history fah
              , fa_category_books fcb
              , gl_code_combinations CC
            WHERE
              1              =1
            AND fah.asset_id = FA.asset_id
              -- AND fah.book_type_code = :p_book
            AND fah.date_ineffective IS NULL
            AND fcb.category_id = fah.category_id
              AND fcb.book_type_code = fb.book_type_code
            AND fcb.asset_cost_account_ccid = cc.code_combination_id
            AND ROWNUM                      =1 ) AS ASSET_COST_ACCOUNT
			      , (
            SELECT
              CC.segment1||'.' ||CC.segment2 || '.' || CC.segment3 || '.' || CC.segment4 || '.' || CC.segment5 || '.' || CC.segment6 || '.' || CC.segment7 || '.' || CC.segment8 || '.' || CC.segment9 || '.' || CC.segment10 || '.' || CC.segment11 || '.' || CC.segment12
            FROM
              fa_asset_history fah
              , fa_category_books fcb
              , gl_code_combinations CC
            WHERE
              1              =1
            AND fah.asset_id = FA.asset_id
              -- AND fah.book_type_code = :p_book
            AND fah.date_ineffective IS NULL
            AND fcb.category_id = fah.category_id
              AND fcb.book_type_code = fb.book_type_code
            AND fcb.deprn_expense_account_ccid = cc.code_combination_id
            AND ROWNUM                      =1 ) AS dep_expense_acct

          , (
            CASE
            WHEN
              (
                SELECT
                  fb.cost              + nvl(SUM(decode(transaction_type_code
                    , 'REINSTATEMENT', -fr.cost_retired
                      , fr.cost_retired)), 0)
                FROM
                  fa_transaction_headers th
                  , fa_retirements fr
                WHERE
                  fa.asset_id         = th.asset_id
                AND fb.book_type_code = th.book_type_code
                AND th.transaction_type_code IN ('FULL RETIREMENT'
                                                , 'PARTIAL RETIREMENT'
                                                , 'REINSTATEMENT')
                AND th.transaction_header_id = decode(transaction_type_code
                    , 'REINSTATEMENT', fr.transaction_header_id_out
                      , fr.transaction_header_id_in)
                AND trunc(th.transaction_date_entered, 'mm') > to_date(:p_period_name, 'Mon-yyyy', 'nls_date_language = AMERICAN')) != 0
            THEN
              'N'
            ELSE
              'Y'
            END)                                                                                                                                                                                                                                                                                                                     AS retired_flag
          , gcc_KEY.segment1||'.'||gcc_KEY.segment2 || '.' || gcc_KEY.segment3 || '.' || gcc_KEY.segment4 || '.' || gcc_KEY.segment5 || '.' || gcc_KEY.segment6 || '.' || gcc_KEY.segment7 || '.' || gcc_KEY.segment8 || '.' || gcc_KEY.segment9 || '.' || gcc_KEY.segment10 || '.' || gcc_KEY.segment11 || '.' || gcc_KEY.segment12 AS ASSET_KEY
          , (fl.segment1 || '-' || fl.segment2 || '-' || fl.segment3 || '-' || fl.segment4)                                                                                                                                                                                                                                          AS ASSET_location
        FROM
          fa_deprn_summary fds
          , fa_books fb
          , fa_additions_vl fa
          , fa_distribution_history fdh
          , fa_locations fl
          -- , gl_code_combinations gcc
          , gl_code_combinations gcc_KEY
          , fa_methods mth
          , fa_convention_types fct
          , fa_deprn_periods fdp
          , PO_DETAILS PD
          , GL_Code GC
          , Company CN
          , ADJUSTMENT ADJ
          , REINSTATEMENT RET
          , DEPRN DR
          , TAB_BKS BKS
        WHERE
          1                              =1
        AND FA.ASSET_ID                  = PD.ASSET_ID(+)
        AND fds.book_type_code(       +) = fb.book_type_code
        AND fds.asset_id(             +) = fa.asset_id
          --AND fds.deprn_source_code(+) = 'DEPRN'
        AND (
            fds.deprn_run_date =
            (
              SELECT
                MAX(fds1.deprn_run_date)
              FROM
                fa_deprn_summary fds1
              WHERE
                fds1.book_type_code = fds.book_type_code
              AND fds1.asset_id     = fds.asset_id
                --AND fds1.deprn_source_code = 'DEPRN'
              AND fds1.deprn_run_date <= nvl(fdp.period_close_date, SYSDATE))
          OR fds.deprn_run_date IS NULL)
        AND fb.asset_id        = fa.asset_id
        AND fa.asset_id        = fdh.asset_id
        AND fdh.book_type_code = fb.book_type_code
        AND fdh.location_id    = fl.location_id
        AND fb.date_ineffective IS NULL
        AND fdh.date_ineffective IS NULL
        AND fdh.code_combination_id = gc.s_g_0(          +)
        AND GC.GL_BALANCING_        = CN.VALUE(          +)
        AND GC.GL_BALANCING_c       = CN.VALUE_SET_CODE( +)
        AND FA.ASSET_KEY_CCID     = gcc_KEY.code_combination_id(+)
        AND fb.method_id          = mth.method_id
        AND fb.convention_type_id = fct.convention_type_id
        AND fdh.book_type_code    = fdp.book_type_code
        AND ADJ.ASSET_ID_ADJ(      +)  = FA.asset_id
        AND RET.ASSET_ID_RET(      +)  = FA.asset_id
        AND DR.ASSET_ID(           +)  = FA.ASSET_ID
        AND BKS.ASSET_ID_BKS (     +)  = FA.asset_id
        AND ADJ.BOOK_TYPE_CODE(    +)  = FB.BOOK_TYPE_CODE
        AND RET.BOOK_TYPE_CODE(    +)  = FB.BOOK_TYPE_CODE
        AND DR.BOOK_TYPE_CODE(     +)  = FB.BOOK_TYPE_CODE
        AND BKS.BOOK_TYPE_CODE_BKS(+)  = FB.BOOK_TYPE_CODE
        AND (
            (
              fdh.book_type_code ) IN (:p_asset_book_type)
          OR COALESCE (:p_asset_book_type,NULL) IS NULL )
        AND (
            (
              CN.DESCRIPTION ) IN (:p_Company)
          OR COALESCE (:p_Company,NULL) IS NULL )
        AND (
            (
              fdp.period_name ) IN (:p_period_name)
          OR COALESCE (:p_period_name,NULL) IS NULL )
        AND (
            (
              fa.attribute_category_code ) IN (:p_Category)
          OR COALESCE (:p_Category,NULL) IS NULL )
        AND trunc(fb.date_placed_in_service) between nvl(:p_from_date_ps,trunc(fb.date_placed_in_service))
        and nvl(:p_to_date_ps,trunc(fb.date_placed_in_service))   -----------
      )
      ,
      --param
      (
        SELECT
          CASE
          WHEN
            (:asset_number_from) IS NULL
          THEN
            (
              SELECT
                MIN(asset_number)
              FROM
                fa_additions_vl)
          ELSE
            :asset_number_from
          END number_from
        FROM
          dual) asset_number_from
      , (
        SELECT
          CASE
          WHEN
            (:asset_number_to) IS NULL
          THEN
            (
              SELECT
                MAX(asset_number)
              FROM
                fa_additions_vl)
          ELSE
            :asset_number_to
          END number_to
        FROM
          dual) asset_number_to
    WHERE
      asset_number   >= (asset_number_from.number_from)
    AND asset_number <= (asset_number_to.number_to)) ab
WHERE 1=1 --(ab.retired_flag = (:p_retired_flag) OR (:p_retired_flag) is null)
 AND  (
    CASE
    WHEN
      :p_retired_flag = 'Y'
    THEN
      'Y'
    ELSE
      ab.retired_flag
    END) = :p_retired_flag
ORDER BY
  ab.attribute_category_code
  , ab.asset_number