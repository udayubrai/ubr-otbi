-- ============================================================
-- REPORT  : Shipments Receipts (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_V, FUN_ALL_BUSINESS_UNITS_V, HZ_PARTIES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES
-- PARAMS  : :P_BUSINESS_UNIT, :P_FROM_RECEIVE_DATE, :P_ITEM_NUMBER, :P_PO_NUMBER, :P_RECEIPT_NUMBER, :P_TO_RECEIVE_DATE, :P_VENDOR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 281@2025-01-27_164044 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With SELECT
        -- PHA.SEGMENT1                                                  AS PO_Number
        --, PLA.LINE_NUM                                                  AS Line_Num
        FABUV.BU_NAME                                           AS Business_Unit
      , HZP.PARTY_NAME                                          AS Vendor
      , PHA.SEGMENT1||'/'||PLA.LINE_NUM||'/'||PLLA.SHIPMENT_NUM AS PO_Line_Sched
      , RSH.RECEIPT_NUM                                         AS Receipt_ID
      , NVL(SUM(RSL.QUANTITY_RECEIVED),0)                       AS Receipt_Quantity
      , ESIV.ITEM_NUMBER                                        AS Item_Number
      , PLA.ITEM_DESCRIPTION                                    AS Item_Description
      , 1                                                    AS Lot_Number
      , 2                                                    AS Alert
      , 3                                                    AS Culling
      , 4                                                    AS Defect
      , NULL                                                    AS Percent_RFT
FROM
        FUN_ALL_BUSINESS_UNITS_V FABUV
      , PO_HEADERS_ALL           PHA
      , POZ_SUPPLIERS            POS
      , HZ_PARTIES               HZP
      , EGP_SYSTEM_ITEMS_V       ESIV
      , PO_LINES_ALL             PLA
      , PO_LINE_LOCATIONS_ALL    PLLA
      , RCV_SHIPMENT_HEADERS     RSH
      , RCV_SHIPMENT_LINES       RSL
WHERE
        FABUV.BU_ID                 =PHA.PRC_BU_ID
AND     POS.PARTY_ID                =HZP.PARTY_ID
AND     POS.VENDOR_ID               =PHA.VENDOR_ID
AND     PLA.ITEM_ID                 =ESIV.INVENTORY_ITEM_ID(+)
AND     PLLA.SHIP_TO_ORGANIZATION_ID=ESIV.ORGANIZATION_ID(+)
AND     PHA.PO_HEADER_ID            =PLA.PO_HEADER_ID
AND     PLA.PO_LINE_ID              =PLLA.PO_LINE_ID
AND     RSL.SHIPMENT_HEADER_ID      =RSH.SHIPMENT_HEADER_ID(+)
AND     PLA.PO_LINE_ID              =RSL.PO_LINE_ID(+)
AND     (
                (
                        HZP.PARTY_NAME) IN (:P_Vendor)
                OR COALESCE(:P_Vendor, NULL) IS NULL )
AND     (
                (
                        FABUV.BU_NAME) IN (:P_Business_Unit)
                OR COALESCE(:P_Business_Unit, NULL) IS NULL )
AND     (
                (
                        PHA.SEGMENT1) IN (:P_PO_Number)
                OR COALESCE(:P_PO_Number, NULL) IS NULL )
AND     (
                (
                        ESIV.ITEM_NUMBER) IN (:P_Item_Number)
                OR COALESCE(:P_Item_Number, NULL) IS NULL )
AND     (
                (
                        RSH.RECEIPT_NUM) IN (:P_Receipt_Number)
                OR COALESCE(:P_Receipt_Number, NULL) IS NULL )
AND     (
                (
                        trunc(RSH.EXPECTED_RECEIPT_DATE)) BETWEEN nvl(:P_From_Receive_Date, trunc(RSH.EXPECTED_RECEIPT_DATE))
                AND nvl(:P_To_Receive_Date, trunc(RSH.EXPECTED_RECEIPT_DATE))
                OR RSH.EXPECTED_RECEIPT_DATE IS NULL ) 
AND     UPPER(PLA.LINE_STATUS) <> 'CANCELED'
AND     UPPER(PHA.DOCUMENT_STATUS) NOT IN ('CANCELED'
                                         , 'INCOMPLETE')
        --AND     PHA.SEGMENT1                ='V100001'
GROUP BY
        FABUV.BU_NAME
      , HZP.PARTY_NAME
      , PHA.SEGMENT1
      , PLA.LINE_NUM
      , PLLA.SHIPMENT_NUM
      , RSH.RECEIPT_NUM
      , ESIV.ITEM_NUMBER
      , PLA.ITEM_DESCRIPTION
ORDER BY
        HZP.PARTY_NAME
      , PHA.SEGMENT1
      , PLA.LINE_NUM
      , PLLA.SHIPMENT_NUM
      , RSH.RECEIPT_NUM
        -- ORDER BY HZP.PARTY_NAME, PHA.SEGMENT1