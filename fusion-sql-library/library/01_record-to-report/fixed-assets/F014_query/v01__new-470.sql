-- ============================================================
-- REPORT  : Query (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, FA_BOOKS, FA_DEPRN_DETAIL, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY
-- PARAMS  : :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 470.sql (last saved 2025-07-28)
-- FAMILY  : F014 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT *
FROM
(

              SELECT
                     DEPRN_AMOUNT
                   -- , DEPRN_AMOUNT_TOTAL
                   , NVL(NEED_BY_MONTH,'TOTAL')NEED_BY_MONTH
                   , ASSET_ID
				   , ASSET_NUMBER
              FROM
                     (
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'CURRENT_MONTH', 'TOTAL')NEED_BY_MONTH
                                   -- ,SUM(B.DEPRN_AMOUNT)DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT 
								 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								 , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID          =1
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   ) --AND ROWNUM=1)
                            -- )
                            -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                         
                            -- FB.ASSET_ID,
                            -- DS.DEPRN_AMOUNT
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'FIRST_MONTH', 'TOTAL')NEED_BY_MONTH
                                  -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
								 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								 , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID =1
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-1)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )-- AND ROWNUM=1)
								     -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                      
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'SECOND_MONTH', 'TOTAL')NEED_BY_MONTH
                                   -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
								 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID =1
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-2)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )-- AND ROWNUM=1)
                             -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'THIRD_MONTH', 'TOTAL')NEED_BY_MONTH
                                 -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
								  ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID =1
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-3)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )-- AND ROWNUM=1)
                            -- AND
                            -- (
                            -- (
                            -- FDP.PERIOD_NAME
                            -- )
                            -- IN (:P_PERIOD_NAME)
                            -- OR COALESCE (:P_PERIOD_NAME,NULL) IS NULL
                            -- )
                              -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'FOURTH_MONTH', 'TOTAL')NEED_BY_MONTH
                                  -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
								 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID =1
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-4)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )-- AND ROWNUM=1)
                             -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'FIFTH_MONTH', 'TOTAL')NEED_BY_MONTH
                                   -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
							 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID =1
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-5)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )-- AND ROWNUM=1)
                             -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'SIX_MONTH', 'TOTAL')NEED_BY_MONTH
                                  -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
								 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID =1
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-6)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )-- AND ROWNUM=1)
                            -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'SEVENTH_MONTH', 'TOTAL')NEED_BY_MONTH
                                   -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
								 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID =1
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-7)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )--AND ROWNUM=1)
                            -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'EIGHT_MONTH', 'TOTAL')NEED_BY_MONTH
                                  -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
								 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID =1
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-8)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )-- AND ROWNUM=1)
                           -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'NINTH_MONTH', 'TOTAL')NEED_BY_MONTH
                                   -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
								 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = FB.BOOK_TYPE_CODE
                                   -- AND FBC.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   -- AND FB.ASSET_ID =1
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-9)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )-- AND ROWNUM=1)
                            -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'TENTH_MONTH', 'TOTAL')NEED_BY_MONTH
                                   -- ,DS.SYSTEM_DEPRN_AMOUNT DEPRN_AMOUNT_TOTAL
                                 -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
								 ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-10)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )
								     -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                            UNION ALL
                            SELECT DISTINCT
                                   NVL2(FDP.PERIOD_NAME,'ELEVENGTH_MONTH', 'TOTAL')NEED_BY_MONTH
                                                               -- , SUM(DS.SYSTEM_DEPRN_AMOUNT) DEPRN_AMOUNT
															    ,DS.DEPRN_AMOUNT DEPRN_AMOUNT
                                 , FB.ASSET_ID
								  , FAB.ASSET_NUMBER
                            FROM
                                   FA_BOOKS         FB
                                 , FA_DEPRN_SUMMARY DS
                                 , FA_ADDITIONS_VL  FAB
                                 , FA_DEPRN_DETAIL  B
                                 , FA_DEPRN_PERIODS FDP
                                   -- , FA_BOOK_CONTROLS FBC
                            WHERE
                                   1                      = 1
                                   AND FB.ASSET_ID        = DS.ASSET_ID
                                   AND FB.ASSET_ID        = FAB.ASSET_ID
                                   AND FB.ASSET_ID        = B.ASSET_ID
                                   AND FDP.PERIOD_COUNTER = DS.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = DS.BOOK_TYPE_CODE
                                   AND FDP.PERIOD_COUNTER = B.PERIOD_COUNTER
                                   AND FDP.BOOK_TYPE_CODE = B.BOOK_TYPE_CODE
                                   AND DS.DEPRN_SOURCE_CODE<>'BOOKS'
                                   AND
                                   (
                                          FDP.FISCAL_YEAR
                                                 ||FDP.PERIOD_NUM =
                                          (
                                                 SELECT
                                                        (FISCAL_YEAR
                                                               ||(PERIOD_NUM-11)) PERIOD
                                                 FROM
                                                        FA_DEPRN_PERIODS
                                                 WHERE
                                                        PERIOD_NAME=:P_PERIOD_NAME
                                                        AND ROWNUM =1
                                          )
                                   )
								     -- GROUP BY
                            -- CUBE(FDP.PERIOD_NAME,FB.ASSET_ID)
                     )

       )
	   
       PIVOT ( SUM((DEPRN_AMOUNT)) FOR ( NEED_BY_MONTH ) IN ( 'CURRENT_MONTH'
                                                           , 'FIRST_MONTH'
                                                           , 'SECOND_MONTH'
                                                           , 'THIRD_MONTH'
                                                           , 'FOURTH_MONTH'
                                                           , 'FIFTH_MONTH'
                                                           , 'SIX_MONTH'
                                                           , 'SEVENTH_MONTH'
                                                           , 'EIGHT_MONTH'
                                                           , 'NINTH_MONTH'
                                                           , 'TENTH_MONTH'
                                                           , 'ELEVENGTH_MONTH'
                                                           , 'TOTAL'
												
															) )
																				 ORDER BY
      to_number(ASSET_NUMBER)