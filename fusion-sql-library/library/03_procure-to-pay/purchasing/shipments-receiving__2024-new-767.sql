-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : INV_ORG_PARAMETERS_V, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 767.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T289277.C467365633   as c2
      , T289277.C18958248  as c3
      , T289277.C349614787 as c4
    from
      (
        SELECT
          V440983608.RSH_RECEIPT_NUM          AS C467365633
          , V440983608.RSL_QUANTITY_RECEIVED  AS C18958248
          , V440983608.RSL_QUANTITY_REJECTED  AS C349614787
          , V440983608.RSH_SHIPMENT_HEADER_ID AS PKA_RcvShipmentHeadersPEOShip0
          , V440983608.RSL_SHIPMENT_LINE_ID   AS PKA_RcvShipmentLinesPEOShipme0
        FROM
          (
            SELECT
              RcvShipmentHeadersPEO.RECEIPT_NUM          AS RSH_RECEIPT_NUM
              , RcvShipmentHeadersPEO.SHIPMENT_HEADER_ID AS RSH_SHIPMENT_HEADER_ID
              , RcvShipmentLinesPEO.QUANTITY_RECEIVED    AS RSL_QUANTITY_RECEIVED
              , RcvShipmentLinesPEO.QUANTITY_REJECTED    AS RSL_QUANTITY_REJECTED
              , RcvShipmentLinesPEO.SHIPMENT_LINE_ID     AS RSL_SHIPMENT_LINE_ID
              , ReceivingTransactionPEO.TRANSACTION_ID   AS RT_TRANSACTION_ID
              , MtlParametersAll.ORGANIZATION_ID
            FROM
              RCV_SHIPMENT_HEADERS RcvShipmentHeadersPEO
              , RCV_SHIPMENT_LINES RcvShipmentLinesPEO
              , RCV_TRANSACTIONS ReceivingTransactionPEO
              , INV_ORG_PARAMETERS_V MtlParametersAll
            WHERE
              (
                RcvShipmentHeadersPEO.SHIPMENT_HEADER_ID = RcvShipmentLinesPEO.SHIPMENT_HEADER_ID
              AND RcvShipmentLinesPEO.SHIPMENT_HEADER_ID = ReceivingTransactionPEO.SHIPMENT_HEADER_ID
              AND RcvShipmentLinesPEO.SHIPMENT_LINE_ID   = ReceivingTransactionPEO.SHIPMENT_LINE_ID
              AND RcvShipmentLinesPEO.TO_ORGANIZATION_ID = MtlParametersAll.ORGANIZATION_ID)
            AND (
                (
                  (
                    (
                      RcvShipmentHeadersPEO.RECEIPT_NUM IS NOT NULL ) ) )
              AND (
                  (
                    1=2)) )) V440983608
        WHERE
          (
            (
              (
                V440983608.RSH_RECEIPT_NUM = '110' ) ) )) T289277)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      count(
        case
        when
          not D1.c3 is null
          or not D1.c4 is null
        then
          1
        else
          0
        end ) as c1
      , D1.c2 as c2
    from
      SAWITH0 D1
    group by
      D1.c2)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select
      0       as c1
      , D1.c2 as c2
      , D1.c1 as c3
    from
      SAWITH1 D1
    order by
      c2 ) D1
where
  rownum <= 75001