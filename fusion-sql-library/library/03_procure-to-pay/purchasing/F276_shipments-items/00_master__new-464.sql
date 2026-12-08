-- ============================================================
-- REPORT  : Shipments Items (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINES_ALL, PO_ORIG_LINE_LOCATIONS, PO_ORIG_LINE_LOCATIONS_ALL_V, PO_SYSTEM_PARAMETERS_ALL, PO_VERSIONS
-- PARAMS  : :P_SEGMENT1
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 464.sql (last saved 2025-07-28)
-- FAMILY  : F276 (master)
-- TAGS    : shipments, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
  (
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
          -- TO_CHAR(d,'DY') NOT IN ('6'
          -- ,'7')
          AND TRUNC(d)  = TRUNC(mcw.WEEK_START_DATE)
          AND TRUNC(d) <= TRUNC(SYSDATE)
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
          --DISTINCT
          Header.PO_header_id
        , Header.Segment1 PO_Number
        , Header.creation_date
        , pll.po_line_id
        , pll.line_location_id
        , pll.shipment_num
        , pla.line_num
          -- , pll.attribute_date6  OCSD_temp
          -- , pll.last_update_date OCSD
          -- , pll.attribute_date6
          -- , ORIG.PROMISED_DATE
          -- , NVL(pll.attribute_date6, ORIG.PROMISED_DATE) OCSD
        , pll.PROMISED_DATE OCSD
        , pll.PROMISED_DATE
          -- , lag(NVL(pll.attribute_date6, ORIG.PROMISED_DATE)) over (PARTITION by pll.line_location_id ORDER BY
          -- to_number(nvl(version.co_num,'0'))) LAGOCSD
        , lag(pll.PROMISED_DATE) over (PARTITION by pll.line_location_id ORDER BY
                                       to_number(nvl(version.co_num,'0'))) LAGOCSD
          -- , DENSE_Rank() over (PARTITION BY pll.line_location_id ORDER BY
          -- NVL(NVL(pll.attribute_date6, ORIG.PROMISED_DATE),SYSDATE-3650) ) DenseRankCSD
        , nvl
            (
              Case
                when pll.PROMISED_DATE = lag(pll.PROMISED_DATE) over (PARTITION by pll.line_location_id ORDER BY
                                                                      to_number(nvl(version.co_num,'0')))
                  then null
                  else to_number(nvl(version.co_num,'0'))
              end,-99
            )
          DenseRankCSD
          -- , version.co_sequence
        , version.approved_date
        , to_number(nvl(version.co_num,'0')) co_num
          -- , version.co_num
        , itm.item_number
        , pla.ITEM_DESCRIPTION
        FROM
          PO_HEADERS_ALL                Header
        , po_versions                   Version
        , po_line_locations_archive_all pll
        , po_lines_all                  pla
        , PO_ORIG_LINE_LOCATIONS        ORIG
        , egp_system_items_vl           itm
        , PO_SYSTEM_PARAMETERS_ALL      psp
        WHERE
          1                                 =1
          AND Header.PO_HEADER_ID           = Version.PO_HEADER_ID
          AND Header.PO_HEADER_ID           = pll.PO_HEADER_ID
          AND pla.po_line_id                = pll.po_line_id
          AND pla.po_HEADER_id              = Header.po_header_id
          AND pll.from_co_seq              <= version.co_sequence
          AND pll.to_co_seq                 >version.co_sequence
          AND pll.LINE_LOCATION_ID          = ORIG.LINE_LOCATION_ID(+)
          and itm.inventory_item_id         = pla.item_id
          and psp.PRC_BU_ID                 = Header.PRC_BU_ID
          and psp.INVENTORY_ORGANIZATION_ID = itm.ORGANIZATION_ID
          -- AND Header.PO_header_id     = 3951
          -- AND Header.PO_header_id  = 4962 -- BIT-1343-T
          -- AND pll.LINE_LOCATION_ID = 9656
          -- AND pll.LINE_LOCATION_ID = 14638
          -- AND pll.LINE_LOCATION_ID = 441
          -- AND pll.PO_LINE_ID       = 10306
          -- and Header.Segment1      = 'PH-1234-C'
          -- and pll.LINE_LOCATION_ID = 73
          AND
          (
            Header.po_header_id in (:p_Segment1)
            or coalesce(:p_Segment1,null) is NULL
          )
          -- AND
          -- (
          -- pla.po_line_id in (:p_line_num)
          -- or coalesce(:p_line_num,null) is NULL
          -- )
          -- AND
          -- (
          -- pll.line_location_id in(:p_shipment_num)
          -- or coalesce(:p_shipment_num,null) is NULL
          -- )
        ORDER BY
          pll.line_location_id
      )
      -- select *
      -- from
      -- inner_query
      -- order by
      -- co_num
    , int_layer as
      (
        select
          iq.po_header_id
        , iq.po_number
        , iq.po_line_id
        , iq.line_location_id
        , iq.shipment_num
        , iq.line_num
        , iq.creation_date
        , iq.DENSERANKCSD Raw_dnsrak
        , iq.ocsd
        , iq.approved_date
        , iq.item_number
        , iq.item_description
        , iq.co_num
        , Lag(iq.DenseRankCSD) over (Partition by iq.line_location_id order by
                                     iq.DenseRankCSD ) Lag_DR_CSD
        , DENSE_RANK() over (Partition by iq.line_location_id order by
                             iq.DenseRankCSD) DenseRankCSD
        from
          inner_query iq
      )
      -- select * from int_layer
    , new_second_layer AS
      (
        -- select *
        -- from
        -- (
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
          -- , rd.Lag_DR_CSD
        , rd.item_number
        , rd.item_description
          -- , rd.co_num
        , to_number(nvl(rd.co_num,'0')) co_num
          -- , rank() over (Partition by rd.line_location_id order by
          -- wk.wk_strt_date) RN
        , CASE
            WHEN (
                nvl(approved_date,creation_date) BETWEEN wk.wk_strt_date AND wk.wk_End_date --
                ---or nvl(Lag_DR_CSD,0) != DENSERANKCSD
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
      )
    -- SELECT *
    -- FROM
    -- new_second_layer
    -- order by
    -- wk_strt_date
    -- , DENSERANKCSD
    SELECT *
    FROM
      (
        SELECT
          po_number
        , to_char(wk_strt_date,'DD-MON-YY','nls_date_language=english') wk_strt_date
        , to_char(ocsd,'DD-MON-YY','nls_date_language=english')         ocsd
        , po_line_id
        , line_location_id
        , po_line_id||
          '~'       ||
                            line_location_id Unique_id
		, po_number||
          '~'       ||line_num||
          '~'       ||shipment_num TAB_NAME
        , (DENSERANKCSD -1) DENSERANKCSD
        , shipment_num
        , line_num
        , to_char(wk_strt_date,'iw') wk
        , item_number
        , item_description
        FROM
          new_second_layer
        ORDER BY
          wk
      )
      pivot (MAX(OCSD) FOR DENSERANKCSD IN (
                                            -- 0  AS CO0
                                            1  AS CO1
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
  )
ORDER BY
  wk