-- ============================================================
-- REPORT  : Shipments Purchase Orders (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 621.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/shared/Custom/Financials/Collections/Correspondence/Collections Send Dunning Letters
/shared/Custom/Financials/Collections/Correspondence/Data Models/Collections Send Dunning Letters Data Model
/shared/Custom/Financials/GL/VM - GL Subledger Detail Report - Phase 2
	/shared/Custom/Financials/GL/Data Model/GL Subledger Detail DM - Phase 2
		/shared/Custom/Financials/Receivables/Bill Presentment/Invoice Print Template
	/shared/Custom/Financials/Receivables/Data Model/Purchase Order Data Model
		/shared/Custom/Procurement/Purchasing/Purchase Order PDF Report
			/shared/Custom/Supply Chain Management/VM - Sales Order Report
			/shared/Custom/Supply Chain Management/VM - RMA and Return Instructions Report	
	/shared/Custom/Supply Chain Management/Data Model/VM RMA DM
	/shared/Custom/Supply Chain Management/Data Model/ VM Sales Order UI DM
	
	/shared/Custom/Supply Chain Management/Warehouse Operations/Inventory/Data ModelsMovement Request Pick Slip Report Data Model
	
		/shared/Custom/Supply Chain Management/Warehouse Operations/Inventory/Movement Request Pick Slip Report
			/shared/Custom/Supply Chain Management/Warehouse Operations/Shipments/Packing Slip Report
			/shared/Custom/Supply Chain Management/Warehouse Operations/Shipments/Commercial Invoice Report
			
				/shared/Custom/Supply Chain Management/Warehouse Operations/Shipments/Data Models/Commercial Invoice Report Data Model
				/shared/Custom/Supply Chain Management/Warehouse Operations/Shipments/Data Models/Packing Slip Report Data Model
					/shared/Custom/Conversions/Finance/GL Journal Extract for Phase2 accounting reversal
					