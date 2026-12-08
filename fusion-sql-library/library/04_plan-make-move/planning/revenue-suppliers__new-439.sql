-- ============================================================
-- REPORT  : Revenue Suppliers (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_CAL_WEEK_START_DATES, MSC_CALENDARS, MSC_CATALOG_CATEGORIES, MSC_DEMANDS, MSC_FULL_PEGGING, MSC_GLOBAL_TRADING_PARTNERS, MSC_ITEM_CATEGORIES, MSC_ITEM_SOURCING, MSC_PLAN_DEFINITIONS, MSC_PLAN_ORGANIZATIONS, MSC_SAFETY_STOCK_TXNS, MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_BUYER, :P_PLAN_NAME, :P_VENDOR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 439.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : revenue, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH input_date AS
  (
    SELECT
      /*+ MATERIALIZE */
      TRUNC(plan_start_date) plan_start_date
    , calendar_code
    FROM
      msc_plan_definitions
    , MSC_CALENDARS
    WHERE
      plan_id IN (:p_plan_name)
      AND calendar_name = 'TEC:TSE_CAL'
  )
, wk_dates AS
  (
    SELECT
      /*+ MATERIALIZE */
      rownum      id
    , d           wk_strt_date
    , NEXT_DATE-3 wk_end_date
    FROM
      (
        SELECT
          ind.plan_start_date + rownum+27 AS d
        FROM
          input_date ind
          CONNECT BY level <= 67
      )
    , MSC_CAL_WEEK_START_DATES mcw
    , input_date               ind
    WHERE
      TO_CHAR(d,'DY') NOT IN ('6'
                            ,'7')
      AND TRUNC(d) = TRUNC(mcw.WEEK_START_DATE)
      AND TRUNC(d) < TRUNC(ind.plan_start_date)+99
      -- and trunc(d) > trunc(sysdate)+29
      AND mcw.calendar_code = ind.calendar_code
  )
, dates AS
  (
    SELECT
      /*+ MATERIALIZE */
      rownum id
    , d
    FROM
      (
        SELECT
          ind.plan_start_date + rownum-1 AS d
        FROM
          input_date ind
          CONNECT BY level <=
          (
            SELECT
              TRUNC(wk_dates.wk_strt_date) wk_strt_date
            FROM
              wk_dates
            WHERE
              rownum=1
          )
          - TRUNC(ind.plan_start_date)
      )
    WHERE
      TO_CHAR(d,'DY') NOT IN ('6'
                            ,'7')
  )
, TIE_Count AS
  (
    SELECT
      /*+ MATERIALIZE */
      ORGANIZATION_ID
    , inventory_item_id
    , to_number(SUM(ibk1))  ibk1
    , to_number(SUM(ibk2))  ibk2
    , to_number(SUM(ibk3))  ibk3
    , to_number(SUM(ibk4))  ibk4
    , to_number(SUM(iBK5))  iBK5
    , to_number(SUM(iBK6))  iBK6
    , to_number(SUM(iBK7))  iBK7
    , to_number(SUM(iBK8))  iBK8
    , to_number(SUM(iBK9))  iBK9
    , to_number(SUM(iBK10)) iBK10
    , to_number(SUM(iBK11)) iBK11
    , to_number(SUM(iBK12)) iBK12
    , to_number(SUM(iBK13)) iBK13
    , to_number(SUM(iBK14)) iBK14
    , to_number(SUM(iBK15)) iBK15
    , to_number(SUM(iBK16)) iBK16
    , to_number(SUM(iBK17)) iBK17
    , to_number(SUM(iBK18)) iBK18
    , to_number(SUM(iBK19)) iBK19
    , to_number(SUM(iBK20)) iBK20
    , to_number(SUM(iBK21)) iBK21
    , to_number(SUM(iBK22)) iBK22
    , to_number(SUM(iBK23)) iBK23
    , to_number(SUM(iBK24)) iBK24
    FROM
      (
        SELECT
          /*+ MATERIALIZE */
          mfp2.DEMAND_DATE raw_qty
        , mfp2.ORGANIZATION_id
        , mfp2.inventory_item_id
        , CASE
            WHEN dates.id                 =1
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK1
        , CASE
            WHEN dates.id                 =2
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK2
        , CASE
            WHEN dates.id                 =3
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK3
        , CASE
            WHEN dates.id                 =4
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK4
        , CASE
            WHEN dates.id                 =5
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK5
        , CASE
            WHEN dates.id                 =6
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK6
        , CASE
            WHEN dates.id                 =7
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK7
        , CASE
            WHEN dates.id                 =8
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK8
        , CASE
            WHEN dates.id                 =9
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK9
        , CASE
            WHEN dates.id                 =10
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK10
        , CASE
            WHEN dates.id                 =11
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK11
        , CASE
            WHEN dates.id                 =12
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK12
        , CASE
            WHEN dates.id                 =13
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK13
        , CASE
            WHEN dates.id                 =14
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK14
        , CASE
            WHEN dates.id                 =15
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK15
        , CASE
            WHEN dates.id                 =16
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK16
        , CASE
            WHEN dates.id                 =17
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK17
        , CASE
            WHEN dates.id                 =18
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK18
        , CASE
            WHEN dates.id                 =19
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK19
        , CASE
            WHEN dates.id                 =20
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK20
        , CASE
            WHEN dates.id                 =21
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK21
        , CASE
            WHEN dates.id                 =22
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK22
        , CASE
            WHEN dates.id                 =23
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END iBK23
        , CASE
            WHEN dates.id                 =24
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              THEN mfp2.allocated_quantity
              ELSE 0
          END      iBK24
        , dates.ID id
        FROM
          dates
        , msc_full_pegging     mfp2
        , msc_plan_definitions mpd
        WHERE
          1                           =1
          AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
          AND mfp2.plan_id IN (:P_PLAN_NAME)
          AND mfp2.plan_id = mpd.plan_id --300000002968037
          AND mfp2.organization_id IN
          (
            SELECT DISTINCT
              mpo.organization_id
            FROM
              msc_plan_organizations mpo
            WHERE
              UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TIE%')
              AND mpo.plan_id IN (:P_PLAN_NAME)
          )
          AND mfp2.supply_type        = 18
          AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+29
          -- and mfp2.inventory_item_id=17146
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
      -- , Demand_raw_date
  )
, tse_count AS
  (
    SELECT
      /*+ MATERIALIZE */
      ORGANIZATION_ID
    , inventory_item_id
    , to_number(SUM(sbk1))  Sbk1
    , to_number(SUM(sbk2))  Sbk2
    , to_number(SUM(sbk3))  Sbk3
    , to_number(SUM(sbk4))  Sbk4
    , to_number(SUM(sBK5))  SBK5
    , to_number(SUM(sBK6))  SBK6
    , to_number(SUM(sBK7))  SBK7
    , to_number(SUM(sBK8))  SBK8
    , to_number(SUM(sBK9))  SBK9
    , to_number(SUM(sBK10)) SBK10
    , to_number(SUM(sBK11)) SBK11
    , to_number(SUM(sBK12)) SBK12
    , to_number(SUM(sBK13)) SBK13
    , to_number(SUM(sBK14)) SBK14
    , to_number(SUM(sBK15)) SBK15
    , to_number(SUM(sBK16)) SBK16
    , to_number(SUM(sBK17)) SBK17
    , to_number(SUM(sBK18)) SBK18
    , to_number(SUM(sBK19)) SBK19
    , to_number(SUM(sBK20)) SBK20
    , to_number(SUM(sBK21)) SBK21
    , to_number(SUM(sBK22)) SBK22
    , to_number(SUM(sBK23)) SBK23
    , to_number(SUM(sBK24)) SBK24
    FROM
      (
        SELECT
          /*+ MATERIALIZE */
          md.ORGANIZATION_id
        , md.inventory_item_id
        , CASE
            WHEN dates.id                              =1
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK1
        , CASE
            WHEN dates.id                              =2
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK2
        , CASE
            WHEN dates.id                              =3
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK3
        , CASE
            WHEN dates.id                              =4
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK4
        , CASE
            WHEN dates.id                              =5
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK5
        , CASE
            WHEN dates.id                              =6
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK6
        , CASE
            WHEN dates.id                              =7
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK7
        , CASE
            WHEN dates.id                              =8
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK8
        , CASE
            WHEN dates.id                              =9
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK9
        , CASE
            WHEN dates.id                              =10
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK10
        , CASE
            WHEN dates.id                              =11
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK11
        , CASE
            WHEN dates.id                              =12
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK12
        , CASE
            WHEN dates.id                              =13
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK13
        , CASE
            WHEN dates.id                              =14
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK14
        , CASE
            WHEN dates.id                              =15
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK15
        , CASE
            WHEN dates.id                              =16
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK16
        , CASE
            WHEN dates.id                              =17
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK17
        , CASE
            WHEN dates.id                              =18
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK18
        , CASE
            WHEN dates.id                              =19
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK19
        , CASE
            WHEN dates.id                              =20
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK20
        , CASE
            WHEN dates.id                              =21
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK21
        , CASE
            WHEN dates.id                              =22
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK22
        , CASE
            WHEN dates.id                              =23
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK23
        , CASE
            WHEN dates.id                              =24
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
              THEN md.USING_REQUIREMENT_QUANTITY
              ELSE 0
          END sBK24
          -- , TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) raw_date
          -- , SUM(mfp2.allocated_quantity) over (PARTITION BY mfp2.plan_id, mfp2.organization_id, mfp2.inventory_item_id ORDER BY
          -- mfp2.DEMAND_DATE ) RSUM_SBK
        , dates.ID id
        FROM
          dates
        , msc_demands          md
        , msc_plan_definitions mpd
        WHERE
          1                                        =1
          AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) = TRUNC(dates.d)
          AND mpd.plan_id        IN (:P_PLAN_NAME)
          AND md.organization_id IN
          (
            SELECT DISTINCT
              mpo.organization_id
            FROM
              msc_plan_organizations mpo
            WHERE
              UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
              AND mpo.plan_id IN (:P_PLAN_NAME)
          )
          AND md.plan_id                           = mpd.plan_id --300000002968037
          AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) < TRUNC(mpd.plan_start_date)+29
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
      -- , Demand_raw_date
  )
, Del_qty AS
  (
    SELECT
      /*+ MATERIALIZE */
      ORGANIZATION_ID
    , inventory_item_id
    , to_number(SUM(DBK1))                                               DBK1
    , to_number(SUM(DBK2))                                               DBK2
    , to_number(SUM(DBK3))                                               DBK3
    , to_number(SUM(DBK4))                                               DBK4
    , to_number(SUM(DBK5))                                               DBK5
    , to_number(SUM(DBK6))                                               DBK6
    , to_number(SUM(DBK7))                                               DBK7
    , to_number(SUM(DBK8))                                               DBK8
    , to_number(SUM(DBK9))                                               DBK9
    , to_number(SUM(DBK10))                                              DBK10
    , to_number(SUM(DBK11))                                              DBK11
    , to_number(SUM(DBK12))                                              DBK12
    , to_number(SUM(DBK13))                                              DBK13
    , to_number(SUM(DBK14))                                              DBK14
    , to_number(SUM(DBK15))                                              DBK15
    , to_number(SUM(DBK16))                                              DBK16
    , to_number(SUM(DBK17))                                              DBK17
    , to_number(SUM(DBK18))                                              DBK18
    , to_number(SUM(DBK19))                                              DBK19
    , to_number(SUM(DBK20))                                              DBK20
    , to_number(SUM(DBK21))                                              DBK21
    , to_number(SUM(DBK22))                                              DBK22
    , to_number(SUM(DBK23))                                              DBK23
    , to_number(SUM(DBK24))                                              DBK24
    , to_number(SUM(RSUM_DBK))                                           RSUM_DBK
    , TO_CHAR(MAX(DBK_dt1 ),'dd-Mon-YY', 'nls_date_language = American') DBK_dt1
    , TO_CHAR(MAX(DBK_dt2 ),'dd-Mon-YY', 'nls_date_language = American') DBK_dt2
    , TO_CHAR(MAX(DBK_dt3 ),'dd-Mon-YY', 'nls_date_language = American') DBK_dt3
    , TO_CHAR(MAX(DBK_dt4 ),'dd-Mon-YY', 'nls_date_language = American') DBK_dt4
    , TO_CHAR(MAX(DBK_dt5 ),'dd-Mon-YY', 'nls_date_language = American') DBK_dt5
    , TO_CHAR(MAX(DBK_dt6 ),'dd-Mon-YY', 'nls_date_language = American') DBK_dt6
    , TO_CHAR(MAX(DBK_dt7 ),'dd-Mon-YY', 'nls_date_language = American') DBK_dt7
    , TO_CHAR(MAX(DBK_dt8 ),'dd-Mon-YY', 'nls_date_language = American') DBK_dt8
    , TO_CHAR(MAX(DBK_dt9 ),'dd-Mon-YY', 'nls_date_language = American') DBK_dt9
    , TO_CHAR(MAX(DBK_dt10),'dd-Mon-YY', 'nls_date_language = American') DBK_dt10
    , TO_CHAR(MAX(DBK_dt11),'dd-Mon-YY', 'nls_date_language = American') DBK_dt11
    , TO_CHAR(MAX(DBK_dt12),'dd-Mon-YY', 'nls_date_language = American') DBK_dt12
    , TO_CHAR(MAX(DBK_dt13),'dd-Mon-YY', 'nls_date_language = American') DBK_dt13
    , TO_CHAR(MAX(DBK_dt14),'dd-Mon-YY', 'nls_date_language = American') DBK_dt14
    , TO_CHAR(MAX(DBK_dt15),'dd-Mon-YY', 'nls_date_language = American') DBK_dt15
    , TO_CHAR(MAX(DBK_dt16),'dd-Mon-YY', 'nls_date_language = American') DBK_dt16
    , TO_CHAR(MAX(DBK_dt17),'dd-Mon-YY', 'nls_date_language = American') DBK_dt17
    , TO_CHAR(MAX(DBK_dt18),'dd-Mon-YY', 'nls_date_language = American') DBK_dt18
    , TO_CHAR(MAX(DBK_dt19),'dd-Mon-YY', 'nls_date_language = American') DBK_dt19
    , TO_CHAR(MAX(DBK_dt20),'dd-Mon-YY', 'nls_date_language = American') DBK_dt20
    , TO_CHAR(MAX(DBK_dt21),'dd-Mon-YY', 'nls_date_language = American') DBK_dt21
    , TO_CHAR(MAX(DBK_dt22),'dd-Mon-YY', 'nls_date_language = American') DBK_dt22
    , TO_CHAR(MAX(DBK_dt23),'dd-Mon-YY', 'nls_date_language = American') DBK_dt23
    , TO_CHAR(MAX(DBK_dt24),'dd-Mon-YY', 'nls_date_language = American') DBK_dt24
    FROM
      (
        SELECT
          ms.ORGANIZATION_id
        , ms.inventory_item_id
        , CASE
            WHEN dates.id              =1
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK1
        , CASE
            WHEN dates.id              =2
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK2
        , CASE
            WHEN dates.id              =3
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK3
        , CASE
            WHEN dates.id              =4
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK4
        , CASE
            WHEN dates.id              =5
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK5
        , CASE
            WHEN dates.id              =6
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK6
        , CASE
            WHEN dates.id              =7
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK7
        , CASE
            WHEN dates.id              =8
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK8
        , CASE
            WHEN dates.id              =9
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK9
        , CASE
            WHEN dates.id              =10
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK10
        , CASE
            WHEN dates.id              =11
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK11
        , CASE
            WHEN dates.id              =12
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK12
        , CASE
            WHEN dates.id              =13
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK13
        , CASE
            WHEN dates.id              =14
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK14
        , CASE
            WHEN dates.id              =15
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK15
        , CASE
            WHEN dates.id              =16
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK16
        , CASE
            WHEN dates.id              =17
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK17
        , CASE
            WHEN dates.id              =18
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK18
        , CASE
            WHEN dates.id              =19
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK19
        , CASE
            WHEN dates.id              =20
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK20
        , CASE
            WHEN dates.id              =21
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK21
        , CASE
            WHEN dates.id              =22
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK22
        , CASE
            WHEN dates.id              =23
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK23
        , CASE
            WHEN dates.id              =24
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK24
          --
        , CASE
            WHEN dates.id              =1
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt1
        , CASE
            WHEN dates.id              =2
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt2
        , CASE
            WHEN dates.id              =3
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt3
        , CASE
            WHEN dates.id              =4
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt4
        , CASE
            WHEN dates.id              =5
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt5
        , CASE
            WHEN dates.id              =6
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt6
        , CASE
            WHEN dates.id              =7
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt7
        , CASE
            WHEN dates.id              =8
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt8
        , CASE
            WHEN dates.id              =9
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt9
        , CASE
            WHEN dates.id              =10
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt10
        , CASE
            WHEN dates.id              =11
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt11
        , CASE
            WHEN dates.id              =12
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt12
        , CASE
            WHEN dates.id              =13
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt13
        , CASE
            WHEN dates.id              =14
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt14
        , CASE
            WHEN dates.id              =15
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt15
        , CASE
            WHEN dates.id              =16
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt16
        , CASE
            WHEN dates.id              =17
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt17
        , CASE
            WHEN dates.id              =18
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt18
        , CASE
            WHEN dates.id              =19
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt19
        , CASE
            WHEN dates.id              =20
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt20
        , CASE
            WHEN dates.id              =21
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt21
        , CASE
            WHEN dates.id              =22
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt22
        , CASE
            WHEN dates.id              =23
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt23
        , CASE
            WHEN dates.id              =24
              AND TRUNC(PROMISED_DATE) = TRUNC(dates.d)
              THEN TRUNC(PROMISED_DATE)
              ELSE NULL
          END DBK_dt24
        , SUM(ms.NEW_ORDER_QUANTITY) over (PARTITION BY ms.inventory_item_id ORDER BY
                                           TRUNC(PROMISED_DATE) ) RSUM_DBK
        , dates.ID                                                id
        FROM
          MSC_SUPPLIES     ms
        , MSC_SYSTEM_ITEMS MSI
        , dates
        WHERE
          1                        =1
          AND MS.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
          AND ms.PLAN_ID           = MSI.PLAN_ID
          AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
          AND ms.ORDER_TYPE        = 1
          AND msi.PLAN_ID IN (:P_PLAN_NAME)
          AND TRUNC(ms.PROMISED_DATE)    = TRUNC(dates.d)
          AND ms.promised_date IS NOT NULL
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
  )
, Del_qty_Without_PR_DT AS
  (
    SELECT
      /*+ MATERIALIZE */
      ORGANIZATION_ID
    , inventory_item_id
    , to_number(SUM(DBK1))                                               DWBK1
    , to_number(SUM(DBK2))                                               DWBK2
    , to_number(SUM(DBK3))                                               DWBK3
    , to_number(SUM(DBK4))                                               DWBK4
    , to_number(SUM(DBK5))                                               DWBK5
    , to_number(SUM(DBK6))                                               DWBK6
    , to_number(SUM(DBK7))                                               DWBK7
    , to_number(SUM(DBK8))                                               DWBK8
    , to_number(SUM(DBK9))                                               DWBK9
    , to_number(SUM(DBK10))                                              DWBK10
    , to_number(SUM(DBK11))                                              DWBK11
    , to_number(SUM(DBK12))                                              DWBK12
    , to_number(SUM(DBK13))                                              DWBK13
    , to_number(SUM(DBK14))                                              DWBK14
    , to_number(SUM(DBK15))                                              DWBK15
    , to_number(SUM(DBK16))                                              DWBK16
    , to_number(SUM(DBK17))                                              DWBK17
    , to_number(SUM(DBK18))                                              DWBK18
    , to_number(SUM(DBK19))                                              DWBK19
    , to_number(SUM(DBK20))                                              DWBK20
    , to_number(SUM(DBK21))                                              DWBK21
    , to_number(SUM(DBK22))                                              DWBK22
    , to_number(SUM(DBK23))                                              DWBK23
    , to_number(SUM(DBK24))                                              DWBK24
    , TO_CHAR(MAX(DBK_dt1 ),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt1
    , TO_CHAR(MAX(DBK_dt2 ),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt2
    , TO_CHAR(MAX(DBK_dt3 ),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt3
    , TO_CHAR(MAX(DBK_dt4 ),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt4
    , TO_CHAR(MAX(DBK_dt5 ),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt5
    , TO_CHAR(MAX(DBK_dt6 ),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt6
    , TO_CHAR(MAX(DBK_dt7 ),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt7
    , TO_CHAR(MAX(DBK_dt8 ),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt8
    , TO_CHAR(MAX(DBK_dt9 ),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt9
    , TO_CHAR(MAX(DBK_dt10),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt10
    , TO_CHAR(MAX(DBK_dt11),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt11
    , TO_CHAR(MAX(DBK_dt12),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt12
    , TO_CHAR(MAX(DBK_dt13),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt13
    , TO_CHAR(MAX(DBK_dt14),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt14
    , TO_CHAR(MAX(DBK_dt15),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt15
    , TO_CHAR(MAX(DBK_dt16),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt16
    , TO_CHAR(MAX(DBK_dt17),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt17
    , TO_CHAR(MAX(DBK_dt18),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt18
    , TO_CHAR(MAX(DBK_dt19),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt19
    , TO_CHAR(MAX(DBK_dt20),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt20
    , TO_CHAR(MAX(DBK_dt21),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt21
    , TO_CHAR(MAX(DBK_dt22),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt22
    , TO_CHAR(MAX(DBK_dt23),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt23
    , TO_CHAR(MAX(DBK_dt24),'dd-Mon-YY', 'nls_date_language = American') DWBK_dt24
    , to_number(SUM(RSUM_DBK))                                           RSUM_DBK
    FROM
      (
        SELECT
          ms.ORGANIZATION_id
        , ms.inventory_item_id
        , CASE
            WHEN dates.id                      =1
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK1
        , CASE
            WHEN dates.id                      =2
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK2
        , CASE
            WHEN dates.id                      =3
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK3
        , CASE
            WHEN dates.id                      =4
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK4
        , CASE
            WHEN dates.id                      =5
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK5
        , CASE
            WHEN dates.id                      =6
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK6
        , CASE
            WHEN dates.id                      =7
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK7
        , CASE
            WHEN dates.id                      =8
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK8
        , CASE
            WHEN dates.id                      =9
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK9
        , CASE
            WHEN dates.id                     =10
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK10
        , CASE
            WHEN dates.id                     =11
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK11
        , CASE
            WHEN dates.id                     =12
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK12
        , CASE
            WHEN dates.id                     =13
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK13
        , CASE
            WHEN dates.id                     =14
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK14
        , CASE
            WHEN dates.id                     =15
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK15
        , CASE
            WHEN dates.id                     =16
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK16
        , CASE
            WHEN dates.id                     =17
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK17
        , CASE
            WHEN dates.id                     =18
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK18
        , CASE
            WHEN dates.id                     =19
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK19
        , CASE
            WHEN dates.id                     =20
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK20
        , CASE
            WHEN dates.id                     =21
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK21
        , CASE
            WHEN dates.id                     =22
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK22
        , CASE
            WHEN dates.id                     =23
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK23
        , CASE
            WHEN dates.id                     =24
              AND TRUNC(original_need_by_date)= TRUNC(dates.d)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK24
          ----
        , CASE
            WHEN dates.id                      =1
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt1
        , CASE
            WHEN dates.id                      =2
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt2
        , CASE
            WHEN dates.id                      =3
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt3
        , CASE
            WHEN dates.id                      =4
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt4
        , CASE
            WHEN dates.id                      =5
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt5
        , CASE
            WHEN dates.id                      =6
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt6
        , CASE
            WHEN dates.id                      =7
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt7
        , CASE
            WHEN dates.id                      =8
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt8
        , CASE
            WHEN dates.id                      =9
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt9
        , CASE
            WHEN dates.id                      =10
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt10
        , CASE
            WHEN dates.id                      =11
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt11
        , CASE
            WHEN dates.id                      =12
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt12
        , CASE
            WHEN dates.id                      =13
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt13
        , CASE
            WHEN dates.id                      =14
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt14
        , CASE
            WHEN dates.id                      =15
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt15
        , CASE
            WHEN dates.id                      =16
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt16
        , CASE
            WHEN dates.id                      =17
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt17
        , CASE
            WHEN dates.id                      =18
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt18
        , CASE
            WHEN dates.id                      =19
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt19
        , CASE
            WHEN dates.id                      =20
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt20
        , CASE
            WHEN dates.id                      =21
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt21
        , CASE
            WHEN dates.id                      =22
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt22
        , CASE
            WHEN dates.id                      =23
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt23
        , CASE
            WHEN dates.id                      =24
              AND TRUNC(original_need_by_date) = TRUNC(dates.d)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt24
        , SUM(ms.NEW_ORDER_QUANTITY) over (PARTITION BY ms.inventory_item_id ORDER BY
                                           TRUNC(original_need_by_date) ) RSUM_DBK
        , dates.ID                                                        id
        FROM
          MSC_SUPPLIES     ms
        , MSC_SYSTEM_ITEMS MSI
        , dates
        WHERE
          1                        =1
          AND MS.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
          AND ms.PLAN_ID           = MSI.PLAN_ID
          AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
          AND ms.ORDER_TYPE        = 1
          AND msi.PLAN_ID IN (:P_PLAN_NAME)
          AND TRUNC(ms.original_need_by_date) = TRUNC(dates.d)
          AND PROMISED_DATE             IS NULL
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
  )
, TIE_Count_wk AS
  (
    SELECT
      /*+ MATERIALIZE */
      ORGANIZATION_ID
    , inventory_item_id
    , to_number (SUM(IWBK1))   iwbk1
    , to_number (SUM(IWBK2))   iwbk2
    , to_number (SUM(IWBK3))   iwbk3
    , to_number (SUM(IWBK4))   iwbk4
    , to_number (SUM(IWBK5))   iwBK5
    , to_number (SUM(IWBK6))   iwBK6
    , to_number (SUM(IWBK7))   iwBK7
    , to_number (SUM(IWBK8))   iwBK8
    , to_number (SUM(IWBK9))   iwBK9
    , to_number (SUM( IWBK10)) iwBK10
    FROM
      (
        SELECT
          /*+ MATERIALIZE */
          mfp2.ORGANIZATION_id
        , mfp2.inventory_item_id
        , CASE
            WHEN wk_dates.id =1
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END IWBK1
        , CASE
            WHEN wk_dates.id =2
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END IWBK2
        , CASE
            WHEN wk_dates.id =3
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END IWBK3
        , CASE
            WHEN wk_dates.id =4
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END IWBK4
        , CASE
            WHEN wk_dates.id =5
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END IWBK5
        , CASE
            WHEN wk_dates.id =6
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END IWBK6
        , CASE
            WHEN wk_dates.id =7
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END IWBK7
        , CASE
            WHEN wk_dates.id =8
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END IWBK8
        , CASE
            WHEN wk_dates.id =9
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END IWBK9
        , CASE
            WHEN wk_dates.id =10
              AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (mfp2.allocated_quantity)
              ELSE 0
          END         IWBK10
        , wk_dates.ID id
        FROM
          wk_dates
        , msc_full_pegging       mfp2
        , msc_plan_organizations mpo
        WHERE
          1 =1
          AND mfp2.plan_id IN (:P_PLAN_NAME)
          AND TRUNC(mfp2.DEMAND_DATE) between TRUNC(wk_dates.wk_strt_date) and TRUNC(wk_dates.wk_end_date)
          and UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TIE%')
          AND mfp2.organization_id            = mpo.organization_id
          AND mpo.plan_id                     = mfp2.plan_id
          AND mfp2.supply_type                = 18
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
  )
, TSE_Count_wk AS
  (
    SELECT
      /*+ MATERIALIZE */
      ORGANIZATION_ID
    , inventory_item_id
    , to_number (SUM(SWBK1))  Swbk1
    , to_number (SUM(SWBK2))  Swbk2
    , to_number (SUM(SWBK3))  Swbk3
    , to_number (SUM(SWBK4))  Swbk4
    , to_number (SUM(SWBK5))  SwBK5
    , to_number (SUM(SWBK6))  SwBK6
    , to_number (SUM(SWBK7))  SwBK7
    , to_number (SUM(SWBK8))  SwBK8
    , to_number (SUM(SWBK9))  SwBK9
    , to_number (SUM(SWBK10)) SwBK10
    FROM
      (
        SELECT
          /*+ MATERIALIZE */
          md.ORGANIZATION_id
        , md.inventory_item_id
        , CASE
            WHEN wk_dates.id =1
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK1
        , CASE
            WHEN wk_dates.id =2
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK2
        , CASE
            WHEN wk_dates.id =3
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK3
        , CASE
            WHEN wk_dates.id =4
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK4
        , CASE
            WHEN wk_dates.id =5
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK5
        , CASE
            WHEN wk_dates.id =6
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK6
        , CASE
            WHEN wk_dates.id =7
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK7
        , CASE
            WHEN wk_dates.id =8
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK8
        , CASE
            WHEN wk_dates.id =9
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK9
        , CASE
            WHEN wk_dates.id =10
              AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN (md.USING_REQUIREMENT_QUANTITY)
              ELSE 0
          END SWBK10
          -- , mfp2.DEMAND_DATE Demand_raw_date
          -- , SUM(mfp2.allocated_quantity) over (PARTITION BY mfp2.plan_id, mfp2.organization_id, mfp2.inventory_item_id ORDER BY mfp2.DEMAND_DATE ) RSUM_IBK
        , wk_dates.ID id
        FROM
          wk_dates
        , msc_demands            md
        , msc_plan_organizations mpo
        WHERE
          1 =1
          AND md.plan_id IN (:P_PLAN_NAME)
          AND md.organization_id = mpo.ORGANIZATION_ID
          AND mpo.plan_id        = md.plan_id
          AND TRUNC(md.USING_ASSEMBLY_DEMAND_DATE) between TRUNC(wk_dates.wk_strt_date) and TRUNC(wk_dates.wk_end_date)
          and UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
  )
, Del_qty_WK AS
  (
    SELECT
      /*+ MATERIALIZE */
      ORGANIZATION_ID
    , inventory_item_id
    , to_number(SUM(DWBK1))                                               D_WK_BK1
    , to_number(SUM(DWBK2))                                               D_Wk_BK2
    , to_number(SUM(DWBK3))                                               D_Wk_BK3
    , to_number(SUM(DWBK4))                                               D_Wk_BK4
    , to_number(SUM(DWBK5))                                               D_Wk_BK5
    , to_number(SUM(DWBK6))                                               D_Wk_BK6
    , to_number(SUM(DWBK7))                                               D_Wk_BK7
    , to_number(SUM(DWBK8))                                               D_Wk_BK8
    , to_number(SUM(DWBK9))                                               D_Wk_BK9
    , to_number(SUM(DWBK10))                                              D_Wk_BK10
    , TO_CHAR(MAX(DWBK_dt1 ),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt1
    , TO_CHAR(MAX(DWBK_dt2 ),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt2
    , TO_CHAR(MAX(DWBK_dt3 ),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt3
    , TO_CHAR(MAX(DWBK_dt4 ),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt4
    , TO_CHAR(MAX(DWBK_dt5 ),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt5
    , TO_CHAR(MAX(DWBK_dt6 ),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt6
    , TO_CHAR(MAX(DWBK_dt7 ),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt7
    , TO_CHAR(MAX(DWBK_dt8 ),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt8
    , TO_CHAR(MAX(DWBK_dt9 ),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt9
    , TO_CHAR(MAX(DWBK_dt10),'dd-Mon-YY', 'nls_date_language = American') D_WK_BK_dt10
    FROM
      (
        SELECT
          ms.ORGANIZATION_id
        , ms.inventory_item_id
        , CASE
            WHEN wk_dates.id =1
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK1
        , CASE
            WHEN wk_dates.id =2
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK2
        , CASE
            WHEN wk_dates.id =3
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK3
        , CASE
            WHEN wk_dates.id =4
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK4
        , CASE
            WHEN wk_dates.id =5
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK5
        , CASE
            WHEN wk_dates.id =6
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK6
        , CASE
            WHEN wk_dates.id =7
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK7
        , CASE
            WHEN wk_dates.id =8
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK8
        , CASE
            WHEN wk_dates.id =9
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK9
        , CASE
            WHEN wk_dates.id =10
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DWBK10
          --
        , CASE
            WHEN wk_dates.id =1
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt1
        , CASE
            WHEN wk_dates.id =2
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt2
        , CASE
            WHEN wk_dates.id =3
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt3
        , CASE
            WHEN wk_dates.id =4
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt4
        , CASE
            WHEN wk_dates.id =5
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt5
        , CASE
            WHEN wk_dates.id =6
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt6
        , CASE
            WHEN wk_dates.id =7
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt7
        , CASE
            WHEN wk_dates.id =8
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt8
        , CASE
            WHEN wk_dates.id =9
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt9
        , CASE
            WHEN wk_dates.id =10
              AND TRUNC(PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date))
              ELSE NULL
          END DWBK_dt10
        , SUM(ms.NEW_ORDER_QUANTITY) over (PARTITION BY ms.inventory_item_id ORDER BY
                                           NVL(TRUNC(PROMISED_DATE),TRUNC(original_need_by_date)) ) RSUM_DBK
        , wk_dates.ID                                                                               id
        FROM
          MSC_SUPPLIES             ms
        , MSC_SYSTEM_ITEMS         MSI
        , MSC_CAL_WEEK_START_DATES mcw
        , msc_plan_definitions     mpd
        , wk_dates
        , input_date ind
        WHERE
          1                        =1
          AND MS.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
          AND ms.PLAN_ID           = MSI.PLAN_ID
          AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
          AND ms.ORDER_TYPE        = 1
          AND msi.PLAN_ID IN (:P_PLAN_NAME)
          AND msi.PLAN_id                  = mpd.plan_id
          AND TRUNC(ms.PROMISED_DATE)      > TRUNC(mpd.plan_start_date)+28
          AND TRUNC(ms.PROMISED_DATE)      < TRUNC(mpd.plan_start_date)+99
          AND TRUNC(wk_dates.wk_strt_date) > TRUNC(mpd.plan_start_date)+28
          AND TRUNC(wk_dates.wk_strt_date) < TRUNC(mpd.plan_start_date)+99
          AND ms.PROMISED_DATE            >= mcw.WEEK_START_DATE
          AND ms.PROMISED_DATE             < mcw.NEXT_DATE
          AND mcw.calendar_code            = ind.calendar_code
          AND ms.PROMISED_DATE   IS NOT NULL
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
  )
, Del_qty_Without_PR_DT_wk AS
  (
    SELECT
      /*+ MATERIALIZE */
      ORGANIZATION_ID
    , inventory_item_id
    , to_number(MAX(DBK1))                                               DW_wk_BK1
    , to_number(MAX(DBK2))                                               DW_wk_BK2
    , to_number(MAX(DBK3))                                               DW_wk_BK3
    , to_number(MAX(DBK4))                                               DW_wk_BK4
    , to_number(MAX(DBK5))                                               DW_wk_BK5
    , to_number(MAX(DBK6))                                               DW_wk_BK6
    , to_number(MAX(DBK7))                                               DW_wk_BK7
    , to_number(MAX(DBK8))                                               DW_wk_BK8
    , to_number(MAX(DBK9))                                               DW_wk_BK9
    , to_number(MAX(DBK10))                                              DW_wk_BK10
    , TO_CHAR(MAX(DBK_dt1 ),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt1
    , TO_CHAR(MAX(DBK_dt2 ),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt2
    , TO_CHAR(MAX(DBK_dt3 ),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt3
    , TO_CHAR(MAX(DBK_dt4 ),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt4
    , TO_CHAR(MAX(DBK_dt5 ),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt5
    , TO_CHAR(MAX(DBK_dt6 ),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt6
    , TO_CHAR(MAX(DBK_dt7 ),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt7
    , TO_CHAR(MAX(DBK_dt8 ),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt8
    , TO_CHAR(MAX(DBK_dt9 ),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt9
    , TO_CHAR(MAX(DBK_dt10),'dd-Mon-YY', 'nls_date_language = American') DW_wk_BK_dt10
    FROM
      (
        SELECT
          ms.ORGANIZATION_id
        , ms.inventory_item_id
        , CASE
            WHEN wk_dates.id =1
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK1
        , CASE
            WHEN wk_dates.id =2
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK2
        , CASE
            WHEN wk_dates.id =3
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK3
        , CASE
            WHEN wk_dates.id =4
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK4
        , CASE
            WHEN wk_dates.id =5
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK5
        , CASE
            WHEN wk_dates.id =6
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK6
        , CASE
            WHEN wk_dates.id =7
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK7
        , CASE
            WHEN wk_dates.id =8
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK8
        , CASE
            WHEN wk_dates.id =9
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK9
        , CASE
            WHEN wk_dates.id =10
              AND TRUNC(original_need_by_date)BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN ms.NEW_ORDER_QUANTITY
              ELSE 0
          END DBK10
          ----
        , CASE
            WHEN wk_dates.id =1
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt1
        , CASE
            WHEN wk_dates.id =2
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt2
        , CASE
            WHEN wk_dates.id =3
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt3
        , CASE
            WHEN wk_dates.id =4
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt4
        , CASE
            WHEN wk_dates.id =5
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt5
        , CASE
            WHEN wk_dates.id =6
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt6
        , CASE
            WHEN wk_dates.id =7
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt7
        , CASE
            WHEN wk_dates.id =8
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt8
        , CASE
            WHEN wk_dates.id =9
              AND TRUNC(original_need_by_date) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt9
        , CASE
            WHEN wk_dates.id =10
              AND TRUNC(original_need_by_date)BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN TRUNC(original_need_by_date)
              ELSE NULL
          END DBK_dt10
        , SUM(ms.NEW_ORDER_QUANTITY) over (PARTITION BY ms.inventory_item_id ORDER BY
                                           TRUNC(original_need_by_date) ) RSUM_DBK
        , wk_dates.id
        FROM
          MSC_SUPPLIES             ms
        , MSC_SYSTEM_ITEMS         MSI
        , MSC_CAL_WEEK_START_DATES mcw
        , msc_plan_definitions     mpd
        , wk_dates
        , input_date ind
        WHERE
          1                        =1
          AND MS.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
          AND ms.PLAN_ID           = MSI.PLAN_ID
          AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
          AND ms.ORDER_TYPE        = 1
          AND msi.PLAN_ID IN (:P_PLAN_NAME)
          AND msi.PLAN_ID                  = mpd.PLAN_ID
          AND TRUNC(ms.PROMISED_DATE)      > TRUNC(mpd.plan_start_date)+28
          AND TRUNC(ms.PROMISED_DATE)      < TRUNC(mpd.plan_start_date)+99
          AND TRUNC(wk_dates.wk_strt_date) > TRUNC(mpd.plan_start_date)+28
          AND TRUNC(wk_dates.wk_strt_date) < TRUNC(mpd.plan_start_date)+99
          AND TRUNC(ms.PROMISED_DATE)     >= TRUNC(mcw.WEEK_START_DATE)
          AND TRUNC(ms.PROMISED_DATE)      < TRUNC(mcw.NEXT_DATE)
          AND mcw.calendar_code            = ind.calendar_code
          AND PROMISED_DATE          IS NULL
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
  )
, TSE_PO_Line_DOWN_DATE AS
  (
    SELECT
      /*+ MATERIALIZE */
      MIN(new_schedule_date) TSE_PO_LDD
    , md.inventory_item_id
    , md.organization_id
    , item_name
    FROM
      msc_demands      md
    , msc_system_items msi
    , msc_supplies     ms
    WHERE
      1=1
      AND md.plan_id IN (:P_PLAN_NAME)
      AND buyer_name  IS NOT NULL
      AND msi.inventory_item_id = md.inventory_item_id
      AND msi.plan_id           = md.plan_id
      AND msi.organization_id   = md.organization_id
      -- join msc_supplies and msc_system_items
      AND msi.inventory_item_id = ms.inventory_item_id
      AND msi.plan_id           = ms.plan_id
      AND msi.organization_id   = ms.organization_id
      AND ms.order_type         = 5
      -- AND ms.organization_id = 25002
      AND UPPER(msi.ORGANIZATION_CODE) LIKE '%TSE%'
      AND md.inventory_item_id           <> md.using_assembly_item_id
      AND NOT EXISTS
      (
        SELECT
          1
        FROM
          msc_system_items msi1
        WHERE
          1                          =1
          AND msi1.inventory_item_id = msi.inventory_item_id
          AND msi1.plan_id IN (:P_PLAN_NAME)
          -- AND md1.organization_id = 25001
          AND UPPER(msi1.ORGANIZATION_CODE) LIKE '%TIE%'
      ) -- TSE
    GROUP BY
      md.inventory_item_id
    , md.organization_id
    , item_name
  )
, TIE_PO_Line_DOWN_DATE AS
  (
    SELECT
      /*+ MATERIALIZE */
      MIN(ms.new_schedule_date)+5 TIE_PO_LDD
    , md.inventory_item_id
    , msi1.organization_ID
    , msi1.item_name
    FROM
      msc_demands      md
    , msc_system_items msi1
    , msc_supplies     ms
    WHERE
      1=1
      AND md.plan_id IN (:P_PLAN_NAME)
      AND msi1.buyer_name        IS NOT NULL
      AND msi1.inventory_item_id           = md.inventory_item_id
      AND msi1.plan_id                     = md.plan_id
      AND msi1.organization_id             = md.organization_id
      AND msi1.inventory_item_id           = ms.inventory_item_id
      AND msi1.plan_id                     = ms.plan_id
      AND msi1.organization_id             = ms.organization_id
      AND ms.order_type                    = 5
      AND UPPER(msi1.ORGANIZATION_CODE) LIKE '%TSE%'
      AND md.inventory_item_id             = md.using_assembly_item_id
    GROUP BY
      md.inventory_item_id
    , msi1.organization_ID
    , msi1.item_name
  )
, TIE_Line_DOWN_DATE AS
  (
    SELECT
      /*+ MATERIALIZE */
      MIN(ms.new_schedule_date) TIE_LDD
    , msi1.inventory_item_id
    , msi1.organization_ID
    , msi1.item_name
    FROM
      -- msc_demands      md
      msc_system_items msi1
    , msc_supplies     ms
    WHERE
      1=1
      AND MS.plan_id IN (:P_PLAN_NAME)
      AND msi1.buyer_name IS NOT NULL
      -- AND msi1.inventory_item_id = md.inventory_item_id
      -- AND msi1.plan_id           = md.plan_id
      -- AND msi1.organization_id   = md.organization_id
      AND msi1.inventory_item_id           = ms.inventory_item_id
      AND msi1.plan_id                     = ms.plan_id
      AND msi1.organization_id             = ms.organization_id
      AND ms.order_type                    = 5
      AND UPPER(msi1.ORGANIZATION_CODE) LIKE '%TIE%'
    GROUP BY
      msi1.inventory_item_id
    , msi1.organization_ID
    , msi1.item_name
  )
, TSE_Line_DOWN_DATE AS
  (
    SELECT
      /*+ MATERIALIZE */
      MIN(demand_date) TSE_LDD
    , md.inventory_item_id
    , md.organization_id
    , item_name
    FROM
      msc_full_pegging md
    , msc_system_items msi
      -- , msc_supplies     ms
    WHERE
      1=1
      AND md.plan_id IN (:P_PLAN_NAME)
      AND buyer_name            IS NOT NULL
      AND msi.inventory_item_id           = md.inventory_item_id
      AND msi.plan_id                     = md.plan_id
      AND msi.organization_id             = md.organization_id
      AND md.supply_type                  = 1
      AND UPPER(msi.ORGANIZATION_CODE) LIKE '%TSE%'
      AND NOT EXISTS
      (
        SELECT
          1
        FROM
          msc_system_items msi1
        WHERE
          1                          =1
          AND msi1.inventory_item_id = msi.inventory_item_id
          AND msi1.plan_id IN (:P_PLAN_NAME)
          AND UPPER(msi1.ORGANIZATION_CODE) LIKE '%TIE%'
      ) -- TSE
    GROUP BY
      md.inventory_item_id
    , md.organization_id
    , item_name
  )
, TIE_MO_Order AS
  (
    SELECT distinct
                                                                                                                                              md.inventory_item_id
    , listagg(WIP_ENTITY_NAME,',' ON OVERFLOW TRUNCATE '~~~') within GROUP (ORDER BY inventory_item_id) OVER (PARTITION BY inventory_item_id) WIP_ENTITY_NAME
    FROM
      msc_demands            md
    , msc_plan_organizations MPO
    WHERE
      1                                   =1
      AND md.plan_id                      = (:P_PLAN_NAME)
      AND MPO.organization_id             = md.organization_id
      AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TIE%'
      AND MPO.plan_id                     = md.plan_id
      -- GROUP BY
      -- md.inventory_item_id
  )
, TSE_MO_Order AS
  (
    SELECT distinct
                                                                                                                                             md.inventory_item_id
    , listagg(WIP_ENTITY_NAME,',' ON OVERFLOW TRUNCATE '~~~') within GROUP (ORDER BY inventory_item_id) OVER (PARTITION BY inventory_item_id)WIP_ENTITY_NAME
    FROM
      msc_demands            md
    , msc_plan_organizations MPO
    WHERE
      1                                   =1
      AND md.plan_id                      = (:P_PLAN_NAME)
      AND MPO.organization_id             = md.organization_id
      AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TSE%'
      AND MPO.plan_id                     = md.plan_id
      -- GROUP BY
      -- md.inventory_item_id
  )
, Affected_item_TIE as
  (
    SELECT distinct
      listagg(item_name,',' ON OVERFLOW TRUNCATE '~~~') within GROUP (ORDER BY item_name) OVER (PARTITION BY inventory_item_id) affected_items_tie
    , inventory_item_id
    FROM
      (
        SELECT
          item_name
        , mfp2.inventory_item_id
        FROM
          msc_full_pegging mfp1
        , -- parent table
          msc_full_pegging mfp2
        , -- child table
          msc_system_items       msi
        , msc_catalog_categories mcc
        , msc_item_categories    mic
        WHERE
          1                            =1
          AND mfp1.plan_id             = mfp2.plan_id
          AND mfp1.organization_id     = mfp2.organization_id
          AND msi.inventory_item_id    = mfp1.inventory_item_id
          AND msi.organization_id      = mfp1.organization_id
          AND msi.plan_id              = mfp1.plan_id
          AND msi.inventory_item_id    = mic.inventory_item_id
          AND msi.organization_id      = mic.organization_id
          AND mcc.category_id          = mic.category_id
          AND mic.organization_id      = mfp1.organization_id
          AND msi.organization_id      = mfp2.organization_id
          AND msi.plan_id              = mfp2.plan_id
          AND mfp1.pegging_id          = mfp2.prev_pegging_id
          AND mfp2.plan_id             = (:p_plan_name)
          AND mcc.category_name     LIKE '%TIE%'
          and msi.organization_code LIKE '%TIE%'
        GROUP BY
          item_name
        , mfp2.inventory_item_id
      )
      -- group by
      -- inventory_item_id
  )
, Affected_item_TSE as
  (
    SELECT
      listagg(item_name,',' ON OVERFLOW TRUNCATE '~~~') within GROUP (ORDER BY item_name) OVER (PARTITION BY inventory_item_id) affected_items_TSE
    , inventory_item_id
    FROM
      (
        SELECT
          item_name
        , mfp2.inventory_item_id
        FROM
          msc_full_pegging mfp1
        , -- parent table
          msc_full_pegging mfp2
        , -- child table
          msc_system_items       msi
        , msc_catalog_categories mcc
        , msc_item_categories    mic
        WHERE
          1                            =1
          AND mfp1.plan_id             = mfp2.plan_id
          AND mfp1.organization_id     = mfp2.organization_id
          AND msi.inventory_item_id    = mfp1.inventory_item_id
          AND msi.organization_id      = mfp1.organization_id
          AND msi.plan_id              = mfp1.plan_id
          AND msi.inventory_item_id    = mic.inventory_item_id
          AND msi.organization_id      = mic.organization_id
          AND mcc.category_id          = mic.category_id
          AND mic.organization_id      = mfp1.organization_id
          AND msi.organization_id      = mfp2.organization_id
          AND msi.plan_id              = mfp2.plan_id
          AND mfp1.pegging_id          = mfp2.prev_pegging_id
          AND mfp2.plan_id             = (:p_plan_name)
          AND mcc.category_name     LIKE '%TSE%'
          and msi.organization_code LIKE '%TSE%'
        GROUP BY
          item_name
        , mfp2.inventory_item_id
      )
      -- group by
      -- inventory_item_id
  )
SELECT
  c.*
FROM
  (
    SELECT
      B.*
    , to_number(bal     -req1)                                                                                                                                                                                                                                                                                                                                                                                                        Bal1
    , to_number(Bal_W_PO-req1+DBK1)                                                                                                                                                                                                                                                                                                                                                                                                   Bal_WPO1
    , to_number(bal     -(Req1+Req2))                                                                                                                                                                                                                                                                                                                                                                                                 Bal2
    , to_number(Bal_W_PO-(Req1+Req2)+(DBK1+DBK2))                                                                                                                                                                                                                                                                                                                                                                                     Bal_WPO2
    , to_number(bal     -(Req1+Req2+Req3))                                                                                                                                                                                                                                                                                                                                                                                            Bal3
    , to_number(Bal_W_PO-(Req1+Req2+Req3)+(DBK1+DBK2+DBK3))                                                                                                                                                                                                                                                                                                                                                                           Bal_WPO3
    , to_number(bal     -(Req1+Req2+Req3+Req4))                                                                                                                                                                                                                                                                                                                                                                                       Bal4
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4)+(DBK1+DBK2+DBK3+DBK4))                                                                                                                                                                                                                                                                                                                                                                 Bal_WPO4
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5))                                                                                                                                                                                                                                                                                                                                                                                  Bal5
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5)+(DBK1+DBK2+DBK3+DBK4+DBK5))                                                                                                                                                                                                                                                                                                                                                       Bal_WPO5
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6))                                                                                                                                                                                                                                                                                                                                                                             Bal6
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6))                                                                                                                                                                                                                                                                                                                                             Bal_WPO6
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7))                                                                                                                                                                                                                                                                                                                                                                        Bal7
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7))                                                                                                                                                                                                                                                                                                                                   Bal_WPO7
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8))                                                                                                                                                                                                                                                                                                                                                                   Bal_WPO8
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8))                                                                                                                                                                                                                                                                                                                         Bal8
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9))                                                                                                                                                                                                                                                                                                                                                              Bal9
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9))                                                                                                                                                                                                                                                                                                               Bal_WPO9
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10))                                                                                                                                                                                                                                                                                                                                                        Bal10
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10))                                                                                                                                                                                                                                                                                                   Bal_WPO10
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11))                                                                                                                                                                                                                                                                                                                                                  Bal11
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11))                                                                                                                                                                                                                                                                                       Bal_WPO11
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12))                                                                                                                                                                                                                                                                                                                                            Bal12
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12))                                                                                                                                                                                                                                                                           Bal_WPO12
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13))                                                                                                                                                                                                                                                                                                                                      Bal13
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13))                                                                                                                                                                                                                                                               Bal_WPO13
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14))                                                                                                                                                                                                                                                                                                                                Bal14
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14))                                                                                                                                                                                                                                                   Bal_WPO14
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15))                                                                                                                                                                                                                                                                                                                          Bal15
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15))                                                                                                                                                                                                                                       Bal_WPO15
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16))                                                                                                                                                                                                                                                                                                                    Bal16
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16))                                                                                                                                                                                                                           Bal_WPO16
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17))                                                                                                                                                                                                                                                                                                              Bal17
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17))                                                                                                                                                                                                               Bal_WPO17
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18))                                                                                                                                                                                                                                                                                                        Bal18
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18))                                                                                                                                                                                                   Bal_WPO18
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19))                                                                                                                                                                                                                                                                                                  Bal_WPO19
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19))                                                                                                                                                                                       Bal19
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20))                                                                                                                                                                                                                                                                                            Bal20
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20))                                                                                                                                                                           Bal_WPO20
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1))                                                                                                                                                                                                                                                              Balw1
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1))                                                                                                               Bal_WPOW1
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2))                                                                                                                                                                                                                                                        Balw2
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1+DWBK2))                                                                                                   Bal_WPOW2
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3))                                                                                                                                                                                                                                                  Balw3
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1+DWBK2+DWBK3))                                                                                       Bal_WPOW3
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4))                                                                                                                                                                                                                                            Balw4
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1+DWBK2+DWBK3+DWBK4))                                                                           Bal_WPOW4
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5))                                                                                                                                                                                                                                      Balw5
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1+DWBK2+DWBK3+DWBK4+DWBK5))                                                               Bal_WPOW5
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6))                                                                                                                                                                                                                                Balw6
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1+DWBK2+DWBK3+DWBK4+DWBK5+DWBK6))                                                   Bal_WPOW6
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6+Reqw7))                                                                                                                                                                                                                          Balw7
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6+Reqw7)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1+DWBK2+DWBK3+DWBK4+DWBK5+DWBK6+DWBK7))                                       Bal_WPOW7
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6+Reqw7+Reqw8))                                                                                                                                                                                                                    Balw8
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6+Reqw7+Reqw8)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1+DWBK2+DWBK3+DWBK4+DWBK5+DWBK6+DWBK7+DWBK8))                           Bal_WPOW8
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6+Reqw7+Reqw8+Reqw9))                                                                                                                                                                                                              Balw9
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6+Reqw7+Reqw8+Reqw9)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1+DWBK2+DWBK3+DWBK4+DWBK5+DWBK6+DWBK7+DWBK8+DWBK9))               Bal_WPOW9
    , to_number(bal     -(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6+Reqw7+Reqw8+Reqw9+Reqw10))                                                                                                                                                                                                       Balw10
    , to_number(Bal_W_PO-(Req1+Req2+Req3+Req4+Req5+Req6+Req7+Req8+Req9+Req10+Req11+Req12+Req13+Req14+Req15+Req16+Req17+Req18+Req19+Req20+Req21+Req22+Req23+Req24+Reqw1+Reqw2+Reqw3+Reqw4+Reqw5+Reqw6+Reqw7+Reqw8+Reqw9+Reqw10)+(DBK1+DBK2+DBK3+DBK4+DBK5+DBK6+DBK7+DBK8+DBK9+DBK10+DBK11+DBK12+DBK13+DBK14+DBK15+DBK16+DBK17+DBK18+DBK19+DBK20+DBK21+DBK22+DBK23+DBK24+DWBK1+DWBK2+DWBK3+DWBK4+DWBK5+DWBK6+DWBK7+DWBK8+DWBK9+DWBK10)) Bal_WPOW10
    FROM
      (
        SELECT
          A.*
        , to_number(NVL(A.ibk1 ,0)  +NVL(A.sbk1 ,0))  Req1
        , to_number(NVL(A.ibk2 ,0)  +NVL(A.sbk2 ,0))  Req2
        , to_number(NVL(A.ibk3 ,0)  +NVL(A.sbk3 ,0))  Req3
        , to_number(NVL(A.ibk4 ,0)  +NVL(A.sbk4 ,0))  Req4
        , to_number(NVL(A.ibk5 ,0)  +NVL(A.sbk5 ,0))  Req5
        , to_number(NVL(A.ibk6 ,0)  +NVL(A.sbk6 ,0))  Req6
        , to_number(NVL(A.ibk7 ,0)  +NVL(A.sbk7 ,0))  Req7
        , to_number(NVL(A.ibk8 ,0)  +NVL(A.sbk8 ,0))  Req8
        , to_number(NVL(A.ibk9 ,0)  +NVL(A.sbk9 ,0))  Req9
        , to_number(NVL(A.ibk10,0)  +NVL(A.sbk10,0))  Req10
        , to_number(NVL(A.ibk11,0)  +NVL(A.sbk11,0))  Req11
        , to_number(NVL(A.ibk12,0)  +NVL(A.sbk12,0))  Req12
        , to_number(NVL(A.ibk13,0)  +NVL(A.sbk13,0))  Req13
        , to_number(NVL(A.ibk14,0)  +NVL(A.sbk14,0))  Req14
        , to_number(NVL(A.ibk15,0)  +NVL(A.sbk15,0))  Req15
        , to_number(NVL(A.ibk16,0)  +NVL(A.sbk16,0))  Req16
        , to_number(NVL(A.ibk17,0)  +NVL(A.sbk17,0))  Req17
        , to_number(NVL(A.ibk18,0)  +NVL(A.sbk18,0))  Req18
        , to_number(NVL(A.ibk19,0)  +NVL(A.sbk19,0))  Req19
        , to_number(NVL(A.ibk20,0)  +NVL(A.sbk20,0))  Req20
        , to_number(NVL(A.ibk21,0)  +NVL(A.sbk21,0))  Req21
        , to_number(NVL(A.ibk22,0)  +NVL(A.sbk22,0))  Req22
        , to_number(NVL(A.ibk23,0)  +NVL(A.sbk23,0))  Req23
        , to_number(NVL(A.ibk24,0)  +NVL(A.sbk24,0))  Req24
        , to_number(NVL(A.iwbk1,0)  +NVL(A.Swbk1,0))  Reqw1
        , to_number(NVL(A.iwbk2,0)  +NVL(A.Swbk2,0))  Reqw2
        , to_number(NVL(A.iwbk3,0)  +NVL(A.Swbk3,0))  Reqw3
        , to_number(NVL(A.iwbk4,0)  +NVL(A.Swbk4,0))  Reqw4
        , to_number(NVL(A.iwbk5,0)  +NVL(A.Swbk5,0))  Reqw5
        , to_number(NVL(A.iwbk6,0)  +NVL(A.Swbk6,0))  Reqw6
        , to_number(NVL(A.iwbk7,0)  +NVL(A.Swbk7,0))  Reqw7
        , to_number(NVL(A.iwbk8,0)  +NVL(A.Swbk8,0))  Reqw8
        , to_number(NVL(A.iwbk9,0)  +NVL(A.Swbk9,0))  Reqw9
        , to_number(NVL(A.iwbk10,0) +NVL(A.Swbk10,0)) Reqw10
          -- , to_number(NVL(A.TIE_STORE_OH,0)+NVL(A.TIE_STORE_BF,0))
        , to_number(NVL(A.TIE_STORE_OH,0)+NVL(A.TIE_STORE_BF,0)+NVL(A.TSE_STORE_OH,0)+NVL(A.TSE_STORE_BF,0))                                                                                                                                    QTY_OH
        , to_number(NVL(A.TIE_STORE_OH,0)+NVL(A.TIE_STORE_BF,0)+NVL(A.TSE_STORE_OH,0)+NVL(A.TSE_STORE_BF,0) + NVL(TSE_IN_TRANSIST,0)+NVL(TIE_IN_TRANSIST,0)+NVL(TSE_IN_RECEIVING,0)+NVL(TIE_IN_RECEIVING,0)- NVL(EXPIRED_QTY,0) )               Bal
        , to_number(NVL(A.TIE_STORE_OH,0)+NVL(A.TIE_STORE_BF,0)+NVL(A.TSE_STORE_OH,0)+NVL(A.TSE_STORE_BF,0) +NVL(TSE_IN_TRANSIST,0)+NVL(TIE_IN_TRANSIST,0)+NVL(TSE_IN_RECEIVING,0)+NVL(TIE_IN_RECEIVING,0)- NVL(EXPIRED_QTY,0)+NVL(DEL_QTY,0) ) Bal_W_PO
          -- +nvl(TSE_IN_TRANSIST,0)+nvl(TIE_IN_TRANSIST,0)+nvl(TSE_IN_RECEIVING,0)+nvl(TIE_IN_RECEIVING,0)
        FROM
          (
            SELECT
              MSI.ITEM_NAME              AS PARTS_NO
            , NULL                       AS PERIOD
            , MSI.DESCRIPTION            AS DESCRIPTION
            , MSI.FULL_LEAD_TIME         AS LT
            , msi.BUYER_NAME             AS BUYER
            , msi.GLOBAL_ATTRIBUTE_CHAR4 AS BGA_STATUS
            , msi.GLOBAL_ATTRIBUTE_CHAR1 AS ROHS_Status
            , (
                SELECT
                  SUBSTR(PARTNER_NUMBER,INSTR(PARTNER_NUMBER,'-',1,1)+1)
                FROM
                  msc_item_sourcing           mic
                , msc_global_trading_partners mtp
                WHERE
                  1                         =1
                  AND mic.inventory_item_id = MSI.inventory_item_id
                  AND mic.plan_id           = MSI.plan_id
                  AND mic.supplier_id       = mtp.tp_id
                  and mtp.PARTNER_TYPE      =1
                  AND rownum                =1
              )
              AS VENDOR
            , (
                SELECT
                  SUBSTR(PARTNER_NUMBER,1,INSTR(PARTNER_NUMBER,'-',1,1)-1)
                  -- first part
                FROM
                  msc_item_sourcing           mic
                , msc_global_trading_partners mtp
                WHERE
                  1                         =1
                  AND mic.inventory_item_id = MSI.inventory_item_id
                  AND mic.plan_id           = MSI.plan_id
                  AND mic.supplier_id       = mtp.tp_id
                  AND rownum                =1
              )
                                                         AS TORICO_VENDOR
            , TO_CHAR(TSE_LINE.TSE_LDD,'dd-mm-yy')       AS TSE_LDD
            , TO_CHAR(TIE_LINE.TIE_LDD,'dd-mm-yy')       AS TIE_LDD
            , TO_CHAR(TSE_PO_LINE.TSE_PO_LDD,'dd-mm-yy') AS TSE_PO_LDD
            , TO_CHAR(TIE_PO_LINE.TIE_PO_LDD,'dd-mm-yy') AS TIE_PO_LDD
            , NULL                                       AS PIPELINE
            , to_number(MINIMUM_ORDER_QUANTITY)          AS MIN_QTY
            , to_number(MAXIMUM_ORDER_QUANTITY)          AS MAX_QTY
            , (
                SELECT
                  safety_stock_quantity SAFETY
                FROM
                  (
                    SELECT
                      to_number(SAFETY_STOCK_QUANTITY) SAFETY_STOCK_QUANTITY
                    , period_start_date
                    FROM
                      MSC_SAFETY_STOCK_TXNS mss
                    WHERE
                      mss.INVENTORY_ITEM_ID   = MSI.INVENTORY_ITEM_ID
                      AND mss.ORGANIZATION_ID = MSI.ORGANIZATION_ID
                    ORDER BY
                      period_start_date DESC
                  )
                WHERE
                  1          =1
                  AND rownum = 1
              )
                                         AS SAFETY
            , msi.GLOBAL_ATTRIBUTE_CHAR2 AS MANUFACTURER
            , NULL                       AS SCHEDULER_TSE
            , NULL                       AS SCHEDULER_TIE
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) TSE_IN_TRANSIST
                FROM
                  MSC_SUPPLIES           ms1
                , msc_plan_organizations MPO
                WHERE
                  ms1.ORDER_TYPE                      =11
                  AND mpo.PLAN_ID                     = MS1.plan_id
                  AND msi.INVENTORY_ITEM_ID           = MS1.INVENTORY_ITEM_ID
                  AND mpo.ORGANIZATION_id             = MS1.ORGANIZATION_id
                  AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TSE%'
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
              )
              AS TSE_IN_TRANSIST
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) TSE_IN_RECEIVING
                FROM
                  MSC_SUPPLIES           ms1
                , msc_plan_organizations MPO
                WHERE
                  ms1.ORDER_TYPE                      = 8
                  AND mpo.PLAN_ID                     = MS1.plan_id
                  AND msi.INVENTORY_ITEM_ID           = MS1.INVENTORY_ITEM_ID
                  AND mpo.ORGANIZATION_id             = MS1.ORGANIZATION_id
                  AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TSE%'
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
              )
              AS TSE_IN_RECEIVING
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) TIE_IN_TRANSIST
                FROM
                  MSC_SUPPLIES           ms1
                , msc_plan_organizations MPO
                WHERE
                  ms1.ORDER_TYPE            = 11
                  AND mpo.PLAN_ID           = MS1.plan_id
                  AND msi.INVENTORY_ITEM_ID = MS1.INVENTORY_ITEM_ID
                  AND mpo.ORGANIZATION_id   =ms1.ORGANIZATION_id
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
                  AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TIE%'
              )
              AS TIE_IN_TRANSIST
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) TIE_IN_RECEIVING
                FROM
                  MSC_SUPPLIES           ms1
                , msc_plan_organizations MPO
                WHERE
                  ms1.ORDER_TYPE            = 8
                  AND mpo.PLAN_ID           = MS1.plan_id
                  AND msi.INVENTORY_ITEM_ID = MS1.INVENTORY_ITEM_ID
                  AND mpo.ORGANIZATION_id   =ms1.ORGANIZATION_id
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
                  AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TIE%'
              )
              AS TIE_IN_RECEIVING
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) TSE_STORE_OH
                FROM
                  MSC_SUPPLIES           ms1
                , msc_plan_organizations MPO
                WHERE
                  ms1.ORDER_TYPE                      =18
                  AND mpo.PLAN_ID                     = MS1.plan_id
                  AND msi.INVENTORY_ITEM_ID           = MS1.INVENTORY_ITEM_ID
                  AND mpo.ORGANIZATION_id             = MS1.ORGANIZATION_id
                  AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TSE%'
                  AND ms1.SUBINVENTORY_CODE NOT IN ('BF_BULK'
                                                  ,'BF_MOULD'
                                                  ,'BF_PROD')
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
              )
              AS TSE_STORE_OH
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) TSE_STORE_BF
                FROM
                  MSC_SUPPLIES           ms1
                , msc_plan_organizations MPO
                WHERE
                  ms1.ORDER_TYPE            =18
                  AND msi.INVENTORY_ITEM_ID = MS1.INVENTORY_ITEM_ID
                  AND msi.ORGANIZATION_id   = ms1.ORGANIZATION_id
                  AND mpo.plan_id           = MS1.plan_id
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
                  AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TSE%'
                  AND ms1.SUBINVENTORY_CODE IN ('BF_BULK'
                                              ,'BF_MOULD'
                                              ,'BF_PROD')
              )
              AS TSE_STORE_BF
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) TIE_STORE_OH
                FROM
                  MSC_SUPPLIES           ms1
                , msc_plan_organizations MPO
                WHERE
                  ms1.ORDER_TYPE            = 18
                  AND mpo.PLAN_ID           = MS1.plan_id
                  AND msi.INVENTORY_ITEM_ID = MS1.INVENTORY_ITEM_ID
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
                  AND mpo.ORGANIZATION_id             =ms1.ORGANIZATION_id
                  AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TIE%'
                  AND ms1.SUBINVENTORY_CODE NOT IN ('BF_BULK'
                                                  ,'BF_MOULD'
                                                  ,'BF_PROD')
              )
              AS TIE_STORE_OH
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) TIE_STORE_BF
                FROM
                  MSC_SUPPLIES           ms1
                , msc_plan_organizations MPO
                WHERE
                  ms1.ORDER_TYPE            =18
                  AND mpo.plan_id           = MS1.plan_id
                  AND msi.INVENTORY_ITEM_ID = MS1.INVENTORY_ITEM_ID
                  AND MS1.PLAN_ID IN (:P_PLAN_NAME)
                  AND UPPER(mpo.ORGANIZATION_CODE) LIKE '%TIE%'
                  AND mpo.ORGANIZATION_id             =ms1.ORGANIZATION_id
                  AND ms1.SUBINVENTORY_CODE IN ('BF_BULK'
                                              ,'BF_MOULD'
                                              ,'BF_PROD')
              )
              AS TIE_STORE_BF
            , (
                SELECT
                  to_number(SUM(ms.EXPIRATION_QUANTITY)) EXPIRED_QTY
                FROM
                  MSC_SUPPLIES         MS
                , msc_plan_definitions mpd
                WHERE
                  1                        =1
                  AND MS.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
                  AND ms.PLAN_ID           = MSI.PLAN_ID
                  -- AND MS.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
                  AND ms.order_type             =18
                  AND TRUNC(ms.expiration_date) < TRUNC(mpd.plan_start_date)
                  AND mpd.PLAN_ID               = MSI.PLAN_ID
                  AND mpd.plan_id               = (:p_plan_name)
                  -- AND rownum               =1
              )
                   AS EXPIRED_QTY
            , NULL AS REQ
              -- , NULL AS BAL_W_PO
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) DEL_QTY
                FROM
                  MSC_SUPPLIES ms
                WHERE
                  1                           =1
                  AND MS.INVENTORY_ITEM_ID    = MSI.INVENTORY_ITEM_ID
                  AND ms.PLAN_ID              = MSI.PLAN_ID
                  AND ms.ORGANIZATION_ID      = MSI.ORGANIZATION_ID
                  AND ms.ORDER_TYPE           = 1
                  AND rownum                  = 1
                  AND TRUNC(ms.PROMISED_DATE) < TRUNC(mpd.plan_start_date)
              )
              AS DEL_QTY
            , MSI.ORGANIZATION_CODE
            , NULL TSE_Req_Past
            , NULL TIE_Req_Past
            , (
                SELECT
                  TO_CHAR(MAX(PROMISED_DATE), 'dd-Mon-YY', 'nls_date_language = American') DEL_DATE
                FROM
                  MSC_SUPPLIES ms
                WHERE
                  1                        =1
                  AND MS.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
                  AND ms.PLAN_ID           = MSI.PLAN_ID
                  AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
                  AND ms.ORDER_TYPE        = 1
                  AND rownum               = 1
                  AND TRUNC(PROMISED_DATE) < TRUNC(mpd.plan_start_date)
              )
              AS DEL_DATE
            , (
                SELECT
                  TO_CHAR(MAX(original_need_by_date), 'dd-Mon-YY', 'nls_date_language = American') DEL_WO_PROMISE_DATE
                FROM
                  MSC_SUPPLIES ms
                WHERE
                  1                        =1
                  AND MS.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
                  AND ms.PLAN_ID           = MSI.PLAN_ID
                  AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
                  AND ms.ORDER_TYPE        = 1
                  -- AND rownum               = 1
                  AND TRUNC(original_need_by_date) < TRUNC(mpd.plan_start_date)
                  AND PROMISED_DATE          IS NULL
              )
              AS DEL_WO_PROMISE_DATE
            , (
                SELECT
                  to_number(SUM(NEW_ORDER_QUANTITY)) DEL_QTY_WO_PROMISE_DATE
                FROM
                  MSC_SUPPLIES ms
                WHERE
                  1                        =1
                  AND MS.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
                  AND ms.PLAN_ID           = MSI.PLAN_ID
                  AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
                  AND ms.ORDER_TYPE        = 1
                  -- AND rownum               = 1
                  AND TRUNC(original_need_by_date) < TRUNC(mpd.plan_start_date)
                  AND ms.PROMISED_DATE       IS NULL
              )
              AS DEL_QTY_WO_PROMISE_DATE
            , MSI.ORGANIZATION_ID
            , MSI.INVENTORY_ITEM_ID
            , (
                SELECT
                  TO_CHAR(ms.new_schedule_date, 'dd-Mon-YY', 'nls_date_language = American') new_schedule_date
                FROM
                  MSC_SUPPLIES MS
                WHERE
                  1                        =1
                  AND MS.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
                  AND ms.PLAN_ID           = MSI.PLAN_ID
                  AND MS.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
                  -- and
                  AND ms.order_type =18
                  AND rownum        =1
              )
              new_schedule_date
            , MSI.PLAN_ID
            , TIE_Count.ibk1
            , TIE_Count.ibk2
            , TIE_Count.ibk3
            , TIE_Count.ibk4
            , TIE_Count.iBK5
            , TIE_Count.iBK6
            , TIE_Count.iBK7
            , TIE_Count.iBK8
            , TIE_Count.iBK9
            , TIE_Count.iBK10
            , TIE_Count.iBK11
            , TIE_Count.iBK12
            , TIE_Count.iBK13
            , TIE_Count.iBK14
            , TIE_Count.iBK15
            , TIE_Count.iBK16
            , TIE_Count.iBK17
            , TIE_Count.iBK18
            , TIE_Count.iBK19
            , TIE_Count.iBK20
            , TIE_Count.iBK21
            , TIE_Count.iBK22
            , TIE_Count.iBK23
            , TIE_Count.iBK24
              -- , TIE_Count.RSUM_IBK
            , TsE_Count.sbk1
            , TsE_Count.sbk2
            , TsE_Count.sbk3
            , TsE_Count.sbk4
            , TsE_Count.sBK5
            , TsE_Count.sBK6
            , TsE_Count.sBK7
            , TsE_Count.sBK8
            , TsE_Count.sBK9
            , TsE_Count.sBK10
            , TsE_Count.sBK11
            , TsE_Count.sBK12
            , TsE_Count.sBK13
            , TsE_Count.sBK14
            , TsE_Count.sBK15
            , TsE_Count.sBK16
            , TsE_Count.sBK17
            , TsE_Count.sBK18
            , TsE_Count.sBK19
            , TsE_Count.sBK20
            , TsE_Count.sBK21
            , TsE_Count.sBK22
            , TsE_Count.sBK23
            , TsE_Count.sBK24
              -- , TsE_Count.RSUM_sBK
            , del_qty.DBK1
            , del_qty.DBK2
            , del_qty.DBK3
            , del_qty.DBK4
            , del_qty.DBK5
            , del_qty.DBK6
            , del_qty.DBK7
            , del_qty.DBK8
            , del_qty.DBK9
            , del_qty.DBK10
            , del_qty.DBK11
            , del_qty.DBK12
            , del_qty.DBK13
            , del_qty.DBK14
            , del_qty.DBK15
            , del_qty.DBK16
            , del_qty.DBK17
            , del_qty.DBK18
            , del_qty.DBK19
            , del_qty.DBK20
            , del_qty.DBK21
            , del_qty.DBK22
            , del_qty.DBK23
            , del_qty.DBK24
            , del_qty.DBK_dt1
            , del_qty.DBK_dt2
            , del_qty.DBK_dt3
            , del_qty.DBK_dt4
            , del_qty.DBK_dt5
            , del_qty.DBK_dt6
            , del_qty.DBK_dt7
            , del_qty.DBK_dt8
            , del_qty.DBK_dt9
            , del_qty.DBK_dt10
            , del_qty.DBK_dt11
            , del_qty.DBK_dt12
            , del_qty.DBK_dt13
            , del_qty.DBK_dt14
            , del_qty.DBK_dt15
            , del_qty.DBK_dt16
            , del_qty.DBK_dt17
            , del_qty.DBK_dt18
            , del_qty.DBK_dt19
            , del_qty.DBK_dt20
            , del_qty.DBK_dt21
            , del_qty.DBK_dt22
            , del_qty.DBK_dt23
            , del_qty.DBK_dt24
            , dqwpd.DWBK1
            , dqwpd.DWBK2
            , dqwpd.DWBK3
            , dqwpd.DWBK4
            , dqwpd.DWBK5
            , dqwpd.DWBK6
            , dqwpd.DWBK7
            , dqwpd.DWBK8
            , dqwpd.DWBK9
            , dqwpd.DWBK10
            , dqwpd.DWBK11
            , dqwpd.DWBK12
            , dqwpd.DWBK13
            , dqwpd.DWBK14
            , dqwpd.DWBK15
            , dqwpd.DWBK16
            , dqwpd.DWBK17
            , dqwpd.DWBK18
            , dqwpd.DWBK19
            , dqwpd.DWBK20
            , dqwpd.DWBK21
            , dqwpd.DWBK22
            , dqwpd.DWBK23
            , dqwpd.DWBK24
            , dqwpd.DWBK_dt1
            , dqwpd.DWBK_dt2
            , dqwpd.DWBK_dt3
            , dqwpd.DWBK_dt4
            , dqwpd.DWBK_dt5
            , dqwpd.DWBK_dt6
            , dqwpd.DWBK_dt7
            , dqwpd.DWBK_dt8
            , dqwpd.DWBK_dt9
            , dqwpd.DWBK_dt10
            , dqwpd.DWBK_dt11
            , dqwpd.DWBK_dt12
            , dqwpd.DWBK_dt13
            , dqwpd.DWBK_dt14
            , dqwpd.DWBK_dt15
            , dqwpd.DWBK_dt16
            , dqwpd.DWBK_dt17
            , dqwpd.DWBK_dt18
            , dqwpd.DWBK_dt19
            , dqwpd.DWBK_dt20
            , dqwpd.DWBK_dt21
            , dqwpd.DWBK_dt22
            , dqwpd.DWBK_dt23
            , dqwpd.DWBK_dt24
            , TIE_Count_wk.iwbk1
            , TIE_Count_wk.iwbk2
            , TIE_Count_wk.iwbk3
            , TIE_Count_wk.iwbk4
            , TIE_Count_wk.iwBK5
            , TIE_Count_wk.iwBK6
            , TIE_Count_wk.iwBK7
            , TIE_Count_wk.iwBK8
            , TIE_Count_wk.iwBK9
            , TIE_Count_wk.iwBK10
            , TSE_Count_wk.Swbk1
            , TSE_Count_wk.Swbk2
            , TSE_Count_wk.Swbk3
            , TSE_Count_wk.Swbk4
            , TSE_Count_wk.SwBK5
            , TSE_Count_wk.SwBK6
            , TSE_Count_wk.SwBK7
            , TSE_Count_wk.SwBK8
            , TSE_Count_wk.SwBK9
            , TSE_Count_wk.SwBK10
            , Del_qty_WK.D_WK_BK1
            , Del_qty_WK.D_Wk_BK2
            , Del_qty_WK.D_Wk_BK3
            , Del_qty_WK.D_Wk_BK4
            , Del_qty_WK.D_Wk_BK5
            , Del_qty_WK.D_Wk_BK6
            , Del_qty_WK.D_Wk_BK7
            , Del_qty_WK.D_Wk_BK8
            , Del_qty_WK.D_Wk_BK9
            , Del_qty_WK.D_Wk_BK10
            , Del_qty_WK.D_WK_BK_dt1
            , Del_qty_WK.D_WK_BK_dt2
            , Del_qty_WK.D_WK_BK_dt3
            , Del_qty_WK.D_WK_BK_dt4
            , Del_qty_WK.D_WK_BK_dt5
            , Del_qty_WK.D_WK_BK_dt6
            , Del_qty_WK.D_WK_BK_dt7
            , Del_qty_WK.D_WK_BK_dt8
            , Del_qty_WK.D_WK_BK_dt9
            , Del_qty_WK.D_WK_BK_dt10
            , dqwpdwk.DW_wk_BK1
            , dqwpdwk.DW_wk_BK2
            , dqwpdwk.DW_wk_BK3
            , dqwpdwk.DW_wk_BK4
            , dqwpdwk.DW_wk_BK5
            , dqwpdwk.DW_wk_BK6
            , dqwpdwk.DW_wk_BK7
            , dqwpdwk.DW_wk_BK8
            , dqwpdwk.DW_wk_BK9
            , dqwpdwk.DW_wk_BK10
            , dqwpdwk.DW_wk_BK_dt1
            , dqwpdwk.DW_wk_BK_dt2
            , dqwpdwk.DW_wk_BK_dt3
            , dqwpdwk.DW_wk_BK_dt4
            , dqwpdwk.DW_wk_BK_dt5
            , dqwpdwk.DW_wk_BK_dt6
            , dqwpdwk.DW_wk_BK_dt7
            , dqwpdwk.DW_wk_BK_dt8
            , dqwpdwk.DW_wk_BK_dt9
            , dqwpdwk.DW_wk_BK_dt10
            , NULL AS Part_Status
              -- , listagg(Affected_item_TSE.affected_items_TSE,',' on overflow truncate) within GROUP (ORDER BY Affected_item_TSE.affected_items_TSE) OVER (PARTITION BY msi.inventory_item_id) TSE_Affected_Models
              -- , listagg(Affected_item_TIE.affected_items_TIE,',' on overflow truncate) within GROUP (ORDER BY Affected_item_TIE.affected_items_TIE) OVER (PARTITION BY msi.inventory_item_id) TIE_Affected_Models
            , Affected_item_TSE.affected_items_TSE AS TSE_Affected_Models
            , TSE_MO_Order.WIP_ENTITY_NAME         AS TSE_Affected_MOOrders
            , Affected_item_TIE.affected_items_TIE AS TIE_Affected_Models
            , TIE_MO_Order.WIP_ENTITY_NAME         AS TIE_Affected_MOOrders
            FROM
              MSC_SYSTEM_ITEMS     MSI
            , msc_plan_definitions mpd
            , TIE_Count
            , tse_count
            , Del_qty
            , Del_qty_Without_PR_DT dqwpd
            , TIE_Count_wk
            , TSE_Count_wk
            , Del_qty_WK
            , Del_qty_Without_PR_DT_wk dqwpdwk
            , TSE_PO_Line_DOWN_DATE    TSE_PO_Line
            , TIE_PO_Line_DOWN_DATE    TIE_PO_Line
            , TIE_Line_DOWN_DATE       TIE_LINE
            , TSE_Line_DOWN_DATE       TSE_LINE
            , TIE_MO_Order
            , TSE_MO_Order
            , Affected_item_TIE
            , Affected_item_TSE
            WHERE
              1=1
              AND MSI.PLAN_ID IN (:P_PLAN_NAME)
              AND MPD.PLAN_ID = MSI.PLAN_ID
              AND
              (
                decode (instr(BUYER_NAME,',',1)
                        , 0, BUYER_NAME
                        , SUBSTR(BUYER_NAME,1,instr(BUYER_NAME,',', 1)-1)) IN (:P_Buyer)
                OR COALESCE(:P_Buyer, NULL) IS NULL
              )
              -- AND TIE_Count.ORGANIZATION_ID (+)     = MSI.ORGANIZATION_ID
              AND TIE_Count.INVENTORY_ITEM_ID (+)   = MSI.INVENTORY_ITEM_ID
              AND TsE_Count.ORGANIZATION_ID(+)      = MSI.ORGANIZATION_ID
              AND TsE_Count.INVENTORY_ITEM_ID(+)    = MSI.INVENTORY_ITEM_ID
              AND Del_qty.INVENTORY_ITEM_ID(+)      = MSI.INVENTORY_ITEM_ID
              AND Del_qty.ORGANIZATION_ID(+)        = MSI.ORGANIZATION_ID
              AND dqwpd.INVENTORY_ITEM_ID(+)        = MSI.INVENTORY_ITEM_ID
              AND dqwpd.ORGANIZATION_ID(+)          = MSI.ORGANIZATION_ID
              AND TIE_Count_wk.INVENTORY_ITEM_ID(+) = MSI.INVENTORY_ITEM_ID
              -- AND TIE_Count_wk.ORGANIZATION_ID(+)   = MSI.ORGANIZATION_ID
              AND TSE_Count_wk.INVENTORY_ITEM_ID(+) = MSI.INVENTORY_ITEM_ID
              AND TSE_Count_wk.ORGANIZATION_ID(+)   = MSI.ORGANIZATION_ID
              AND Del_qty_WK.INVENTORY_ITEM_ID(+)   = MSI.INVENTORY_ITEM_ID
              AND Del_qty_WK.ORGANIZATION_ID(+)     = MSI.ORGANIZATION_ID
              AND dqwpdwk.INVENTORY_ITEM_ID(+)      = MSI.INVENTORY_ITEM_ID
              AND dqwpdwk.ORGANIZATION_ID(+)        = MSI.ORGANIZATION_ID
              AND TSE_PO_LINE.INVENTORY_ITEM_ID (+) = MSI.INVENTORY_ITEM_ID
              AND TSE_PO_LINE.ORGANIZATION_ID (+)   = MSI.ORGANIZATION_ID
              AND TIE_PO_LINE.INVENTORY_ITEM_ID (+) = MSI.INVENTORY_ITEM_ID
              -- AND TIE_PO_LINE.ORGANIZATION_ID (+)         = MSI.ORGANIZATION_ID
              AND TIE_LINE.INVENTORY_ITEM_ID (+) = MSI.INVENTORY_ITEM_ID
              -- AND TIE_LINE.ORGANIZATION_ID (+)            = MSI.ORGANIZATION_ID
              AND TSE_LINE.INVENTORY_ITEM_ID (+)          = MSI.INVENTORY_ITEM_ID
              AND TSE_LINE.ORGANIZATION_ID (+)            = MSI.ORGANIZATION_ID
              AND TIE_MO_ORDER.INVENTORY_ITEM_ID (+)      = MSI.INVENTORY_ITEM_ID
              AND TSE_MO_ORDER.INVENTORY_ITEM_ID (+)      = MSI.INVENTORY_ITEM_ID
              AND Affected_item_TIE.INVENTORY_ITEM_ID (+) = MSI.INVENTORY_ITEM_ID
              AND Affected_item_TSE.INVENTORY_ITEM_ID (+) = MSI.INVENTORY_ITEM_ID
              -- AND MSI.ITEM_NAME IN ('00000079F2218'
              -- ,'00000008G4971')
              -- AND msi.ITEM_NAME= '000000000MC62'
            ORDER BY
              MSI.INVENTORY_ITEM_ID
          )
          A
        WHERE
          BUYER IS NOT NULL
          AND
          (
            A.VENDOR IN (:P_VENDOR)
            OR COALESCE(:P_VENDOR, NULL) IS NULL
          )
      )
      B
    WHERE
      b.ORGANIZATION_CODE LIKE '%TSE%'
      -- and b.INVENTORY_ITEM_ID= 36286
      -- AND rownum < 10
  )
  c