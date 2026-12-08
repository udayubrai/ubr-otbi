-- ============================================================
-- REPORT  : Sales Orders Shipments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL, INV_ORG_PARAMETERS, INV_PICK_SLIP_LINES_V
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 1new 6.sql (last saved 2025-07-28)
-- FAMILY  : F380 (variant)
-- TAGS    : sales-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        *
from
        (
                with WorkDefinitionNamePEO as
                        (
                                SELECT
                                        WorkDefinitionPEO.WORK_DEFINITION_ID
                                      , WorkDefinitionNamePEO.WORK_DEFINITION_NAME_ID AS WORK_DEFINITION_NAME_ID1
                                      , WorkDefinitionNamePEO.WORK_DEF_NAME
                                        -- , WorkDefinitionVersionPEO.WORK_DEFINITION_VERSION_ID AS WDV_WORK_DEFINITION_VERSION_ID
                                FROM
                                        WIS_WORK_DEFINITIONS WorkDefinitionPEO
                                      , WIS_WORK_DEFINITION_NAMES_VL WorkDefinitionNamePEO
                                        -- , WIS_WD_VERSIONS              WorkDefinitionVersionPEO
                                WHERE
                                        WorkDefinitionPEO.WORK_DEFINITION_NAME_ID = WorkDefinitionNamePEO.WORK_DEFINITION_NAME_ID(+)
                                -- AND WorkDefinitionPEO.WORK_DEFINITION_ID  = WorkDefinitionVersionPEO.WORK_DEFINITION_ID
                        )
                select
                        FacilityId
                      , OrderId
                      , OrderProcessTypeId
                      , to_char(OrderPlacedDateTime,'yyyy-mm-dd hh24:mi:ss') OrderPlacedDateTime
                      , OriginFacilityId
                      , ItemId
                      , OrderedQuantity
                      , ProductTypeId
                      , QuantityUomId
                      , Service_Type_ID
                      , ProvidedServiceId
                      , Sequence
                      , ServiceUomId
                      , Pick_Up_Start_Date
                      , Pick_Up_End_Date
                      , ProductStatusId
                      , countryoforiginid
                      , WORKORDERTYPE
                      , Kitting_Quantity
                      , ORGANIZATION_ID
                      , OPERATION_SEQ_NUMBER
                      , WO_PICK_SLIP_NUMBER
                      , WO_PICK_SLIP_LINE_NUMBER
                      , WORK_ORDER_ID
                      , WO_OPERATION_ID
                      , UCM_DOCUMENT_ID
                        -- , unions
                from
                        (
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
                                      , WDN.WORK_DEF_NAME                                            as ProvidedServiceId
                                      , Null                                                         as Sequence
                                      , WOB.UOM_CODE                                                 as ServiceUomId
                                      , TO_CHAR(WOB.PLANNED_START_DATE,'yyyy-mm-dd hh24:mi:ss')      AS Pick_Up_Start_Date
                                      , TO_CHAR(WOB.PLANNED_COMPLETION_DATE,'yyyy-mm-dd hh24:mi:ss') AS Pick_Up_End_Date
                                      , WWS.WO_STATUS_NAME                                           AS ProductStatusId
                                      , WOB.WORK_ORDER_ID
                                      , NULL as countryoforiginid
                                        -- (
                                        -- select
                                        -- COUNTRY
                                        -- from
                                        -- HR_ORGANIZATION_V HOV
                                        -- , HR_LOCATIONS_ALL  HLA
                                        -- where
                                        -- HOV.ORGANIZATION_ID= IOP.ORGANIZATION_ID
                                        -- and HOV.LOCATION_ID= HLA.LOCATION_ID
                                        -- )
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
                                                      , fnd_documents_tl fdt
                                                WHERE
                                                        fad.entity_name = 'WORK_ORDER_OPERATION'
                                                AND     fad.pk1_value   = WOB.work_order_id
                                                AND     fdt.document_id = fad.document_id
                                                AND     fdt.language    = 'US'
                                                AND     ROWNUM          = 1 ) UCM_DOCUMENT_ID
                                      , 'union1' unions
                                from
                                        WIE_WORK_ORDERS_B WOB
                                      , egp_system_items_vl ESIB
                                      , INV_ORG_PARAMETERS IOP
                                      , WIE_WO_STATUSES_VL WWS
                                      , WorkDefinitionNamePEO WDN
                                where
                                        1                       =1
                                AND     IOP.ORGANIZATION_ID     = WOB.ORGANIZATION_ID
                                AND     WOB.ORGANIZATION_ID     = ESIB.ORGANIZATION_ID
                                AND     WOB.INVENTORY_ITEM_ID   = ESIB.INVENTORY_ITEM_ID
                                and     WOB.WORK_ORDER_STATUS_ID= WWS.WO_STATUS_ID(+)
                                        --and WOB.WORK_ORDER_NUMBER   = 'CRA1008'
                                AND     WOB.WORK_DEFINITION_ID = WDN.WORK_DEFINITION_ID(+)
                                AND     (
                                                WOB.LAST_UPDATE_DATE BETWEEN NVL(:P_FROM_DATE,TRUNC(SYSDATE-1500))
                                        AND NVL(:P_TO_DATE,TRUNC(SYSDATE+1)) )
                                and     WWS.WO_STATUS_NAME in('Canceled')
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
                                
                                UNION ALL
                                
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
                                      , WDN.WORK_DEF_NAME                                            as ProvidedServiceId
                                      , Null                                                         as Sequence
                                      , WOB.UOM_CODE                                                 as ServiceUomId
                                      , TO_CHAR(WOB.PLANNED_START_DATE,'yyyy-mm-dd hh24:mi:ss')      AS Pick_Up_Start_Date
                                      , TO_CHAR(WOB.PLANNED_COMPLETION_DATE,'yyyy-mm-dd hh24:mi:ss') AS Pick_Up_End_Date
                                      , WWS.WO_STATUS_NAME                                           AS ProductStatusId
                                      , WOB.WORK_ORDER_ID
                                      , NULL as countryoforiginid
                                        -- (
                                        -- select
                                        -- COUNTRY
                                        -- from
                                        -- HR_ORGANIZATION_V HOV
                                        -- , HR_LOCATIONS_ALL  HLA
                                        -- where
                                        -- HOV.ORGANIZATION_ID= IOP.ORGANIZATION_ID
                                        -- and HOV.LOCATION_ID= HLA.LOCATION_ID
                                        -- )
                                      , WDN.WORK_DEF_NAME as workordertype
                                      , null              as Kitting_Quantity
                                      , WOB.ORGANIZATION_ID
                                      , (
                                                select
                                                        max(WWO.OPERATION_SEQ_NUMBER)
                                                from
                                                        WIE_WO_OPERATIONS_VL WWO
                                                        -- , wie_wo_operation_materials wwom
                                                where
                                                        1                   =1
                                                and     WWO.organization_id = wob.organization_id
                                                and     wwo.work_order_id   = wob.work_order_id
                                                        -- and wwo.wo_operation_id                           = wwom.wo_operation_id(+)
                                                and     nvl(wob.inventory_item_id,wwo.osp_item_id)   = ESIB.inventory_item_id
                                                and     nvl(wob.organization_id,wwo.organization_id) = ESIB.organization_id ) OPERATION_SEQ_NUMBER-- added today
                                      , NULL WO_PICK_SLIP_NUMBER
                                      , NULL WO_PICK_SLIP_LINE_NUMBER
                                      , NULL WO_OPERATION_ID
                                      , (
                                                SELECT
                                                        fdt.dm_document_id
                                                FROM
                                                        fnd_attached_documents fad
                                                      , fnd_documents_tl fdt
                                                WHERE
                                                        fad.entity_name = 'WORK_ORDER_OPERATION'
                                                AND     fad.pk1_value   = WOB.work_order_id
                                                AND     fdt.document_id = fad.document_id
                                                AND     fdt.language    = 'US'
                                                AND     ROWNUM          = 1 ) UCM_DOCUMENT_ID
                                      , 'union2' unions
                                from
                                        WIE_WORK_ORDERS_B WOB
                                      , egp_system_items_vl ESIB
                                      , INV_ORG_PARAMETERS IOP
                                      , WIE_WO_STATUSES_VL WWS
                                      , WorkDefinitionNamePEO WDN
                                where
                                        1                       =1
                                AND     IOP.ORGANIZATION_ID     = WOB.ORGANIZATION_ID
                                AND     WOB.ORGANIZATION_ID     = ESIB.ORGANIZATION_ID
                                AND     WOB.INVENTORY_ITEM_ID   = ESIB.INVENTORY_ITEM_ID
                                and     WOB.WORK_ORDER_STATUS_ID= WWS.WO_STATUS_ID(+)
                                        --and WOB.WORK_ORDER_NUMBER   = 'CRA1008'
                                AND     WOB.WORK_DEFINITION_ID = WDN.WORK_DEFINITION_ID(+)
                                AND     (
                                                WOB.CREATION_DATE BETWEEN NVL(:P_FROM_DATE,TRUNC(SYSDATE-1500))
                                        AND NVL(:P_TO_DATE,TRUNC(SYSDATE+1)) )
                                and     WWS.WO_STATUS_NAME in('Released')
                                AND     EXISTS
                                        (
                                                SELECT
                                                        1
                                                FROM
                                                        INV_PICK_SLIP_LINES_V IPSLV
                                                WHERE
                                                        IPSLV.TRANSACTION_SOURCE_ID = WOB.WORK_ORDER_ID
                                                AND     IPSLV.QUANTITY_DELIVERED IS NULL )
                                
                                UNION ALL
                                
                                select
                                        IOP.ORGANIZATION_CODE as FacilityId
                                      , WOB.WORK_ORDER_NUMBER as OrderId
                                      , 'Work Order'          as OrderProcessTypeId
                                      , wob.creation_date     AS OrderPlacedDateTime
                                      , IOP.ORGANIZATION_CODE as OriginFacilityId
                                      , ESIB.ITEM_NUMBER      as ItemId
                                      , wwom.QUANTITY         as OrderedQuantity
                                        -- , wwom.QUANTITY                                                as QUANTITY
                                        -- , NULL                                                         AS PLANNED_START_QUANTITY
                                      , 'Component Item'                                             as ProductTypeId
                                      , WWOM.UOM_CODE                                                 as QuantityUomId
                                      , WWO.OPERATION_NAME                                           as Service_Type_ID
                                      , WDN.WORK_DEF_NAME                                            as ProvidedServiceId
                                      , Null                                                         as Sequence
                                      , WWOM.UOM_CODE                                                 as ServiceUomId
                                      , TO_CHAR(WOB.PLANNED_START_DATE,'yyyy-mm-dd hh24:mi:ss')      AS Pick_Up_Start_Date
                                      , TO_CHAR(WOB.PLANNED_COMPLETION_DATE,'yyyy-mm-dd hh24:mi:ss') AS Pick_Up_End_Date
                                      , WWS.WO_STATUS_NAME                                           AS ProductStatusId
                                      , WOB.WORK_ORDER_ID
                                      , NULL as COUNTRYOFORIGINID
                                        -- (
                                        -- select
                                        -- COUNTRY
                                        -- from
                                        -- HR_ORGANIZATION_V HOV
                                        -- , HR_LOCATIONS_ALL  HLA
                                        -- where
                                        -- HOV.ORGANIZATION_ID= IOP.ORGANIZATION_ID
                                        -- AND HOV.LOCATION_ID= HLA.LOCATION_ID
                                        -- )
                                      , WDN.WORK_DEF_NAME                        AS WORKORDERTYPE
                                      , wwom.QUANTITY/WOB.PLANNED_START_QUANTITY AS Kitting_Quantity
                                      , WOB.ORGANIZATION_ID
                                      , WWO.OPERATION_SEQ_NUMBER
                                      , IPSLV.PICK_SLIP_NUMBER WO_PICK_SLIP_NUMBER
                                      , IPSLV.PICK_SLIP_LINE WO_PICK_SLIP_LINE_NUMBER
                                      , wwo.WO_OPERATION_ID WO_OPERATION_ID
                                      , (
                                                SELECT
                                                        fdt.dm_document_id
                                                FROM
                                                        fnd_attached_documents fad
                                                      , fnd_documents_tl fdt
                                                WHERE
                                                        fad.entity_name = 'WORK_ORDER_OPERATION'
                                                AND     fad.pk1_value   = WWO.WO_OPERATION_ID
                                                AND     fdt.document_id = fad.document_id
                                                AND     fdt.language    = 'US'
                                                AND     ROWNUM          = 1 ) UCM_DOCUMENT_ID
                                      , 'union3' unions
                                from
                                        WIE_WORK_ORDERS_B WOB
                                      , egp_system_items_vl ESIB
                                      , INV_ORG_PARAMETERS IOP
                                      , WIE_WO_STATUSES_VL WWS
                                      , WIE_WO_OPERATIONS_VL WWO
                                      , wie_wo_operation_materials wwom
                                      , WorkDefinitionNamePEO WDN
                                      , inv_pick_slip_lines_v IPSLV
                                where
                                        1                   =1
                                AND     IOP.ORGANIZATION_ID = WOB.ORGANIZATION_ID
                                        -- AND WOT.ORGANIZATION_ID     = ESIB.ORGANIZATION_ID
                                        -- AND WOT.INVENTORY_ITEM_ID   = ESIB.INVENTORY_ITEM_ID
                                        -- and WOT.WORK_ORDER_ID       = WOB.WORK_ORDER_ID
                                        -- and WOT.WO_OPERATION_ID     = WWO.WO_OPERATION_ID
                                and     WOB.WORK_ORDER_STATUS_ID= WWS.WO_STATUS_ID(+)
                                and     WOB.WORK_ORDER_ID       =WWO.WORK_ORDER_ID(+)
                                        -- and WOB.WORK_ORDER_NUMBER   = 'TRA1004'
                                and     WWO.organization_id                           = wwom.organization_id(+)
                                and     wwo.work_order_id                             = wwom.work_order_id(  +)
                                and     wwo.wo_operation_id                           = wwom.wo_operation_id(+)
                                and     nvl(wwom.inventory_item_id,wwo.osp_item_id)   = ESIB.inventory_item_id
                                and     nvl(wwom.organization_id,wwo.organization_id) = ESIB.organization_id
                                and     WOB.WORK_DEFINITION_ID                        = WDN.WORK_DEFINITION_ID(+)
                                AND     (
                                                WOB.CREATION_DATE BETWEEN NVL(:P_FROM_DATE,TRUNC(SYSDATE-1500))
                                        AND NVL(:P_TO_DATE,TRUNC(SYSDATE+1)) )
                                and     WWS.WO_STATUS_NAME in('Released'
                                                            ,'Canceled')
                                AND     IPSLV.TRANSACTION_SOURCE_ID = WOB.WORK_ORDER_ID
                                AND     IPSLV.QUANTITY_DELIVERED IS NULL
                                AND     IPSLV.INVENTORY_ITEM_ID = ESIB.inventory_item_id
                                AND     IPSLV.organization_id   = ESIB.organization_id
                                AND     IPSLV.REQUIRED_QUANTITY = wwom.QUANTITY
                                
                                UNION ALL
                                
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
                                      , WDN.WORK_DEF_NAME                                            as ProvidedServiceId
                                      , Null                                                         as Sequence
                                      , WOB.UOM_CODE                                                 as ServiceUomId
                                      , TO_CHAR(WOB.PLANNED_START_DATE,'yyyy-mm-dd hh24:mi:ss')      AS Pick_Up_Start_Date
                                      , TO_CHAR(WOB.PLANNED_COMPLETION_DATE,'yyyy-mm-dd hh24:mi:ss') AS Pick_Up_End_Date
                                      , WWS.WO_STATUS_NAME                                           AS ProductStatusId
                                      , WOB.WORK_ORDER_ID
                                      , NULL as countryoforiginid
                                        -- (
                                        -- select
                                        -- COUNTRY
                                        -- from
                                        -- HR_ORGANIZATION_V HOV
                                        -- , HR_LOCATIONS_ALL  HLA
                                        -- where
                                        -- HOV.ORGANIZATION_ID= IOP.ORGANIZATION_ID
                                        -- and HOV.LOCATION_ID= HLA.LOCATION_ID
                                        -- ) countryoforiginid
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
                                                      , fnd_documents_tl fdt
                                                WHERE
                                                        fad.entity_name = 'WORK_ORDER_OPERATION'
                                                AND     fad.pk1_value   = WOB.work_order_id
                                                AND     fdt.document_id = fad.document_id
                                                AND     fdt.language    = 'US'
                                                AND     ROWNUM          = 1 ) UCM_DOCUMENT_ID
                                      , 'union4' unions
                                from
                                        WIE_WORK_ORDERS_B WOB
                                      , egp_system_items_vl ESIB
                                      , INV_ORG_PARAMETERS IOP
                                      , WIE_WO_STATUSES_VL WWS
                                      , WorkDefinitionNamePEO WDN
                                where
                                        1                       =1
                                AND     IOP.ORGANIZATION_ID     = WOB.ORGANIZATION_ID
                                AND     WOB.ORGANIZATION_ID     = ESIB.ORGANIZATION_ID
                                AND     WOB.INVENTORY_ITEM_ID   = ESIB.INVENTORY_ITEM_ID
                                and     WOB.WORK_ORDER_STATUS_ID= WWS.WO_STATUS_ID(+)
                                        --and WOB.WORK_ORDER_NUMBER   = 'CRA1008'
                                AND     WOB.WORK_DEFINITION_ID = WDN.WORK_DEFINITION_ID(+)
                                AND     (
                                                WOB.CREATION_DATE BETWEEN NVL(:P_FROM_DATE,TRUNC(SYSDATE-1500))
                                        AND NVL(:P_TO_DATE,TRUNC(SYSDATE+1)) )
                                and     WWS.WO_STATUS_NAME NOT in('Released'
                                                                ,'Canceled')
                                AND     EXISTS
                                        (
                                                SELECT
                                                        1
                                                FROM
                                                        INV_PICK_SLIP_LINES_V IPSLV
                                                WHERE
                                                        IPSLV.TRANSACTION_SOURCE_ID = WOB.WORK_ORDER_ID
                                                AND     IPSLV.QUANTITY_DELIVERED IS NULL ) )
                order by
                        OrderId
                      , PRODUCTTYPEID DESC )
order by
        PRODUCTTYPEID DESC