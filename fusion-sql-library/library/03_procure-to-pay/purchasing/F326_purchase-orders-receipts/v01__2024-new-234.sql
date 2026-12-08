-- ============================================================
-- REPORT  : Purchase Orders Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : CMR_ACCR_RECONC_DTLS, CMR_ACCR_RECONC_HEADERS, CMR_PURCHASE_ORDER_DTLS, CMR_RCV_TRANSACTIONS, EGP_SYSTEM_ITEMS_VL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, INV_ORGANIZATION_DEFINITIONS_V, PO_DISTRIBUTIONS_ALL, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V
-- PARAMS  : :P_BU_NAME, :P_DESTINATION_TYPE, :P_FROM_TRX_DATE, :P_ORG, :P_SUPPLIER, :P_SUPPLIER_TYPE, :P_TO_TRX_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 234.sql (last saved 2025-07-28)
-- FAMILY  : F326 (variant)
-- TAGS    : purchase-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select * from 
(
WITH HEADER_STATUS
AS (
	SELECT PurchaseOrderDistribution.PO_DISTRIBUTION_ID
		,PurchaseOrderDistribution.CODE_COMBINATION_ID AS CODE_COMBINATION_ID
		,PurchaseOrderDistribution.NONRECOVERABLE_TAX AS NONRECOVERABLE_TAX
		,PurchaseOrderDistribution.RECOVERABLE_TAX AS RECOVERABLE_TAX
		,PurchasingDocumentHeader.PO_HEADER_ID AS PO_HEADER_ID
		,PurchasingDocumentHeader.SEGMENT1 AS SEGMENT
		,(PO_CORE_S.GET_ORDER_TOTAL('TXN_LINE', PurchasingDocumentLine.PO_LINE_ID, 'N', 'N')) AS PO_LINE_AMOUNT
		,PurchasingDocumentShipment.LINE_LOCATION_ID
		,DOCUMENT_STATUS
		,LINE_STATUS
	FROM PO_DISTRIBUTIONS_ALL PurchaseOrderDistribution
		,PO_LINE_LOCATIONS_ALL PurchasingDocumentShipment
		,PO_LINES_ALL PurchasingDocumentLine
		,PO_HEADERS_ALL PurchasingDocumentHeader
	WHERE (
			PurchaseOrderDistribution.LINE_LOCATION_ID = PurchasingDocumentShipment.LINE_LOCATION_ID
			AND PurchasingDocumentShipment.PO_LINE_ID = PurchasingDocumentLine.PO_LINE_ID
			AND PurchasingDocumentLine.PO_HEADER_ID = PurchasingDocumentHeader.PO_HEADER_ID
			AND LINE_STATUS = 'CLOSED FOR RECEIVING'
			-- and PurchasingDocumentHeader.segment1      = '320045147'
			)
	)
SELECT distinct  
     Fabuv.Bu_Name Bill_To_Business_Unit
	,Fabuv1.Bu_Name Profit_Center_Business_Unit
	,Crt.Receipt_Number Receipt_Number
	,Crt.Transaction_Date Receipt_Transaction_Date
	,Cpod.Po_Number Purchase_Order
	,Cpod.Line_Number Purchase_Order_Line
	,Cpod.Shipment_Number Purchase_Order_Schedule
	,Cpod.Distribution_Number Purchase_Order_Distribution
	,Gcc1.Segment1 || '-' || Gcc1.Segment2 || '-' || Gcc1.Segment3 || '-' || Gcc1.Segment4 || '-' || Gcc1.Segment5 || '-' || Gcc1.Segment6 || '-' || Gcc1.Segment7 Accrual_Account
	,Gcc.Segment1 || '-' || Gcc.Segment2 || '-' || Gcc.Segment3 || '-' || Gcc.Segment4 || '-' || Gcc.Segment5 || '-' || Gcc.Segment6 || '-' || Gcc.Segment7 Charge_Account
	,Psv.Vendor_Name Supplier
	,Pssv.Party_Site_Name Supplier_Site
	,Iodv.Organization_Name Inventory_Organization
	,Esiv.Item_Number Item
	,Esiv.Description Item_Description
	,Psv.Vendor_Type_Lookup_Code Supplier_Type
	,sum(decode(card.invoice_distribution_id, NULL, nvl(event_accounted_amt, 0), 0)) OVER (
		PARTITION BY crs.sold_to_business_unit_id
		,crs.accrual_account_id
		,crs.chart_of_accounts_id
		,crs.cmr_po_distribution_id
		,cpod.inventory_item_id
		,cpod.uom_code
		) Total_Receipt_Value
	,- HS.NONRECOVERABLE_TAX AS Nonrecoverable_Tax
	,HS.RECOVERABLE_TAX AS Recoverable_Tax
	,CRS.DESTINATION_TYPE_CODE
	-- , NULL              AS Accrual_Adjustment
	-- , NULL AS Item_Price
	,Cpod.Cmr_Po_Distribution_Id
	-- , sum (CRT.TRANSACTION_QUANTITY) over (partition by cpod.PO_HEADER_ID) transaction_qty
	-- , cpod.price*CRT.TRANSACTION_QUANTITY Final_price
	,Card.Cmr_Rcv_Transaction_Id
	,crs.CMR_ACCRUAL_AMT Accrual_Adjustment
	,crs.CMR_ACCRUAL_AMT - nvl(- HS.NONRECOVERABLE_TAX, 0) Item_Price
	, crt.transaction_type
FROM Cmr_Accr_Reconc_Headers CRS
	,Cmr_Accr_Reconc_Dtls CARD
	,Cmr_Purchase_Order_Dtls CPOD
	,Fun_All_Business_Units_V FABUV
	,Fun_All_Business_Units_V FABUV1
	,Gl_Code_Combinations GCC1
	,Gl_Code_Combinations GCC
	,Inv_Organization_Definitions_V IODV
	,Poz_Supplier_Sites_V PSSV
	,Cmr_Rcv_Transactions CRT
	,Egp_System_Items_Vl ESIV
	,Poz_Suppliers_V PSV
	,HEADER_STATUS HS
WHERE 1 = 1
	--AND cpod.po_number                 
	-- AND cpod.po_number ='380000140'
	-- and cpod.Line_Number = '4' 
	-- and RECEIPT_NUMBER ='53'
	-- AND cpod.po_number = '380000236' --IN ('380000236','320001612')
	-- AND cpod.po_number                                                           ='320045147'
	-- and 
	AND Crs.Cmr_Accr_Reconc_Header_Id = Card.Cmr_Accr_Reconc_Header_Id
	AND Cpod.Cmr_Po_Distribution_Id = Crs.Cmr_Po_Distribution_Id
	AND Crs.Sold_To_Business_Unit_Id = Fabuv.Bu_Id
	AND NVL(CPOD.TRADE_ORG_PROFIT_CENTER_BU_ID, CPOD.DELIVER_TO_BUSINESS_UNIT_ID) = Fabuv1.Bu_Id(+)
	AND Card.Cmr_Rcv_Transaction_Id = Crt.Cmr_Rcv_Transaction_Id(+)
	AND Gcc1.Code_Combination_Id(+) = Crs.Accrual_Account_Id
	AND Gcc.Code_Combination_Id(+) = CPOD.CHARGE_ACCOUNT_ID
	AND Cpod.Inventory_Item_Id = Esiv.Inventory_Item_Id(+)
	AND Crs.Inventory_Organization_Id = Esiv.Organization_Id(+)
	AND Iodv.Organization_Id = Crs.Inventory_Organization_Id
	AND Psv.Vendor_Id = Cpod.Vendor_Id
	AND Pssv.Vendor_Site_Id = Cpod.Vendor_Site_Id
	AND  CPOD.PO_HEADER_ID = HS.PO_HEADER_ID(+)
	AND  CPOD.PO_LINE_LOCATION_ID= HS.LINE_LOCATION_ID(+)
	-- and crs.CMR_ACCRUAL_AMT > 0
	AND (
		(Fabuv.Bu_Name) IN (:P_Bu_Name)
		OR COALESCE(:P_Bu_Name, NULL) IS NULL
		)
	AND (
		(Psv.Vendor_Name) IN (:P_Supplier)
		OR COALESCE(:P_Supplier, NULL) IS NULL
		)
	AND (
		(Psv.Vendor_Type_Lookup_Code) IN (:P_Supplier_Type)
		OR COALESCE(:P_Supplier_Type, NULL) IS NULL
		)
	AND (
		(Iodv.Organization_Name) IN (:P_Org)
		OR COALESCE(:P_Org, NULL) IS NULL
		)
	AND (
		(TRUNC(Crt.Transaction_Date)) BETWEEN NVL(:P_FROM_Trx_DATE, TRUNC(Crt.Transaction_Date))
			AND NVL(:P_TO_TRX_DATE, TRUNC(Crt.Transaction_Date))
		OR Crt.Transaction_Date IS NULL
		)
	AND (
		(CRS.DESTINATION_TYPE_CODE) IN (:P_DESTINATION_TYPE)
		OR COALESCE(:P_DESTINATION_TYPE, NULL) IS NULL
		)
		)
		where Accrual_Adjustment != 0