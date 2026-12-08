-- ============================================================
-- REPORT  : Purchase Orders Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : HZ_PARTIES, PER_PERSON_NAMES_F_V, PO_HEADERS_ALL, PO_LINES_ALL, POZ_SUPPLIERS
-- PARAMS  : :P_AGREEMENT_NUMBER, :P_BUYER_ID, :P_HEADERSTATUS, :P_LINESTATUS, :P_NEW_STATUS, :P_SUPPLIER_ID, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 970.sql (last saved 2026-11-25)
-- FAMILY  : F308 (master)
-- TAGS    : purchase-orders, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- BPAs with Open Quantities- Open Qty Active BPAs- Active BPA
select
       :xdo_user_name                         AS USER_nam
     , TO_CHAR(sysdate,'YYYY/MM/DD HH:MM:SS') AS Rn_Date
     , nvl (
       (
              SELECT
                     LISTAGG(distinct segment1, ',') WITHIN GROUP (ORDER BY segment1)
              FROM   PO_HEADERS_ALL PHA
              where  1                    =1
              AND    pha.TYPE_LOOKUP_CODE = 'BLANKET'
              AND    segment1 in (:P_AGREEMENT_NUMBER)) , 'All') AS AGREEMENT_NUMBER_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct PARTY_NAME, ',') WITHIN GROUP (ORDER BY PARTY_NAME)
              FROM   POZ_SUPPLIERS aps
                   , HZ_PARTIES    hzp
              where  1            = 1
              AND    aps.PARTY_ID = hzp.PARTY_ID
              and    aps.VENDOR_ID in (:P_SUPPLIER_ID)),'All') AS SUPPLIER_ID_P
     , nvl(
       (
              SELECT
                     LISTAGG(distinct FULL_NAME, ',') WITHIN GROUP (ORDER BY FULL_NAME)
              FROM   PER_PERSON_NAMES_F_V ppa
              where  1                                                  =1
              AND    ppa.NAME_TYPE(                                  +) = 'GLOBAL'
              AND    TRUNC(SYSDATE) BETWEEN ppa.EFFECTIVE_START_DATE(+) AND ppa.EFFECTIVE_END_DATE(+)
              AND    ppa.PERSON_ID in (:P_BUYER_ID)),'All') AS BUYER_ID_P
     , nvl (
       (
              SELECT
                     LISTAGG(distinct DOCUMENT_STATUS , ',') WITHIN GROUP (ORDER BY DOCUMENT_STATUS )
              FROM   PO_HEADERS_ALL PHA
              where  1                    =1
              AND    pha.TYPE_LOOKUP_CODE = 'BLANKET'
              AND    DOCUMENT_STATUS in (:P_HeaderStatus)) , 'All') AS HEADERSTATUS_P
     , nvl (
       (
              SELECT
                     LISTAGG(distinct line_status , ',') WITHIN GROUP (ORDER BY line_status )
              FROM   PO_LINES_ALL PLA
              where  1 =1
              AND    line_status in (:P_LineStatus)) , 'All') AS LINESTATUS_P
     , NVL((SELECT * FROM
       (
              SELECT
                     'Open Qty' AS Status
              FROM   DUAL
              
              UNION
              
              SELECT
                     'Active BPA' AS Status
              FROM   DUAL) where Status in (:P_New_Status)) , 'All' ) AS STATUS_P
from   Dual