-- ============================================================
-- REPORT  : Invoices Suppliers (tax)
-- MODULE  : 01_record-to-report / tax
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_B, GL_LEDGERS, GL_PERIODS, HZ_PARTIES, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V, ZX_LINES, ZX_PARTY_TAX_PROFILE, ZX_REGISTRATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 5.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT  
      to_char(zl.tax_point_date,'DD/MM/YYYY') vat_date
      ,to_char(aia.invoice_date,'DD/MM/YYYY') TransactionDate
	  ,aia.invoice_num InvoiceNumber
	  ,aia.invoice_id
       ,TO_CHAR ( aila.amount, '999999999990D00', 'NLS_NUMERIC_CHARACTERS='', ''') TaxableBasis
	    ,(select TO_CHAR(sum(b.amount), '999999999990D00', 'NLS_NUMERIC_CHARACTERS='', ''')vat
	      FROM ap_invoice_distributions_all b
		  WHERE b.LINE_TYPE_LOOKUP_CODE='REC_TAX'
		  AND invoice_id        =aila.invoice_id) vatamount	 		  
       ,gl.CURRENCY_CODE Currency 		  
  FROM ap_invoices_all  aia,
       AP_INVOICE_LINES_ALL aila,
	  ap_invoice_distributions_all apid,
       poz_suppliers_v  ps,
	   hz_parties HP,
	   poz_supplier_sites_v pss,
	   poz_supplier_address_v psa,
	  zx_lines zl,
	  zx_party_tax_profile tax,
	   zx_registrations ZR,
	   egp_system_items_b egp,
	   PO_SYSTEM_PARAMETERS_ALL sysp,
	   ego_item_eff_b eff_parts,
	   gl_ledgers gl,
	   -- Bu_Details bu,
      gl_periods glp,
      (SELECT a.description,a.amount,a.invoice_id,a.line_number
	      FROM AP_INVOICE_LINES_ALL a
		 WHERE   1=1
		   AND a.LINE_TYPE_LOOKUP_CODE='TAX') tax_ap,
		xle_entity_profiles xep,
		xle_registrations   xr,
		hz_locations        xla_loc	
	   
WHERE aia.invoice_id      = aila.invoice_id
AND aila.LINE_TYPE_LOOKUP_CODE='ITEM'
 AND aia.invoice_id = apid.invoice_id
AND aila.line_number = apid.invoice_line_number
 AND aia.vendor_id =ps.vendor_id
AND aia.party_id=hp.party_id
AND aia.vendor_id =pss.vendor_id
AND aia.vendor_site_id=pss.vendor_site_id
AND psa.location_id=pss.location_id
AND aia.invoice_id=zl.trx_id(+)
AND zl.TRX_NUMBER(+)=aia.invoice_num
 AND aila.invoice_id=zl.trx_id(+)
AND  zl.TAX_LINE_NUMBER(+)=aila.line_number
AND zl.trx_line_id(+) = aila.line_number
AND pss.party_site_id = tax.party_id(+)
  AND tax.party_type_code (+)= 'THIRD_PARTY_SITE'
  AND tax.PARTY_TAX_PROFILE_ID = zr.PARTY_TAX_PROFILE_ID(+)
  AND zr.EFFECTIVE_TO is null
  AND pss.PRC_BU_ID       = sysp.PRC_BU_ID(+)
  AND aila.inventory_item_id=egp.inventory_item_id(+)  
and       ( (aila.inventory_item_id is not null
             and sysp.INVENTORY_ORGANIZATION_ID = egp.INVENTORY_ORGANIZATION_ID
            )
          or aila.inventory_item_id is null
		  ) 
  AND egp.organization_id= eff_parts.organization_id(+) 
  AND egp.inventory_item_id =eff_parts.inventory_item_id(+)
  AND eff_parts.context_code(+) = 'XXENFI_PARTS'
  AND aila.set_of_books_id=gl.ledger_id
   AND aia.invoice_date BETWEEN glp.start_date and glp.end_date
  AND tax_ap.invoice_id (+)=aia.invoice_id
  AND  tax_ap.line_number(+) =aila.line_number 
  AND xep.legal_entity_id          =  aia.legal_entity_id
  AND xep.legal_entity_id          = xr.source_id
  AND xr.SOURCE_TABLE              = 'XLE_ENTITY_PROFILES'
  AND xr.location_id               = xla_loc.location_id
  AND xr.IDENTIFYING_FLAG='Y'