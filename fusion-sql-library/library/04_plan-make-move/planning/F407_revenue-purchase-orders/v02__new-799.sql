-- ============================================================
-- REPORT  : Revenue Purchase Orders (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_CALENDARS, MSC_CATALOG_CATEGORIES, MSC_DEMANDS, MSC_FULL_PEGGING, MSC_GLOBAL_TRADING_PARTNERS, MSC_ITEM_CATEGORIES, MSC_ITEM_SOURCING, MSC_PLAN_DEFINITIONS, MSC_PLAN_ORGANIZATIONS, MSC_SAFETY_STOCK_TXNS, MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : :CRITICAL_ITEM, :P_BUYER, :P_MODEL, :P_PLAN_NAME, :P_VENDOR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 799.sql (last saved 2025-07-28)
-- FAMILY  : F407 (variant)
-- TAGS    : revenue, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--select count(*) from ( --648
WITH input_date AS
  (
    SELECT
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
      -- AND mcw.calendar_code = 11002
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
          plan_start_date + rownum-1 AS d
        FROM
          input_date
        WHERE
          1                 =1
          CONNECT BY level <=
          (
            SELECT
              TRUNC(wk_dates.wk_strt_date) wk_strt_date
            FROM
              wk_dates
            WHERE
              rownum=1
          )
          - TRUNC(plan_start_date)
      )
    WHERE
      TO_CHAR(d,'DY') NOT IN ('6'
                            ,'7')
  )
, DE_Count AS
  (
    SELECT
      -- ORGANIZATION_ID
      inventory_item_id
    , SUM(Dbk1)  Dbk1
    , SUM(Dbk2)  Dbk2
    , SUM(Dbk3)  Dbk3
    , SUM(Dbk4)  Dbk4
    , SUM(DBK5)  DBK5
    , SUM(DBK6)  DBK6
    , SUM(DBK7)  DBK7
    , SUM(DBK8)  DBK8
    , SUM(DBK9)  DBK9
    , SUM(DBK10) DBK10
    , SUM(DBK11) DBK11
    , SUM(DBK12) DBK12
    , SUM(DBK13) DBK13
    , SUM(DBK14) DBK14
    , SUM(DBK15) DBK15
    , SUM(DBK16) DBK16
    , SUM(DBK17) DBK17
    , SUM(DBK18) DBK18
    , SUM(DBK19) DBK19
    , SUM(DBK20) DBK20
    , SUM(DBK21) DBK21
    , SUM(DBK22) DBK22
    , SUM(DBK23) DBK23
    , SUM(DBK24) DBK24
    FROM
      (
        SELECT
          ORGANIZATION_ID
        , inventory_item_id
        , to_number(SUM(Dbk1))  Dbk1
        , to_number(SUM(Dbk2))  Dbk2
        , to_number(SUM(Dbk3))  Dbk3
        , to_number(SUM(Dbk4))  Dbk4
        , to_number(SUM(DBK5))  DBK5
        , to_number(SUM(DBK6))  DBK6
        , to_number(SUM(DBK7))  DBK7
        , to_number(SUM(DBK8))  DBK8
        , to_number(SUM(DBK9))  DBK9
        , to_number(SUM(DBK10)) DBK10
        , to_number(SUM(DBK11)) DBK11
        , to_number(SUM(DBK12)) DBK12
        , to_number(SUM(DBK13)) DBK13
        , to_number(SUM(DBK14)) DBK14
        , to_number(SUM(DBK15)) DBK15
        , to_number(SUM(DBK16)) DBK16
        , to_number(SUM(DBK17)) DBK17
        , to_number(SUM(DBK18)) DBK18
        , to_number(SUM(DBK19)) DBK19
        , to_number(SUM(DBK20)) DBK20
        , to_number(SUM(DBK21)) DBK21
        , to_number(SUM(DBK22)) DBK22
        , to_number(SUM(DBK23)) DBK23
        , to_number(SUM(DBK24)) DBK24
        FROM
          (
            SELECT
              mfp2.allocated_quantity raw_qty
            , mfp2.ORGANIZATION_id
            , mfp2.inventory_item_id
            , CASE
                WHEN dates.id                  =1
                  AND TRUNC(mfp2.DEMAND_DATE) <= TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK1
            , CASE
                WHEN dates.id                 =2
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK2
            , CASE
                WHEN dates.id                 =3
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK3
            , CASE
                WHEN dates.id                 =4
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK4
            , CASE
                WHEN dates.id                 =5
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK5
            , CASE
                WHEN dates.id                 =6
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK6
            , CASE
                WHEN dates.id                 =7
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK7
            , CASE
                WHEN dates.id                 =8
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK8
            , CASE
                WHEN dates.id                 =9
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK9
            , CASE
                WHEN dates.id                 =10
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK10
            , CASE
                WHEN dates.id                 =11
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK11
            , CASE
                WHEN dates.id                 =12
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK12
            , CASE
                WHEN dates.id                 =13
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK13
            , CASE
                WHEN dates.id                 =14
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK14
            , CASE
                WHEN dates.id                 =15
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK15
            , CASE
                WHEN dates.id                 =16
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK16
            , CASE
                WHEN dates.id                 =17
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK17
            , CASE
                WHEN dates.id                 =18
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK18
            , CASE
                WHEN dates.id                 =19
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK19
            , CASE
                WHEN dates.id                 =20
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK20
            , CASE
                WHEN dates.id                 =21
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK21
            , CASE
                WHEN dates.id                 =22
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK22
            , CASE
                WHEN dates.id                 =23
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK23
            , CASE
                WHEN dates.id                 =24
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK24
              -- , to_char(md.USING_ASSEMBLY_DEMAND_DATE, 'YYYY-MM-DD') Demand_raw_date
              -- , SUM(md.USING_REQUIREMENT_QUANTITY) over (PARTITION BY md.plan_id, md.organization_id, md.inventory_item_id ORDER BY md. USING_ASSEMBLY_DEMAND_DATE range BETWEEN unbounded preceding AND CURRENT row) RSUM_DBK
            , dates.ID id
            FROM
              dates
            , msc_full_pegging       mfp2
            , msc_full_pegging       mfp1
            , msc_demands            md
            , msc_item_categories    mic
            , msc_catalog_categories mcc
            , msc_plan_definitions   mpd
            WHERE
              1                           =1
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              AND mpd.plan_id     IN (:P_PLAN_NAME)
              AND mcc.category_id IN
              (
                SELECT
                  category_id
                FROM
                  msc_catalog_categories
                WHERE
                  SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
              )
              AND mic.category_id = mcc.category_id
              AND mic.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND md.USING_ASSEMBLY_ITEM_ID = mic.inventory_item_id
              AND md.inventory_item_id      = md.USING_ASSEMBLY_ITEM_ID
              /*AND md.organization_id IN
              (
              SELECT
              mpo.organization_id
              FROM
              msc_plan_organizations mpo
              WHERE
              UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
              AND mpo.plan_id IN (:P_PLAN_NAME)
              )*/
              AND md.plan_id                 = mpd.plan_id --300000002968037
              AND mfp1.plan_id               = md.plan_id
              AND mfp1.prev_pegging_id IS NULL
              AND mfp1.demand_id             = md.demand_id
              AND mfp2.plan_id               = mfp1.plan_id
              AND mfp2.pegging_id           <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id        = mfp1.pegging_id
              AND mfp2.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+29
          )
        GROUP BY
          ORGANIZATION_ID
        , inventory_item_id
        union ALL
        --- mfp2.demand_id in (-1,-3)  TSE
        SELECT
          ORGANIZATION_ID
        , inventory_item_id
        , to_number(SUM(Dbk1))  Dbk1
        , to_number(SUM(Dbk2))  Dbk2
        , to_number(SUM(Dbk3))  Dbk3
        , to_number(SUM(Dbk4))  Dbk4
        , to_number(SUM(DBK5))  DBK5
        , to_number(SUM(DBK6))  DBK6
        , to_number(SUM(DBK7))  DBK7
        , to_number(SUM(DBK8))  DBK8
        , to_number(SUM(DBK9))  DBK9
        , to_number(SUM(DBK10)) DBK10
        , to_number(SUM(DBK11)) DBK11
        , to_number(SUM(DBK12)) DBK12
        , to_number(SUM(DBK13)) DBK13
        , to_number(SUM(DBK14)) DBK14
        , to_number(SUM(DBK15)) DBK15
        , to_number(SUM(DBK16)) DBK16
        , to_number(SUM(DBK17)) DBK17
        , to_number(SUM(DBK18)) DBK18
        , to_number(SUM(DBK19)) DBK19
        , to_number(SUM(DBK20)) DBK20
        , to_number(SUM(DBK21)) DBK21
        , to_number(SUM(DBK22)) DBK22
        , to_number(SUM(DBK23)) DBK23
        , to_number(SUM(DBK24)) DBK24
        FROM
          (
            SELECT
              mfp2.allocated_quantity raw_qty
            , mfp2.ORGANIZATION_id
            , mfp2.inventory_item_id
            , CASE
                WHEN dates.id                  =1
                  AND TRUNC(mfp2.DEMAND_DATE) <= TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK1
            , CASE
                WHEN dates.id                 =2
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK2
            , CASE
                WHEN dates.id                 =3
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK3
            , CASE
                WHEN dates.id                 =4
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK4
            , CASE
                WHEN dates.id                 =5
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK5
            , CASE
                WHEN dates.id                 =6
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK6
            , CASE
                WHEN dates.id                 =7
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK7
            , CASE
                WHEN dates.id                 =8
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK8
            , CASE
                WHEN dates.id                 =9
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK9
            , CASE
                WHEN dates.id                 =10
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK10
            , CASE
                WHEN dates.id                 =11
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK11
            , CASE
                WHEN dates.id                 =12
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK12
            , CASE
                WHEN dates.id                 =13
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK13
            , CASE
                WHEN dates.id                 =14
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK14
            , CASE
                WHEN dates.id                 =15
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK15
            , CASE
                WHEN dates.id                 =16
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK16
            , CASE
                WHEN dates.id                 =17
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK17
            , CASE
                WHEN dates.id                 =18
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK18
            , CASE
                WHEN dates.id                 =19
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK19
            , CASE
                WHEN dates.id                 =20
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK20
            , CASE
                WHEN dates.id                 =21
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK21
            , CASE
                WHEN dates.id                 =22
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK22
            , CASE
                WHEN dates.id                 =23
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK23
            , CASE
                WHEN dates.id                 =24
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK24
              -- , to_char(md.USING_ASSEMBLY_DEMAND_DATE, 'YYYY-MM-DD') Demand_raw_date
              -- , SUM(md.USING_REQUIREMENT_QUANTITY) over (PARTITION BY md.plan_id, md.organization_id, md.inventory_item_id ORDER BY md. USING_ASSEMBLY_DEMAND_DATE range BETWEEN unbounded preceding AND CURRENT row) RSUM_DBK
            , dates.ID id
            FROM
              dates
            , msc_full_pegging       mfp2
            , msc_full_pegging       mfp1
            , msc_demands            md
            , msc_item_categories    mic
            , msc_catalog_categories mcc
            , msc_plan_definitions   mpd
            WHERE
              1                           =1
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              AND mpd.plan_id     IN (:P_PLAN_NAME)
              AND mcc.category_id IN
              (
                SELECT
                  category_id
                FROM
                  msc_catalog_categories
                WHERE
                  SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
              )
              AND mic.category_id        = mcc.category_id
              AND mfp1.inventory_item_id = mic.inventory_item_id
              AND mic.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND mfp1.plan_id               = mpd.plan_id
              AND mfp1.plan_id               = md.plan_id (+)
              AND mfp1.prev_pegging_id IS NULL
              AND mfp1.demand_id             = md.demand_id(+)
              and mfp1.demand_id in (-1
                                   , -3)
              AND mfp2.plan_id        = mfp1.plan_id
              AND mfp2.pegging_id    <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id = mfp1.pegging_id
              AND mfp2.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+29
          )
        GROUP BY
          ORGANIZATION_ID
        , inventory_item_id
        UNION ALL
        SELECT
          ORGANIZATION_ID
        , inventory_item_id
        , to_number(SUM(Dbk1))  Dbk1
        , to_number(SUM(Dbk2))  Dbk2
        , to_number(SUM(Dbk3))  Dbk3
        , to_number(SUM(Dbk4))  Dbk4
        , to_number(SUM(DBK5))  DBK5
        , to_number(SUM(DBK6))  DBK6
        , to_number(SUM(DBK7))  DBK7
        , to_number(SUM(DBK8))  DBK8
        , to_number(SUM(DBK9))  DBK9
        , to_number(SUM(DBK10)) DBK10
        , to_number(SUM(DBK11)) DBK11
        , to_number(SUM(DBK12)) DBK12
        , to_number(SUM(DBK13)) DBK13
        , to_number(SUM(DBK14)) DBK14
        , to_number(SUM(DBK15)) DBK15
        , to_number(SUM(DBK16)) DBK16
        , to_number(SUM(DBK17)) DBK17
        , to_number(SUM(DBK18)) DBK18
        , to_number(SUM(DBK19)) DBK19
        , to_number(SUM(DBK20)) DBK20
        , to_number(SUM(DBK21)) DBK21
        , to_number(SUM(DBK22)) DBK22
        , to_number(SUM(DBK23)) DBK23
        , to_number(SUM(DBK24)) DBK24
        FROM
          (
            SELECT
              mfp2.allocated_quantity raw_qty
            , mfp2.ORGANIZATION_id
            , mfp2.inventory_item_id
            , CASE
                WHEN dates.id                  =1
                  AND TRUNC(mfp2.DEMAND_DATE) <= TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK1
            , CASE
                WHEN dates.id                 =2
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK2
            , CASE
                WHEN dates.id                 =3
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK3
            , CASE
                WHEN dates.id                 =4
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK4
            , CASE
                WHEN dates.id                 =5
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK5
            , CASE
                WHEN dates.id                 =6
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK6
            , CASE
                WHEN dates.id                 =7
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK7
            , CASE
                WHEN dates.id                 =8
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK8
            , CASE
                WHEN dates.id                 =9
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK9
            , CASE
                WHEN dates.id                 =10
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK10
            , CASE
                WHEN dates.id                 =11
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK11
            , CASE
                WHEN dates.id                 =12
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK12
            , CASE
                WHEN dates.id                 =13
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK13
            , CASE
                WHEN dates.id                 =14
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK14
            , CASE
                WHEN dates.id                 =15
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK15
            , CASE
                WHEN dates.id                 =16
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK16
            , CASE
                WHEN dates.id                 =17
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK17
            , CASE
                WHEN dates.id                 =18
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK18
            , CASE
                WHEN dates.id                 =19
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK19
            , CASE
                WHEN dates.id                 =20
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK20
            , CASE
                WHEN dates.id                 =21
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK21
            , CASE
                WHEN dates.id                 =22
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK22
            , CASE
                WHEN dates.id                 =23
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK23
            , CASE
                WHEN dates.id                 =24
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END      DBK24
            , dates.ID id
            FROM
              dates
            , msc_full_pegging       mfp2
            , msc_full_pegging       mfp1
            , msc_demands            md
            , msc_item_categories    mic
            , msc_catalog_categories mcc
            , msc_plan_definitions   mpd
            , msc_supplies           ms
            WHERE
              1                           =1
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              AND mpd.plan_id     IN (:P_PLAN_NAME)
              AND mcc.category_id IN
              (
                SELECT
                  category_id
                FROM
                  msc_catalog_categories
                WHERE
                  SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
              )
              AND mic.category_id = mcc.category_id
              AND mic.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND md.USING_ASSEMBLY_ITEM_ID = mic.inventory_item_id
              AND md.inventory_item_id      = md.USING_ASSEMBLY_ITEM_ID
              /*AND md.organization_id IN
              (
              SELECT
              mpo.organization_id
              FROM
              msc_plan_organizations mpo
              WHERE
              UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TIE%')
              AND mpo.plan_id IN (:P_PLAN_NAME)
              )*/
              AND md.plan_id                 = mpd.plan_id --300000002968037
              AND mfp1.plan_id               = md.plan_id
              AND mfp1.prev_pegging_id IS NULL
              AND mfp1.demand_id             = md.demand_id
              AND mfp2.plan_id               = mfp1.plan_id
              AND mfp2.pegging_id           <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id        = mfp1.pegging_id
              AND mfp2.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TIE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+29
              AND ms.plan_id              = mfp2.plan_id
              AND ms.organization_id      = mfp2.organization_id
              AND ms.inventory_item_id    = mfp2.inventory_item_id
              AND ms.transaction_id       = mfp2.transaction_id
              AND ms.order_type IN (18
                                  , 8
                                  , 11)
          )
        GROUP BY
          ORGANIZATION_ID
        , inventory_item_id
        union ALL
        -- mfp1.demand_id in (-1,-3) TIE
        SELECT
          ORGANIZATION_ID
        , inventory_item_id
        , to_number(SUM(Dbk1))  Dbk1
        , to_number(SUM(Dbk2))  Dbk2
        , to_number(SUM(Dbk3))  Dbk3
        , to_number(SUM(Dbk4))  Dbk4
        , to_number(SUM(DBK5))  DBK5
        , to_number(SUM(DBK6))  DBK6
        , to_number(SUM(DBK7))  DBK7
        , to_number(SUM(DBK8))  DBK8
        , to_number(SUM(DBK9))  DBK9
        , to_number(SUM(DBK10)) DBK10
        , to_number(SUM(DBK11)) DBK11
        , to_number(SUM(DBK12)) DBK12
        , to_number(SUM(DBK13)) DBK13
        , to_number(SUM(DBK14)) DBK14
        , to_number(SUM(DBK15)) DBK15
        , to_number(SUM(DBK16)) DBK16
        , to_number(SUM(DBK17)) DBK17
        , to_number(SUM(DBK18)) DBK18
        , to_number(SUM(DBK19)) DBK19
        , to_number(SUM(DBK20)) DBK20
        , to_number(SUM(DBK21)) DBK21
        , to_number(SUM(DBK22)) DBK22
        , to_number(SUM(DBK23)) DBK23
        , to_number(SUM(DBK24)) DBK24
        FROM
          (
            SELECT
              mfp2.allocated_quantity raw_qty
            , mfp2.ORGANIZATION_id
            , mfp2.inventory_item_id
            , CASE
                WHEN dates.id                  =1
                  AND TRUNC(mfp2.DEMAND_DATE) <= TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK1
            , CASE
                WHEN dates.id                 =2
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK2
            , CASE
                WHEN dates.id                 =3
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK3
            , CASE
                WHEN dates.id                 =4
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK4
            , CASE
                WHEN dates.id                 =5
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK5
            , CASE
                WHEN dates.id                 =6
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK6
            , CASE
                WHEN dates.id                 =7
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK7
            , CASE
                WHEN dates.id                 =8
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK8
            , CASE
                WHEN dates.id                 =9
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK9
            , CASE
                WHEN dates.id                 =10
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK10
            , CASE
                WHEN dates.id                 =11
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK11
            , CASE
                WHEN dates.id                 =12
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK12
            , CASE
                WHEN dates.id                 =13
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK13
            , CASE
                WHEN dates.id                 =14
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK14
            , CASE
                WHEN dates.id                 =15
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK15
            , CASE
                WHEN dates.id                 =16
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK16
            , CASE
                WHEN dates.id                 =17
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK17
            , CASE
                WHEN dates.id                 =18
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK18
            , CASE
                WHEN dates.id                 =19
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK19
            , CASE
                WHEN dates.id                 =20
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK20
            , CASE
                WHEN dates.id                 =21
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK21
            , CASE
                WHEN dates.id                 =22
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK22
            , CASE
                WHEN dates.id                 =23
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DBK23
            , CASE
                WHEN dates.id                 =24
                  AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END      DBK24
            , dates.ID id
            FROM
              dates
            , msc_full_pegging       mfp2
            , msc_full_pegging       mfp1
            , msc_demands            md
            , msc_item_categories    mic
            , msc_catalog_categories mcc
            , msc_plan_definitions   mpd
            , msc_supplies           ms
            WHERE
              1                           =1
              AND TRUNC(mfp2.DEMAND_DATE) = TRUNC(dates.d)
              AND mpd.plan_id     IN (:P_PLAN_NAME)
              AND mcc.category_id IN
              (
                SELECT
                  category_id
                FROM
                  msc_catalog_categories
                WHERE
                  SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
              )
              AND mic.category_id        = mcc.category_id
              AND mfp1.inventory_item_id = mic.inventory_item_id
              AND mic.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND mfp1.plan_id               = mpd.plan_id
              AND mfp1.plan_id               = md.plan_id (+)
              AND mfp1.prev_pegging_id IS NULL
              AND mfp1.demand_id             = md.demand_id (+)
              AND mfp1.demand_id in (-1
                                   , -3)
              AND mfp2.plan_id        = mfp1.plan_id
              AND mfp2.pegging_id    <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id = mfp1.pegging_id
              AND mfp2.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TIE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+29
              AND ms.plan_id              = mfp2.plan_id
              AND ms.organization_id      = mfp2.organization_id
              AND ms.inventory_item_id    = mfp2.inventory_item_id
              AND ms.transaction_id       = mfp2.transaction_id
              AND ms.order_type IN (18
                                  , 8
                                  , 11)
          )
        GROUP BY
          ORGANIZATION_ID
        , inventory_item_id
      )
    GROUP BY
      inventory_item_id
  )
, SU_count AS
  (
    SELECT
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
      -- , to_number(Sum(RSUM_SBK)) RSUM_SBK
      -- , supply_raw_date
    FROM
      (
        SELECT
          ms.NEW_ORDER_QUANTITY raw_qty
        , ms.ORGANIZATION_id
        , ms.inventory_item_id
        , CASE
            WHEN dates.id                 =1
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK1
        , CASE
            WHEN dates.id                 =2
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK2
        , CASE
            WHEN dates.id                 =3
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK3
        , CASE
            WHEN dates.id                 =4
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK4
        , CASE
            WHEN dates.id                 =5
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK5
        , CASE
            WHEN dates.id                 =6
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK6
        , CASE
            WHEN dates.id                 =7
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK7
        , CASE
            WHEN dates.id                 =8
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK8
        , CASE
            WHEN dates.id                 =9
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK9
        , CASE
            WHEN dates.id                 =10
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK10
        , CASE
            WHEN dates.id                 =11
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK11
        , CASE
            WHEN dates.id                 =12
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK12
        , CASE
            WHEN dates.id                 =13
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK13
        , CASE
            WHEN dates.id                 =14
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK14
        , CASE
            WHEN dates.id                 =15
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK15
        , CASE
            WHEN dates.id                 =16
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK16
        , CASE
            WHEN dates.id                 =17
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK17
        , CASE
            WHEN dates.id                 =18
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK18
        , CASE
            WHEN dates.id                 =19
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK19
        , CASE
            WHEN dates.id                 =20
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK20
        , CASE
            WHEN dates.id                 =21
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK21
        , CASE
            WHEN dates.id                 =22
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK22
        , CASE
            WHEN dates.id                 =23
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK23
        , CASE
            WHEN dates.id                 =24
              AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END sBK24
          -- , TRUNC(ms.NEW_SCHEDULE_DATE) supply_raw_date
          -- , SUM(ms.NEW_ORDER_QUANTITY) over (PARTITION BY ms.plan_id, ms.organization_id, ms.inventory_item_id ORDER BY
          -- ms. NEW_SCHEDULE_DATE range BETWEEN unbounded preceding AND CURRENT row) RSUM_SBK
        , dates.ID id
        FROM
          MSC_SUPPLIES           MS
        , msc_plan_organizations MPO
        , dates
        WHERE
          1                           =1
          AND ms.ORGANIZATION_ID      = MPO.ORGANIZATION_ID
          AND TRUNC(mS.PROMISED_DATE) = TRUNC(dates.d)
          -- AND mpo.plan_id             = ms.plan_id
          AND mpo.PLAN_ID   IN (:P_PLAN_NAME)
          AND ms.order_type IN (1
                              , 8
                              , 11)
          AND ms.attribute_char1              = 'NO'
          AND ms.plan_id                      = -1
          AND UPPER(MPO.ORGANIZATION_CODE) LIKE ('%TSE%')
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
      --, supply_raw_date	
  )
, DE_Count_wk AS
  (
    SELECT
      inventory_item_id
    , SUM(DWbk1)  DWbk1
    , SUM(DWbk2)  DWbk2
    , SUM(DWbk3)  DWbk3
    , SUM(DWbk4)  DWbk4
    , SUM(DWBK5)  DWBK5
    , SUM(DWBK6)  DWBK6
    , SUM(DWBK7)  DWBK7
    , SUM(DWBK8)  DWBK8
    , SUM(DWBK9)  DWBK9
    , SUM(DWBK10) DWBK10
    FROM
      (
        SELECT
          ORGANIZATION_ID
        , inventory_item_id
        , to_number(SUM(DWbk1))  DWbk1
        , to_number(SUM(DWbk2))  DWbk2
        , to_number(SUM(DWbk3))  DWbk3
        , to_number(SUM(DWbk4))  DWbk4
        , to_number(SUM(DWBK5))  DWBK5
        , to_number(SUM(DWBK6))  DWBK6
        , to_number(SUM(DWBK7))  DWBK7
        , to_number(SUM(DWBK8))  DWBK8
        , to_number(SUM(DWBK9))  DWBK9
        , to_number(SUM(DWBK10)) DWBK10
        FROM
          (
            SELECT
              mfp2.ORGANIZATION_id
            , mfp2.inventory_item_id
            , CASE
                WHEN wk_dates.id =1
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK1
            , CASE
                WHEN wk_dates.id =2
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK2
            , CASE
                WHEN wk_dates.id =3
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK3
            , CASE
                WHEN wk_dates.id =4
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK4
            , CASE
                WHEN wk_dates.id =5
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK5
            , CASE
                WHEN wk_dates.id =6
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK6
            , CASE
                WHEN wk_dates.id =7
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK7
            , CASE
                WHEN wk_dates.id =8
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK8
            , CASE
                WHEN wk_dates.id =9
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK9
            , CASE
                WHEN wk_dates.id =10
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END         DWBK10
            , wk_dates.ID id
            FROM
              wk_dates
            , msc_full_pegging       mfp2
            , msc_full_pegging       mfp1
            , msc_demands            md
            , msc_item_categories    mic
            , msc_catalog_categories mcc
            , msc_plan_definitions   mpd
              -- , MSC_CAL_WEEK_START_DATES mcw
            WHERE
              1                           =1
              AND TRUNC(mfp2.DEMAND_DATE) > TRUNC(mpd.plan_start_date)+28
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+99
              AND mpd.plan_id     IN (:P_PLAN_NAME)
              AND mcc.category_id IN
              (
                SELECT
                  category_id
                FROM
                  msc_catalog_categories
                WHERE
                  SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
              )
              AND mic.category_id = mcc.category_id
              AND mic.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND md.USING_ASSEMBLY_ITEM_ID = mic.inventory_item_id
              AND md.inventory_item_id      = md.USING_ASSEMBLY_ITEM_ID
              /*AND md.organization_id IN
              (
              SELECT
              mpo.organization_id
              FROM
              msc_plan_organizations mpo
              WHERE
              UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
              AND mpo.plan_id IN (:P_PLAN_NAME)
              )*/
              AND md.plan_id                 = mpd.plan_id --300000002968037
              AND mfp1.plan_id               = md.plan_id
              AND mfp1.prev_pegging_id IS NULL
              AND mfp1.demand_id             = md.demand_id
              AND mfp2.plan_id               = mfp1.plan_id
              AND mfp2.pegging_id           <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id        = mfp1.pegging_id
              AND TRUNC(mfp2.DEMAND_DATE)   >= TRUNC(wk_dates.wk_strt_date)
              AND TRUNC(mfp2.DEMAND_DATE)   <= TRUNC(wk_dates.wk_end_date)
              AND mfp2.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+99
          )
        GROUP BY
          ORGANIZATION_ID
        , inventory_item_id
        UNION ALL
        ------ mfp2.demand_id in (-1,-3)  TSE
        SELECT
          ORGANIZATION_ID
        , inventory_item_id
        , to_number(SUM(DWbk1))  DWbk1
        , to_number(SUM(DWbk2))  DWbk2
        , to_number(SUM(DWbk3))  DWbk3
        , to_number(SUM(DWbk4))  DWbk4
        , to_number(SUM(DWBK5))  DWBK5
        , to_number(SUM(DWBK6))  DWBK6
        , to_number(SUM(DWBK7))  DWBK7
        , to_number(SUM(DWBK8))  DWBK8
        , to_number(SUM(DWBK9))  DWBK9
        , to_number(SUM(DWBK10)) DWBK10
        FROM
          (
            SELECT
              -- mfp2.allocated_quantity raw_qty
              mfp2.ORGANIZATION_id
            , mfp2.inventory_item_id
            , CASE
                WHEN wk_dates.id =1
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK1
            , CASE
                WHEN wk_dates.id =2
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK2
            , CASE
                WHEN wk_dates.id =3
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK3
            , CASE
                WHEN wk_dates.id =4
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK4
            , CASE
                WHEN wk_dates.id =5
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK5
            , CASE
                WHEN wk_dates.id =6
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK6
            , CASE
                WHEN wk_dates.id =7
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK7
            , CASE
                WHEN wk_dates.id =8
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK8
            , CASE
                WHEN wk_dates.id =9
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK9
            , CASE
                WHEN wk_dates.id =10
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END         DWBK10
            , wk_dates.ID id
            FROM
              wk_dates
            , msc_full_pegging       mfp2
            , msc_full_pegging       mfp1
            , msc_demands            md
            , msc_item_categories    mic
            , msc_catalog_categories mcc
            , msc_plan_definitions   mpd
            WHERE
              1                           =1
              AND TRUNC(mfp2.DEMAND_DATE) > TRUNC(mpd.plan_start_date)+28
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+99
              AND mpd.plan_id     IN (:P_PLAN_NAME)
              AND mcc.category_id IN
              (
                SELECT
                  category_id
                FROM
                  msc_catalog_categories
                WHERE
                  SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
              )
              AND mic.category_id = mcc.category_id
              AND mic.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND mfp1.inventory_item_id     = mic.inventory_item_id
              AND mfp1.plan_id               = mpd.plan_id
              AND mfp1.plan_id               = md.plan_id(+)
              AND mfp1.prev_pegging_id IS NULL
              AND mfp1.demand_id             = md.demand_id(+)
              AND mfp2.plan_id               = mfp1.plan_id
              and mfp1.demand_id in (-1
                                   , -3)
              AND mfp2.pegging_id         <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id      = mfp1.pegging_id
              AND TRUNC(mfp2.DEMAND_DATE) >= TRUNC(wk_dates.wk_strt_date)
              AND TRUNC(mfp2.DEMAND_DATE) <= TRUNC(wk_dates.wk_end_date)
              AND mfp2.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+99
          )
        GROUP BY
          ORGANIZATION_ID
        , inventory_item_id
        UNION ALL
        SELECT
          ORGANIZATION_ID
        , inventory_item_id
        , to_number(SUM(DWbk1))  DWbk1
        , to_number(SUM(DWbk2))  DWbk2
        , to_number(SUM(DWbk3))  DWbk3
        , to_number(SUM(DWbk4))  DWbk4
        , to_number(SUM(DWBK5))  DWBK5
        , to_number(SUM(DWBK6))  DWBK6
        , to_number(SUM(DWBK7))  DWBK7
        , to_number(SUM(DWBK8))  DWBK8
        , to_number(SUM(DWBK9))  DWBK9
        , to_number(SUM(DWBK10)) DWBK10
        FROM
          (
            SELECT
              mfp2.allocated_quantity raw_qty
            , mfp2.ORGANIZATION_id
            , mfp2.inventory_item_id
            , CASE
                WHEN wk_dates.id =1
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK1
            , CASE
                WHEN wk_dates.id =2
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK2
            , CASE
                WHEN wk_dates.id =3
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK3
            , CASE
                WHEN wk_dates.id =4
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK4
            , CASE
                WHEN wk_dates.id =5
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK5
            , CASE
                WHEN wk_dates.id =6
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK6
            , CASE
                WHEN wk_dates.id =7
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK7
            , CASE
                WHEN wk_dates.id =8
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK8
            , CASE
                WHEN wk_dates.id =9
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK9
            , CASE
                WHEN wk_dates.id =10
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END         DWBK10
            , wk_dates.ID id
            FROM
              wk_dates
            , msc_full_pegging       mfp2
            , msc_full_pegging       mfp1
            , msc_demands            md
            , msc_item_categories    mic
            , msc_catalog_categories mcc
            , msc_plan_definitions   mpd
            , msc_supplies           ms
            WHERE
              1 =1
              AND mpd.plan_id     IN (:P_PLAN_NAME)
              AND mcc.category_id IN
              (
                SELECT
                  category_id
                FROM
                  msc_catalog_categories
                WHERE
                  SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
              )
              AND mic.category_id = mcc.category_id
              AND mic.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND md.USING_ASSEMBLY_ITEM_ID = mic.inventory_item_id
              AND md.inventory_item_id      = md.USING_ASSEMBLY_ITEM_ID
              /*AND md.organization_id IN
              (
              SELECT
              mpo.organization_id
              FROM
              msc_plan_organizations mpo
              WHERE
              UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
              AND mpo.plan_id IN (:P_PLAN_NAME)
              )*/
              AND md.plan_id                 = mpd.plan_id
              AND mfp1.plan_id               = md.plan_id
              AND mfp1.prev_pegging_id IS NULL
              AND mfp1.demand_id             = md.demand_id
              AND mfp2.plan_id               = mfp1.plan_id
              AND mfp2.pegging_id           <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id        = mfp1.pegging_id
              AND TRUNC(mfp2.DEMAND_DATE)    > TRUNC(mpd.plan_start_date)+28
              AND TRUNC(mfp2.DEMAND_DATE)    < TRUNC(mpd.plan_start_date)+99
              AND TRUNC(mfp2.DEMAND_DATE)   >= TRUNC(wk_dates.wk_strt_date)
              AND TRUNC(mfp2.DEMAND_DATE)   <= TRUNC(wk_dates.wk_end_date)
              -- AND mcw.calendar_code            = 11002
              AND mfp2.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TIE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND ms.plan_id           = mfp2.plan_id
              AND ms.organization_id   = mfp2.organization_id
              AND ms.inventory_item_id = mfp2.inventory_item_id
              AND ms.transaction_id    = mfp2.transaction_id
              AND ms.order_type IN (18
                                  , 8
                                  , 11)
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+99
          )
        GROUP BY
          ORGANIZATION_ID
        , inventory_item_id
        UNION ALL
        --- mfp2.demand_id in (-1,-3)  TIE
        SELECT
          ORGANIZATION_ID
        , inventory_item_id
        , to_number(SUM(DWbk1))  DWbk1
        , to_number(SUM(DWbk2))  DWbk2
        , to_number(SUM(DWbk3))  DWbk3
        , to_number(SUM(DWbk4))  DWbk4
        , to_number(SUM(DWBK5))  DWBK5
        , to_number(SUM(DWBK6))  DWBK6
        , to_number(SUM(DWBK7))  DWBK7
        , to_number(SUM(DWBK8))  DWBK8
        , to_number(SUM(DWBK9))  DWBK9
        , to_number(SUM(DWBK10)) DWBK10
        FROM
          (
            SELECT
              mfp2.allocated_quantity raw_qty
            , mfp2.ORGANIZATION_id
            , mfp2.inventory_item_id
            , CASE
                WHEN wk_dates.id =1
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK1
            , CASE
                WHEN wk_dates.id =2
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK2
            , CASE
                WHEN wk_dates.id =3
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK3
            , CASE
                WHEN wk_dates.id =4
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK4
            , CASE
                WHEN wk_dates.id =5
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK5
            , CASE
                WHEN wk_dates.id =6
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK6
            , CASE
                WHEN wk_dates.id =7
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK7
            , CASE
                WHEN wk_dates.id =8
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK8
            , CASE
                WHEN wk_dates.id =9
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END DWBK9
            , CASE
                WHEN wk_dates.id =10
                  AND TRUNC(mfp2.DEMAND_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
                  THEN mfp2.allocated_quantity
                  ELSE 0
              END         DWBK10
            , wk_dates.ID id
            FROM
              wk_dates
            , msc_full_pegging       mfp2
            , msc_full_pegging       mfp1
            , msc_demands            md
            , msc_item_categories    mic
            , msc_catalog_categories mcc
            , msc_plan_definitions   mpd
            , msc_supplies           ms
            WHERE
              1 =1
              AND mpd.plan_id     IN (:P_PLAN_NAME)
              AND mcc.category_id IN
              (
                SELECT
                  category_id
                FROM
                  msc_catalog_categories
                WHERE
                  SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
              )
              AND mic.category_id = mcc.category_id
              AND mic.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TSE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND mfp1.inventory_item_id     = mic.inventory_item_id
              AND mfp1.plan_id               = mpd.plan_id
              AND mfp1.plan_id               = md.plan_id(+)
              AND mfp1.prev_pegging_id IS NULL
              AND mfp1.demand_id             = md.demand_id(+)
              and mfp1.demand_id in (-1
                                   , -3)
              AND mfp2.plan_id             = mfp1.plan_id
              AND mfp2.pegging_id         <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id      = mfp1.pegging_id
              AND TRUNC(mfp2.DEMAND_DATE)  > TRUNC(mpd.plan_start_date)+28
              AND TRUNC(mfp2.DEMAND_DATE)  < TRUNC(mpd.plan_start_date)+99
              AND TRUNC(mfp2.DEMAND_DATE) >= TRUNC(wk_dates.wk_strt_date)
              AND TRUNC(mfp2.DEMAND_DATE) <= TRUNC(wk_dates.wk_end_date)
              AND mfp2.organization_id IN
              (
                SELECT
                  mpo.organization_id
                FROM
                  msc_plan_organizations mpo
                WHERE
                  UPPER(mpo.ORGANIZATION_CODE) LIKE ('%TIE%')
                  AND mpo.plan_id IN (:P_PLAN_NAME)
              )
              AND ms.plan_id           = mfp2.plan_id
              AND ms.organization_id   = mfp2.organization_id
              AND ms.inventory_item_id = mfp2.inventory_item_id
              AND ms.transaction_id    = mfp2.transaction_id
              AND ms.order_type IN (18
                                  , 8
                                  , 11)
              AND TRUNC(mfp2.DEMAND_DATE) < TRUNC(mpd.plan_start_date)+99
          )
        GROUP BY
          ORGANIZATION_ID
        , inventory_item_id
      )
    GROUP BY
      inventory_item_id
  )
, SU_count_wk AS
  (
    SELECT
      ORGANIZATION_ID
    , inventory_item_id
    , to_number(SUM(swbk1))  Swbk1
    , to_number(SUM(swbk2))  Swbk2
    , to_number(SUM(swbk3))  Swbk3
    , to_number(SUM(swbk4))  Swbk4
    , to_number(SUM(swBK5))  SwBK5
    , to_number(SUM(swBK6))  SwBK6
    , to_number(SUM(swBK7))  SwBK7
    , to_number(SUM(swBK8))  SwBK8
    , to_number(SUM(swBK9))  SwBK9
    , to_number(SUM(swBK10)) SwBK10
    FROM
      (
        SELECT
          ms.NEW_ORDER_QUANTITY raw_qty
        , ms.ORGANIZATION_id
        , ms.inventory_item_id
        , CASE
            WHEN wk_dates.id =1
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END swBK1
        , CASE
            WHEN wk_dates.id =2
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END swBK2
        , CASE
            WHEN wk_dates.id =3
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END swBK3
        , CASE
            WHEN wk_dates.id =4
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END swBK4
        , CASE
            WHEN wk_dates.id =5
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END swBK5
        , CASE
            WHEN wk_dates.id =6
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END swBK6
        , CASE
            WHEN wk_dates.id =7
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END swBK7
        , CASE
            WHEN wk_dates.id =8
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END swBK8
        , CASE
            WHEN wk_dates.id =9
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END swBK9
        , CASE
            WHEN wk_dates.id =10
              AND TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(wk_dates.wk_strt_date) AND TRUNC(wk_dates.wk_end_date)
              THEN mS.NEW_ORDER_QUANTITY
              ELSE 0
          END         swBK10
        , wk_dates.ID id
        FROM
          MSC_SUPPLIES MS
        , wk_dates
        , msc_plan_definitions mpd
        WHERE
          1                            =1
          AND TRUNC(mS.PROMISED_DATE)  > TRUNC(mpd.plan_start_date)+28
          AND TRUNC(mS.PROMISED_DATE)  < TRUNC(mpd.plan_start_date)+99
          AND TRUNC(mS.PROMISED_DATE) >= TRUNC(wk_dates.wk_strt_date)
          AND TRUNC(mS.PROMISED_DATE) <= TRUNC(wk_dates.wk_end_date)
          AND TRUNC(mS.PROMISED_DATE ) < TRUNC(mpd.plan_start_date)+99
          AND mpd.PLAN_ID IN (:P_PLAN_NAME)
          AND ms.attribute_char1 = 'NO'
          AND ms.plan_id         = -1
          AND ms.order_type IN (1
                              , 8
                              , 11)
      )
    GROUP BY
      ORGANIZATION_ID
    , inventory_item_id
  )
, item_cat AS
  (
    SELECT
      category_id
    , CATEGORY_NAME
    , SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) model
    FROM
      msc_catalog_categories
    WHERE
      SUBSTR(CATEGORY_NAME, instr(CATEGORY_NAME, '.', 1) + 1, instr(CATEGORY_NAME, '.', 1, 2) - instr(CATEGORY_NAME, '.', 1) - 1) IN (:P_Model)
  )
, mmmsc_temp_mfp AS
  (
    SELECT
      LEVEL peg_level
    , mfp1.*
    FROM
      (
        SELECT
          mfp.*
        FROM
          msc_full_pegging mfp
        WHERE
          1 = 1
          AND mfp.plan_id IN (:p_plan_name)
      )
      mfp1
      START WITH ( pegging_id ,demand_id ) IN
      (
        SELECT DISTINCT
          mfp.end_pegging_id
        , mfp.demand_id
        FROM
          msc_full_pegging    mfp
        , msc_system_items    msi
        , msc_item_categories mic
        , item_cat
        WHERE
          1 = 1
          AND mfp.plan_id IN (:p_plan_name)
          AND mfp.organization_id   = msi.organization_id
          AND mfp.inventory_item_id = msi.inventory_item_id
          AND mfp.plan_id           = msi.plan_id
          AND mic.organization_id   = mfp.organization_id
          AND mic.inventory_item_id = mfp.inventory_item_id
          AND mic.category_id       = item_cat.category_id
      )
      CONNECT BY NOCYCLE PRIOR pegging_id = prev_pegging_id
      AND prior end_pegging_id            = end_pegging_id
  )
, months_date AS
  (
    SELECT *
    FROM
      (
        SELECT
          B.Dat
          -- , B.Mon
        , rownum ID
        FROM
          (
            SELECT
              MAX(A.d)                                              Dat
            , TO_CHAR(a.d,'Mon-yy', 'nls_date_language = American') Mon
            FROM
              (
                SELECT
                  dates.d
                FROM
                  dates
                UNION ALL
                SELECT
                  wk_dates.wk_strt_date
                FROM
                  wk_dates
              )
              a
            GROUP BY
              TO_CHAR(a.d,'Mon-yy', 'nls_date_language = American')
            ORDER BY
              MAX(A.d)
          )
          B
        WHERE
          rownum<4
      )
      -- pivot (max(Dat) For ID in ('1' as Mon1, '2' as Mon2, '3' as Mon3))
  )
, dates_select AS
  (
    SELECT
      id
    , d
    , last_date_flag-1 + ROW_NUMBER() over (ORDER BY d) last_date_flag
    FROM
      (
        SELECT
          -- rownum id
          ROW_NUMBER() over (ORDER BY d) id
        , d
          -- , Dat
          -- , last_date
        , CASE
            WHEN D = dat
              THEN 1
              ELSE 0
          END last_date_flag
        FROM
          (
            SELECT
              XD.*
            , YD.*
            FROM
              (
                SELECT
                  plan_start_date + rownum-1 AS d
                FROM
                  input_date
                  CONNECT BY level <= 99
              )
              XD
            , (
                SELECT
                  md.dat
                FROM
                  months_date md
              )
              YD
            WHERE
              1       =1
              AND xd.d=yd.dat(+)
          )
        WHERE
          TO_CHAR(d,'DY') NOT IN ('6'
                                ,'7')
          -- order by id
      )
    WHERE
      last_date_flag > 0
  )
, LDD_Date as
  (
    SELECT
      TO_CHAR(MIN(LDD),'dd-Mon-yy', 'nls_date_language = American') ldd
    , INVENTORY_ITEM_ID
    FROM
      (
        SELECT
          min(demand_date) LDD
        , msi.INVENTORY_ITEM_ID
        FROM
          msc_full_pegging mfp
        , msc_supplies     ms
        , msc_system_items msi
        WHERE
          1                            =1
          AND ms.transaction_id        = mfp.transaction_id
          AND ms.order_type            = 5
          AND mfp.organization_id      = msi.organization_id
          AND mfp.inventory_item_id    = msi.INVENTORY_ITEM_ID
          AND msi.ORGANIZATION_CODE LIKE '%TSE%'
          AND mfp.plan_id IN (:P_PLAN_NAME)
        group by
          msi.INVENTORY_ITEM_ID
        UNION ALL
        SELECT
          min(demand_date) LDD
        , msi.INVENTORY_ITEM_ID
        FROM
          msc_full_pegging mfp
        , msc_supplies     ms
        , msc_system_items msi
        WHERE
          1                            =1
          AND ms.transaction_id        = mfp.transaction_id
          AND ms.order_type            = 1
          AND mfp.demand_date          < ms.old_schedule_date
          AND mfp.organization_id      = msi.organization_id
          AND mfp.inventory_item_id    = msi.INVENTORY_ITEM_ID
          AND msi.ORGANIZATION_CODE LIKE '%TSE%'
          AND mfp.plan_id IN (:P_PLAN_NAME)
        group by
          msi.INVENTORY_ITEM_ID
      )
    group by
      INVENTORY_ITEM_ID
  )
, Safety_Stock AS
  (
    select
      nvl(SUM(safety_stock_quantity),0) safety_stock
    , INVENTORY_ITEM_ID
    from
      (
        select
          mss.safety_stock_quantity
        , mss.INVENTORY_ITEM_ID
        , mss.organization_id
        , mss.period_start_date
        , dense_rank() over(partition by mss.INVENTORY_ITEM_ID,mss.organization_id order by
                            mss.period_start_date desc) safety
        from
          msc_safety_stock_txns mss
          -- , msc_system_items      msi
        WHERE
          1=1
          -- AND inventory_item_id IN (22653, 28758)
          -- and mss.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
      )
    where
      safety = 1
    group by
      INVENTORY_ITEM_ID
  )
-- Main Query--
SELECT
  B.*
, CASE
    WHEN b.type = 'Req'
      THEN lead(b.mon1_1,2) over(PARTITION BY b.inventory_item_id ORDER BY
                                 b.type DESC)
    WHEN b.type = 'Del'
      THEN LAG(b.Mon1_del,1) over(PARTITION BY b.inventory_item_id ORDER BY
                                  b.type DESC)
      ELSE NULL
  END Mon1
, CASE
    WHEN b.type = 'Req'
      THEN lead(b.mon2_1,2) over(PARTITION BY b.inventory_item_id ORDER BY
                                 b.type DESC)
    WHEN b.type = 'Del'
      THEN LAG(b.Mon2_del,1) over(PARTITION BY b.inventory_item_id ORDER BY
                                  b.type DESC)
      ELSE NULL
  END Mon2
, CASE
    WHEN b.type = 'Req'
      THEN lead(b.mon3_1,2) over(PARTITION BY b.inventory_item_id ORDER BY
                                 b.type DESC)
    WHEN b.type = 'Del'
      THEN LAG(b.Mon3_del,1) over(PARTITION BY b.inventory_item_id ORDER BY
                                  b.type DESC)
      ELSE NULL
  END Mon3
FROM
  (
    SELECT
      A.*
    , TO_NUMBER(a.TSE_STORE_OH-a.SAFETY)      Qty_OH_min_Safety_Stock
    , TO_NUMBER(a.TSE_STORE_OH-a.Expired_Qty) Qty_OH_min_Exp_Qty
    , (
        SELECT
          CASE
            WHEN ds.input_id = 1
              AND a.type     = 'Bal Without SS'
              THEN a.current_past1
            WHEN ds.input_id = 2
              AND a.type     = 'Bal Without SS'
              THEN a.current_past2
            WHEN ds.input_id = 3
              AND a.type     = 'Bal Without SS'
              THEN a.current_past3
            WHEN ds.input_id = 4
              AND a.type     = 'Bal Without SS'
              THEN a.current_past4
            WHEN ds.input_id = 5
              AND a.type     = 'Bal Without SS'
              THEN a.current_past5
            WHEN ds.input_id = 6
              AND a.type     = 'Bal Without SS'
              THEN a.current_past6
            WHEN ds.input_id = 7
              AND a.type     = 'Bal Without SS'
              THEN a.current_past7
            WHEN ds.input_id = 8
              AND a.type     = 'Bal Without SS'
              THEN a.current_past8
            WHEN ds.input_id = 9
              AND a.type     = 'Bal Without SS'
              THEN a.current_past9
            WHEN ds.input_id = 10
              AND a.type     = 'Bal Without SS'
              THEN a.current_past10
            WHEN ds.input_id = 11
              AND a.type     = 'Bal Without SS'
              THEN a.current_past11
            WHEN ds.input_id = 12
              AND a.type     = 'Bal Without SS'
              THEN a.current_past12
            WHEN ds.input_id = 13
              AND a.type     = 'Bal Without SS'
              THEN a.current_past13
            WHEN ds.input_id = 14
              AND a.type     = 'Bal Without SS'
              THEN a.current_past14
            WHEN ds.input_id = 15
              AND a.type     = 'Bal Without SS'
              THEN a.current_past15
            WHEN ds.input_id = 16
              AND a.type     = 'Bal Without SS'
              THEN a.current_past16
            WHEN ds.input_id = 17
              AND a.type     = 'Bal Without SS'
              THEN a.current_past17
            WHEN ds.input_id = 18
              AND a.type     = 'Bal Without SS'
              THEN a.current_past18
            WHEN ds.input_id = 19
              AND a.type     = 'Bal Without SS'
              THEN a.current_past19
            WHEN ds.input_id = 20
              AND a.type     = 'Bal Without SS'
              THEN a.current_past20
              ELSE NULL
          END copy_1
        FROM
          (
            SELECT
              dates_select.id Input_id
            , dates_select.last_date_flag
            FROM
              dates_select
            WHERE
              dates_select.last_date_flag=1
              AND rownum                 =1
          )
          DS
      )
      Mon1_1
    , (
        SELECT
          CASE
            WHEN ds.input_id = 1
              AND a.type     = 'Bal Without SS'
              THEN a.current_past1
            WHEN ds.input_id = 2
              AND a.type     = 'Bal Without SS'
              THEN a.current_past2
            WHEN ds.input_id = 3
              AND a.type     = 'Bal Without SS'
              THEN a.current_past3
            WHEN ds.input_id = 4
              AND a.type     = 'Bal Without SS'
              THEN a.current_past4
            WHEN ds.input_id = 5
              AND a.type     = 'Bal Without SS'
              THEN a.current_past5
            WHEN ds.input_id = 6
              AND a.type     = 'Bal Without SS'
              THEN a.current_past6
            WHEN ds.input_id = 7
              AND a.type     = 'Bal Without SS'
              THEN a.current_past7
            WHEN ds.input_id = 8
              AND a.type     = 'Bal Without SS'
              THEN a.current_past8
            WHEN ds.input_id = 9
              AND a.type     = 'Bal Without SS'
              THEN a.current_past9
            WHEN ds.input_id = 10
              AND a.type     = 'Bal Without SS'
              THEN a.current_past10
            WHEN ds.input_id = 11
              AND a.type     = 'Bal Without SS'
              THEN a.current_past11
            WHEN ds.input_id = 12
              AND a.type     = 'Bal Without SS'
              THEN a.current_past12
            WHEN ds.input_id = 13
              AND a.type     = 'Bal Without SS'
              THEN a.current_past13
            WHEN ds.input_id = 14
              AND a.type     = 'Bal Without SS'
              THEN a.current_past14
            WHEN ds.input_id = 15
              AND a.type     = 'Bal Without SS'
              THEN a.current_past15
            WHEN ds.input_id = 16
              AND a.type     = 'Bal Without SS'
              THEN a.current_past16
            WHEN ds.input_id = 17
              AND a.type     = 'Bal Without SS'
              THEN a.current_past17
            WHEN ds.input_id = 18
              AND a.type     = 'Bal Without SS'
              THEN a.current_past18
            WHEN ds.input_id = 19
              AND a.type     = 'Bal Without SS'
              THEN a.current_past19
            WHEN ds.input_id = 20
              AND a.type     = 'Bal Without SS'
              THEN a.current_past20
            WHEN ds.input_id  > 20
              AND ds.input_id < 26
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw1
            WHEN ds.input_id  > 25
              AND ds.input_id < 31
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw2
            WHEN ds.input_id  > 30
              AND ds.input_id < 36
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw3
            WHEN ds.input_id  > 35
              AND ds.input_id < 41
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw4
            WHEN ds.input_id  > 40
              AND ds.input_id < 46
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw5
            WHEN ds.input_id  > 45
              AND ds.input_id < 51
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw6
            WHEN ds.input_id  > 50
              AND ds.input_id < 56
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw7
            WHEN ds.input_id  > 55
              AND ds.input_id < 61
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw8
            WHEN ds.input_id  > 60
              AND ds.input_id < 66
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw9
            WHEN ds.input_id   > 65
              AND ds.input_id <=70
              AND a.type       = 'Bal Without SS'
              THEN a.current_pastw10
              ELSE NULL
          END copy_2
        FROM
          (
            SELECT
              dates_select.id Input_id
            , dates_select.last_date_flag
            FROM
              dates_select
            WHERE
              dates_select.last_date_flag=2
              AND rownum                 =1
          )
          DS
      )
      Mon2_1
    , (
        SELECT
          CASE
            WHEN ds.input_id = 1
              AND a.type     = 'Bal Without SS'
              THEN a.current_past1
            WHEN ds.input_id = 2
              AND a.type     = 'Bal Without SS'
              THEN a.current_past2
            WHEN ds.input_id = 3
              AND a.type     = 'Bal Without SS'
              THEN a.current_past3
            WHEN ds.input_id = 4
              AND a.type     = 'Bal Without SS'
              THEN a.current_past4
            WHEN ds.input_id = 5
              AND a.type     = 'Bal Without SS'
              THEN a.current_past5
            WHEN ds.input_id = 6
              AND a.type     = 'Bal Without SS'
              THEN a.current_past6
            WHEN ds.input_id = 7
              AND a.type     = 'Bal Without SS'
              THEN a.current_past7
            WHEN ds.input_id = 8
              AND a.type     = 'Bal Without SS'
              THEN a.current_past8
            WHEN ds.input_id = 9
              AND a.type     = 'Bal Without SS'
              THEN a.current_past9
            WHEN ds.input_id = 10
              AND a.type     = 'Bal Without SS'
              THEN a.current_past10
            WHEN ds.input_id = 11
              AND a.type     = 'Bal Without SS'
              THEN a.current_past11
            WHEN ds.input_id = 12
              AND a.type     = 'Bal Without SS'
              THEN a.current_past12
            WHEN ds.input_id = 13
              AND a.type     = 'Bal Without SS'
              THEN a.current_past13
            WHEN ds.input_id = 14
              AND a.type     = 'Bal Without SS'
              THEN a.current_past14
            WHEN ds.input_id = 15
              AND a.type     = 'Bal Without SS'
              THEN a.current_past15
            WHEN ds.input_id = 16
              AND a.type     = 'Bal Without SS'
              THEN a.current_past16
            WHEN ds.input_id = 17
              AND a.type     = 'Bal Without SS'
              THEN a.current_past17
            WHEN ds.input_id = 18
              AND a.type     = 'Bal Without SS'
              THEN a.current_past18
            WHEN ds.input_id = 19
              AND a.type     = 'Bal Without SS'
              THEN a.current_past19
            WHEN ds.input_id = 20
              AND a.type     = 'Bal Without SS'
              THEN a.current_past20
            WHEN ds.input_id  > 20
              AND ds.input_id < 26
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw1
            WHEN ds.input_id  > 25
              AND ds.input_id < 31
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw2
            WHEN ds.input_id  > 30
              AND ds.input_id < 36
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw3
            WHEN ds.input_id  > 35
              AND ds.input_id < 41
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw4
            WHEN ds.input_id  > 40
              AND ds.input_id < 46
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw5
            WHEN ds.input_id  > 45
              AND ds.input_id < 51
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw6
            WHEN ds.input_id  > 50
              AND ds.input_id < 56
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw7
            WHEN ds.input_id  > 55
              AND ds.input_id < 61
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw8
            WHEN ds.input_id  > 60
              AND ds.input_id < 66
              AND a.type      = 'Bal Without SS'
              THEN a.current_pastw9
            WHEN ds.input_id   > 65
              AND ds.input_id <=70
              AND a.type       = 'Bal Without SS'
              THEN a.current_pastw10
              ELSE NULL
          END copy_3
        FROM
          (
            SELECT
              dates_select.id Input_id
            , dates_select.last_date_flag
            FROM
              dates_select
            WHERE
              dates_select.last_date_flag=3
              AND rownum                 =1
          )
          DS
      )
      Mon3_1
    , (
        SELECT
          SUM (ms.NEW_ORDER_QUANTITY) NEW_ORDER_QUANTITY_Mon1
        FROM
          MSC_SUPPLIES ms
        , (
            SELECT
              dates_select.d End_date
            , dates_select.last_date_flag
            FROM
              dates_select
            WHERE
              dates_select.last_date_flag=1
              AND rownum                 =1
          )
                     DS
        , input_date inp
        WHERE
          TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(inp.plan_start_date) AND TRUNC(ds.End_date)
          AND ms.inventory_item_id=a.inventory_item_id
          AND ms.ORGANIZATION_ID  =a.ORGANIZATION_ID
          AND ms.PLAN_ID    IN (:P_PLAN_NAME)
          AND ms.order_type IN (1
                              , 8
                              , 11)
          AND ms.attribute_char1 = 'NO'
          AND ms.plan_id         = -1
      )
      Mon1_del
    , (
        SELECT
          SUM (ms.NEW_ORDER_QUANTITY) NEW_ORDER_QUANTITY_Mon1
        FROM
          MSC_SUPPLIES ms
        , (
            SELECT
              MAX(dates_select.d)   end_date
            , MIN(dates_select.d)+1 start_date
            FROM
              dates_select
            WHERE
              dates_select.last_date_flag IN (1
                                            , 2)
          )
          DS
        WHERE
          TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(DS.start_date) AND TRUNC(ds.End_date)
          AND ms.inventory_item_id=a.inventory_item_id
          AND ms.ORGANIZATION_ID  =a.ORGANIZATION_ID
          AND ms.PLAN_ID    IN (:P_PLAN_NAME)
          AND ms.order_type IN (1
                              , 8
                              , 11)
          AND ms.attribute_char1 = 'NO'
          AND ms.plan_id         = -1
      )
      Mon2_del
    , (
        SELECT
          SUM (ms.NEW_ORDER_QUANTITY) NEW_ORDER_QUANTITY_Mon1
        FROM
          MSC_SUPPLIES ms
        , (
            SELECT
              MAX(dates_select.d)   end_date
            , MIN(dates_select.d)+1 start_date
            FROM
              dates_select
            WHERE
              dates_select.last_date_flag IN (2
                                            , 3)
          )
          DS
        WHERE
          TRUNC(mS.PROMISED_DATE) BETWEEN TRUNC(DS.start_date) AND TRUNC(ds.End_date)
          AND ms.inventory_item_id=a.inventory_item_id
          AND ms.ORGANIZATION_ID  =a.ORGANIZATION_ID
          AND ms.PLAN_ID    IN (:P_PLAN_NAME)
          AND ms.order_type IN (1
                              , 8
                              , 11)
          AND ms.attribute_char1 = 'NO'
          AND ms.plan_id         = -1
      )
      Mon3_del
    FROM
      (
        SELECT
          req.*
        , NULL       current_past
        , req.Dbk1   current_past1
        , req.Dbk2   current_past2
        , req.Dbk3   current_past3
        , req.Dbk4   current_past4
        , req.Dbk5   current_past5
        , req.Dbk6   current_past6
        , req.Dbk7   current_past7
        , req.Dbk8   current_past8
        , req.Dbk9   current_past9
        , req.Dbk10  current_past10
        , req.Dbk11  current_past11
        , req.Dbk12  current_past12
        , req.Dbk13  current_past13
        , req.Dbk14  current_past14
        , req.Dbk15  current_past15
        , req.Dbk16  current_past16
        , req.Dbk17  current_past17
        , req.Dbk18  current_past18
        , req.Dbk19  current_past19
        , req.Dbk20  current_past20
        , req.DWbk1  current_pastw1
        , req.DWbk2  current_pastw2
        , req.DWbk3  current_pastw3
        , req.DWbk4  current_pastw4
        , req.DWbk5  current_pastw5
        , req.DWbk6  current_pastw6
        , req.DWbk7  current_pastw7
        , req.DWbk8  current_pastw8
        , req.DWbk9  current_pastw9
        , req.DWbk10 current_pastw10
        FROM
          (
            SELECT DISTINCT
              MSI.ITEM_NAME      AS PARTS_NO
            , MSI.DESCRIPTION    AS DESCRIPTION
            , MSI.FULL_LEAD_TIME AS LT
            , msi.BUYER_NAME     AS BUYER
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
                  AND mtp.PARTNER_TYPE      =1
                  AND rownum                =1
              )
              AS VENDOR
            , NVL(
                   (
                     select
                       SUM(safety_stock_quantity) safety_stock
                       -- , inventory_item_id
                     from
                       (
                         select
                           safety_stock_quantity
                         , inventory_item_id
                         , organization_id
                         , period_start_date
                         , dense_rank() over(partition by inventory_item_id,organization_id order by
                                             period_start_date desc) safety
                         from
                           msc_safety_stock_txns mss
                         WHERE
                           1=1
                           -- AND inventory_item_id IN (22653, 28758)
                           and mss.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
                       )
                     where
                       safety = 1
                  )
                  ,0)                    AS SAFETY
            , NULL                       AS safety_stock
            , MSI.GLOBAL_ATTRIBUTE_CHAR2 AS MANUFACTURER
            , (
                SELECT
                  to_number(NVL(SUM(NEW_ORDER_QUANTITY),0)) TSE_STORE_OH
                FROM
                  MSC_SUPPLIES ms1
                  -- , msc_plan_organizations MPO
                WHERE
                  ms1.ORDER_TYPE IN (18
                                   , 11
                                   , 8)
                  -- AND mpo.PLAN_ID           = MS1.plan_id
                  AND msi.INVENTORY_ITEM_ID = MS1.INVENTORY_ITEM_ID
                  -- AND mpo.ORGANIZATION_id   = MS1.ORGANIZATION_id
                  -- AND ms1.SUBINVENTORY_CODE NOT IN ('BF_BULK'
                  -- ,'BF_MOULD'
                  -- ,'BF_PROD')
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
              )
              AS TSE_STORE_OH
            ,
               -- SELECT
              -- TO_NUMBER(NVL(SUM (md.USING_REQUIREMENT_QUANTITY),0))
              -- FROM
              -- msc_demands md
              -- WHERE
              -- TRUNC(MD.USING_ASSEMBLY_DEMAND_DATE) < TRUNC(SYSDATE) -- AND md.ORGANIZATION_ID=MSI.ORGANIZATION_ID -- AND md.INVENTORY_ITEM_ID=MSI.INVENTORY_ITEM_ID -- AND md.PLAN_ID IN (:P_PLAN_NAME)
              NULL AS Past
            , MSI.ORGANIZATION_CODE
            , MSI.ORGANIZATION_ID
            , MSI.PLAN_ID
            , NVL(DE_Count.Dbk1,0)                                                                                           Dbk1
            , NVL(DE_Count.Dbk2,0)                                                                                           Dbk2
            , NVL(DE_Count.Dbk3,0)                                                                                           Dbk3
            , NVL(DE_Count.Dbk4,0)                                                                                           Dbk4
            , NVL(DE_Count.DBK5,0)                                                                                           DBK5
            , NVL(DE_Count.DBK6,0)                                                                                           DBK6
            , NVL(DE_Count.DBK7,0)                                                                                           DBK7
            , NVL(DE_Count.DBK8,0)                                                                                           DBK8
            , NVL(DE_Count.DBK9,0)                                                                                           DBK9
            , NVL(DE_Count.DBK10,0)                                                                                          DBK10
            , NVL(DE_Count.DBK11,0)                                                                                          DBK11
            , NVL(DE_Count.DBK12,0)                                                                                          DBK12
            , NVL(DE_Count.DBK13,0)                                                                                          DBK13
            , NVL(DE_Count.DBK14,0)                                                                                          DBK14
            , NVL(DE_Count.DBK15,0)                                                                                          DBK15
            , NVL(DE_Count.DBK16,0)                                                                                          DBK16
            , NVL(DE_Count.DBK17,0)                                                                                          DBK17
            , NVL(DE_Count.DBK18,0)                                                                                          DBK18
            , NVL(DE_Count.DBK19,0)                                                                                          DBK19
            , NVL(DE_Count.DBK20,0)+NVL(DE_Count.DBK21,0) +NVL(DE_Count.DBK22,0)+NVL(DE_Count.DBK23,0)+NVL(DE_Count.DBK24,0) DBK20
            , NVL(DE_Count.DBK21,0)                                                                                          DBK21
            , NVL(DE_Count.DBK22,0)                                                                                          DBK22
            , NVL(DE_Count.DBK23,0)                                                                                          DBK23
            , NVL(DE_Count.DBK24,0)                                                                                          DBK24
            , NVL(DE_Count_wk.DWbk1,0)                                                                                       DWbk1
            , NVL(DE_Count_wk.DWbk2,0)                                                                                       DWbk2
            , NVL(DE_Count_wk.DWbk3,0)                                                                                       DWbk3
            , NVL(DE_Count_wk.DWbk4,0)                                                                                       DWbk4
            , NVL(DE_Count_wk.DWbk5,0)                                                                                       DWbk5
            , NVL(DE_Count_wk.DWbk6,0)                                                                                       DWbk6
            , NVL(DE_Count_wk.DWbk7,0)                                                                                       DWbk7
            , NVL(DE_Count_wk.DWbk8,0)                                                                                       DWbk8
            , NVL(DE_Count_wk.DWbk9,0)                                                                                       DWbk9
            , NVL(DE_Count_wk.DWbk10,0)                                                                                      DWbk10
            , 'Req'                                                                                                          type
            , MSI.INVENTORY_ITEM_ID
            , (
                SELECT
                  DECODE(MSI1.ENFORCE_PURCHASE_LT
                         , 1,'Yes'
                         , 2,'No'
                         , MSI1.ENFORCE_PURCHASE_LT)
                FROM
                  msc_system_items msi1
                WHERE
                  msi1.PLAN_id             =-1
                  AND MSI.INVENTORY_ITEM_ID=MSI1.INVENTORY_ITEM_ID
                  AND msi1.ORGANIZATION_ID = MSI.ORGANIZATION_ID
                  AND rownum               =1
              )
                                         AS reply
            , LDD_Date.ldd               AS ldd
            , NULL                       AS Shortage1
            , NULL                       AS Shortage2
            , NULL                       AS Shortage3
            , msi.GLOBAL_ATTRIBUTE_CHAR3 AS COO
            , NULL                       AS Atos_Subinventory
              -- , NULL AS Qty_OH_min_Exp_Qty
              -- ,NULL AS Qty_OH_min_Safety_Stock
            , (
                SELECT
                  NVL(SUM (ms.EXPIRATION_QUANTITY),0)
                FROM
                  MSC_SUPPLIES         ms
                , msc_plan_definitions mpd
                WHERE
                  TRUNC(Ms.EXPIRATION_DATE) < TRUNC(mpd.plan_start_date)
                  AND ms.ORGANIZATION_ID    = MSI.ORGANIZATION_ID
                  AND ms.INVENTORY_ITEM_ID  = MSI.INVENTORY_ITEM_ID
                  AND mpd.plan_id           = ms.plan_id
                  AND ms.PLAN_ID IN (:P_PLAN_NAME)
              )
                                      AS Expired_Qty
            , mpd1.compile_designator    plan_name
            FROM
              mmmsc_temp_mfp   mfp1
            , mmmsc_temp_mfp   mfp2
            , msc_system_items msi
            , DE_Count
            , DE_Count_wk
            , msc_plan_definitions mpd1
            , ldd_date
            WHERE
              1=1
              AND
              (
                DECODE (instr(BUYER_NAME,',',1)
                        , 0, BUYER_NAME
                        , SUBSTR(BUYER_NAME,1,instr(BUYER_NAME,',', 1)-1)) IN (:P_Buyer)
                OR COALESCE(:P_Buyer, NULL) IS NULL
              )
              AND DE_Count.INVENTORY_ITEM_ID    = MSI.INVENTORY_ITEM_ID
              AND DE_Count_wk.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
              AND msi.ORGANIZATION_CODE      LIKE '%TSE%'
              AND mfp2.plan_id IN (:p_plan_name)
              AND mfp2.inventory_item_id        = msi.inventory_item_id
              AND mfp2.plan_id                  = msi.plan_id
              AND mfp2.organization_id          = msi.organization_id
              AND mfp2.peg_level               <> 1
              AND mfp2.pegging_id              <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id           = mfp1.pegging_id
              AND mfp1.peg_level                = 1
              AND mfp1.plan_id                  = mfp2.plan_id
              AND msi.BUYER_NAME      IS NOT NULL
              AND TRUNC(mfp2.DEMAND_DATE)       < TRUNC(mpd1.plan_start_date)+99
              AND mpd1.plan_id                  = mfp2.plan_id
              and ldd_date.inventory_item_id(+) = MSI.INVENTORY_ITEM_ID
              AND mfp1.prev_pegging_id    IS NULL
              AND
              (
                msi.ENFORCE_PURCHASE_LT IN (:critical_item)
                OR COALESCE(:critical_item, NULL) IS NULL
              )
          )
          req
        --(1-->'Yes',2 --> 'No') (This attribute value is Yes, if (Need by Date - Earliest Start Date) < lead time of the supply)
        UNION ALL
        SELECT
          del.*
        , NULL       current_past
        , del.Dbk1   current_past1
        , del.Dbk2   current_past2
        , del.Dbk3   current_past3
        , del.Dbk4   current_past4
        , del.Dbk5   current_past5
        , del.Dbk6   current_past6
        , del.Dbk7   current_past7
        , del.Dbk8   current_past8
        , del.Dbk9   current_past9
        , del.Dbk10  current_past10
        , del.Dbk11  current_past11
        , del.Dbk12  current_past12
        , del.Dbk13  current_past13
        , del.Dbk14  current_past14
        , del.Dbk15  current_past15
        , del.Dbk16  current_past16
        , del.Dbk17  current_past17
        , del.Dbk18  current_past18
        , del.Dbk19  current_past19
        , del.Dbk20  current_past20
        , del.DWbk1  current_pastw1
        , del.DWbk2  current_pastw2
        , del.DWbk3  current_pastw3
        , del.DWbk4  current_pastw4
        , del.DWbk5  current_pastw5
        , del.DWbk6  current_pastw6
        , del.DWbk7  current_pastw7
        , del.DWbk8  current_pastw8
        , del.DWbk9  current_pastw9
        , del.DWbk10 current_pastw10
        FROM
          (
            SELECT DISTINCT
              NULL AS PARTS_NO
            , NULL AS DESCRIPTION
            , NULL AS LT
            , NULL AS BUYER
            , NULL AS VENDOR
            , NULL AS SAFETY
            , NULL AS safety_stock
            , NULL AS MANUFACTURER
            , NULL AS TSE_STORE_OH
              -- , NULL AS Past_Demand
            , (
                SELECT
                  TO_NUMBER(NVL(SUM (ms.NEW_ORDER_QUANTITY),0))
                FROM
                  MSC_SUPPLIES         ms
                , msc_plan_definitions mpd
                WHERE
                  TRUNC(Ms.promised_date)  < TRUNC(mpd.plan_start_date)
                  AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
                  AND ms.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
                  AND mpd.plan_id          = MSI.plan_id
                  AND ms.attribute_char1   = 'NO'
                  AND ms.plan_id           = -1
                  AND MPD.PLAN_ID   IN (:P_PLAN_NAME)
                  AND ms.order_type IN (1
                                      , 8
                                      , 11)
              )
                                                                                                                            past
            , NULL                                                                                                          ORGANIZATION_CODE
            , NULL                                                                                                          ORGANIZATION_ID
            , NULL                                                                                                          PLAN_ID
            , NVL(SU_Count.sbk1,0)                                                                                          Dbk1
            , NVL(SU_Count.sbk2,0)                                                                                          Dbk2
            , NVL(SU_Count.sbk3,0)                                                                                          Dbk3
            , NVL(SU_Count.sbk4,0)                                                                                          Dbk4
            , NVL(SU_Count.sBK5,0)                                                                                          DBK5
            , NVL(SU_Count.sBK6,0)                                                                                          DBK6
            , NVL(SU_Count.sBK7,0)                                                                                          DBK7
            , NVL(SU_Count.sBK8,0)                                                                                          DBK8
            , NVL(SU_Count.sBK9,0)                                                                                          DBK9
            , NVL(SU_Count.sBK10,0)                                                                                         DBK10
            , NVL(SU_Count.sBK11,0)                                                                                         DBK11
            , NVL(SU_Count.sBK12,0)                                                                                         DBK12
            , NVL(SU_Count.sBK13,0)                                                                                         DBK13
            , NVL(SU_Count.sBK14,0)                                                                                         DBK14
            , NVL(SU_Count.sBK15,0)                                                                                         DBK15
            , NVL(SU_Count.sBK16,0)                                                                                         DBK16
            , NVL(SU_Count.sBK17,0)                                                                                         DBK17
            , NVL(SU_Count.sBK18,0)                                                                                         DBK18
            , NVL(SU_Count.sBK19,0)                                                                                         DBK19
            , NVL(SU_Count.sBK20,0)+NVL(SU_Count.sBK21,0)+NVL(SU_Count.sBK22,0)+NVL(SU_Count.sBK23,0)+NVL(SU_Count.sBK24,0) DBK20
            , NVL(SU_Count.sBK21,0)                                                                                         DBK21
            , NVL(SU_Count.sBK22,0)                                                                                         DBK22
            , NVL(SU_Count.sBK23,0)                                                                                         DBK23
            , NVL(SU_Count.sBK24,0)                                                                                         DBK24
            , NVL(SU_Count_wk.Swbk1,0)                                                                                      DWbk1
            , NVL(SU_Count_wk.Swbk2,0)                                                                                      DWbk2
            , NVL(SU_Count_wk.Swbk3,0)                                                                                      DWbk3
            , NVL(SU_Count_wk.Swbk4,0)                                                                                      DWbk4
            , NVL(SU_Count_wk.Swbk5,0)                                                                                      DWbk5
            , NVL(SU_Count_wk.Swbk6,0)                                                                                      DWbk6
            , NVL(SU_Count_wk.Swbk7,0)                                                                                      DWbk7
            , NVL(SU_Count_wk.Swbk8,0)                                                                                      DWbk8
            , NVL(SU_Count_wk.Swbk9,0)                                                                                      DWbk9
            , NVL(SU_Count_wk.Swbk10,0)                                                                                     DWbk10
            , 'Del'                                                                                                         type
            , MSI.INVENTORY_ITEM_ID
            , NULL  AS reply
            , 'Del' AS ldd
            , NULL  AS Shortage1
            , NULL  AS Shortage2
            , NULL  AS Shortage3
            , NULL  AS COO
            , NULL  AS Atos_Subinventory
              -- , NULL AS Qty_OH_min_Exp_Qty
              -- ,NULL AS Qty_OH_min_Safety_Stock
            , NULL AS Expired_Qty
            , NULL    plan_name
              -- , item_cat.CATEGORY_NAME
            FROM
              mmmsc_temp_mfp mfp1
            , mmmsc_temp_mfp mfp2
              -- , msc_system_items msi1
            , msc_system_items msi
            , SU_count
            , SU_count_wk
            , DE_count
            , DE_Count_wk
            WHERE
              1=1
              AND msi.PLAN_ID IN (:P_PLAN_NAME)
              AND
              (
                DECODE (instr(BUYER_NAME,',',1)
                        , 0, BUYER_NAME
                        , SUBSTR(BUYER_NAME,1,instr(BUYER_NAME,',', 1)-1)) IN (:P_Buyer)
                OR COALESCE(:P_Buyer, NULL) IS NULL
              )
              AND SU_count.ORGANIZATION_ID (+)     = MSI.ORGANIZATION_ID
              AND SU_count_wk.ORGANIZATION_ID(+)   = MSI.ORGANIZATION_ID
              AND SU_count.INVENTORY_ITEM_ID (+)   = MSI.INVENTORY_ITEM_ID
              AND SU_count_wk.INVENTORY_ITEM_ID(+) = MSI.INVENTORY_ITEM_ID
              AND DE_Count_wk.INVENTORY_ITEM_ID    = MSI.INVENTORY_ITEM_ID
              AND DE_count.INVENTORY_ITEM_ID       = MSI.INVENTORY_ITEM_ID
              AND msi.ORGANIZATION_CODE         LIKE '%TSE%'
              AND mfp2.plan_id IN (:p_plan_name)
              AND mfp2.inventory_item_id = msi.inventory_item_id
              AND mfp2.plan_id           = msi.plan_id
              AND mfp2.organization_id   = msi.organization_id
              -- AND msi1.item_name          <> msi.item_name
              AND mfp2.peg_level            <> 1
              AND mfp2.pegging_id           <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id        = mfp1.pegging_id
              AND mfp1.peg_level             = 1
              AND mfp1.plan_id               = mfp2.plan_id
              AND msi.BUYER_NAME   IS NOT NULL
              AND TRUNC(mfp2.DEMAND_DATE)    < TRUNC(SYSDATE)+99
              AND mfp1.prev_pegging_id IS NULL
              AND
              (
                msi.ENFORCE_PURCHASE_LT IN (:critical_item)
                OR COALESCE(:critical_item, NULL) IS NULL
              )
          )
          del
        --(1-->'Yes',2 --> 'No') (This attribute value is Yes, if (Need by Date - Earliest Start Date) < lead time of the supply)
        UNION ALL
        SELECT
          bal.*
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)                                                                                                                                                                                                     current_past
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1                                                                                                                                                                                                current_past1
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2                                                                                                                                                                                           current_past2
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3                                                                                                                                                                                      current_past3
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4                                                                                                                                                                                 current_past4
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5                                                                                                                                                                            current_past5
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6                                                                                                                                                                       current_past6
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7                                                                                                                                                                  current_past7
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8                                                                                                                                                             current_past8
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9                                                                                                                                                        current_past9
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10                                                                                                                                                  current_past10
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11                                                                                                                                            current_past11
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12                                                                                                                                      current_past12
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13                                                                                                                                current_past13
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14                                                                                                                          current_past14
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15                                                                                                                    current_past15
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16                                                                                                              current_past16
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17                                                                                                        current_past17
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18                                                                                                  current_past18
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19                                                                                            current_past19
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20                                                                                      current_past20
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1                                                        current_pastw1
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2                                                  current_pastw2
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3                                            current_pastw3
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4                                      current_pastw4
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5                                current_pastw5
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6                          current_pastw6
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6+DWbk7                    current_pastw7
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6+DWbk7+DWbk8              current_pastw8
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6+DWbk7+DWbk8+DWbk9        current_pastw9
        , FIRST_VALUE(bal.past) OVER (ORDER BY bal.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6+DWbk7+DWbk8+DWbk9+DWbk10 current_pastw10
        FROM
          (
            SELECT DISTINCT
              NULL AS PARTS_NO
            , NULL AS DESCRIPTION
            , NULL AS LT
            , NULL AS BUYER
            , NULL AS VENDOR
            , NULL AS SAFETY
            , NULL AS safety_stock
            , NULL AS MANUFACTURER
            , NULL AS TSE_STORE_OH
              -- , NULL AS Past_Demand
            , (
                SELECT
                  NVL(to_number(SUM(NEW_ORDER_QUANTITY)),0) TSE_STORE_OH
                FROM
                  MSC_SUPPLIES ms1
                WHERE
                  ms1.ORDER_TYPE IN (18
                                   , 11
                                   , 8)
                  AND msi.INVENTORY_ITEM_ID = MS1.INVENTORY_ITEM_ID
                  AND ms1.plan_id           = msi.plan_id
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
              )
              +
              (
                SELECT
                  NVL(SUM (ms.NEW_ORDER_QUANTITY),0)
                FROM
                  MSC_SUPPLIES         ms
                , msc_plan_definitions mpd
                WHERE
                  -- TRUNC(Ms.PROMISED_DATE)  < TRUNC(SYSDATE)
                  TRUNC(Ms.PROMISED_DATE)  < TRUNC(mpd.plan_start_date)
                  AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
                  AND ms.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
                  -- AND ms.plan_id           = msi.plan_id
                  AND mpd.plan_id        =msi.plan_id
                  AND ms.attribute_char1 = 'NO'
                  AND ms.plan_id         = -1
                  AND mpd.PLAN_ID   IN (:P_PLAN_NAME)
                  AND ms.order_type IN (1
                                      , 8
                                      , 11)
              )
              -
              (
                SELECT
                  TO_NUMBER(NVL(SUM (md.USING_REQUIREMENT_QUANTITY),0))
                FROM
                  msc_demands          md
                , msc_plan_definitions mpd
                WHERE
                  -- TRUNC(MD.USING_ASSEMBLY_DEMAND_DATE) < TRUNC(SYSDATE)
                  TRUNC(MD.USING_ASSEMBLY_DEMAND_DATE) < TRUNC(mpd.plan_start_date)
                  AND md.ORGANIZATION_ID               = MSI.ORGANIZATION_ID
                  AND md.INVENTORY_ITEM_ID             = MSI.INVENTORY_ITEM_ID
                  AND mpd.plan_id                      =msi.plan_id
                  AND md.plan_id                       = msi.plan_id
                  AND md.PLAN_ID IN (:P_PLAN_NAME)
              )
                                                                   AS past
            , NULL                                                 AS ORGANIZATION_CODE
            , NULL                                                 AS ORGANIZATION_ID
            , NULL                                                 AS PLAN_ID
            , NVL(SU_Count.sbk1,0)     - NVL(DE_Count.Dbk1,0)         Dbk1
            , NVL(SU_Count.sbk2,0)     - NVL(DE_Count.Dbk2,0)         Dbk2
            , NVL(SU_Count.sbk3,0)     - NVL(DE_Count.Dbk3,0)         Dbk3
            , NVL(SU_Count.sbk4,0)     - NVL(DE_Count.Dbk4,0)         Dbk4
            , NVL(SU_Count.sbk5,0)     - NVL(DE_Count.Dbk5,0)         DBK5
            , NVL(SU_Count.sbk6,0)     - NVL(DE_Count.Dbk6,0)         DBK6
            , NVL(SU_Count.sbk7,0)     - NVL(DE_Count.Dbk7,0)         DBK7
            , NVL(SU_Count.sbk8,0)     - NVL(DE_Count.Dbk8,0)         DBK8
            , NVL(SU_Count.sbk9,0)     - NVL(DE_Count.Dbk9,0)         DBK9
            , NVL(SU_Count.sbk10,0)    - NVL(DE_Count.Dbk10,0)        DBK10
            , NVL(SU_Count.sbk11,0)    - NVL(DE_Count.Dbk11,0)        DBK11
            , NVL(SU_Count.sbk12,0)    - NVL(DE_Count.Dbk12,0)        DBK12
            , NVL(SU_Count.sbk13,0)    - NVL(DE_Count.Dbk13,0)        DBK13
            , NVL(SU_Count.sbk14,0)    - NVL(DE_Count.Dbk14,0)        DBK14
            , NVL(SU_Count.sbk15,0)    - NVL(DE_Count.Dbk15,0)        DBK15
            , NVL(SU_Count.sbk16,0)    - NVL(DE_Count.Dbk16,0)        DBK16
            , NVL(SU_Count.sbk17,0)    - NVL(DE_Count.Dbk17,0)        DBK17
            , NVL(SU_Count.sbk18,0)    - NVL(DE_Count.Dbk18,0)        DBK18
            , NVL(SU_Count.sbk19,0)    - NVL(DE_Count.Dbk19,0)        DBK19
            , NVL(SU_Count.sbk20,0)    - NVL(DE_Count.Dbk20,0)        DBK20
            , NVL(SU_Count.sbk21,0)    - NVL(DE_Count.Dbk21,0)        DBK21
            , NVL(SU_Count.sbk22,0)    - NVL(DE_Count.Dbk22,0)        DBK22
            , NVL(SU_Count.sbk23,0)    - NVL(DE_Count.Dbk23,0)        DBK23
            , NVL(SU_Count.sbk24,0)    - NVL(DE_Count.Dbk24,0)        DBK24
            , NVL(SU_Count_wk.Swbk1,0) - NVL(DE_Count_wk.DWbk1,0)     DWbk1
            , NVL(SU_Count_wk.Swbk2,0) - NVL(DE_Count_wk.DWbk2,0)     DWbk2
            , NVL(SU_Count_wk.Swbk3,0) - NVL(DE_Count_wk.DWbk3,0)     DWbk3
            , NVL(SU_Count_wk.Swbk4,0) - NVL(DE_Count_wk.DWbk4,0)     DWbk4
            , NVL(SU_Count_wk.Swbk5,0) - NVL(DE_Count_wk.DWbk5,0)     DWbk5
            , NVL(SU_Count_wk.Swbk6,0) - NVL(DE_Count_wk.DWbk6,0)     DWbk6
            , NVL(SU_Count_wk.Swbk7,0) - NVL(DE_Count_wk.DWbk7,0)     DWbk7
            , NVL(SU_Count_wk.Swbk8,0) - NVL(DE_Count_wk.DWbk8,0)     DWbk8
            , NVL(SU_Count_wk.Swbk9,0) - NVL(DE_Count_wk.DWbk9,0)     DWbk9
            , NVL(SU_Count_wk.Swbk10,0)- NVL(DE_Count_wk.DWbk10,0)    DWbk10
              -- , NULL                                            Demand_raw_date
              -- , NULL supply_raw_date
            , 'Bal Without SS' type
            , MSI.INVENTORY_ITEM_ID
            , NULL AS reply
            , NULL AS ldd
            , NULL AS Shortage1
            , NULL AS Shortage2
            , NULL AS Shortage3
            , NULL AS COO
            , NULL AS Atos_Subinventory
              -- , NULL AS Qty_OH_min_Exp_Qty
              -- ,NULL AS Qty_OH_min_Safety_Stock
            , NULL AS Expired_Qty
            , NULL    plan_name
              -- , item_cat.CATEGORY_NAME
            FROM
              mmmsc_temp_mfp mfp1
            , mmmsc_temp_mfp mfp2
              -- , msc_system_items msi1
            , msc_system_items msi
            , DE_Count
            , SU_count
            , DE_Count_wk
            , SU_count_wk
            WHERE
              1=1
              AND mfp1.PLAN_ID IN (:P_PLAN_NAME)
              AND
              (
                DECODE (instr(BUYER_NAME,',',1)
                        , 0, BUYER_NAME
                        , SUBSTR(BUYER_NAME,1,instr(BUYER_NAME,',', 1)-1)) IN (:P_Buyer)
                OR COALESCE(:P_Buyer, NULL) IS NULL
              )
              AND DE_Count.INVENTORY_ITEM_ID       = MSI.INVENTORY_ITEM_ID
              AND DE_Count_wk.INVENTORY_ITEM_ID    = MSI.INVENTORY_ITEM_ID
              AND SU_count.ORGANIZATION_ID(+)      = MSI.ORGANIZATION_ID
              AND SU_count_wk.ORGANIZATION_ID(+)   = MSI.ORGANIZATION_ID
              AND SU_count.INVENTORY_ITEM_ID(+)    = MSI.INVENTORY_ITEM_ID
              AND SU_count_wk.INVENTORY_ITEM_ID(+) = MSI.INVENTORY_ITEM_ID
              AND msi.ORGANIZATION_CODE         LIKE '%TSE%'
              AND mfp2.plan_id IN (:p_plan_name)
              AND mfp2.inventory_item_id     = msi.inventory_item_id
              AND mfp2.plan_id               = msi.plan_id
              AND mfp2.organization_id       = msi.organization_id
              AND mfp2.peg_level            <> 1
              AND mfp2.pegging_id           <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id        = mfp1.pegging_id
              AND mfp1.peg_level             = 1
              AND mfp1.plan_id               = mfp2.plan_id
              AND msi.BUYER_NAME   IS NOT NULL
              AND TRUNC(mfp2.DEMAND_DATE)    < TRUNC(SYSDATE)+99
              AND mfp1.prev_pegging_id IS NULL
              AND
              (
                msi.ENFORCE_PURCHASE_LT IN (:critical_item)
                OR COALESCE(:critical_item, NULL) IS NULL
              )
          )
          bal
        union all
        SELECT
          bal_SS.*
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)                                                                                                                                                                                                     current_past
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1                                                                                                                                                                                                current_past1
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2                                                                                                                                                                                           current_past2
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3                                                                                                                                                                                      current_past3
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4                                                                                                                                                                                 current_past4
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5                                                                                                                                                                            current_past5
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6                                                                                                                                                                       current_past6
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7                                                                                                                                                                  current_past7
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8                                                                                                                                                             current_past8
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9                                                                                                                                                        current_past9
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10                                                                                                                                                  current_past10
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11                                                                                                                                            current_past11
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12                                                                                                                                      current_past12
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13                                                                                                                                current_past13
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14                                                                                                                          current_past14
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15                                                                                                                    current_past15
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16                                                                                                              current_past16
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17                                                                                                        current_past17
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18                                                                                                  current_past18
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19                                                                                            current_past19
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20                                                                                      current_past20
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1                                                        current_pastw1
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2                                                  current_pastw2
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3                                            current_pastw3
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4                                      current_pastw4
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5                                current_pastw5
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6                          current_pastw6
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6+DWbk7                    current_pastw7
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6+DWbk7+DWbk8              current_pastw8
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6+DWbk7+DWbk8+DWbk9        current_pastw9
        , FIRST_VALUE(bal_SS.past) OVER (ORDER BY bal_SS.past ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)+Dbk1+Dbk2+Dbk3+Dbk4+Dbk5+Dbk6+Dbk7+Dbk8+Dbk9+Dbk10+Dbk11+Dbk12+Dbk13+Dbk14+Dbk15+Dbk16+Dbk17+Dbk18+Dbk19+Dbk20+Dbk21+Dbk22+Dbk23+Dbk24+DWbk1+DWbk2+DWbk3+DWbk4+DWbk5+DWbk6+DWbk7+DWbk8+DWbk9+DWbk10 current_pastw10
        FROM
          (
            SELECT DISTINCT
              NULL AS PARTS_NO
            , NULL AS DESCRIPTION
            , NULL AS LT
            , NULL AS BUYER
            , NULL AS VENDOR
            , NULL AS SAFETY
            , ss.safety_stock
            , NULL AS MANUFACTURER
            , NULL AS TSE_STORE_OH
              -- , NULL AS Past_Demand
            , (
                SELECT
                  NVL(to_number(SUM(NEW_ORDER_QUANTITY)),0) TSE_STORE_OH
                FROM
                  MSC_SUPPLIES ms1
                WHERE
                  ms1.ORDER_TYPE IN (18
                                   , 11
                                   , 8)
                  AND msi.INVENTORY_ITEM_ID = MS1.INVENTORY_ITEM_ID
                  AND ms1.plan_id           = msi.plan_id
                  AND ms1.PLAN_ID IN (:P_PLAN_NAME)
              )
              +
              (
                SELECT
                  NVL(SUM (ms.NEW_ORDER_QUANTITY),0)
                FROM
                  MSC_SUPPLIES         ms
                , msc_plan_definitions mpd
                WHERE
                  -- TRUNC(Ms.PROMISED_DATE)  < TRUNC(SYSDATE)
                  TRUNC(Ms.PROMISED_DATE)  < TRUNC(mpd.plan_start_date)
                  AND ms.ORGANIZATION_ID   = MSI.ORGANIZATION_ID
                  AND ms.INVENTORY_ITEM_ID = MSI.INVENTORY_ITEM_ID
                  -- AND ms.plan_id           = msi.plan_id
                  AND mpd.plan_id        =msi.plan_id
                  AND ms.attribute_char1 = 'NO'
                  AND ms.plan_id         = -1
                  AND mpd.PLAN_ID   IN (:P_PLAN_NAME)
                  AND ms.order_type IN (1
                                      , 8
                                      , 11)
              )
              -
              (
                SELECT
                  TO_NUMBER(NVL(SUM (md.USING_REQUIREMENT_QUANTITY),0))
                FROM
                  msc_demands          md
                , msc_plan_definitions mpd
                WHERE
                  -- TRUNC(MD.USING_ASSEMBLY_DEMAND_DATE) < TRUNC(SYSDATE)
                  TRUNC(MD.USING_ASSEMBLY_DEMAND_DATE) < TRUNC(mpd.plan_start_date)
                  AND md.ORGANIZATION_ID               = MSI.ORGANIZATION_ID
                  AND md.INVENTORY_ITEM_ID             = MSI.INVENTORY_ITEM_ID
                  AND mpd.plan_id                      =msi.plan_id
                  AND md.plan_id                       = msi.plan_id
                  AND md.PLAN_ID IN (:P_PLAN_NAME)
              )
              -(ss.safety_stock)                                             AS past
            , NULL                                                           AS ORGANIZATION_CODE
            , NULL                                                           AS ORGANIZATION_ID
            , NULL                                                           AS PLAN_ID
            , NVL(SU_Count.sbk1,0)     - NVL(DE_Count.Dbk1,0) 					    Dbk1
            , NVL(SU_Count.sbk2,0)     - NVL(DE_Count.Dbk2,0)                       Dbk2
            , NVL(SU_Count.sbk3,0)     - NVL(DE_Count.Dbk3,0)                       Dbk3
            , NVL(SU_Count.sbk4,0)     - NVL(DE_Count.Dbk4,0)                       Dbk4
            , NVL(SU_Count.sbk5,0)     - NVL(DE_Count.Dbk5,0)                       DBK5
            , NVL(SU_Count.sbk6,0)     - NVL(DE_Count.Dbk6,0)                       DBK6
            , NVL(SU_Count.sbk7,0)     - NVL(DE_Count.Dbk7,0)                       DBK7
            , NVL(SU_Count.sbk8,0)     - NVL(DE_Count.Dbk8,0)                       DBK8
            , NVL(SU_Count.sbk9,0)     - NVL(DE_Count.Dbk9,0)                       DBK9
            , NVL(SU_Count.sbk10,0)    - NVL(DE_Count.Dbk10,0)                      DBK10
            , NVL(SU_Count.sbk11,0)    - NVL(DE_Count.Dbk11,0)                      DBK11
            , NVL(SU_Count.sbk12,0)    - NVL(DE_Count.Dbk12,0)                      DBK12
            , NVL(SU_Count.sbk13,0)    - NVL(DE_Count.Dbk13,0)                      DBK13
            , NVL(SU_Count.sbk14,0)    - NVL(DE_Count.Dbk14,0)                      DBK14
            , NVL(SU_Count.sbk15,0)    - NVL(DE_Count.Dbk15,0)                      DBK15
            , NVL(SU_Count.sbk16,0)    - NVL(DE_Count.Dbk16,0)                      DBK16
            , NVL(SU_Count.sbk17,0)    - NVL(DE_Count.Dbk17,0)                      DBK17
            , NVL(SU_Count.sbk18,0)    - NVL(DE_Count.Dbk18,0)                      DBK18
            , NVL(SU_Count.sbk19,0)    - NVL(DE_Count.Dbk19,0)                      DBK19
            , NVL(SU_Count.sbk20,0)    - NVL(DE_Count.Dbk20,0)                      DBK20
            , NVL(SU_Count.sbk21,0)    - NVL(DE_Count.Dbk21,0)                      DBK21
            , NVL(SU_Count.sbk22,0)    - NVL(DE_Count.Dbk22,0)                      DBK22
            , NVL(SU_Count.sbk23,0)    - NVL(DE_Count.Dbk23,0)                      DBK23
            , NVL(SU_Count.sbk24,0)    - NVL(DE_Count.Dbk24,0)                      DBK24
            , NVL(SU_Count_wk.Swbk1,0) - NVL(DE_Count_wk.DWbk1,0)                   DWbk1
            , NVL(SU_Count_wk.Swbk2,0) - NVL(DE_Count_wk.DWbk2,0)                   DWbk2
            , NVL(SU_Count_wk.Swbk3,0) - NVL(DE_Count_wk.DWbk3,0)                   DWbk3
            , NVL(SU_Count_wk.Swbk4,0) - NVL(DE_Count_wk.DWbk4,0)                   DWbk4
            , NVL(SU_Count_wk.Swbk5,0) - NVL(DE_Count_wk.DWbk5,0)                   DWbk5
            , NVL(SU_Count_wk.Swbk6,0) - NVL(DE_Count_wk.DWbk6,0)                   DWbk6
            , NVL(SU_Count_wk.Swbk7,0) - NVL(DE_Count_wk.DWbk7,0)                   DWbk7
            , NVL(SU_Count_wk.Swbk8,0) - NVL(DE_Count_wk.DWbk8,0)                   DWbk8
            , NVL(SU_Count_wk.Swbk9,0) - NVL(DE_Count_wk.DWbk9,0)                   DWbk9
            , NVL(SU_Count_wk.Swbk10,0)- NVL(DE_Count_wk.DWbk10,0)                  DWbk10
            , 'Bal With SS' type
            , MSI.INVENTORY_ITEM_ID
            , NULL AS reply
            , NULL AS ldd
            , NULL AS Shortage1
            , NULL AS Shortage2
            , NULL AS Shortage3
            , NULL AS COO
            , NULL AS Atos_Subinventory
            , NULL AS Expired_Qty
            , NULL    plan_name
            FROM
              mmmsc_temp_mfp mfp1
            , mmmsc_temp_mfp mfp2
            , msc_system_items msi
            , DE_Count
            , SU_count
            , DE_Count_wk
            , SU_count_wk
            , Safety_Stock ss
            WHERE
              1=1
              AND mfp1.PLAN_ID IN (:P_PLAN_NAME)
              AND
              (
                DECODE (instr(BUYER_NAME,',',1)
                        , 0, BUYER_NAME
                        , SUBSTR(BUYER_NAME,1,instr(BUYER_NAME,',', 1)-1)) IN (:P_Buyer)
                OR COALESCE(:P_Buyer, NULL) IS NULL
              )
              AND DE_Count.INVENTORY_ITEM_ID       = MSI.INVENTORY_ITEM_ID
              AND DE_Count_wk.INVENTORY_ITEM_ID    = MSI.INVENTORY_ITEM_ID
              AND SU_count.ORGANIZATION_ID(+)      = MSI.ORGANIZATION_ID
              AND SU_count_wk.ORGANIZATION_ID(+)   = MSI.ORGANIZATION_ID
              AND SU_count.INVENTORY_ITEM_ID(+)    = MSI.INVENTORY_ITEM_ID
              AND SU_count_wk.INVENTORY_ITEM_ID(+) = MSI.INVENTORY_ITEM_ID
              AND msi.ORGANIZATION_CODE         LIKE '%TSE%'
              AND mfp2.plan_id IN (:p_plan_name)
              AND mfp2.inventory_item_id     = msi.inventory_item_id
              AND mfp2.plan_id               = msi.plan_id
              AND mfp2.organization_id       = msi.organization_id
              AND mfp2.peg_level            <> 1
              AND mfp2.pegging_id           <> mfp2.end_pegging_id
              AND mfp2.end_pegging_id        = mfp1.pegging_id
              AND mfp1.peg_level             = 1
              AND mfp1.plan_id               = mfp2.plan_id
              AND msi.BUYER_NAME   IS NOT NULL
              AND TRUNC(mfp2.DEMAND_DATE)    < TRUNC(SYSDATE)+99
              AND mfp1.prev_pegging_id IS NULL
              and msi.inventory_item_id      = ss.inventory_item_id
              AND
              (
                msi.ENFORCE_PURCHASE_LT IN (:critical_item)
                OR COALESCE(:critical_item, NULL) IS NULL
              )
          )
          bal_SS
      )
      A
      -- , dates_select
    WHERE
      (
        A.VENDOR IN (:P_VENDOR)
        OR COALESCE(:P_VENDOR, NULL) IS NULL
      )
      -- and PARTS_NO in ('00000038F7678')
    ORDER BY
      INVENTORY_ITEM_ID
    , type DESC
  )
  B
  --)