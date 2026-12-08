-- ============================================================
-- REPORT  : Shipments Items (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ARCHIVE_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, PO_VERSIONS
-- PARAMS  : :P_LINE_NUM, :P_SEGMENT1, :P_SHIPMENT_NUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 461.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 -- Change Log UAT
--  **********************************************************************
--  Date         Author   Issue#/Ticket                 Change
--  5Jul22       Uday     Inital development
-- 10Jul22		 Uday	  							Modification to get the content based upon the UNIQUE_ID grouping
-- **********************************************************************
SELECT *
FROM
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
        , pll.PROMISED_DATE OCSD
        , pll.PROMISED_DATE
        , lag(pll.PROMISED_DATE) over (PARTITION BY pll.line_location_id ORDER BY
                                       to_number(NVL(version.co_num,'0'))) LAGOCSD
        , NVL
            (
              CASE
                WHEN pll.PROMISED_DATE = lag(pll.PROMISED_DATE) over (PARTITION BY pll.line_location_id ORDER BY
                                                                      to_number(NVL(version.co_num,'0')))
                  THEN NULL
                  ELSE to_number(NVL(version.co_num,'0'))
              END,-99
            )
          DenseRankCSD
        , version.approved_date
        , to_number(NVL(version.co_num,'0')) co_num
        , itm.item_number
        , pla.ITEM_DESCRIPTION
        FROM
          PO_HEADERS_ALL                Header
        , po_versions                   Version
        , po_line_locations_archive_all pll
        , po_lines_all                  pla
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
          AND itm.inventory_item_id         = pla.item_id
          AND psp.PRC_BU_ID                 = Header.PRC_BU_ID
          AND psp.INVENTORY_ORGANIZATION_ID = itm.ORGANIZATION_ID
          AND
          (
            Header.po_header_id IN (:p_Segment1)
            OR COALESCE(:p_Segment1,NULL) IS NULL
          )
          AND
          (
            pla.po_line_id IN (:p_line_num)
            OR COALESCE(:p_line_num,NULL) IS NULL
          )
          AND
          (
            pll.line_location_id IN(:p_shipment_num)
            OR COALESCE(:p_shipment_num,NULL) IS NULL
          )
        ORDER BY
          pll.line_location_id
      )
    , int_layer AS
      (
        SELECT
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
        , Lag(iq.DenseRankCSD) over (PARTITION BY iq.line_location_id ORDER BY
                                     iq.DenseRankCSD ) Lag_DR_CSD
        , DENSE_RANK() over (PARTITION BY iq.line_location_id ORDER BY
                             iq.DenseRankCSD) DenseRankCSD
        FROM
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
        , rd.item_number
        , rd.item_description
        , to_number(NVL(rd.co_num,'0')) co_num
        , CASE
            WHEN (
                NVL(approved_date,creation_date) BETWEEN wk.wk_strt_date AND wk.wk_End_date --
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
    SELECT *
    FROM
      (
        SELECT
          po_number
        , TO_CHAR(wk_strt_date,'DD-MON-YY','nls_date_language=english') wk_strt_date
        , TO_CHAR(ocsd,'DD-MON-YY','nls_date_language=english')         ocsd
        , po_line_id
        , line_location_id
        , po_line_id||
          '~'       ||
            line_location_id Unique_id
        , po_number ||
          '~'       ||
            line_num||
          '~'       ||
            shipment_num    TAB_NAME
        , (DENSERANKCSD -1) DENSERANKCSD
        , shipment_num
        , line_num
        , TO_CHAR(wk_strt_date,'iw') wk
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