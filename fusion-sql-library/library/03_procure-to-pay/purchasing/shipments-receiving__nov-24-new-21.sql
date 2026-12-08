-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, GL_PERIODS, HZ_PARTIES, INV_ORG_PARAMETERS, PER_PERSON_NAMES_F, PO_HEADERS_ALL, PO_LINES_ALL, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_ORGN_ID, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 21.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
	iop.organization_code,
	msi.item_number                     				item,
	pol.item_description								description,
	rsl.shipment_line_status_code,
	rct.inspection_status_code,
	rsh.receipt_num receipt_num,
	rct.source_document_code,
	poh.segment1,
	(
        	SELECT
          		display_name
        	FROM
          		per_person_names_f p
        	WHERE
          		p.person_id          = poh.agent_id
        		AND p.name_type        = 'GLOBAL'
        		AND EFFECTIVE_END_DATE >= SYSDATE ) BUYER,
	rct.transaction_type,
	rct.quantity,
	rct.uom_code,
	hp.party_name supplier_name,
	rct.transaction_date transaction_date,
	rct.created_by,
	rct.last_updated_by
FROM
	rcv_shipment_headers      rsh,
	rcv_shipment_lines		  rsl,
	rcv_transactions          rct,
	gl_periods                gp,
	po_headers_all            poh,
	po_lines_all              pol,
	egp_system_items_b        msi,
	inv_org_parameters		  iop,
	poz_suppliers			  ps,
	hz_parties				  hp
WHERE
	rsl.shipment_header_id      = rsh.shipment_header_id
	AND rct.shipment_header_id = rsh.shipment_header_id
	AND trunc(rct.transaction_date) BETWEEN gp.start_date AND gp.end_date
	AND poh.po_header_id = pol.po_header_id
    AND rct.po_line_id = pol.po_line_id
	AND pol.item_id = msi.inventory_item_id
	AND rct.organization_id = msi.organization_id
	ANd msi.organization_id = iop.organization_id
	AND rsh.vendor_id = ps.vendor_id
	AND ps.party_id = hp.party_id
	AND iop.organization_id = :p_orgn_id
	AND gp.period_name = :p_period
	AND transaction_type IN ('ACCEPT', 'REJECT')
	AND rsl.shipment_line_status_code <> 'EXPECTED'
	AND pol.item_id IS NOT NULL
--	AND rsh.receipt_num = '5530' --('104', '97', '5530')
	AND NOT EXISTS
		(SELECT 1
		 FROM rcv_transactions
		 WHERE shipment_header_id = rct.shipment_header_id
		 AND shipment_line_id = rct.shipment_line_id
		 AND transaction_type = 'DELIVER')
	AND NOT EXISTS
		(SELECT 1
		 FROM rcv_transactions
		 WHERE parent_transaction_id = rct.transaction_id
		 AND shipment_line_id = rct.shipment_line_id
		 AND transaction_type = 'CORRECT')
UNION
SELECT
	iop.organization_code,
	msi.item_number                     				item,
	pol.item_description								description,
	rsl.shipment_line_status_code,
	'NOT_INSPECTED'									inspection_status_code,
	rsh.receipt_num receipt_num,
	rct.source_document_code,
	poh.segment1,
	(
        	SELECT
          		display_name
        	FROM
          		per_person_names_f p
        	WHERE
          		p.person_id          = poh.agent_id
        		AND p.name_type        = 'GLOBAL'
        		AND EFFECTIVE_END_DATE >= SYSDATE ) BUYER,
	rct.transaction_type,
	rct.quantity,
	rct.uom_code,
	hp.party_name supplier_name,
	rct.transaction_date transaction_date,
	rct.created_by,
	rct.last_updated_by
FROM
	rcv_shipment_headers      rsh,
	rcv_shipment_lines		  rsl,
	rcv_transactions          rct,
	gl_periods                gp,
	po_headers_all            poh,
	po_lines_all              pol,
	egp_system_items_b        msi,
	inv_org_parameters		  iop,
	poz_suppliers			  ps,
	hz_parties				  hp
WHERE
	rsl.shipment_header_id      = rsh.shipment_header_id
	AND rct.shipment_header_id = rsh.shipment_header_id
	AND trunc(rct.transaction_date) BETWEEN gp.start_date AND gp.end_date
	AND poh.po_header_id = pol.po_header_id
    AND rct.po_line_id = pol.po_line_id
	AND pol.item_id = msi.inventory_item_id
	AND rct.organization_id = msi.organization_id
	ANd msi.organization_id = iop.organization_id
	AND rsh.vendor_id = ps.vendor_id
	AND ps.party_id = hp.party_id
	AND iop.organization_id = :p_orgn_id
	AND gp.period_name = :p_period
	AND transaction_type = 'RECEIVE'
    AND rsl.shipment_line_status_code <> 'EXPECTED'
	AND pol.item_id IS NOT NULL
--	AND rsh.receipt_num = '5530' --('104', '97', '101')
	AND NOT EXISTS
		(SELECT 1
		 FROM rcv_transactions
		 WHERE shipment_header_id = rct.shipment_header_id
		 AND shipment_line_id = rct.shipment_line_id
		 AND transaction_type IN ('ACCEPT', 'REJECT', 'DELIVER'))
UNION
SELECT
	iop.organization_code,
	NULL			                     				item,
	pol.item_description								description,
	rsl.shipment_line_status_code,
	'NOT_INSPECTED'										inspection_status_code,
	rsh.receipt_num receipt_num,
	rct.source_document_code,
	poh.segment1,
	(
        	SELECT
          		display_name
        	FROM
          		per_person_names_f p
        	WHERE
          		p.person_id          = poh.agent_id
        		AND p.name_type        = 'GLOBAL'
        		AND EFFECTIVE_END_DATE >= SYSDATE ) BUYER,
	rct.transaction_type,
	rct.quantity,
	rct.uom_code,
	hp.party_name supplier_name,
	rct.transaction_date transaction_date,
	rct.created_by,
	rct.last_updated_by
FROM
	rcv_shipment_headers      rsh,
	rcv_shipment_lines		  rsl,
	rcv_transactions          rct,
	gl_periods                gp,
	po_headers_all            poh,
	po_lines_all              pol,
	inv_org_parameters		  iop,
	poz_suppliers			  ps,
	hz_parties				  hp
WHERE
	rsl.shipment_header_id      = rsh.shipment_header_id
	AND rct.shipment_header_id = rsh.shipment_header_id
	AND trunc(rct.transaction_date) BETWEEN gp.start_date AND gp.end_date
	AND poh.po_header_id = pol.po_header_id
    AND rct.po_line_id = pol.po_line_id
	AND rct.organization_id = iop.organization_id
	AND rsh.vendor_id = ps.vendor_id
	AND ps.party_id = hp.party_id
	AND iop.organization_id = :p_orgn_id
	AND gp.period_name = :p_period
	AND transaction_type = 'RECEIVE'
    AND rsl.shipment_line_status_code <> 'EXPECTED'
	AND pol.item_id IS NULL
--	AND rsh.receipt_num in ('104', '97', '101')
	AND NOT EXISTS
		(SELECT 1
		 FROM rcv_transactions
		 WHERE shipment_header_id = rct.shipment_header_id
		 AND shipment_line_id = rct.shipment_line_id
		 AND transaction_type IN ('ACCEPT', 'REJECT', 'DELIVER'))
ORDER BY
	transaction_date,
    receipt_num