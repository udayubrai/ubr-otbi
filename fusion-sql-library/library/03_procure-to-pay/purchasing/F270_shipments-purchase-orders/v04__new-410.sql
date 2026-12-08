-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINES_ALL, PO_ORIG_LINE_LOCATIONS, PO_ORIG_LINE_LOCATIONS_ALL_V, PO_VERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 410.sql (last saved 2025-07-28)
-- FAMILY  : F270 (variant)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Weekly AS
  (
    SELECT
      rownum                  id
    , d                       wk_strt_date
    , (mcw.WEEK_START_DATE+6) wk_End_date
    FROM
      (
        SELECT
          TRUNC(SYSDATE) + rownum -365 AS d
        FROM
          dual
          CONNECT BY level <= 365
      )
    , ZMM_SR_WEEK_START_DATES mcw
    WHERE
      1=1
      AND TRUNC(d) = TRUNC(mcw.WEEK_START_DATE)
      AND TRUNC(d) < TRUNC(SYSDATE)
	  order by wk_strt_date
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
, inner_query AS
  (
    SELECT
      Header.PO_header_id
    , Header.Segment1 PO_Number
    , Header.creation_date
    , pll.po_line_id
    , pll.line_location_id
    , pll.shipment_num
    , pla.line_num
    , NVL(pll.attribute_date6, ORIG.PROMISED_DATE) OCSD
    , DENSE_Rank() over (PARTITION BY pll.line_location_id ORDER BY
                         NVL(pll.last_update_date,SYSDATE-3650) ) DenseRankCSD
    , version.approved_date
    , version.co_num
    FROM
      PO_HEADERS_ALL                Header
    , po_versions                   Version
    , po_line_locations_archive_all pll
    , po_lines_all                  pla
    , PO_ORIG_LINE_LOCATIONS        ORIG
    WHERE
      1                        =1
      AND Header.PO_HEADER_ID  = Version.PO_HEADER_ID
      AND Header.PO_HEADER_ID  = pll.PO_HEADER_ID
      AND pla.po_line_id       = pll.po_line_id
      AND pla.po_HEADER_id     = Header.po_header_id
      AND pll.from_co_seq     <= version.co_sequence
      AND pll.to_co_seq        >version.co_sequence
      AND pll.LINE_LOCATION_ID = ORIG.LINE_LOCATION_ID(+)
      AND pll.LINE_LOCATION_ID = 14638
    ORDER BY
      pll.line_location_id
  )
, int_layer as
  (
    select
      iq.*
    , Lag(iq.DenseRankCSD) over (Partition by iq.line_location_id order by
                                 iq.DenseRankCSD ) Lag_DR_CSD
    from
      inner_query iq
  )
, new_second_layer AS
  (
    SELECT
      rd.po_header_id
    , rd.po_number
    , rd.po_line_id
    , rd.line_location_id
    , rd.shipment_num
    , rd.line_num
    , rd.creation_date
    , rd.DENSERANKCSD
    , rd.ocsd ocsd_raw
    , rd.approved_date
    , wk.wk_strt_date
    , rd.Lag_DR_CSD
    , CASE
        WHEN (
            approved_date BETWEEN wk.wk_strt_date AND wk.wk_End_date
          )
          THEN rd.ocsd
          ELSE NULL
      END ocsd
    FROM
      int_layer rd
    , weekly    wk
    WHERE
      1=1
      AND wk.wk_strt_date BETWEEN TRUNC(rd.creation_date,'iw') AND TRUNC(SYSDATE,'iw')
	  order by wk_strt_date

  )
-- select * from new_second_layer
SELECT *
FROM
  (
    SELECT
      po_number
    , to_char(wk_strt_date,'DD-MON-YY','nls_date_language=english') wk_strt_date
    , to_char(ocsd,'DD-MON-YY','nls_date_language=english') ocsd
	-- , ocsd
	-- ,wk_strt_date
    , line_location_id
    , DENSERANKCSD
    , shipment_num
    , line_num
    FROM
      new_second_layer
  )
  pivot (MAX(OCSD) FOR DENSERANKCSD IN (1  AS CO1
                                      , 2  AS CO2
                                      , 3  AS CO3
                                      , 4  AS CO4
                                      , 5  AS CO5
                                      , 6  AS CO6
                                      , 7  AS CO7
                                      , 8  AS CO8
                                      , 9  AS CO9
                                      , 10 AS CO10
                                      , 11 AS CO11
                                      , 12 AS CO12
                                      , 13 AS CO13
                                      , 14 AS CO14
                                      , 15 AS CO15
                                      , 16 AS CO16
                                      , 17 AS CO17
                                      , 18 AS CO18
                                      , 19 AS CO19
                                      , 20 AS CO20 ))
 -- ORDER BY wk_strt_date('DD-MON-YY', '%dd/%MON/%YY')
  -- wk_strt_date