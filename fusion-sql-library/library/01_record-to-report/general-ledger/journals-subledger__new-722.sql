-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_VS_TYPED_VALUES_VL, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS, GL_SL_LINK_ID, GL_SL_LINK_TABLE, JE_BATCH_ID1, JE_HEADER_ID, JE_LINE_NUM, XLA_AE_HEADERS, XLA_GL_LEDGERS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 722.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T5747416.C233929166 as c8
    , T5747416.C22341043  as c9
    , T5747416.C59463633  as c10
    , T5747416.C244133595 as c11
    , T5747416.C23635656  as c12
    , T5747416.C7207427   as c13
    , T5747416.C519411571 as c14
    , T5747416.C100452041 as c15
    , T5747416.C217839199 as c16
    , T5747416.C392207362 as c17
    , T5747416.C510110868 as c18
    , T5747416.C270670433 as c19
    , T5747416.C317114048 as c20
    , T5747416.C224929374 as c21
    , T5747416.C5484697   as c22
    , T5747416.C306331383 as c23
    , T5747416.C528066610 as c24
    , T5747416.C266904990 as c25
    , T5747416.C47395675  as c26
    from
      (
        SELECT
          V470773127.VALUE                 AS C233929166
        , V169022212.NAME1                 AS C22341043
        , V97717822.ACCOUNTING_DATE        AS C59463633
        , V97717822.PERIOD_NAME            AS C244133595
        , V97717822.TRANSACTION_NUMBER     AS C23635656
        , V435856572.VALUE                 AS C7207427
        , V97717822.SR1                    AS C519411571
        , V97717822.SR2                    AS C100452041
        , V97717822.SR3                    AS C217839199
        , V97717822.SR4                    AS C392207362
        , V97717822.SR5                    AS C510110868
        , V169022212.JE_BATCH_ID1          AS C270670433
        , V97717822.UNROUNDED_ENTERED_CR   AS C317114048
        , V97717822.UNROUNDED_ACCOUNTED_DR AS C224929374
        , V97717822.UNROUNDED_ACCOUNTED_CR AS C5484697
        , V97717822.ENTERED_DR             AS C306331383
        , V97717822.ENTERED_CR             AS C528066610
        , V97717822.ACCOUNTED_DR           AS C266904990
        , V97717822.ACCOUNTED_CR           AS C47395675
        , V208318186.s_g_0                 AS C210356818
        , V367001394.GL_SL_LINK_ID         AS C190639067
        , V367001394.GL_SL_LINK_TABLE      AS C363364264
        , V367001394.JE_HEADER_ID          AS C306833588
        , V367001394.JE_LINE_NUM           AS C483234663
        , V97717822.AE_HEADER_ID           AS PKA_AeHeaderId0
        , V97717822.AE_LINE_NUM            AS PKA_AeLineNum0
        , V97717822.AE_HEADER_ID1          AS PKA_XlahdrAeHeaderId0
        , V97717822.ENTITY_ID1             AS PKA_TransactionEntityEntityId0
        , V470773127.VALUE_ID              AS PKA_ValueId0
        , V435856572.VALUE_ID              AS PKA_ValueId1
        FROM
          (
            SELECT
              /*+ qb_name(JournalEntryLinePVO) */
              Xlalines.ACCOUNTED_CR
            , Xlalines.ACCOUNTED_DR
            , Xlalines.ACCOUNTING_DATE
            , Xlalines.AE_HEADER_ID
            , Xlalines.AE_LINE_NUM
            , Xlalines.CODE_COMBINATION_ID
            , Xlalines.ENTERED_CR
            , Xlalines.ENTERED_DR
            , Xlalines.GL_SL_LINK_ID
            , Xlalines.GL_SL_LINK_TABLE
            , Xlalines.LEDGER_ID
            , Xlalines.UNROUNDED_ACCOUNTED_CR
            , Xlalines.UNROUNDED_ACCOUNTED_DR
            , Xlalines.UNROUNDED_ENTERED_CR
            , Xlahdr.AE_HEADER_ID AS AE_HEADER_ID1
            , Xlahdr.PERIOD_NAME
            , TransactionEntity.ENTITY_ID AS ENTITY_ID1
            , TransactionEntity.TRANSACTION_NUMBER
            , Ledgers.CHART_OF_ACCOUNTS_ID
            , Xlalines.SR1
            , Xlalines.SR2
            , Xlalines.SR3
            , Xlalines.SR4
            , Xlalines.SR5
            , XlaGlLedgers.LEDGER_ID AS LEDGER_ID4
            FROM
              XLA_AE_LINES             Xlalines
            , XLA_AE_HEADERS           Xlahdr
            , XLA_TRANSACTION_ENTITIES TransactionEntity
            , GL_LEDGERS               Ledgers
            , XLA_GL_LEDGERS           XlaGlLedgers
            WHERE
              Xlalines.AE_HEADER_ID  = Xlahdr.AE_HEADER_ID
              AND Xlahdr.ENTITY_ID   = TransactionEntity.ENTITY_ID
              AND Xlalines.LEDGER_ID = Ledgers.LEDGER_ID
              AND Xlalines.LEDGER_ID = XlaGlLedgers.LEDGER_ID
          )
          V97717822
        , (
            SELECT
              /*+ qb_name(AccountBIVO) */
              BIFlexfieldEO.CODE_COMBINATION_ID  AS s_g_0
            , BIFlexfieldEO.CHART_OF_ACCOUNTS_ID AS s_g_1
            , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 2001, BIFlexfieldEO.SEGMENT4
                      , null)) AS GL_ACCOUNT_
            , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 2001,'UTAC_COA_IFRS_Account'
                      , null)) AS GL_ACCOUNT_c
            , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 2001, BIFlexfieldEO.SEGMENT1
                      , null)) AS GL_BALANCING_
            , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 2001,'UTAC_COA_Company'
                      , null)) AS GL_BALANCING_c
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
          V208318186
        , (
            SELECT
              ValueSetTypedValuePEO.VALUE_ID
            , ValueSetTypedValuePEO.VALUE_SET_CODE
            , ValueSetTypedValuePEO.VALUE_SET_ID
            , ValueSetTypedValuePEO.VALUE
            , ValueSetTypedValuePEO.VALUE_NUMBER
            , ValueSetTypedValuePEO.VALUE_DATE
            , ValueSetTypedValuePEO.VALUE_TIMESTAMP
            , ValueSetTypedValuePEO.TRANSLATED_VALUE
            , ValueSetTypedValuePEO.DESCRIPTION
            , ValueSetTypedValuePEO.INDEPENDENT_VALUE
            , ValueSetTypedValuePEO.INDEPENDENT_VALUE_NUMBER
            , ValueSetTypedValuePEO.INDEPENDENT_VALUE_DATE
            , ValueSetTypedValuePEO.INDEPENDENT_VALUE_TIMESTAMP
            , ValueSetTypedValuePEO.ENABLED_FLAG
            , ValueSetTypedValuePEO.START_DATE_ACTIVE
            , ValueSetTypedValuePEO.END_DATE_ACTIVE
            , ValueSetTypedValuePEO.SORT_ORDER
            , ValueSetTypedValuePEO.ATTRIBUTE_CATEGORY
            , ValueSetTypedValuePEO.ATTRIBUTE1
            , ValueSetTypedValuePEO.ATTRIBUTE2
            , ValueSetTypedValuePEO.ATTRIBUTE3
            , ValueSetTypedValuePEO.ATTRIBUTE4
            , ValueSetTypedValuePEO.ATTRIBUTE5
            , ValueSetTypedValuePEO.ATTRIBUTE6
            , ValueSetTypedValuePEO.ATTRIBUTE7
            , ValueSetTypedValuePEO.ATTRIBUTE8
            , ValueSetTypedValuePEO.ATTRIBUTE9
            , ValueSetTypedValuePEO.ATTRIBUTE10
            , ValueSetTypedValuePEO.ATTRIBUTE11
            , ValueSetTypedValuePEO.ATTRIBUTE12
            , ValueSetTypedValuePEO.ATTRIBUTE13
            , ValueSetTypedValuePEO.ATTRIBUTE14
            , ValueSetTypedValuePEO.ATTRIBUTE15
            , ValueSetTypedValuePEO.ATTRIBUTE16
            , ValueSetTypedValuePEO.ATTRIBUTE17
            , ValueSetTypedValuePEO.ATTRIBUTE18
            , ValueSetTypedValuePEO.ATTRIBUTE19
            , ValueSetTypedValuePEO.ATTRIBUTE20
            , ValueSetTypedValuePEO.ATTRIBUTE21
            , ValueSetTypedValuePEO.ATTRIBUTE22
            , ValueSetTypedValuePEO.ATTRIBUTE23
            , ValueSetTypedValuePEO.ATTRIBUTE24
            , ValueSetTypedValuePEO.ATTRIBUTE25
            , ValueSetTypedValuePEO.ATTRIBUTE26
            , ValueSetTypedValuePEO.ATTRIBUTE27
            , ValueSetTypedValuePEO.ATTRIBUTE28
            , ValueSetTypedValuePEO.ATTRIBUTE29
            , ValueSetTypedValuePEO.ATTRIBUTE30
            , ValueSetTypedValuePEO.ATTRIBUTE31
            , ValueSetTypedValuePEO.ATTRIBUTE32
            , ValueSetTypedValuePEO.ATTRIBUTE33
            , ValueSetTypedValuePEO.ATTRIBUTE34
            , ValueSetTypedValuePEO.ATTRIBUTE35
            , ValueSetTypedValuePEO.ATTRIBUTE36
            , ValueSetTypedValuePEO.ATTRIBUTE37
            , ValueSetTypedValuePEO.ATTRIBUTE38
            , ValueSetTypedValuePEO.ATTRIBUTE39
            , ValueSetTypedValuePEO.ATTRIBUTE40
            , ValueSetTypedValuePEO.ATTRIBUTE41
            , ValueSetTypedValuePEO.ATTRIBUTE42
            , ValueSetTypedValuePEO.ATTRIBUTE43
            , ValueSetTypedValuePEO.ATTRIBUTE44
            , ValueSetTypedValuePEO.ATTRIBUTE45
            , ValueSetTypedValuePEO.ATTRIBUTE46
            , ValueSetTypedValuePEO.ATTRIBUTE47
            , ValueSetTypedValuePEO.ATTRIBUTE48
            , ValueSetTypedValuePEO.ATTRIBUTE49
            , ValueSetTypedValuePEO.ATTRIBUTE50
            , ValueSetTypedValuePEO.SUMMARY_FLAG
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE1
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE2
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE3
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE4
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE5
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE6
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE7
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE8
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE9
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE10
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE11
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE12
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE13
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE14
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE15
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE16
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE17
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE18
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE19
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE20
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE1
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE2
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE3
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE4
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE5
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE6
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE7
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE8
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE9
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE10
            , ValueSetTypedValuePEO.CREATION_DATE
            , ValueSetTypedValuePEO.CREATED_BY
            , ValueSetTypedValuePEO.LAST_UPDATE_DATE
            , ValueSetTypedValuePEO.LAST_UPDATED_BY
            , ValueSetTypedValuePEO.LAST_UPDATE_LOGIN
            , (NVL(ValueSetTypedValuePEO.INDEPENDENT_VALUE, '<{[(/null varchar2\)]}>'))          AS IndependentValueNull
            , (NVL(ValueSetTypedValuePEO.INDEPENDENT_VALUE_NUMBER, -9.98877665544332211e-99))    AS IndependentValueNullBigDecimal
            , (NVL(ValueSetTypedValuePEO.INDEPENDENT_VALUE_DATE, to_date('346', 'J')))           AS IndependentValueNullDate
            , (NVL(ValueSetTypedValuePEO.INDEPENDENT_VALUE_TIMESTAMP, to_timestamp('680', 'J'))) AS IndependentValueNullTimestamp
            FROM
              FND_VS_TYPED_VALUES_VL ValueSetTypedValuePEO
            WHERE
              ValueSetTypedValuePEO.VALUE_SET_CODE in ('UTAC_COA_Company')
          )
          V470773127
        , (
            SELECT
              ValueSetTypedValuePEO.VALUE_ID
            , ValueSetTypedValuePEO.VALUE_SET_CODE
            , ValueSetTypedValuePEO.VALUE_SET_ID
            , ValueSetTypedValuePEO.VALUE
            , ValueSetTypedValuePEO.VALUE_NUMBER
            , ValueSetTypedValuePEO.VALUE_DATE
            , ValueSetTypedValuePEO.VALUE_TIMESTAMP
            , ValueSetTypedValuePEO.TRANSLATED_VALUE
            , ValueSetTypedValuePEO.DESCRIPTION
            , ValueSetTypedValuePEO.INDEPENDENT_VALUE
            , ValueSetTypedValuePEO.INDEPENDENT_VALUE_NUMBER
            , ValueSetTypedValuePEO.INDEPENDENT_VALUE_DATE
            , ValueSetTypedValuePEO.INDEPENDENT_VALUE_TIMESTAMP
            , ValueSetTypedValuePEO.ENABLED_FLAG
            , ValueSetTypedValuePEO.START_DATE_ACTIVE
            , ValueSetTypedValuePEO.END_DATE_ACTIVE
            , ValueSetTypedValuePEO.SORT_ORDER
            , ValueSetTypedValuePEO.ATTRIBUTE_CATEGORY
            , ValueSetTypedValuePEO.ATTRIBUTE1
            , ValueSetTypedValuePEO.ATTRIBUTE2
            , ValueSetTypedValuePEO.ATTRIBUTE3
            , ValueSetTypedValuePEO.ATTRIBUTE4
            , ValueSetTypedValuePEO.ATTRIBUTE5
            , ValueSetTypedValuePEO.ATTRIBUTE6
            , ValueSetTypedValuePEO.ATTRIBUTE7
            , ValueSetTypedValuePEO.ATTRIBUTE8
            , ValueSetTypedValuePEO.ATTRIBUTE9
            , ValueSetTypedValuePEO.ATTRIBUTE10
            , ValueSetTypedValuePEO.ATTRIBUTE11
            , ValueSetTypedValuePEO.ATTRIBUTE12
            , ValueSetTypedValuePEO.ATTRIBUTE13
            , ValueSetTypedValuePEO.ATTRIBUTE14
            , ValueSetTypedValuePEO.ATTRIBUTE15
            , ValueSetTypedValuePEO.ATTRIBUTE16
            , ValueSetTypedValuePEO.ATTRIBUTE17
            , ValueSetTypedValuePEO.ATTRIBUTE18
            , ValueSetTypedValuePEO.ATTRIBUTE19
            , ValueSetTypedValuePEO.ATTRIBUTE20
            , ValueSetTypedValuePEO.ATTRIBUTE21
            , ValueSetTypedValuePEO.ATTRIBUTE22
            , ValueSetTypedValuePEO.ATTRIBUTE23
            , ValueSetTypedValuePEO.ATTRIBUTE24
            , ValueSetTypedValuePEO.ATTRIBUTE25
            , ValueSetTypedValuePEO.ATTRIBUTE26
            , ValueSetTypedValuePEO.ATTRIBUTE27
            , ValueSetTypedValuePEO.ATTRIBUTE28
            , ValueSetTypedValuePEO.ATTRIBUTE29
            , ValueSetTypedValuePEO.ATTRIBUTE30
            , ValueSetTypedValuePEO.ATTRIBUTE31
            , ValueSetTypedValuePEO.ATTRIBUTE32
            , ValueSetTypedValuePEO.ATTRIBUTE33
            , ValueSetTypedValuePEO.ATTRIBUTE34
            , ValueSetTypedValuePEO.ATTRIBUTE35
            , ValueSetTypedValuePEO.ATTRIBUTE36
            , ValueSetTypedValuePEO.ATTRIBUTE37
            , ValueSetTypedValuePEO.ATTRIBUTE38
            , ValueSetTypedValuePEO.ATTRIBUTE39
            , ValueSetTypedValuePEO.ATTRIBUTE40
            , ValueSetTypedValuePEO.ATTRIBUTE41
            , ValueSetTypedValuePEO.ATTRIBUTE42
            , ValueSetTypedValuePEO.ATTRIBUTE43
            , ValueSetTypedValuePEO.ATTRIBUTE44
            , ValueSetTypedValuePEO.ATTRIBUTE45
            , ValueSetTypedValuePEO.ATTRIBUTE46
            , ValueSetTypedValuePEO.ATTRIBUTE47
            , ValueSetTypedValuePEO.ATTRIBUTE48
            , ValueSetTypedValuePEO.ATTRIBUTE49
            , ValueSetTypedValuePEO.ATTRIBUTE50
            , ValueSetTypedValuePEO.SUMMARY_FLAG
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE1
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE2
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE3
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE4
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE5
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE6
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE7
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE8
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE9
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE10
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE11
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE12
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE13
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE14
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE15
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE16
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE17
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE18
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE19
            , ValueSetTypedValuePEO.FLEX_VALUE_ATTRIBUTE20
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE1
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE2
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE3
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE4
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE5
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE6
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE7
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE8
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE9
            , ValueSetTypedValuePEO.CUSTOM_VALUE_ATTRIBUTE10
            , ValueSetTypedValuePEO.CREATION_DATE
            , ValueSetTypedValuePEO.CREATED_BY
            , ValueSetTypedValuePEO.LAST_UPDATE_DATE
            , ValueSetTypedValuePEO.LAST_UPDATED_BY
            , ValueSetTypedValuePEO.LAST_UPDATE_LOGIN
            , (NVL(ValueSetTypedValuePEO.INDEPENDENT_VALUE, '<{[(/null varchar2\)]}>'))          AS IndependentValueNull
            , (NVL(ValueSetTypedValuePEO.INDEPENDENT_VALUE_NUMBER, -9.98877665544332211e-99))    AS IndependentValueNullBigDecimal
            , (NVL(ValueSetTypedValuePEO.INDEPENDENT_VALUE_DATE, to_date('346', 'J')))           AS IndependentValueNullDate
            , (NVL(ValueSetTypedValuePEO.INDEPENDENT_VALUE_TIMESTAMP, to_timestamp('680', 'J'))) AS IndependentValueNullTimestamp
            FROM
              FND_VS_TYPED_VALUES_VL ValueSetTypedValuePEO
            WHERE
              ValueSetTypedValuePEO.VALUE_SET_CODE in ('UTAC_COA_IFRS_Account')
          )
          V435856572
        , (
            SELECT
              /*+ qb_name(JournalImportReferencePVO) */
              GlImportReferences.JE_HEADER_ID
            , GlImportReferences.JE_LINE_NUM
            , GlImportReferences.GL_SL_LINK_ID
            , GlImportReferences.GL_SL_LINK_TABLE
            , JrnlHdr.LEDGER_ID
            FROM
              GL_IMPORT_REFERENCES GlImportReferences
            , GL_JE_HEADERS        JrnlHdr
            WHERE
              (
                GlImportReferences.JE_HEADER_ID = JrnlHdr.JE_HEADER_ID
              )
              AND
              (
                (
                  (
                    GlImportReferences.GL_SL_LINK_ID IS NOT NULL
                  )
                )
              )
          )
          V367001394
        , (
            SELECT
              /*+ qb_name(JournalLinePVO) */
              JrnlLine.JE_HEADER_ID
            , JrnlLine.JE_LINE_NUM
            , JrnlBatch.JE_BATCH_ID AS JE_BATCH_ID1
            , JrnlBatch.NAME        AS NAME1
            FROM
              GL_JE_LINES   JrnlLine
            , GL_JE_HEADERS JrnlHdr
            , GL_JE_BATCHES JrnlBatch
            WHERE
              (
                JrnlLine.JE_HEADER_ID   = JrnlHdr.JE_HEADER_ID
                AND JrnlHdr.JE_BATCH_ID = JrnlBatch.JE_BATCH_ID
              )
              AND
              (
                (
                  JrnlLine.ledger_id in ( 300000002531148
                                       , 300000002531147
                                       , 300000002531146 )
                )
              )
          )
          V169022212
        WHERE
          (
            V97717822.CODE_COMBINATION_ID      = V208318186.s_g_0
            AND V97717822.CHART_OF_ACCOUNTS_ID = V208318186.s_g_1
            AND V208318186.GL_BALANCING_       = V470773127.VALUE(+)
            AND V208318186.GL_BALANCING_c      = V470773127.VALUE_SET_CODE(+)
            AND V208318186.GL_ACCOUNT_         = V435856572.VALUE(+)
            AND V208318186.GL_ACCOUNT_c        = V435856572.VALUE_SET_CODE(+)
            AND V97717822.GL_SL_LINK_ID        = V367001394.GL_SL_LINK_ID(+)
            AND V97717822.GL_SL_LINK_TABLE     = V367001394.GL_SL_LINK_TABLE(+)
            AND V97717822.LEDGER_ID            = V367001394.LEDGER_ID(+)
            AND V367001394.JE_HEADER_ID        = V169022212.JE_HEADER_ID(+)
            AND V367001394.JE_LINE_NUM         = V169022212.JE_LINE_NUM(+)
          )
          AND
          (
            (
              (
                V97717822.PERIOD_NAME = 'PD08-2022'
              )
            )
            AND
            (
              (
                V169022212.NAME1 = 'Cost Accounting A 601070000001 601178 N'
              )
            )
            AND
            (
              (
                V435856572.VALUE = '530003'
              )
            )
            AND
            (
              (
                V470773127.VALUE = '1020'
              )
            )
          )
      )
      T5747416
  )
, SAWITH1 AS
  (
    select
      sum(D1.c20) as c1
    , sum(D1.c21) as c2
    , sum(D1.c22) as c3
    , sum(D1.c23) as c4
    , sum(D1.c24) as c5
    , sum(D1.c25) as c6
    , sum(D1.c26) as c7
    , D1.c8       as c8
    , D1.c9       as c9
    , D1.c10      as c10
    , D1.c11      as c11
    , D1.c12      as c12
    , D1.c13      as c13
    , D1.c14      as c14
    , D1.c15      as c15
    , D1.c16      as c16
    , D1.c17      as c17
    , D1.c18      as c18
    , D1.c19      as c19
    from
      SAWITH0 D1
    group by
      D1.c8
    , D1.c9
    , D1.c10
    , D1.c11
    , D1.c12
    , D1.c13
    , D1.c14
    , D1.c15
    , D1.c16
    , D1.c17
    , D1.c18
    , D1.c19
  )
select
  D1.c1  as c1
, D1.c2  as c2
, D1.c3  as c3
, D1.c4  as c4
, D1.c5  as c5
, D1.c6  as c6
, D1.c7  as c7
, D1.c8  as c8
, D1.c9  as c9
, D1.c10 as c10
, D1.c11 as c11
, D1.c12 as c12
, D1.c13 as c13
, D1.c14 as c14
, D1.c15 as c15
, D1.c16 as c16
, D1.c17 as c17
, D1.c18 as c18
, D1.c19 as c19
from
  (
    select
      0      as c1
    , D1.c8  as c2
    , D1.c9  as c3
    , D1.c10 as c4
    , D1.c11 as c5
    , D1.c12 as c6
    , D1.c13 as c7
    , D1.c14 as c8
    , D1.c15 as c9
    , D1.c16 as c10
    , D1.c17 as c11
    , D1.c18 as c12
    , D1.c7  as c13
    , D1.c6  as c14
    , D1.c5  as c15
    , D1.c4  as c16
    , D1.c3  as c17
    , D1.c2  as c18
    , D1.c1  as c19
    from
      SAWITH1 D1
    order by
      c2
    , c7
    , c5
    , c4
    , c3
    , c6
    , c11
    , c9
    , c10
    , c12
    , c8
  )
  D1
where
  rownum <= 75001