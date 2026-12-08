-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FUN_INTERCO_ORGANIZATIONS, FUN_LOOKUPS, FUN_TRX_BATCHES, GL_DATE
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : intercompany_accounting.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    (
      select
        T289537.C505597630   as c5
        , T289537.C338887971 as c6
        , T289537.C401064232 as c7
        , T289537.C100649938 as c8
        , T289537.C402020573 as c9
        , T289537.C511940557 as c10
        , T289537.C525500267 as c11
        , T289537.C446422976 as c14
        , T289537.C396380537 as c15
        , T289537.C203823584 as c16
        , T289537.C18714393  as c17
      from
        (
          SELECT
            V254652292.INTERCO_ORG_NAME1 AS C505597630
            , V254652292.BATCH_DATE      AS C338887971
            , V254652292.DESCRIPTION1560 AS C401064232
            , V254652292.GL_DATE         AS C100649938
            , V254652292.BATCH_NUMBER    AS C402020573
            , V254652292.MEANING         AS C511940557
            , V254652292.BATCH_ID1       AS C525500267
            , V254652292.RECI_AMOUNT_DR  AS C446422976
            , V254652292.RECI_AMOUNT_CR  AS C396380537
            , V254652292.INIT_AMOUNT_DR  AS C203823584
            , V254652292.INIT_AMOUNT_CR  AS C18714393
            , V254652292.TRX_ID          AS PKA_TrxId0
            , V254652292.LOOKUP_TYPE2    AS PKA_BatchLookupLookupType0
            , V254652292.LOOKUP_CODE     AS PKA_BatchLookupLookupCode0
            , V254652292.INTERCO_ORG_ID1 AS PKA_IntercoOrgRecipientInterc0
          FROM
            (
              SELECT
                TransactionHeader.INIT_AMOUNT_CR
                , TransactionHeader.INIT_AMOUNT_DR
                , TransactionHeader.RECI_AMOUNT_CR
                , TransactionHeader.RECI_AMOUNT_DR
                , TransactionHeader.TRX_ID
                , TransactionBatch.BATCH_DATE
                , TransactionBatch.BATCH_ID AS BATCH_ID1
                , TransactionBatch.BATCH_NUMBER
                , TransactionBatch.DESCRIPTION AS DESCRIPTION1560
                , TransactionBatch.GL_DATE
                , BatchLookup.LOOKUP_CODE
                , BatchLookup.LOOKUP_TYPE AS LOOKUP_TYPE2
                , BatchLookup.MEANING
                , IntercoOrgRecipient.INTERCO_ORG_ID   AS INTERCO_ORG_ID1
                , IntercoOrgRecipient.INTERCO_ORG_NAME AS INTERCO_ORG_NAME1
              FROM
                FUN_TRX_HEADERS TransactionHeader
                , FUN_TRX_BATCHES TransactionBatch
                , FUN_LOOKUPS BatchLookup
                , FUN_INTERCO_ORGANIZATIONS IntercoOrgRecipient
              WHERE
                (
                  TransactionHeader.BATCH_ID(                             +) = TransactionBatch.BATCH_ID
                AND TransactionBatch.STATUS     = BatchLookup.LOOKUP_CODE(+)
                AND (
                    'FUN_BATCH_STATUS')            = BatchLookup.LOOKUP_TYPE(+)
                AND TransactionHeader.RECIPIENT_ID = IntercoOrgRecipient.INTERCO_ORG_ID)
             ) V254652292) T289537
      
      union all
      
      select
        T289538.C435998399   as c5
        , T289538.C359717345 as c6
        , T289538.C516756648 as c7
        , T289538.C278124339 as c8
        , T289538.C517770579 as c9
        , T289538.C305500881 as c10
        , T289538.C465264459 as c11
        , T289538.C180328779 as c14
        , T289538.C126095246 as c15
        , T289538.C469917483 as c16
        , T289538.C288999918 as c17
      from
        (
          SELECT
            V398439617.INTERCO_ORG_NAME1 AS C435998399
            , V398439617.BATCH_DATE      AS C359717345
            , V398439617.DESCRIPTION1560 AS C516756648
            , V398439617.GL_DATE         AS C278124339
            , V398439617.BATCH_NUMBER    AS C517770579
            , V398439617.MEANING         AS C305500881
            , V398439617.BATCH_ID1       AS C465264459
            , V398439617.RECI_AMOUNT_DR  AS C180328779
            , V398439617.RECI_AMOUNT_CR  AS C126095246
            , V398439617.INIT_AMOUNT_DR  AS C469917483
            , V398439617.INIT_AMOUNT_CR  AS C288999918
            , V398439617.TRX_ID          AS PKA_TrxId0
            , V398439617.LOOKUP_TYPE2    AS PKA_BatchLookupLookupType0
            , V398439617.LOOKUP_CODE     AS PKA_BatchLookupLookupCode0
            , V398439617.INTERCO_ORG_ID1 AS PKA_IntercoOrgRecipientInterc0
          FROM
            (
              SELECT
                TransactionHeader.INIT_AMOUNT_CR
                , TransactionHeader.INIT_AMOUNT_DR
                , TransactionHeader.RECI_AMOUNT_CR
                , TransactionHeader.RECI_AMOUNT_DR
                , TransactionHeader.TRX_ID
                , TransactionBatch.BATCH_DATE
                , TransactionBatch.BATCH_ID AS BATCH_ID1
                , TransactionBatch.BATCH_NUMBER
                , TransactionBatch.DESCRIPTION AS DESCRIPTION1560
                , TransactionBatch.GL_DATE
                , BatchLookup.LOOKUP_CODE
                , BatchLookup.LOOKUP_TYPE AS LOOKUP_TYPE2
                , BatchLookup.MEANING
                , IntercoOrgRecipient.INTERCO_ORG_ID   AS INTERCO_ORG_ID1
                , IntercoOrgRecipient.INTERCO_ORG_NAME AS INTERCO_ORG_NAME1
              FROM
                FUN_TRX_HEADERS TransactionHeader
                , FUN_TRX_BATCHES TransactionBatch
                , FUN_LOOKUPS BatchLookup
                , FUN_INTERCO_ORGANIZATIONS IntercoOrgInitiator
                , FUN_INTERCO_ORGANIZATIONS IntercoOrgRecipient
              WHERE
                (
                  TransactionHeader.BATCH_ID(                             +) = TransactionBatch.BATCH_ID
                AND TransactionBatch.STATUS     = BatchLookup.LOOKUP_CODE(+)
                AND (
                    'FUN_BATCH_STATUS')            = BatchLookup.LOOKUP_TYPE(+)
                AND TransactionHeader.INITIATOR_ID = IntercoOrgInitiator.INTERCO_ORG_ID
                AND TransactionHeader.RECIPIENT_ID = IntercoOrgRecipient.INTERCO_ORG_ID)
             ) V398439617) T289538))
select
  D6.c11        as c4
  , D6.c8       as c1
  , sum(D6.c15) as c2
  , sum(D6.c17) as c3
  , D6.c5       as c5
  , sum(D6.c16) as c6
  , D6.c9       as c7
  , sum(D6.c14) as c8
  , D6.c6       as c9
  , D6.c10      as c10
  , D6.c7       as c11
from
  SAWITH0 D6
group by
  D6.c5
  , D6.c6
  , D6.c7
  , D6.c8
  , D6.c9
  , D6.c10
  , D6.c11