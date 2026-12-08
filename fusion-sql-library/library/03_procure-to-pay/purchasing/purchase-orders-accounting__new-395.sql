-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINES_ALL, PO_NUMBER, PO_ORIG_LINE_LOCATIONS_ALL_V, PO_VERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 395.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Weekly as
  (
    SELECT
      rownum                  id
    , d                       wk_strt_date
    , (mcw.WEEK_START_DATE+6) wk_End_date
    FROM
      (
        SELECT
          TRUNC(sysdate) + rownum -365 AS d
        FROM
          dual
          CONNECT BY level <= 365
      )
    , ZMM_SR_WEEK_START_DATES mcw
    WHERE
      1=1
      -- TO_CHAR(d,'DY') NOT IN ('6'
      -- ,'7')
      AND TRUNC(d) = TRUNC(mcw.WEEK_START_DATE)
      AND TRUNC(d) < TRUNC(SYSDATE)
  )
, PO_ORIG_LINE_LOCATIONS AS
  (
    SELECT
      PO_HEADER_ID
    , LINE_LOCATION_ID
    , (
        SELECT
          MIN(PROMISED_DATE)
        FROM
          PO_LINE_LOCATIONS_ARCHIVE_ALL pllaa
        WHERE
          pllaa.ENTITY_CO_DISPOSITION = 'ACCEPTED'
          AND POLLV.LINE_LOCATION_ID  = pllaa.LINE_LOCATION_ID
          AND pllaa.FROM_CO_SEQ       =
          (
            SELECT
              MIN(FROM_CO_SEQ)
            FROM
              PO_LINE_LOCATIONS_ARCHIVE_ALL plla
            WHERE
              plla.LINE_LOCATION_ID            = pllaa.LINE_LOCATION_ID
              AND plla.ENTITY_CO_DISPOSITION   = 'ACCEPTED'
              AND plla.PROMISED_DATE IS NOT NULL
          )
      )
                          PROMISED_DATE
    , POLLV.promised_date xx_promised_date
    FROM
      PO_ORIG_LINE_LOCATIONS_ALL_V POLLV
  )
-- select
-- b.*
-- , Case b.DenseRankCSD != b.DenseRankCSD then OCSD else
-- from
-- (
select *
from
  (
    select
      case
        when b.Lag_DR_CSD = b.DenseRankCSD
          then null
          else b.OCSD
      end OCSD1
    , b.PO_header_id
    , b.PO_Number
    , b.creation_date
    , b.po_line_id
    , b.line_location_id
	, b.DENSERANKCSD
	, b.wk_strt_date
    from
      (
        select
          A.*
        , Lag(A.DenseRankCSD) over (Partition by A.line_location_id order by
                                    A.DenseRankCSD ) Lag_DR_CSD
        , wk.wk_strt_date
        from
          (
            SELECT distinct
                              Header.PO_header_id
            , Header.Segment1 PO_Number
            , Header.creation_date
            , pll.po_line_id
            , pll.line_location_id
              -- , pll.attribute_date6 OCSD
            , pll.last_update_date OCSD
            , DENSE_Rank() over (PARTITION BY pll.line_location_id ORDER BY
                                 nvl(pll.last_update_date,sysdate-3650) ) DenseRankCSD
            from
              PO_HEADERS_ALL                Header
            , po_versions                   Version
            , po_line_locations_archive_all pll
            , po_lines_all                  pla
            where
              1                       =1
              and Header.PO_HEADER_ID = Version.PO_HEADER_ID
              and Header.PO_HEADER_ID = pll.PO_HEADER_ID
              and pla.po_line_id      = pll.po_line_id
              and pla.po_HEADER_id    = Header.po_header_id
              and pll.from_co_seq    <= version.co_sequence
              and pll.to_co_seq       >version.co_sequence
              -- AND Header.PO_header_id     = 3951
              and pll.LINE_LOCATION_ID = 9656
              -- and Header.Segment1      = 'PH-1234-C'
              -- and pll.LINE_LOCATION_ID = 73
            order by
              pll.line_location_id
              -- , version.version_id
              -- , Version.APPROVED_DATE
          )
                 A
        , weekly wk
        where
          1=1
          and TRUNC(wk.wk_strt_date) between trunc(A.creation_date) and trunc(sysdate)
        order by
          wk.wk_strt_date
        , a.DenseRankCSD
      )
      B
/*   )
  pivot (max(OCSD1) for DENSERANKCSD in (1  as CO1
                                       , 2  as CO2
                                       , 3  as CO3
                                       , 4  as CO4
                                       , 5  as CO5
                                       , 6  as CO6
                                       , 7  as CO7
                                       , 8  as CO8
                                       , 9  as CO9
                                       , 10 as CO10
                                       , 11 as CO11
                                       , 12 as CO12
                                       , 13 as CO13
                                       , 14 as CO14
                                       , 15 as CO15
                                       , 16 as CO16
                                       , 17 as CO17
                                       , 18 as CO18
                                       , 19 as CO19
                                       , 20 as CO20 ))
order by
  WK_STRT_DATE */