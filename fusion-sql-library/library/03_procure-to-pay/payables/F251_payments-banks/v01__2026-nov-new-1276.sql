-- ============================================================
-- REPORT  : Payments Banks (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, CE_BANK_ACCOUNTS, CE_PAYMENT_DOCUMENTS, FND_LOOKUP_VALUES, FUN_FIN_BUSINESS_UNITS_V, GL_PERIODS, IBY_PAY_INSTRUCTIONS_ALL, IBY_PAYMENTS_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_BANK_AC_ID, :P_BU_ID, :P_PERIOD_NAME, :P_VENDOR_ID, :P_VENDOR_NUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1276.sql (last saved 2026-11-25)
-- FAMILY  : F251 (variant)
-- TAGS    : payments, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:Escrow Payment NS Report/Escrow Payment NS DM
DataSetName: ESCROW_NS_DS
Purpose: Payments paid from each of the Disbursement Bank Accounts
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    28/09/26        Anil                Initial Version 1.0
-- **************************************************************************
*/
SELECT fbu.bu_name
      ,ac.check_number
      ,ac.check_date
	  ,ac.amount
	  ,ac.description                         payment_description
	  ,flvpm.meaning                          payment_method
	  ,ac.bank_account_name
	  ,aip.period_name
	  ,aip.invoice_payment_type
	  ,flvpt.meaning                          payment_type
	  ,ipa.process_type
	  ,TO_CHAR(ipa.payment_date,'MM/DD/YYYY') payment_date
	  ,ipa.paper_document_number
	  ,ipa.payee_name
	  ,cpd.payment_document_name
  FROM ap_invoices_all          aia
      ,ap_invoice_payments_all  aip
      ,ap_payment_schedules_all aps
      ,ap_checks_all            ac
	  ,iby_payments_all         ipa
	  ,iby_pay_instructions_all ipia
	  ,ce_payment_documents     cpd
	  ,ce_bank_accounts         cba
	  ,fun_fin_business_units_v fbu
	  ,poz_suppliers_v          psv
	  ,gl_periods               gp
	  ,fnd_lookup_values        flvpt
	  ,fnd_lookup_values        flvpm
 WHERE aia.invoice_id              = aip.invoice_id
   AND aia.invoice_id              = aps.invoice_id
   AND aip.check_id                = ac.check_id
   AND ipa.payment_id              = ac.payment_id
   AND ipa.payment_profile_id      = ac.payment_profile_id
   AND ipa.payee_party_id          = ac.party_id
   AND ipia.payment_document_id    = ac.payment_document_id
   AND ipia.payment_instruction_id = ac.payment_instruction_id
   AND cpd.payment_document_id     = ipia.payment_document_id
   AND cba.bank_account_id         = cpd.internal_bank_account_id
   AND aia.org_id                  = fbu.bu_id
   AND psv.vendor_id               = ac.vendor_id
   AND gp.period_name              = aip.period_name
   AND ac.payment_type_flag        = flvpt.lookup_code
   AND flvpt.lookup_type           = 'PAYMENT TYPE'
   AND flvpt.enabled_flag          = 'Y'
   AND NVL(flvpt.end_date_active, 
                      SYSDATE + 1) > SYSDATE
   AND aps.payment_method_code     = flvpm.lookup_code 
   AND flvpm.lookup_type           = 'PAYMENT METHOD'
   AND flvpm.enabled_flag          = 'Y'
   AND NVL(flvpm.end_date_active, 
                      SYSDATE + 1) > SYSDATE
   AND gp.period_set_name          = 'CORPORATE'
   AND (fbu.bu_id                 IN (:P_BU_ID) OR COALESCE(:P_BU_ID,NULL) IS NULL)
   AND (psv.vendor_id             IN (:P_VENDOR_ID) OR COALESCE(:P_VENDOR_ID,NULL) IS NULL)
   AND (psv.segment1              IN (:P_VENDOR_NUM) OR COALESCE(:P_VENDOR_NUM,NULL) IS NULL)
   AND (gp.period_name            IN (:P_PERIOD_NAME) OR COALESCE(:P_PERIOD_NAME,NULL) IS NULL)
   AND (cba.bank_account_id       IN (:P_BANK_AC_ID) OR COALESCE(:P_BANK_AC_ID,NULL) IS NULL)
   AND ac.status_lookup_code       = 'NEGOTIABLE'
   AND ac.void_date               IS NULL
   --AND aia.invoice_id             IN (300000197623435)
 ORDER BY ipa.payment_date