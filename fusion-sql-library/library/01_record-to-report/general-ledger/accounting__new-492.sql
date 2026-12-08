-- ============================================================
-- REPORT  : Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 492.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T289721.C484802159 as c1
    , T289721.C10223035  as c2
	, T289721.segment1 as c3
    from
      (
        SELECT
          V220481105.CONCAT_VALUES AS C484802159
        , V498378102.NAME496       AS C10223035
        , V498378102.LEDGER_ID     AS PKA_LedgerId0
        , V220481105.s_g_0         AS PKA_s_g_00
		, V220481105.segment1
        FROM
          (
            SELECT
              /*+ qb_name(LedgerPVO) */
              Ledger.CHART_OF_ACCOUNTS_ID
            , Ledger.LEDGER_ID
            , Ledger.NAME AS NAME496
            , Ledger.INTERCO_GAIN_LOSS_CCID
            , Ledger.RET_EARN_CODE_COMBINATION_ID
            FROM
              GL_LEDGERS Ledger
            WHERE
              (
                (
                  Ledger.OBJECT_TYPE_CODE = 'L'
                )
              )
          )
          V498378102
        , (
            SELECT
              BIFlexfieldEO.CODE_COMBINATION_ID  AS s_g_0
            , BIFlexfieldEO.CHART_OF_ACCOUNTS_ID AS s_g_1
            , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 1117, BIFlexfieldEO.SEGMENT1||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT2                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT3                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT4                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT5                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT6                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT7
                      , null)) AS CONCAT_VALUES
            , BIFlexfieldEO.SEGMENT1
            , BIFlexfieldEO.SEGMENT2
            , BIFlexfieldEO.SEGMENT3
            , BIFlexfieldEO.SEGMENT4
            , BIFlexfieldEO.SEGMENT5
            , BIFlexfieldEO.SEGMENT6
            , BIFlexfieldEO.SEGMENT7
            FROM
              GL_CODE_COMBINATIONS BIFlexfieldEO
          )
          V220481105
        WHERE
          V498378102.RET_EARN_CODE_COMBINATION_ID   = V220481105.s_g_0(+)
          AND V498378102.CHART_OF_ACCOUNTS_ID = V220481105.s_g_1(+)
      )
      T289721
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
from
  (
    select distinct
     D1.c1 as c1
    , D1.c2 as c2
    , D1.c3 as c3
    from
      SAWITH0 D1
    order by
      c3
    , c2
  )
  D1
where
  rownum <= 500001