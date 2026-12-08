-- ============================================================
-- REPORT  : Accounting Journals (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_FLEX_VALUES_VL, FND_ID_FLEX_SEGMENTS, FND_KF_SEGMENT_INSTANCES, FND_KF_STR_INSTANCES_B, FND_TREE_NODE, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, GL_CODE_COMBINATIONS, GL_DAILY_RATES, GL_JE_ACTION_LOG, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS, GL_PERIODS, GL_SEG_VAL_HIER_RF, PER_PERSON_NAMES_F, PER_USERS
-- PARAMS  : :P_ACCOUNT, :P_CC, :P_IC, :P_LEDGER, :P_PARENT, :P_PD, :P_PERIOD_FROM, :P_PERIOD_TO, :P_YEAR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 987.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
         GJB.NAME         AS JE_BATCH
       , GJB.DESCRIPTION  AS JE_BATCH_DESCRIPTION
       , GJB.JE_SOURCE    AS JE_BATCH_SOURCE
       , GJH.JE_HEADER_ID AS JE_HEADER_ID
       , GJH.LEDGER_ID    AS LEDGER_ID
       , GL.NAME          AS LEDGER_NAME
       , GCC.SEGMENT1     AS ENTITY
       , (
                Select
                       Description
                FROM
                       FND_FLEX_VALUES_VL
                WHERE
                       FLEX_VALUE         = GCC.SEGMENT1
                       AND VALUE_CATEGORY = 'Company SN_JP_Ledger'
         )
         AS ENTITY_NAME
       , (
                select
                       period_year
                from
                       GL_PERIODS
                where
                       period_name         = GJH.PERIOD_NAME
                       and period_set_name = 'COHU GLOBAL CAL'
         )
         AS YEAR
       , (
                select
                       period_num
                from
                       GL_PERIODS
                where
                       period_name         = GJH.PERIOD_NAME
                       and period_set_name = 'COHU GLOBAL CAL'
         )
         AS PERIOD
       , GJH.PERIOD_NAME
       , GJH.JE_BATCH_ID
       , GJL.JE_LINE_NUM
       ,
         (
                  CASE
                           WHEN GJL.ENTERED_CR IS Null
                                    THEN 'D'
                                    ELSE 'C'
                  END
         )
         AS ENTRY_TYPE
       , GCC.SEGMENT1          ||
         '-'                   ||
                  GCC.SEGMENT2 ||
         '-'                   ||
                  GCC.SEGMENT3 ||
         '-'                   ||
                  GCC.SEGMENT4 ||
         '-'                   ||
                  GCC.SEGMENT5 ||
         '-'                   ||
                  GCC.SEGMENT6 ||
         '-'                   ||
                  GCC.SEGMENT7 AS CODE_COMBINATION
       , GJH.NAME              AS HEADER_NAME
       , GJH.DESCRIPTION       AS HEADER_DESCRIPTION
       , GJL.DESCRIPTION       AS LINE_DESCRIPTION
       , GJL.ACCOUNTED_CR
       , GJL.ACCOUNTED_DR
       , (GJL.ACCOUNTED_DR ||
                  GJL.ACCOUNTED_CR)                                       AS ACCOUNTED_D_C
       , (NVL(GJL.ACCOUNTED_DR,0) - NVL(GJL.ACCOUNTED_CR,0))              AS ACCOUNTED
       , TO_DATE(TO_CHAR(TRUNC(GJH.DATE_CREATED),'MM/DD/YY'),'MM/DD/YY')  AS DATE_CREATED
       , TO_DATE(TO_CHAR(TRUNC(GJH.CREATION_DATE),'MM/DD/YY'),'MM/DD/YY') AS CREATION_DATE
       , GJH.STATUS                                                       AS HEADER_STATUS
       , NVL(GJL.ENTERED_CR,0)                                            AS ENTERED_CR
       , NVL(GJL.ENTERED_DR,0)                                            AS ENTERED_DR
       , (GJL.ENTERED_DR ||
                  GJL.ENTERED_CR)                                                    AS ENTERED_D_C
       , (NVL(GJL.ENTERED_DR,0) - NVL(GJL.ENTERED_CR,0))                             AS ENTERED
       , TO_DATE(TO_CHAR(TRUNC(GJL.CURRENCY_CONVERSION_DATE),'MM/DD/YY'),'MM/DD/YY') AS TRANSACTION_DATE
       , GJL.CURRENCY_CONVERSION_TYPE
       , GJL.CURRENCY_CONVERSION_RATE
       , TO_DATE(TO_CHAR(TRUNC(GJH.CURRENCY_CONVERSION_DATE),'MM/DD/YY'),'MM/DD/YY') AS CURRENCY_CONVERSION_DATE
       , GJH.CURRENCY_CODE                                                           AS JE_CURRENCY_CODE
       , GJL.CURRENCY_CODE                                                           AS JE_LINE_CUR_CODE
       , GJH.JE_SOURCE
       , GJH.JE_CATEGORY
       , (
                Select
                       VALUE_CATEGORY
                FROM
                       FND_FLEX_VALUES_VL
                WHERE
                       FLEX_VALUE = GCC.SEGMENT2
         )
         AS VALUE_CATEGORY
       , (
                Select
                       Description
                FROM
                       FND_FLEX_VALUES_VL
                WHERE
                       FLEX_VALUE = GCC.SEGMENT2
         )
                      AS GL_DESCRIPTION
       , GCC.SEGMENT2 AS NATURAL_ACCOUNT
       , (
                SELECT
                       PARENT_PK1_VALUE
                FROM
                       fnd_tree_node
                WHERE
                       TREE_CODE               ='NATURAL_ACCOUNT_V1'
                       AND TREE_STRUCTURE_CODE = 'GL_ACCT_FLEX'
                       AND PK1_START_VALUE     = GCC.SEGMENT2
         )
         AS PARENT
       , (
                SELECT
                       PARENT_PK1_VALUE
                FROM
                       fnd_tree_node
                WHERE
                       TREE_CODE               ='NATURAL_ACCOUNT_V1'
                       AND TREE_STRUCTURE_CODE = 'GL_ACCT_FLEX'
                       AND PK1_START_VALUE     =
                       (
                              SELECT
                                     PARENT_PK1_VALUE
                              FROM
                                     fnd_tree_node
                              WHERE
                                     TREE_CODE               ='NATURAL_ACCOUNT_V1'
                                     AND TREE_STRUCTURE_CODE = 'GL_ACCT_FLEX'
                                     AND PK1_START_VALUE     = GCC.SEGMENT2
                       )
         )
         AS PARENT2
       , (
                SELECT
                       A1.DESCRIPTION
                FROM
                       FND_FLEX_VALUES_VL A1
                WHERE
                       A1.FLEX_VALUE =
                       (
                              SELECT
                                     PARENT_PK1_VALUE
                              FROM
                                     fnd_tree_node
                              WHERE
                                     TREE_CODE               ='NATURAL_ACCOUNT_V1'
                                     AND TREE_STRUCTURE_CODE = 'GL_ACCT_FLEX'
                                     AND PK1_START_VALUE     = GCC.SEGMENT2
                       )
                       AND A1.FLEX_VALUE_SET_ID IN
                       (
                              SELECT
                                     FLEX_VALUE_SET_ID
                              FROM
                                     FND_ID_FLEX_SEGMENTS
                              WHERE
                                     APPLICATION_ID             = 101
                                     AND ID_FLEX_CODE           = 'GL#'
                                     AND ENABLED_FLAG           = 'Y'
                                     AND APPLICATION_COLUMN_NAME='SEGMENT2'
                       )
         )
                      AS PARENT_DES
       , GCC.SEGMENT3 AS COST_CENTER
       , (
                Select
                       Description
                FROM
                       FND_FLEX_VALUES_VL
                WHERE
                       VALUE_CATEGORY = 'COHU_COST_CENTER'
                       AND FLEX_VALUE = GCC.SEGMENT3
         )
                      AS CC_DESCRIPTION
       , GCC.SEGMENT4 AS PRODUCT
       , (
                Select
                       Description
                FROM
                       FND_FLEX_VALUES_VL
                WHERE
                       VALUE_CATEGORY = 'COHU_PRODUCT'
                       AND FLEX_VALUE = GCC.SEGMENT4
         )
                      AS PD_DESCRIPTION
       , GCC.SEGMENT5 AS INTER_COMPANY
       , (
                Select
                       Description
                FROM
                       FND_FLEX_VALUES_VL
                WHERE
                       VALUE_CATEGORY = 'COHU_INTERCOMPANY'
                       AND FLEX_VALUE = GCC.SEGMENT5
         )
                      AS IC_DESCRIPTION
       , GCC.SEGMENT6 AS TAX
       , (
                Select
                       Description
                FROM
                       FND_FLEX_VALUES_VL
                WHERE
                       VALUE_CATEGORY = 'COHU_TAX'
                       AND FLEX_VALUE = GCC.SEGMENT6
         )
                      AS TAX_DESCRIPTION
       , GCC.SEGMENT7 AS FUTURE1
       , (
                Select
                       Description
                FROM
                       FND_FLEX_VALUES_VL
                WHERE
                       VALUE_CATEGORY = 'COHU_FUTURE1'
                       AND FLEX_VALUE = GCC.SEGMENT7
         )
         AS FUTURE1_DESCRIPTION
       , DECODE(
                 (
                        SELECT
                               FLEX_VALUE_ATTRIBUTE3 AS ACCOUNT_TYPE
                        FROM
                               FND_VS_VALUES_VL  SEGVALS
                             , FND_VS_VALUE_SETS SEGVALSETS
                        WHERE
                               SEGVALS.VALUE_SET_ID          = SEGVALSETS.VALUE_SET_ID
                               AND SEGVALSETS.VALUE_SET_CODE ='COHU_NATURAL ACCOUNT'
                               AND GCC.SEGMENT2              = SEGVALS.VALUE
                               AND SEGVALSETS.VALUE_SET_ID IN
                               (
                                      SELECT
                                             VALUE_SET_ID
                                      FROM
                                             FUSION.FND_KF_SEGMENT_INSTANCES
                                      WHERE
                                             STRUCTURE_INSTANCE_ID IN
                                             (
                                                    SELECT
                                                           FND_KF_STR_INSTANCES_B.STRUCTURE_INSTANCE_ID
                                                    FROM
                                                           FND_KF_STR_INSTANCES_B
                                                    WHERE
                                                           APPLICATION_ID         =101
                                                           AND KEY_FLEXFIELD_CODE = 'GL#'
                                             )
                               )
                         )
                       ,'A','BALANCE SHEET'
                       ,'P/L' ) ORIGIN
       , (
                SELECT
                       ANCESTOR_PK1_VALUE
                FROM
                       GL_SEG_VAL_HIER_RF
                WHERE
                       TREE_CODE     ='NATURAL_ACCOUNT_V1'
                       AND PK1_VALUE = GCC.SEGMENT2
                       AND DISTANCE  ='2'
         )
         AS "2ND_PARENT"
       , (
                SELECT
                       A1.DESCRIPTION
                FROM
                       FND_FLEX_VALUES_VL A1
                WHERE
                       A1.FLEX_VALUE =
                       (
                              SELECT
                                     ANCESTOR_PK1_VALUE
                              FROM
                                     GL_SEG_VAL_HIER_RF
                              WHERE
                                     TREE_CODE     ='NATURAL_ACCOUNT_V1'
                                     AND PK1_VALUE = GCC.SEGMENT2
                                     AND DISTANCE  ='2'
                       )
                       AND A1.FLEX_VALUE_SET_ID IN
                       (
                              SELECT
                                     FLEX_VALUE_SET_ID
                              FROM
                                     FND_ID_FLEX_SEGMENTS
                              WHERE
                                     APPLICATION_ID             = 101
                                     AND ID_FLEX_CODE           = 'GL#'
                                     AND ENABLED_FLAG           = 'Y'
                                     AND APPLICATION_COLUMN_NAME='SEGMENT2'
                       )
         )
                                                                        AS "2ND_PARENT_DES"
       , TO_DATE(TO_CHAR(TRUNC(GJH.POSTED_DATE),'MM/DD/YY'),'MM/DD/YY') AS POSTED_DATE
       , GJH.CREATED_BY
       , (
                SELECT
                       PPF.DISPLAY_NAME
                FROM
                       GL_JE_ACTION_LOG   GJA
                     , PER_PERSON_NAMES_F PPF
                     , PER_USERS          PU
                WHERE
                       GJA.JE_BATCH_ID        = GJB.JE_BATCH_ID
                       AND GJA.ACTION_CODE    = 'CREATED'
                       AND UPPER(PU.USERNAME) = UPPER(GJA.USER_ID)
                       AND PU.PERSON_ID       = PPF.PERSON_ID
                       AND ROWNUM             < 2
         )
                          AS POSTED_BY
       , GL.CURRENCY_CODE AS LEDGER_CURRENCY
       , (
                SELECT
                       CONVERSION_RATE
                FROM
                       GL_DAILY_RATES
                WHERE
                       FROM_CURRENCY              = GJL.CURRENCY_CODE
                       AND TO_CURRENCY            = GL.CURRENCY_CODE
                       AND CONVERSION_TYPE        = 'Corporate'
                       AND TRUNC(CONVERSION_DATE) = TRUNC(GJL.CURRENCY_CONVERSION_DATE)
         )
         AS DAILY_RATE
       , (
                SELECT
                       CONVERSION_RATE
                FROM
                       GL_DAILY_RATES
                WHERE
                       FROM_CURRENCY              = GL.CURRENCY_CODE
                       AND TO_CURRENCY            = 'USD'
                       AND CONVERSION_TYPE        = 'Corporate'
                       AND TRUNC(CONVERSION_DATE) = TRUNC(GJL.CURRENCY_CONVERSION_DATE)
         )
         AS CCY_SPOT_RATE
       , ( (NVL(GJL.ACCOUNTED_DR,0) - NVL(GJL.ACCOUNTED_CR,0)) *
         (
                SELECT
                       CONVERSION_RATE
                FROM
                       GL_DAILY_RATES
                WHERE
                       FROM_CURRENCY              = GL.CURRENCY_CODE
                       AND TO_CURRENCY            = 'USD'
                       AND CONVERSION_TYPE        = 'Corporate'
                       AND TRUNC(CONVERSION_DATE) = TRUNC(GJL.CURRENCY_CONVERSION_DATE)
         )
         ) AS CALCULATED_CCY_VALUE
       , GJH.External_reference
FROM
         GL_JE_HEADERS        GJH
       , GL_JE_BATCHES        GJB
       , GL_JE_LINES          GJL
       , GL_LEDGERS           GL
       , GL_CODE_COMBINATIONS GCC
Where
         GJH.JE_BATCH_ID = GJB.JE_BATCH_ID
         /* AND GJB.JE_BATCH_ID = '74001' */
         AND GJH.JE_HEADER_ID        = GJL.JE_HEADER_ID
         AND GJL.CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID
         AND GL.LEDGER_ID            = GJH.LEDGER_ID
         AND GJH.ACTUAL_FLAG         = 'A'
         AND GJH.STATUS              = 'P'
         /* AND SUBSTR(GJH.DEFAULT_EFFECTIVE_DATE,1,4) = :P_YEAR
         AND GJH.DEFAULT_EFFECTIVE_DATE <= (select end_date from GL_Periods where period_year = :P_year  and period_num = :P_PERIOD_TO and period_set_name = 'COHU GLOBAL CAL' )
         AND GJH.DEFAULT_EFFECTIVE_DATE >= (select start_date from GL_Periods where period_year = :P_year  and period_num = :P_PERIOD_FROM and period_set_name = 'COHU GLOBAL CAL' ) */
         AND SUBSTR(GJH.POSTED_DATE,1,4) = :P_YEAR
         AND GJH.POSTED_DATE            <=
         (
                select
                       end_date
                from
                       GL_Periods
                where
                       period_year         = :P_year
                       and period_num      = :P_PERIOD_TO
                       and period_set_name = 'COHU GLOBAL CAL'
         )
         AND GJH.POSTED_DATE >=
         (
                select
                       start_date
                from
                       GL_Periods
                where
                       period_year         = :P_year
                       and period_num      = :P_PERIOD_FROM
                       and period_set_name = 'COHU GLOBAL CAL'
         )
         -- AND GL.DESCRIPTION = :P_LEDGER
         AND GL.LEDGER_ID = :P_LEDGER
         --AND GCC.SEGMENT1 = SUBSTR(:P_ENTITY,1,3)
         AND GCC.SEGMENT2 = nvl(:P_ACCOUNT,GCC.SEGMENT2)
         AND GCC.SEGMENT3 = nvl(:P_CC,GCC.SEGMENT3)
         AND GCC.SEGMENT4 = nvl(:P_PD,GCC.SEGMENT4)
         AND GCC.SEGMENT5 = nvl(:P_IC,GCC.SEGMENT5)
         AND
         (
                SELECT
                       PARENT_PK1_VALUE
                FROM
                       fnd_tree_node
                WHERE
                       TREE_CODE               ='COHU_NATURAL_ACCOUNT_BS_V1'
                       AND TREE_STRUCTURE_CODE = 'GL_ACCT_FLEX'
                       AND PK1_START_VALUE     = GCC.SEGMENT2
         )
         = nvl(:P_PARENT, (
                SELECT
                       PARENT_PK1_VALUE
                FROM
                       fnd_tree_node
                WHERE
                       TREE_CODE               ='COHU_NATURAL_ACCOUNT_BS_V1'
                       AND TREE_STRUCTURE_CODE = 'GL_ACCT_FLEX'
                       AND PK1_START_VALUE     = GCC.SEGMENT2
         )
         )
order by
         GJH.JE_HEADER_ID
       , GJH.JE_BATCH_ID
       , GJL.JE_LINE_NUM ASC