-- ============================================================
-- REPORT  : Requisitions Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : FND_CURRENCIES_B, FND_CURRENCIES_VL, HR_ORGANIZATION_UNITS_F_TL, HZ_LOCATIONS, HZ_PARTIES, PER_PERSON_NAMES_F_V, PER_USERS, PO_DOC_STYLE_LINES_VL, PO_HEADERS_DRAFT_ALL, PO_SYSTEM_PARAMETERS_ALL, PO_VERSIONS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, XLE_ENTITY_PROFILES
-- PARAMS  : :BINDAPPROVALREQUIRED, :BINDATTACHMENTSTATUS, :BINDCONTRACTDEVIATIONEXISTS, :BINDISIMPLFYITASK, :BINDISONLINENOTIF, :BINDSUBMITINFOREQUIRED, :BINDTASKDETAILSTEXT, :BINDTRANSACTIONDETAILSLINK, :BINDVIEWCHANGEORDERTEXT, :BINDVIEWORDERTEXT, :BINDVIEWPRIVILEGE, :BINDWORKLISTURLLINK
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 718.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : requisitions, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
Header.PO_HEADER_ID AS PoHeaderId,
Header.SEGMENT1 AS Segment1,
Header.VENDOR_ORDER_NUM AS SupplierOrder,
Supplier.SEGMENT1 AS SupplierNumber,
DocStyle.DISPLAY_NAME AS DocumentStyle,
NVL(Version.CO_NUM,0) AS CoNum,
Version.Change_order_desc AS ChangeOrderDesc,
BuyerName.DISPLAY_NAME AS DisplayName1,
Decode(Version.ORIGINATOR_ROLE,'SUPPLIER', SupplierPartyNameForChangeOrder.PARTY_NAME , OriginatorName.DISPLAY_NAME) AS CoInitiatedBy,
ProcurementBu.NAME AS PrcBuName,
RequisitionBu.NAME AS ReqBuName,
SoldToLe.NAME AS SoldToLeName,
Header.TYPE_LOOKUP_CODE AS TypeLookupCode,
Header.CURRENCY_CODE AS CurrencyCode,
Currency.NAME AS Name4,
Header.CANCEL_FLAG AS CancelFlag,
Header.COMMENTS AS Comments,
Header.NOTE_TO_AUTHORIZER AS NoteToAuthorizer ,
Header.NOTE_TO_VENDOR AS NoteToSupplier ,
PO_BIP_HELPER.get_shipto_loc(Header.PO_HEADER_ID,Null,'DRAFT','0') AS ShipToLocation,
PO_BIP_HELPER.get_global_attr('ISSHIPTOLOCMULTIPLE') AS IsShipToLocationMultiple,
PO_BIP_HELPER.get_cost_center(Header.PO_HEADER_ID,NULL,'DRAFT','0') AS CostCenter,
PO_BIP_HELPER.get_global_attr('ISCOSTCENTERMULTIPLE') AS IsCostCenterMultiple,
PurchasingSystemParameterPEO.INVENTORY_ORGANIZATION_ID as Definvorgid,
PozSupplierSite.VENDOR_SITE_CODE AS SupplierSite,
PO_BIP_HELPER.get_formatted_supplier_address(SupplierLocation.LOCATION_ID) as SupplierAddress,
PO_BIP_HELPER.get_ordered_display(Header.PO_HEADER_ID,'0','DRAFT','H',Header.CURRENCY_CODE) AS OrderedDisplay,
PO_BIP_HELPER.get_total_tax(Header.PO_HEADER_ID,'HEADER') AS TotalTaxDisplay,
PO_BIP_HELPER.get_global_attr('RECOVERABLEINCLUSIVETAX_DISPLAY') AS RecoverableInclusiveTaxDisplay,
decode(Version.co_sequence,0,null,PO_BIP_HELPER.get_amount_change(HEADER.po_header_id, null)) AS HeaderAmountChange,
PO_BIP_HELPER.get_header_total_upc_attr(Header.CURRENCY_CODE, FND_GLOBAL.CURRENCY, NVL(FinancialOptions.DEFAULT_EXCHANGE_RATE_TYPE,'Corporate')) AS Total,
PO_BIP_HELPER.get_global_attr('TOTAL_UPC') AS TotalUPC,
PO_BIP_HELPER.get_global_attr('ORDERED_UPC') AS OrderedUPC,
PO_BIP_HELPER.get_global_attr('TOTAL_TAX_UPC') AS TotalTaxUPC,
PO_BIP_HELPER.get_global_attr('RECOVERABLE_TAX_UPC') AS RecoverableTaxUPC,
decode(Version.co_sequence,0,null,PO_BIP_HELPER.get_global_attr('HEADER_AMOUNT_CHANGE_UPC')) AS HeaderAmountChangeUPC,
(SELECT SYMBOL FROM FND_CURRENCIES_B WHERE CURRENCY_CODE = Header.Currency_CODE) AS FuncCurrencySymbol,
FND_GLOBAL.CURRENCY AS UPCCode, 
PO_BIP_HELPER.get_requester_name(Header.PO_HEADER_ID,null,'DRAFT',Version.CO_SEQUENCE) as HdrRequester,
DECODE(Header.CANCEL_FLAG,'Y','CANCELLED',DECODE(Header.ENTITY_CHANGE_TYPE_CODE,'I','NEW','U','CHANGED','C','CHANGED',NULL)) AS HeaderStatus,
PO_BIP_HELPER.get_global_attr('SHIPTOCUSTOMERNAME') AS HdrShipToCustomerName,
PO_BIP_HELPER.get_global_attr('DESTINATIONTYPECODE') AS HdrDestinationTypeCode,
PO_BIP_HELPER.is_ship_to_cust_multiple(Header.PO_HEADER_ID,'DRAFT',0) As IsShipToCustomerMultiple,
PO_BIP_HELPER.is_dest_type_drop_ship(Header.PO_HEADER_ID,'DRAFT',0) As IsDestTypeDropShip,
PO_BIP_HELPER.drop_ship_sched_exists(Header.PO_HEADER_ID,'DRAFT',0) As DropShipSchedExists,
PO_BIP_HELPER.get_global_attr('ISREQUESTERMULTIPLE') AS IsRequesterMultiple,
SupplierPartyName.PARTY_NAME AS SupplierPartyName,
PO_BIP_HELPER.get_requisition_num(Header.PO_HEADER_ID,null,'DRAFT','0') AS RequisitionNum,
PO_BIP_HELPER.get_global_attr('ISREQUISITIONMULTIPLE') AS IsRequisitionMultiple,
decode(Version.co_sequence,0,null,PO_BIP_HELPER.get_co_changed_lines(HEADER.po_header_id)) AS ChangeOrderChangedLines,
decode(Version.co_sequence,0,null,PO_BIP_HELPER.get_global_attr('CO_CANCELED_LINES')) AS ChangeOrderCanceledLines,
decode(Version.co_sequence,0,null,PO_BIP_HELPER.get_global_attr('CO_NEW_LINES')) AS ChangeOrderNewLines,
Header.FUNDS_STATUS AS FundsStatus,
OverriderName.DISPLAY_NAME AS Overrider,
PO_BIP_HELPER.get_credit_amount('DRAFT',Header.PO_HEADER_ID,Header.CURRENCY_CODE) AS CreditAmount,
PO_BIP_HELPER.get_discount_amount('DRAFT',Header.PO_HEADER_ID) AS "DiscountAmount",
PO_BIP_HELPER.get_global_attr('ORDERED_BEFORE_ADJ_DISPLAY') AS OrderedBeforeAdj,
Version.REQUESTER_PROPOSAL_FLAG AS RequesterProposalFlag,
Version.CHANGE_ORDER_STATUS AS ChangeOrderStatus,
PO_BIP_HELPER.get_auto_reject_reason(Header.PO_HEADER_ID, Version.CO_NUM) AS AutoRejectReason,
Header.ALT_CONTACT_EMAIL_ADDRESS AS AdditionalContactEmail,
Checklist.TITLE AS ChecklistTitle,
Checklist.INITIATIVE_NUMBER AS ChecklistNumber,
:bindViewPrivilege AS ViewPrivilege,
:bindAttachmentStatus AS AttachmentStatus,
:bindContractDeviationExists AS ContrDevExists,
:bindWorklistUrlLink AS BINDWORKLISTURLLINK,
:bindTransactionDetailsLink AS BINDTRANSACTIONDETAILSLINK,
:bindViewOrderText AS BINDVIEWORDERTEXT,
:bindViewChangeOrderText AS BINDVIEWCHANGEORDERTEXT,
:bindTaskDetailsText AS BINDTASKDETAILSTEXT,
:bindIsOnlineNotif AS BINDISONLINENOTIF,
:bindSubmitInfoRequired AS BINDSUBMITINFOREQUIRED,
:bindApprovalRequired AS BINDAPPROVALREQUIRED
FROM PO_HEADERS_DRAFT_ALL Header,
  PO_DOC_STYLE_LINES_VL DocStyle,
  PO_VERSIONS Version,
  POZ_SUPPLIERS Supplier,
  HZ_PARTIES SupplierPartyName,
  HZ_PARTIES SupplierPartyNameForChangeOrder,
  POZ_SUPPLIER_SITES_ALL_M PozSupplierSite,
  HR_ORGANIZATION_UNITS_F_TL ProcurementBu,
  HR_ORGANIZATION_UNITS_F_TL RequisitionBu,
  PER_PERSON_NAMES_F_V BuyerName,
  PER_PERSON_NAMES_F_V OriginatorName,
  FND_CURRENCIES_VL Currency,
  XLE_ENTITY_PROFILES SoldToLe,
  FINANCIALS_SYSTEM_PARAMS_ALL FinancialOptions,
  PER_USERS OverrideUser,
  PER_PERSON_NAMES_F_V OverriderName,
  PO_SYSTEM_PARAMETERS_ALL PurchasingSystemParameterPEO, 
  HZ_LOCATIONS SupplierLocation,
  POQ_INITIATIVES Checklist
WHERE (Header.PRC_BU_ID = ProcurementBu.ORGANIZATION_ID(+) and trunc(sysdate) BETWEEN ProcurementBu.EFFECTIVE_START_DATE(+) AND ProcurementBu.EFFECTIVE_END_DATE(+) AND USERENV('LANG') = ProcurementBu.LANGUAGE(+)) 
AND (Header.REQ_BU_ID = RequisitionBu.ORGANIZATION_ID(+)  AND trunc(sysdate) BETWEEN RequisitionBu.EFFECTIVE_START_DATE(+) AND RequisitionBu.EFFECTIVE_END_DATE(+) AND USERENV('LANG') = RequisitionBu.LANGUAGE(+))
and (Header.SOLDTO_LE_ID = SoldToLe.LEGAL_ENTITY_ID)
AND (Header.AGENT_ID = BuyerName.PERSON_ID(+)  AND trunc(sysdate) BETWEEN BuyerName.EFFECTIVE_START_DATE(+) AND BuyerName.EFFECTIVE_END_DATE(+))
AND (Version.ORIGINATOR_ID = OriginatorName.PERSON_ID(+)  AND trunc(sysdate) BETWEEN OriginatorName.EFFECTIVE_START_DATE(+) AND OriginatorName.EFFECTIVE_END_DATE(+))
AND (Header.VENDOR_ID = Supplier.VENDOR_ID(+) AND Supplier.PARTY_ID = SupplierPartyName.PARTY_ID(+))
AND Header.VENDOR_SITE_ID = PozSupplierSite.VENDOR_SITE_ID(+) 
AND Version.ORIGINATOR_ID = SupplierPartyNameForChangeOrder.PARTY_ID(+)
AND (Header.style_id = DocStyle.STYLE_ID (+) AND Header.TYPE_LOOKUP_CODE = DocStyle.DOCUMENT_SUBTYPE (+)) 
AND (Header.TYPE_LOOKUP_CODE = 'STANDARD')
AND (Header.PO_HEADER_ID = Version.PO_HEADER_ID)
AND (Header.CURRENCY_CODE = Currency.CURRENCY_CODE(+))
AND Header.REQ_BU_ID = FinancialOptions.ORG_ID(+)
AND Version.OVERRIDE_USER_ID = OverrideUser.USER_ID(+)
AND OverrideUser.PERSON_ID = OverriderName.PERSON_ID(+)
and (PurchasingSystemParameterPEO.PRC_BU_ID = ProcurementBu.ORGANIZATION_ID) 
AND (PozSupplierSite.LOCATION_ID = SupplierLocation.LOCATION_ID(+))
AND (Version.CHECKLIST_ID = Checklist.INITIATIVE_ID(+))
AND NVL(:bindIsImplFyiTask, 'N') = 'N'
AND rownum = 1