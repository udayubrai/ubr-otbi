-- ============================================================
-- REPORT  : Sales Orders Items (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL, HR_LOCATIONS_ALL, HR_ORGANIZATION_V, INV_ORG_PARAMETERS
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 976.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with WorkDefinitionNamePEO as
     (
            SELECT
                   WorkDefinitionPEO.WORK_DEFINITION_ID
                 , WorkDefinitionNamePEO.WORK_DEFINITION_NAME_ID AS WORK_DEFINITION_NAME_ID1
                 , WorkDefinitionNamePEO.WORK_DEF_NAME
                   -- , WorkDefinitionVersionPEO.WORK_DEFINITION_VERSION_ID AS WDV_WORK_DEFINITION_VERSION_ID
            FROM
                   WIS_WORK_DEFINITIONS         WorkDefinitionPEO
                 , WIS_WORK_DEFINITION_NAMES_VL WorkDefinitionNamePEO
                   -- , WIS_WD_VERSIONS              WorkDefinitionVersionPEO
            WHERE
                   WorkDefinitionPEO.WORK_DEFINITION_NAME_ID = WorkDefinitionNamePEO.WORK_DEFINITION_NAME_ID(+)
                   -- AND WorkDefinitionPEO.WORK_DEFINITION_ID  = WorkDefinitionVersionPEO.WORK_DEFINITION_ID
     )
select
       IOP.ORGANIZATION_CODE      as FacilityId
     , WOB.WORK_ORDER_NUMBER      as OrderId
     , 'Work Order'               as OrderProcessTypeId
     , wob.creation_date          AS OrderPlacedDateTime
     , IOP.ORGANIZATION_CODE      as OriginFacilityId
     , ESIB.ITEM_NUMBER           as ItemId
     , WOB.PLANNED_START_QUANTITY as OrderedQuantity
       -- , null                                                         as QUANTITY
       -- , WOB.PLANNED_START_QUANTITY                                   as PLANNED_START_QUANTITY
     , 'Finished Goods'                                             as ProductTypeId
     , WOB.UOM_CODE                                                 as QuantityUomId
     , Null                                                         as Service_Type_ID
     , null                                                         as ProvidedServiceId
     , Null                                                         as Sequence
     , null                                                         as ServiceUomId
     , TO_CHAR(WOB.PLANNED_START_DATE,'yyyy-mm-dd hh24:mi:ss')      AS Pick_Up_Start_Date
     , TO_CHAR(WOB.PLANNED_COMPLETION_DATE,'yyyy-mm-dd hh24:mi:ss') AS Pick_Up_End_Date
     , WWS.WO_STATUS_NAME                                           AS ProductStatusId
     , WOB.WORK_ORDER_ID
     , (
              select
                     COUNTRY
              from
                     HR_ORGANIZATION_V HOV
                   , HR_LOCATIONS_ALL  HLA
              where
                     HOV.ORGANIZATION_ID= IOP.ORGANIZATION_ID
                     and HOV.LOCATION_ID= HLA.LOCATION_ID
       )
                         as countryoforiginid
     , WDN.WORK_DEF_NAME as workordertype
     , null              as Kitting_Quantity
     , WOB.ORGANIZATION_ID
     , NULL OPERATION_SEQ_NUMBER
     , NULL WO_PICK_SLIP_NUMBER
     , NULL WO_PICK_SLIP_LINE_NUMBER
     , NULL WO_OPERATION_ID
     , (
              SELECT
                     fdt.dm_document_id
              FROM
                     fnd_attached_documents fad
                   , fnd_documents_tl       fdt
              WHERE
                     fad.entity_name     = 'WORK_ORDER_OPERATION'
                     AND fad.pk1_value   = WOB.work_order_id
                     AND fdt.document_id = fad.document_id
                     AND fdt.language    = 'US'
                     AND ROWNUM          = 1
       )
       UCM_DOCUMENT_ID
from
       WIE_WORK_ORDERS_B     WOB
     , egp_system_items_vl   ESIB
     , INV_ORG_PARAMETERS    IOP
     , WIE_WO_STATUSES_VL    WWS
     , WorkDefinitionNamePEO WDN
where
       1                           =1
       AND IOP.ORGANIZATION_ID     = WOB.ORGANIZATION_ID
       AND WOB.ORGANIZATION_ID     = ESIB.ORGANIZATION_ID
       AND WOB.INVENTORY_ITEM_ID   = ESIB.INVENTORY_ITEM_ID
       and WOB.WORK_ORDER_STATUS_ID= WWS.WO_STATUS_ID(+)
       and WOB.WORK_ORDER_NUMBER   = 'WO1120'
       AND WOB.WORK_DEFINITION_ID = WDN.WORK_DEFINITION_ID(+)
       AND
       (
              TRUNC(WOB.CREATION_DATE) BETWEEN NVL(:P_FROM_DATE,TRUNC(SYSDATE-1500)) AND NVL(:P_TO_DATE,TRUNC(SYSDATE+1))
       )
       and WWS.WO_STATUS_NAME in('Released'
                               ,'Canceled')
       -- AND EXISTS
       -- (
              -- SELECT
                     -- 1
              -- FROM
                     -- INV_PICK_SLIP_LINES_V IPSLV
              -- WHERE
                     -- IPSLV.TRANSACTION_SOURCE_ID        = WOB.WORK_ORDER_ID
                     -- AND IPSLV.QUANTITY_DELIVERED IS NULL
       -- )
      