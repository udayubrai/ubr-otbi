-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : INV_ITEM_DESCRIPTION, PAY_ON_RECEIPT_INDICATOR, PO_APPROVAL_CYCLE_TIME, PO_APPROVED_DATE, PO_CLOSE_CYCLE_TIME, PO_CLOSED_DATE, PO_COMMUNICATED_DATE, PO_CREATION_DATE, PO_CREATION_DATE_1, PO_DISTRIBUTION_ID, PO_DOCUMENT_DATE, PO_DOCUMENT_TYPE, PO_HEADER_CARRIER_ID, PO_HEADER_MODE_OF_TRANSPORT, PO_HEADER_SERVICE_LEVEL, PO_LINE_CANCEL_DATE, PO_LINE_CANCELLED_BY, PO_LINE_CREATION_DATE, PO_LINE_LOC_CARRIER_ID, PO_LINE_LOC_MODE_OF_TRANSPORT, PO_LINE_LOC_SERVICE_LEVEL, PO_LINE_TYPE_ID, PO_LINE_UNIT_PRICE, PO_LINE_UNIT_PRICE_DERIVED, PO_LINE_UOM_CODE, PO_OPEN_DATE, PO_SCH_QUANTITY, PO_SCHEDULE_ID, PO_SCHEDULE_NUMBER, PO_SUBMIT_DATE
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 892.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
                     select
                                     T12608.RECEIPT_NUM as c3
                                   , T2701.ITEM_NUMBER  as c5
                                   ,
                                     case
                                     when
                                       T761.CAL_DAY_ID in (-99999
                                                         , 47121231)
                                     then
                                       NULL
                                     else
                                       T761.CALENDAR_DATE
                                     end                                              as c6
                                   , T5597.SUPPLIER_SITE_CODE                         as c8
                                   , T5597.SUPPLIER_SITE_NAME                         as c9
                                   , T2701.INVENTORY_ITEM_ID                          as c11
                                   , T100.TRANSACTION_TYPE                            as c12
                                   , T5519.UOM_CODE                                   as c13
                                   , T5597.SUPPLIER_SITE_ID                           as c14
                                   , T761.CAL_DAY_ID                                  as c15
                                   , cast(T2701.INVENTORY_ITEM_ID as VARCHAR ( 38 ) ) as c17
                                   , T2701.ORGANIZATION_ID                            as c18
                                   ,
                                     case
                                     when
                                       T100.TRANSACTION_TYPE = '~NOVALUE~'
                                     then
                                       NULL
                                     else
                                       cast(T100.TRANSACTION_TYPE as VARCHAR ( 38 ) )
                                     end as c20
                                   ,
                                     case
                                     when
                                       T100.TRANSACTION_TYPE = '~NOVALUE~'
                                     then
                                       NULL
                                     else
                                       T100.TRANSACTION_TYPE
                                     end                                     as c21
                                   , cast(T5519.UOM_CODE as VARCHAR ( 16 ) ) as c23
                                   , min(T12608.PUOM_QUANTITY_RECEIVED)      as c24
                                   , min(T12608.QUANTITY_RECEIVED)           as c25
                                   , T12608.SHIPMENT_LINE_ID                 as c26
                     from            OAX$OAC.DW_SUPPLIER_SITE_D              T5597
                                     /* Dim_DW_SUPPLIER_SITE_D */
                                   , OAX$OAC.DW_DAY_D T761
                                     /* Dim_DW_DAY_D_PRC_ReceiptDate_GregorianCalendar */
                                   , ( ( OAX$OAC.DW_RCV_SHIPMENTS_CF_SEC T12608
                                     /* Fact_DW_RCV_SHIPMENTS_CF */
                     left outer join
                                     (
                                            select
                                                   PO.PUOM_CODE
                                                 , PO.PUOM_CONVERSION_FACTOR
                                                 , PO.ACCEPTANCE_DUE_DATE
                                                 , PO.ACCEPTANCE_REQUIRED_FLAG
                                                 , PO.AGREEMENT_LEAKAGE_FLAG
                                                 , PO.ALLOW_SUBSTITUTE_RECEIPTS_FLAG
                                                 , PO.APPROVED_FLAG
                                                 , PO.BACK_TO_BACK_FLAG
                                                 , PO.BASE_UNIT_PRICE
                                                 , PO.BUDGET_CONTROL_ENABLED_FLAG
                                                 , PO.BUYER_MANAGED_TRANSPORT_FLAG
                                                 , PO.CANCEL_DATE
                                                 , PO.CANCEL_REASON
                                                 , PO.CLOSED_FOR_INVOICE_DATE
                                                 , PO.CLOSED_FOR_RECEIVING_DATE
                                                 , PO.CLOSED_REASON
                                                 , PO.COMMENTS
                                                 , PO.COMMUNICATION_METHOD
                                                 , PO.CONFIRMING_ORDER_FLAG
                                                 , PO.CONSIGNMENT_LINE_FLAG
                                                 , PO.DESTINATION_TYPE_CODE
                                                 , PO.DOCUMENT_CREATION_METHOD
                                                 , PO.DOCUMENT_STATUS
                                                 , PO.DISCOUNT
                                                 , PO.DISCOUNT_REASON
                                                 , PO.DISCOUNT_TYPE
                                                 , PO.FROZEN_FLAG
                                                 , PO.FUNDS_STATUS
                                                 , PO.LINE_STATUS
                                                 , PO.MANUAL_PRICE_CHANGE_FLAG
                                                 , PO.MATCH_APPROVAL_LEVEL
                                                 , PO.MATCH_OPTION
                                                 , PO.NEED_BY_DATE
                                                 , PO.NEGOTIATED_FLAG
                                                 , PO.NOTE_TO_RECEIVER
                                                 , PO.NOTE_TO_VENDOR
                                                 , PO.OVER_RECEIPT_QUANTITY_FLAG
                                                 , PO.PAY_ON_RECEIPT_INDICATOR
                                                 , PO.PO_APPROVAL_CYCLE_TIME
                                                 , PO.PO_APPROVED_DATE
                                                 , PO.PO_CLOSE_CYCLE_TIME
                                                 , PO.PO_CLOSED_DATE
                                                 , PO.PO_COMMUNICATED_DATE
                                                 , PO.PO_CREATION_DATE
                                                 , PO.PO_CREATION_DATE_1
                                                 , PO.PO_DOCUMENT_DATE
                                                 , PO.PO_DOCUMENT_TYPE
                                                 , PO.PO_HEADER_CARRIER_ID
                                                 , PO.PO_HEADER_MODE_OF_TRANSPORT
                                                 , PO.PO_HEADER_SERVICE_LEVEL
                                                 , PO.PO_LINE_CANCEL_DATE
                                                 , PO.PO_LINE_CANCELLED_BY
                                                 , PO.PO_LINE_LOC_CARRIER_ID
                                                 , PO.PO_LINE_LOC_MODE_OF_TRANSPORT
                                                 , PO.PO_LINE_LOC_SERVICE_LEVEL
                                                 , PO.PO_LINE_TYPE_ID
                                                 , PO.PO_LINE_UNIT_PRICE
                                                 , PO.PO_LINE_UNIT_PRICE_DERIVED
                                                 , PO.PO_LINE_UOM_CODE
                                                 , PO.PO_OPEN_DATE
                                                 , PO.PO_SCHEDULE_ID
                                                 , PO.PO_SCHEDULE_NUMBER
                                                 , PO.PO_SCH_QUANTITY
                                                 , PO.PO_SUBMIT_DATE
                                                 , PO.PROC_CARD_INDICATOR
                                                 , PO.PROC_FISCAL_PERIOD_SET_NAME
                                                 , PO.PROC_FISCAL_PERIOD_TYPE
                                                 , PO.PRODUCT_TYPE
                                                 , PO.PROMISED_DATE
                                                 , PO.PROMISED_SHIP_DATE
                                                 , PO.PURCHASE_ORDER_ID
                                                 , PO.PURCHASE_ORDER_LINE_ID
                                                 , PO.PURCHASE_ORDER_LINE_NUMBER
                                                 , PO.PURCHASE_ORDER_NUMBER
                                                 , PO.RECEIVING_ROUTING_ID
                                                 , PO.REQ_FISCAL_PERIOD_SET_NAME
                                                 , PO.REQ_FISCAL_PERIOD_TYPE
                                                 , PO.REQUESTED_SHIP_DATE
                                                 , PO.REVISED_DATE
                                                 , PO.REVISION_NUM
                                                 , PO.SCHEDULE_STATUS
                                                 , PO.SHIPMENT_CLOSED_DATE
                                                 , PO.SOURCING_BASED_FLAG
                                                 , PO.STYLE_ID
                                                 , PO.TERMS_ID
                                                 , PO.TOTAL_EXCLUDING_ALL_TAX
                                                 , PO.UOM_CODE
                                                 , PO.SUPPLIER_ID
                                                 , PO.SUPPLIER_SITE_ID
                                                 , PO.MANUFACTURER
                                                 , PO.MANUFACTURER_PART_NUM
                                                 , PO.WORK_ORDER_NUMBER
                                                 , PO.WORK_ORDER_OPERATION_SEQ
                                                 , PO.INV_ITEM_DESCRIPTION
                                                 , PO.PO_LINE_CREATION_DATE
                                            from   dw_purchase_order_cf PO
                                                 , (
                                                          select
                                                                 PO_DISTRIBUTION_ID
                                                          from   (
                                                                        select
                                                                               PO_SCHEDULE_ID
                                                                             , PO_DISTRIBUTION_ID
                                                                             , ROW_NUMBER() OVER
                                                                                                 (
                                                                                                   PARTITION BY PO_SCHEDULE_ID
                                                                                                   ORDER BY PO_DISTRIBUTION_ID
                                                                                                 )
                                                                               as schedule_row
                                                                        from   dw_purchase_order_cf)
                                                          where  schedule_row = 1) POschedule
                                            where  PO.PO_DISTRIBUTION_ID = POschedule.PO_DISTRIBUTION_ID) T5519
                     On              T5519.PO_SCHEDULE_ID = T12608.PO_LINE_LOCATION_ID)
                     left outer join OAX$OAC.DW_PO_RECEIPT_TRANSACTIONS_CF T100
                                     /* Fact_DW_RCV_TRANSACTIONS_CF */
                     On              T100.SHIPMENT_LINE_ID = T12608.SHIPMENT_LINE_ID)
                     left outer join OAX$OAC.DW_INVENTORY_ITEM_D T2701
                                     /* Dim_DW_INVENTORY_ITEM_D */
                     On              T2701.ORGANIZATION_ID   = T12608.SHIP_TO_ORG_ID
                     and             T2701.INVENTORY_ITEM_ID = T12608.ITEM_ID
                     where           (
                                       T761.CALENDAR_DATE                = T12608.RECEIPT_DATE
                                       and T100.TRANSACTION_TYPE         = 'RECEIVE'
                                       and T5597.SUPPLIER_SITE_ID        = T12608.SUPPLIER_SITE_ID
                                       and T12608.SHIPMENT_RECEIVED_FLAG = 'Y'
                                       and T12608.UNORDERED_RECEIPT_FLAG = 'N'
                                       and T12608.SOURCE_DOCUMENT_CODE   = 'PO' )
                     group by        T100.TRANSACTION_TYPE
                                   , T761.CAL_DAY_ID
                                   , T2701.ORGANIZATION_ID
                                   , T2701.ITEM_NUMBER
                                   , T2701.INVENTORY_ITEM_ID
                                   , T5519.UOM_CODE
                                   , T5597.SUPPLIER_SITE_ID
                                   , T5597.SUPPLIER_SITE_NAME
                                   , T5597.SUPPLIER_SITE_CODE
                                   , T12608.SHIPMENT_LINE_ID
                                   , T12608.RECEIPT_NUM
                                   ,
                                     case
                                     when
                                       T761.CAL_DAY_ID in (-99999
                                                         , 47121231)
                                     then
                                       NULL
                                     else
                                       T761.CALENDAR_DATE
                                     end )
   , SAWITH1 AS
     (
            select
                   sum(D1.c24) over
                                    (
                                      partition by D1.c14
                                      , D1.c13
                                      , D1.c12
                                      , D1.c3
                                      , D1.c15
                                      , D1.c21
                                      , D1.c11
                                    )
                   as c1
                 , sum(D1.c25) over
                                    (
                                      partition by D1.c14
                                      , D1.c13
                                      , D1.c12
                                      , D1.c3
                                      , D1.c15
                                      , D1.c21
                                      , D1.c11
                                    )
                           as c2
                 , D1.c3   as c3
                 , D1.c5   as c5
                 , D1.c6   as c6
                 , D1.c8   as c8
                 , D1.c9   as c9
                 , D1.c11  as c11
                 , D1.c12  as c12
                 , D1.c13  as c13
                 , D1.c14  as c14
                 , D1.c15  as c15
                 , D1.c17  as c17
                 , D1.c18  as c18
                 , D1.c20  as c20
                 , D1.c21  as c21
                 , D1.c23  as c23
            from   SAWITH0 D1)
   , SAWITH2 AS
     (
            select
                   /*+ no_merge */
                   T5857.ITEM_DESCRIPTION         as c1
                 , T5857.INVENTORY_ITEM_ID        as c2
                 , T5857.ORGANIZATION_ID          as c3
            from   OAX$OAC.DW_INVENTORY_ITEM_D_TL T5857
                   /* Lookup_DW_INVENTORY_ITEM_D_TL */
            where  (
                     T5857.LANGUAGE = 'US' ) )
   , SAWITH3 AS
     (
            select
                   /*+ no_merge */
                   T1512.NAME                           as c1
                 , T1512.RCV_TRANSACTION_TYPE_CODE      as c2
            from   OAX$OAC.DW_RCV_TRANSACTION_TYPE_D_TL T1512
                   /* Lookup_DW_RCV_TRANSACTION_TYPE_D_TL */
            where  (
                     T1512.LANGUAGE = 'US' ) )
   , SAWITH4 AS
     (
            select
                   /*+ no_merge */
                   T13429.UNIT_OF_MEASURE_NAME     as c1
                 , T13429.UOM_CODE                 as c2
            from   OAX$OAC.DW_UNIT_OF_MEASURE_D_TL T13429
                   /* Lookup_DW_UNIT_OF_MEASURE_D_TL */
            where  (
                     T13429.LANGUAGE = 'US' ) )
   , SAWITH5 AS
     (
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
            from   (
                                   select
                                                   D1.c1               as c1
                                                 , D1.c2               as c2
                                                 , D1.c3               as c3
                                                 , nvl(D2.c1 , D1.c17) as c4
                                                 , D1.c5               as c5
                                                 , D1.c6               as c6
                                                 , nvl(D3.c1 , D1.c20) as c7
                                                 , D1.c8               as c8
                                                 , D1.c9               as c9
                                                 , nvl(D4.c1 , D1.c23) as c10
                                                 , D1.c11              as c11
                                                 , D1.c12              as c12
                                                 , D1.c13              as c13
                                                 , D1.c14              as c14
                                                 , D1.c15              as c15
                                                 , D1.c17              as c16
                                                 , D1.c18              as c17
                                                 , D1.c21              as c18
                                                 , ROW_NUMBER() OVER
                                                                     (
                                                                       PARTITION BY D1.c3
                                                                       , D1.c5
                                                                       , D1.c6
                                                                       , D1.c8
                                                                       , D1.c9
                                                                       , D1.c11
                                                                       , D1.c12
                                                                       , D1.c13
                                                                       , D1.c14
                                                                       , D1.c15
                                                                       , D1.c17
                                                                       , D1.c18
                                                                       , D1.c21
                                                                       ORDER BY D1.c3 ASC
                                                                       , D1.c5 ASC
                                                                       , D1.c6 ASC
                                                                       , D1.c8 ASC
                                                                       , D1.c9 ASC
                                                                       , D1.c11 ASC
                                                                       , D1.c12 ASC
                                                                       , D1.c13 ASC
                                                                       , D1.c14 ASC
                                                                       , D1.c15 ASC
                                                                       , D1.c17 ASC
                                                                       , D1.c18 ASC
                                                                       , D1.c21 ASC
                                                                     )
                                                   as c19
                                   from            ( ( SAWITH1 D1
                                   left outer join SAWITH2 D2
                                   On              D1.c17     = D2.c2
                                                   and D1.c18 = D2.c3)
                                   left outer join SAWITH3 D3
                                   On              SYS_OP_MAP_NONNULL(D1.c21) = SYS_OP_MAP_NONNULL(D3.c2) )
                                   left outer join SAWITH4 D4
                                   On              SYS_OP_MAP_NONNULL(D1.c13) = SYS_OP_MAP_NONNULL(D4.c2) ) D1
            where  (
                     D1.c19 = 1 ) )
   , SAWITH6 AS
     (
            select
                   0       as c1
                 , D1.c3   as c2
                 , D1.c4   as c3
                 , D1.c5   as c4
                 , D1.c6   as c5
                 , D1.c7   as c6
                 , D1.c8   as c7
                 , D1.c9   as c8
                 , D1.c10  as c9
                 , D1.c11  as c10
                 , D1.c12  as c11
                 , D1.c13  as c12
                 , D1.c2   as c13
                 , D1.c1   as c14
                 , D1.c14  as c15
                 , D1.c15  as c16
                 , D1.c16  as c17
                 , D1.c17  as c18
                 , D1.c18  as c19
            from   SAWITH5 D1)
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
from   (
                select
                         D1.c1   as c1
                       , D1.c2   as c2
                       , D1.c3   as c3
                       , D1.c4   as c4
                       , D1.c5   as c5
                       , D1.c6   as c6
                       , D1.c7   as c7
                       , D1.c8   as c8
                       , D1.c9   as c9
                       , D1.c10  as c10
                       , D1.c11  as c11
                       , D1.c12  as c12
                       , D1.c13  as c13
                       , D1.c14  as c14
                       , D1.c15  as c15
                       , D1.c16  as c16
                from     SAWITH6 D1
                order by c7
                       , c8
                       , c2
                       , c5
                       , c4
                       , c3
                       , c10
                       , c6
                       , c11
                       , c9
                       , c12 ) D1
where  rownum <= 500001