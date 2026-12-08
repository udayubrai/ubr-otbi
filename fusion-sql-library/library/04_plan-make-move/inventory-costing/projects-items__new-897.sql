-- ============================================================
-- REPORT  : Projects Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, INV_ORG_PARAMETERS, INV_ORGANIZATION_DEFINITIONS_V, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 897.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : projects, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  WorkOrderPEO.WORK_ORDER_ID            as WorkOrderId
  , WorkOrderPEO.OBJECT_VERSION_NUMBER  as ObjectVersionNumber
  , WorkOrderPEO.WORK_ORDER_NUMBER      as WorkOrderNumber
  , WorkOrderPEO.WORK_ORDER_DESCRIPTION as WorkOrderDescription
  , (
    SELECT
      MEANING
    FROM FUSION.FND_LOOKUPS
    WHERE LOOKUP_TYPE ='YES_NO'
    AND LOOKUP_CODE   = NVL(WorkOrderPEO.RESEQUENCE_FLAG,'N') ) as ResequenceFlag
  , WorkOrderPEO.ORGANIZATION_ID                                as OrganizationId
  , WorkOrderPEO.WORK_METHOD_ID                                 as WorkMethodId
  , (
    SELECT
      FL.MEANING
    FROM FND_LOOKUPS FL
    WHERE FL.LOOKUP_TYPE = 'ORA_WIE_WO_TYPE'
    and FL.LOOKUP_CODE   = WorkOrderPEO.work_order_type ) AS workordertype
  , (
    SELECT
      FL.MEANING
    FROM FND_LOOKUPS FL
    WHERE FL.LOOKUP_TYPE = 'ORA_WIE_WO_SUB_TYPE'
    and FL.LOOKUP_CODE   = WorkOrderPEO.WORK_ORDER_SUB_TYPE )                                                                                                                                                AS workordersubtype
  , WorkOrderPEO.INVENTORY_ITEM_ID                                                                                                                                                                           as InventoryItemId
  , WorkOrderPEO.ITEM_REVISION                                                                                                                                                                               as ItemRevision
  , WorkOrderPEO.ITEM_VERSION                                                                                                                                                                                as ItemVersion
  , WorkOrderPEO.ITEM_STRUCTURE_NAME                                                                                                                                                                         as ItemStructureName
  , WorkOrderPEO.TRANSFORM_FROM_ITEM_ID                                                                                                                                                                      as TransformFromItemId
  , to_char(WorkOrderPEO.WORK_DEFINITION_AS_OF_DATE,'fmmm/dd/fmrr fmhh:fmmi AM')                                                                                                                             as WorkDefinitionAsOfDate
  , WorkOrderPEO.WORK_DEFINITION_ID                                                                                                                                                                          as WorkDefinitionId
  , WorkOrderPEO.WORK_DEFINITION_VERSION_ID                                                                                                                                                                  as WorkDefinitionVersionId
  , WorkOrderPEO.WORK_ORDER_PRIORITY                                                                                                                                                                         as WorkOrderPriority
  , WorkOrderPEO.WORK_ORDER_STATUS_ID                                                                                                                                                                        as WorkOrderStatusId
  , WorkOrderPEO.SCHEDULING_METHOD                                                                                                                                                                           as SchedulingMethod
  , INV_CONVERT.CONVERT_QTY(NULL, NULL, NULL,WorkOrderPEO.PLANNED_START_QUANTITY)                                                                                                                            as PlannedStartQuantity
  , WorkOrderPEO.NETTABLE_SUPPLY_QTY_OVERRIDE                                                                                                                                                                as NettableSupplyQtyOverride
  , WorkOrderPEO.UOM_CODE                                                                                                                                                                                    as UomCode
  , INV_CONVERT.CONVERT_QTY(NULL, NULL, NULL,WorkOrderPEO.PRIMARY_PRODUCT_QUANTITY)                                                                                                                          as PrimaryProductQuantity
  , WorkOrderPEO.PRIMARY_PRODUCT_UOM_CODE                                                                                                                                                                    as PrimaryProductUomCode
  , WorkOrderPEO.FIRM_PLANNED_FLAG                                                                                                                                                                           as FirmPlannedFlag
  , to_char(WorkOrderPEO.PLANNED_START_DATE,'fmmm/dd/fmrr fmhh:fmmi AM')                                                                                                                                     as PlannedStartDate
  , to_char(WorkOrderPEO.PLANNED_COMPLETION_DATE,'fmmm/dd/fmrr fmhh:fmmi AM')                                                                                                                                as PlannedCompletionDate
  , to_char(WorkOrderPEO.ACTUAL_START_DATE,'fmmm/dd/fmrr fmhh:fmmi AM')                                                                                                                                      as ActualStartDate
  , to_char(WorkOrderPEO.ACTUAL_COMPLETION_DATE,'fmmm/dd/fmrr fmhh:fmmi AM')                                                                                                                                 as ActualCompletionDate
  , to_char(WorkOrderPEO.RELEASED_DATE,'fmmm/dd/fmrr fmhh:fmmi AM')                                                                                                                                          as ReleasedDate
  , to_char(WorkOrderPEO.CLOSED_DATE,'fmmm/dd/fmrr fmhh:fmmi AM')                                                                                                                                            as ClosedDate
  , to_char(WorkOrderPEO.CANCELED_DATE,'fmmm/dd/fmrr fmhh:fmmi AM')                                                                                                                                          as CanceledDate
  , WorkOrderPEO.CANCELED_REASON                                                                                                                                                                             as CanceledReason
  , WorkOrderPEO.STATUS_CHANGE_REASON                                                                                                                                                                        as StatusChangeReason
  , to_char(WorkOrderPEO.NEED_BY_DATE,'fmmm/dd/fmrr fmhh:fmmi AM')                                                                                                                                           as NeedByDate
  , INV_CONVERT.CONVERT_QTY(NULL, NULL, NULL,WorkOrderPEO.COMPLETED_QUANTITY)                                                                                                                                as CompletedQuantity
  , INV_CONVERT.CONVERT_QTY(NULL, NULL, NULL,WorkOrderPEO.SCRAPPED_QUANTITY)                                                                                                                                 as ScrappedQuantity
  , INV_CONVERT.CONVERT_QTY(NULL, NULL, NULL,WorkOrderPEO.REJECTED_QUANTITY)                                                                                                                                 as RejectedQuantity
  , INV_CONVERT.CONVERT_QTY(NULL, NULL, NULL,(WorkOrderPEO.PLANNED_START_QUANTITY - NVL(WorkOrderPEO.COMPLETED_QUANTITY,0) - NVL(WorkOrderPEO.SCRAPPED_QUANTITY,0) - NVL(WorkOrderPEO.REJECTED_QUANTITY,0))) as RemainingQuantity
  , WorkOrderPEO.OVERCOMPL_TOLERANCE_TYPE                                                                                                                                                                    as OvercomplToleranceType
  , WorkOrderPEO.OVERCOMPL_TOLERANCE_VALUE                                                                                                                                                                   as OvercomplToleranceValue
  , WorkOrderPEO.UNDERCOMPL_TOLERANCE_TYPE                                                                                                                                                                   as UndercomplToleranceType
  , WorkOrderPEO.UNDERCOMPL_TOLERANCE_VALUE                                                                                                                                                                  as UndercomplToleranceValue
  , WorkOrderPEO.UNDER_COMPLETED_FLAG                                                                                                                                                                        as UnderCompletedFlag
  , WorkOrderPEO.COMPL_LOCATOR_ID                                                                                                                                                                            as ComplLocatorId
  , WorkOrderPEO.COMPL_SUBINVENTORY_CODE                                                                                                                                                                     as ComplSubinventoryCode
  , WorkOrderPEO.SUPPLY_TYPE                                                                                                                                                                                 as SupplyType
  , WorkOrderPEO.SERIAL_TRACKING_FLAG                                                                                                                                                                        as SerialTrackingFlag
  , WorkOrderPEO.BACK_TO_BACK_FLAG                                                                                                                                                                           as BackToBackFlag
  , WorkOrderPEO.ORCHESTRATION_CODE                                                                                                                                                                          as OrchestrationCode
  , WorkOrderPEO.INTERFACE_SOURCE_CODE                                                                                                                                                                       as InterfaceSourceCode
  , WorkOrderPEO.SCO_SUPPLY_ORDER_ID                                                                                                                                                                         as ScoSupplyOrderId
  , WorkOrderPEO.CONTRACT_MFG_FLAG                                                                                                                                                                           as ContractMfgFlag
  , WorkOrderPEO.CM_PO_HEADER_ID                                                                                                                                                                             as CmPoHeaderId
  , WorkOrderPEO.CM_PO_LINE_ID                                                                                                                                                                               as CmPoLineId
  , WorkOrderPEO.CM_PO_LINE_LOC_ID                                                                                                                                                                           as CmPoLineLocId
  , WorkOrderPEO.SOURCE_SYSTEM_TYPE                                                                                                                                                                          as SourceSystemType
  , WorkOrderPEO.SOURCE_SYSTEM_ID                                                                                                                                                                            as SourceSystemId
  , WorkOrderPEO.SOURCE_HEADER_REF                                                                                                                                                                           as SourceHeaderRef
  , WorkOrderPEO.SOURCE_HEADER_REF_ID                                                                                                                                                                        as SourceHeaderRefId
  , WorkOrderPEO.SOURCE_LINE_REF                                                                                                                                                                             as SourceLineRef
  , WorkOrderPEO.SOURCE_LINE_REF_ID                                                                                                                                                                          as SourceLineRefId
  , WorkOrderPEO.ORDER_LESS_FLAG                                                                                                                                                                             as OrderLessFlag
  , WorkOrderPEO.PJC_CONTEXT_CATEGORY                                                                                                                                                                        as PjcContextCategory
  , (
    select
      PROJECT_REFERENCE_ENABLED
    from inv_org_parameters
    where organization_id = WorkOrderPEO.ORGANIZATION_ID )                      as ProjectReferenceEnabled
  , WorkOrderPEO.PJC_PROJECT_ID                                                 as PjcProjectId
  , WorkOrderPEO.PJC_PROJECT_NUMBER                                             as PjcProjectNumber
  , WorkOrderPEO.PJC_TASK_ID                                                    as PjcTaskId
  , WorkOrderPEO.PJC_TASK_NUMBER                                                as PjcTaskNumber
  , WorkOrderPEO.PJC_EXPENDITURE_TYPE_ID                                        as PjcExpenditureTypeId
  , to_char(WorkOrderPEO.PJC_EXPENDITURE_ITEM_DATE,'fmmm/dd/fmrr fmhh:fmmi AM') as PjcExpenditureItemDate
  , WorkOrderPEO.PJC_ORGANIZATION_ID                                            as PjcOrganizationId
  , WorkOrderPEO.PJC_BILLABLE_FLAG                                              as PjcBillableFlag
  , WorkOrderPEO.PJC_CAPITALIZABLE_FLAG                                         as PjcCapitalizableFlag
  , WorkOrderPEO.PJC_WORK_TYPE_ID                                               as PjcWorkTypeId
  , WorkOrderPEO.PJC_CONTRACT_ID                                                as PjcContractId
  , WorkOrderPEO.PJC_CONTRACT_LINE_ID                                           as PjcContractLineId
  , WorkOrderPEO.PJC_FUNDING_ALLOCATION_ID                                      as PjcFundingAllocationId
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE1                                        as PjcReservedAttribute1
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE2                                        as PjcReservedAttribute2
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE3                                        as PjcReservedAttribute3
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE4                                        as PjcReservedAttribute4
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE5                                        as PjcReservedAttribute5
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE6                                        as PjcReservedAttribute6
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE7                                        as PjcReservedAttribute7
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE8                                        as PjcReservedAttribute8
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE9                                        as PjcReservedAttribute9
  , WorkOrderPEO.PJC_RESERVED_ATTRIBUTE10                                       as PjcReservedAttribute10
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE1                                        as PjcUserDefAttribute1
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE2                                        as PjcUserDefAttribute2
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE3                                        as PjcUserDefAttribute3
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE4                                        as PjcUserDefAttribute4
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE5                                        as PjcUserDefAttribute5
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE6                                        as PjcUserDefAttribute6
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE7                                        as PjcUserDefAttribute7
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE8                                        as PjcUserDefAttribute8
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE9                                        as PjcUserDefAttribute9
  , WorkOrderPEO.PJC_USER_DEF_ATTRIBUTE10                                       as PjcUserDefAttribute10
  , WorkOrderPEO.CREATED_BY                                                     as CreatedBy
  , WorkOrderPEO.CREATION_DATE                                                  as CreationDate
  , WorkOrderPEO.LAST_UPDATED_BY                                                as LastUpdatedBy
  , WorkOrderPEO.LAST_UPDATE_DATE                                               as LastUpdateDate
  , WorkOrderPEO.LAST_UPDATE_LOGIN                                              as LastUpdateLogin
  , WorkOrderPEO.ATTRIBUTE_CATEGORY                                             as AttributeCategory
  , WorkOrderPEO.ATTRIBUTE_CHAR1                                                as AttributeChar1
  , WorkOrderPEO.ATTRIBUTE_CHAR2                                                as AttributeChar2
  , WorkOrderPEO.ATTRIBUTE_CHAR3                                                as AttributeChar3
  , WorkOrderPEO.ATTRIBUTE_CHAR4                                                as AttributeChar4
  , WorkOrderPEO.ATTRIBUTE_CHAR5                                                as AttributeChar5
  , WorkOrderPEO.ATTRIBUTE_CHAR6                                                as AttributeChar6
  , WorkOrderPEO.ATTRIBUTE_CHAR7                                                as AttributeChar7
  , WorkOrderPEO.ATTRIBUTE_CHAR8                                                as AttributeChar8
  , WorkOrderPEO.ATTRIBUTE_CHAR9                                                as AttributeChar9
  , WorkOrderPEO.ATTRIBUTE_CHAR10                                               as AttributeChar10
  , WorkOrderPEO.ATTRIBUTE_CHAR11                                               as AttributeChar11
  , WorkOrderPEO.ATTRIBUTE_CHAR12                                               as AttributeChar12
  , WorkOrderPEO.ATTRIBUTE_CHAR13                                               as AttributeChar13
  , WorkOrderPEO.ATTRIBUTE_CHAR14                                               as AttributeChar14
  , WorkOrderPEO.ATTRIBUTE_CHAR15                                               as AttributeChar15
  , WorkOrderPEO.ATTRIBUTE_CHAR16                                               as AttributeChar16
  , WorkOrderPEO.ATTRIBUTE_CHAR17                                               as AttributeChar17
  , WorkOrderPEO.ATTRIBUTE_CHAR18                                               as AttributeChar18
  , WorkOrderPEO.ATTRIBUTE_CHAR19                                               as AttributeChar19
  , WorkOrderPEO.ATTRIBUTE_CHAR20                                               as AttributeChar20
  , WorkOrderPEO.ATTRIBUTE_NUMBER1                                              as AttributeNumber1
  , WorkOrderPEO.ATTRIBUTE_NUMBER2                                              as AttributeNumber2
  , WorkOrderPEO.ATTRIBUTE_NUMBER3                                              as AttributeNumber3
  , WorkOrderPEO.ATTRIBUTE_NUMBER4                                              as AttributeNumber4
  , WorkOrderPEO.ATTRIBUTE_NUMBER5                                              as AttributeNumber5
  , WorkOrderPEO.ATTRIBUTE_NUMBER6                                              as AttributeNumber6
  , WorkOrderPEO.ATTRIBUTE_NUMBER7                                              as AttributeNumber7
  , WorkOrderPEO.ATTRIBUTE_NUMBER8                                              as AttributeNumber8
  , WorkOrderPEO.ATTRIBUTE_NUMBER9                                              as AttributeNumber9
  , WorkOrderPEO.ATTRIBUTE_NUMBER10                                             as AttributeNumber10
  , WorkOrderPEO.ATTRIBUTE_DATE1                                                as AttributeDate1
  , WorkOrderPEO.ATTRIBUTE_DATE2                                                as AttributeDate2
  , WorkOrderPEO.ATTRIBUTE_DATE3                                                as AttributeDate3
  , WorkOrderPEO.ATTRIBUTE_DATE4                                                as AttributeDate4
  , WorkOrderPEO.ATTRIBUTE_DATE5                                                as AttributeDate5
  , WorkOrderPEO.ATTRIBUTE_TIMESTAMP1                                           as AttributeTimestamp1
  , WorkOrderPEO.ATTRIBUTE_TIMESTAMP2                                           as AttributeTimestamp2
  , WorkOrderPEO.ATTRIBUTE_TIMESTAMP3                                           as AttributeTimestamp3
  , WorkOrderPEO.ATTRIBUTE_TIMESTAMP4                                           as AttributeTimestamp4
  , WorkOrderPEO.ATTRIBUTE_TIMESTAMP5                                           as AttributeTimestamp5
  , WorkOrderPEO.REQUEST_ID                                                     as RequestId
  , WorkOrderPEO.JOB_DEFINITION_NAME                                            as JobDefinitionName
  , WorkOrderPEO.JOB_DEFINITION_PACKAGE                                         as JobDefinitionPackage
  , WorkMethodPEO.WORK_METHOD_CODE                                              as WorkMethodCode
  , WorkMethodPEO.WORK_METHOD_ID                                                AS WorkMethodId1
  , WorkMethodPEO.OBJECT_VERSION_NUMBER                                         AS ObjectVersionNumber1
  , WorkMethodPEO.WORK_METHOD_NAME                                              as WorkMethodName
  , WorkOrderStatusPEO.WO_SYSTEM_STATUS_CODE                                    as WoSystemStatusCode
  , WorkOrderStatusPEO.WO_STATUS_ID                                             as WoStatusId
  , WorkOrderStatusPEO.OBJECT_VERSION_NUMBER                                    AS ObjectVersionNumber2
  , WorkOrderStatusPEO.WO_STATUS_NAME                                           as WoStatusName
  , OrgOrganizationDefinitions.ORGANIZATION_CODE                                as OrganizationCode
  , OrgOrganizationDefinitions.ORGANIZATION_ID                                  AS OrganizationId1
  , egp.item_number
  , egp.description
  , uomclass.UNIT_OF_MEASURE
  , (wie_common_utils_pvt.is_feature_enabled_varchar('ORA_WIE_CERTIFY_OPERATORS'))   AS JOB_PROFILE_ENABLED
  , (wie_common_utils_pvt.is_feature_enabled_varchar('ORA_WIE_EQUIP_QUALIFICATION')) AS EQP_QUAL_PROFILE_ENABLED
  , (
    select
      operation_name
    from wis_wd_operations_vl
    where operation_seq_number=
      (
        select
          min(operation_seq_number)
        from wis_wd_operations_b
        where work_definition_id =WorkOrderPEO.Work_Definition_Id
        and serial_tracking_flag ='Y' )
    and work_definition_id= WorkOrderPEO.Work_Definition_Id ) as SerializationStartOperation
  , (
    Select
      item_number
    from egp_system_items_vl
    where inventory_item_id = WorkOrderPEO.transform_from_item_id
    And organization_id     = WorkOrderPEO.organization_id ) as TransformFromItem
from WIE_WORK_ORDERS_VL                                      WorkOrderPEO
  , WIS_WORK_METHODS_VL                                      WorkMethodPEO
  , WIE_WO_STATUSES_VL                                       WorkOrderStatusPEO
  , INV_ORGANIZATION_DEFINITIONS_V                           OrgOrganizationDefinitions
  , egp_system_items_vl                                      egp
  , inv_units_of_measure_vl                                  uomclass
Where (
    WorkOrderPEO.WORK_METHOD_ID = WorkMethodPEO.WORK_METHOD_ID (+) )
AND (
    WorkOrderPEO.WORK_ORDER_STATUS_ID = WorkOrderStatusPEO.WO_STATUS_ID (+) )
AND (
    WorkOrderPEO.ORGANIZATION_ID = OrgOrganizationDefinitions.ORGANIZATION_ID(+) )
and egp.inventory_item_id=WorkOrderPEO.inventory_item_id
and egp.organization_id  = WorkOrderPEO.organization_id
and uomclass.UOM_CODE(+) =WorkOrderPEO.UOM_CODE