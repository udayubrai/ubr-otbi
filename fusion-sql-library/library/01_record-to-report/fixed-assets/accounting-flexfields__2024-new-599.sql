-- ============================================================
-- REPORT  : Accounting Flexfields (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_BOOK_CONTROLS, FA_BOOKS, FA_CATEGORIES_B, FA_CATEGORIES_TL, FA_CATEGORIES_VL, FA_TRX_EXTRACT, FND_VS_TYPED_VALUES_VL, GL_CODE_COMBINATIONS, GL_LEDGERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 599.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T6214890.C81302920    as c2
      , T6214890.C50912329  as c3
      , T6214890.C49043211  as c4
      , T6214890.C426465754 as c5
      , T6214890.C106671488 as c6
    from
      (
        SELECT
          V287203818.BOOK_TYPE_CODE     AS C81302920
          , V224590945.VALUE            AS C50912329
          , V224590945.DESCRIPTION      AS C49043211
          , V28216331.LANG_DESCRIPTION  AS C426465754
          , V380156519.CONCAT_VALUES    AS C106671488
          , V358059270.DISTRIBUTION_ID  AS C421630410
          , V13172432.s_g_0             AS C151527496
          , V358059270.TRX_EXTRACT_ID   AS PKA_TrxExtractId0
          , V380156519.s_g_0            AS PKA_s_g_00
          , V380156519.s_g_1            AS PKA_s_g_10
          , V28216331.LANG_CATEGORY_ID1 AS PKA_CategoryLangTLCategoryId0
          , V28216331.LANG_LANGUAGE     AS PKA_CategoryLangTLLanguage0
          , V224590945.VALUE_ID         AS PKA_ValueId0
        FROM
          (
            SELECT
              FaTransactionExtract.ASSET_ID
              , FaTransactionExtract.BOOK_TYPE_CODE
              , FaTransactionExtract.BOOKS_TRANSACTION_HEADER_ID
              , FaTransactionExtract.CATEGORY_ID
              , FaTransactionExtract.CODE_COMBINATION_ID
              , FaTransactionExtract.DISTRIBUTION_ID
              , (
                select
                  CATEGORY_FLEX_STRUCTURE
                from
                  FA_SYSTEM_CONTROLS) AS CATEGORY_SIN
              , FaTransactionExtract.TRX_EXTRACT_ID
              , LedgerPEO.CHART_OF_ACCOUNTS_ID
            FROM
              FA_TRX_EXTRACT FaTransactionExtract
              , FA_BOOK_CONTROLS BookControl
              , GL_LEDGERS LedgerPEO
            WHERE
              (
                FaTransactionExtract.BOOK_TYPE_CODE = BookControl.BOOK_TYPE_CODE
              AND FaTransactionExtract.LEDGER_ID    = LedgerPEO.LEDGER_ID(+))
            AND (
                (
                  1=1))) V358059270
          , (
            SELECT
              /*+ qb_name(CategoryBIVO) */
              BIFlexfieldEO.CATEGORY_ID                 AS s_g_0
                , BIFlexfieldEO.STRUCTURE_INSTANCE_NUMBER AS s_g_1
                , (decode(BIFlexfieldEO.STRUCTURE_INSTANCE_NUMBER
                ,2003,BIFlexfieldEO.SEGMENT1||'-'||BIFlexfieldEO.SEGMENT2
                  ,null)) AS CONCAT_VALUES
              , BIFlexfieldEO.SEGMENT1
              ,BIFlexfieldEO.SEGMENT2
            FROM
              FA_CATEGORIES_VL BIFlexfieldEO) V380156519
          , (
            SELECT
              Category.CATEGORY_ID
              , CategoryLangTL.CATEGORY_ID AS LANG_CATEGORY_ID1
              , CategoryLangTL.DESCRIPTION AS LANG_DESCRIPTION
              , CategoryLangTL.LANGUAGE    AS LANG_LANGUAGE
            FROM
              FA_CATEGORIES_B Category
              , FA_CATEGORIES_TL CategoryLangTL
            WHERE
              Category.CATEGORY_ID = CategoryLangTL.CATEGORY_ID
            AND (
                userenv('LANG')) = CategoryLangTL.LANGUAGE) V28216331
          , (
            SELECT
              BookCtrl.BOOK_TYPE_CODE
            FROM
              FA_BOOK_CONTROLS BookCtrl
            WHERE
              (
                1=1)) V287203818
          , (
            SELECT
              Addition.ASSET_ID
              , FaBooks.BOOK_TYPE_CODE
              , FaBooks.TRANSACTION_HEADER_ID_IN
            FROM
              FA_ADDITIONS_B Addition
              , FA_BOOKS FaBooks
              , FA_BOOK_CONTROLS BkCtrl
            WHERE
              (
                Addition.ASSET_ID        = FaBooks.ASSET_ID
              AND FaBooks.BOOK_TYPE_CODE = BkCtrl.BOOK_TYPE_CODE)
            AND (
                (
                  1=1))) V526940554
          , (
            SELECT
              /*+ qb_name(AccountBIVO) */
              BIFlexfieldEO.CODE_COMBINATION_ID    AS s_g_0
                , BIFlexfieldEO.CHART_OF_ACCOUNTS_ID AS s_g_1
                , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID
                ,2001,BIFlexfieldEO.SEGMENT1
                  ,null)) AS GL_BALANCING_
                , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID
                ,2001,'Company SN_JP_Ledger'
                  ,null))                                                                                                                                                                                                                                                                                                                                                           AS GL_BALANCING_c
              , BIFlexfieldEO.segment2 || '.' || BIFlexfieldEO.segment3 || '.' || BIFlexfieldEO.segment4 || '.' || BIFlexfieldEO.segment5 || '.' || BIFlexfieldEO.segment6 || '.' || BIFlexfieldEO.segment7 || '.' || BIFlexfieldEO.segment8 || '.' || BIFlexfieldEO.segment9 || '.' || BIFlexfieldEO.segment10 || '.' || BIFlexfieldEO.segment11 || '.' || BIFlexfieldEO.segment12 AS dep_expense_acct
              , BIFlexfieldEO.SEGMENT1
              ,BIFlexfieldEO.SEGMENT10
              ,BIFlexfieldEO.SEGMENT11
              ,BIFlexfieldEO.SEGMENT12
              ,BIFlexfieldEO.SEGMENT2
              ,BIFlexfieldEO.SEGMENT3
              ,BIFlexfieldEO.SEGMENT4
              ,BIFlexfieldEO.SEGMENT5
              ,BIFlexfieldEO.SEGMENT6
              ,BIFlexfieldEO.SEGMENT7
              ,BIFlexfieldEO.SEGMENT8
              ,BIFlexfieldEO.SEGMENT9
            FROM
              GL_CODE_COMBINATIONS BIFlexfieldEO) V13172432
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
              ValueSetTypedValuePEO.VALUE_SET_CODE in ('Company SN_JP_Ledger')) V224590945
        WHERE
          V358059270.CATEGORY_ID                   = V380156519.s_g_0(                   +)
        AND V358059270.CATEGORY_SIN                = V380156519.s_g_1(                   +)
        AND V358059270.CATEGORY_ID                 = V28216331.CATEGORY_ID(              +)
        AND V358059270.BOOK_TYPE_CODE              = V287203818.BOOK_TYPE_CODE(          +)
        AND V358059270.ASSET_ID                    = V526940554.ASSET_ID(                +)
        AND V358059270.BOOK_TYPE_CODE              = V526940554.BOOK_TYPE_CODE(          +)
        AND V358059270.BOOKS_TRANSACTION_HEADER_ID = V526940554.TRANSACTION_HEADER_ID_IN(+)
        AND V358059270.CODE_COMBINATION_ID         = V13172432.s_g_0(                    +)
        AND V358059270.CHART_OF_ACCOUNTS_ID        = V13172432.s_g_1(                    +)
        AND V13172432.GL_BALANCING_                = V224590945.VALUE(                   +)
        AND V13172432.GL_BALANCING_c               = V224590945.VALUE_SET_CODE(          +)) T6214890)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
  , D1.c6 as c6
from
  (
    select distinct
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
      , D1.c4 as c4
      , D1.c5 as c5
      , D1.c6 as c6
    from
      SAWITH0 D1
    order by
      c3
      , c4
      , c5
      , c2
      , c6 ) D1
where
  rownum <= 75001