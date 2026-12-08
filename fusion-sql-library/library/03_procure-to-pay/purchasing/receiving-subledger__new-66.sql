-- ============================================================
-- REPORT  : Receiving Subledger (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_PURCHASE_ORDER_DTLS, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENT_COSTS, CMR_RCV_EVENTS, CMR_SUB_LEDGER_ID, HR_ALL_ORGANIZATION_UNITS_F, HR_ORGANIZATION_UNITS_F_TL, INV_ORG_PARAMETERS, PO_LINE_LOCATION_ID, PO_NUMBER, XLA_CMR_RCV_EVNT_DSTRBNS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 66.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receiving, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 select Count(*) from (
 SELECT
   CMT.SOURCE_TABLE
 , CMT.TRANSACTION_ID
 , CRX.CMR_SUB_LEDGER_ID
 , CRP.PO_LINE_LOCATION_ID         AS PO_LINE_LOCATION_ID1
 -- , CRP.SOURCE_DOCUMENT_NUMBER      AS SOURCE_DOCUMENT_NUMBER1
 , CRP.PO_NUMBER       AS SOURCE_DOCUMENT_NUMBER1
 -- , CRP.SOURCE_DOCUMENT_LINE_NUMBER AS PO_LINE_NUM
 , CRP.LINE_NUMBER  AS PO_LINE_NUM
 -- , CRP.ITEM_DESCRIPTION
  , (
     SELECT distinct
       itembasepeo.item_number
     FROM
       egp_system_items_vl         itembasepeo
     , inv_org_parameters          itemorganizationparameterpeo
     , hr_all_organization_units_f organizationunitpeo
     , hr_organization_units_f_tl  organizationunittlpeo
     , hr_organization_units_f_tl  masterorgunittlpeo
       -- , CMR_PURCHASE_ORDER_DTLS  pla
     WHERE
       (
         itembasepeo.organization_id                  = itemorganizationparameterpeo.organization_id
         AND itembasepeo.organization_id              = itemorganizationparameterpeo.master_organization_id
         AND itembasepeo.organization_id              = organizationunitpeo.organization_id
         AND organizationunitpeo.organization_id      = organizationunittlpeo.organization_id
         AND organizationunitpeo.effective_start_date = organizationunittlpeo.effective_start_date
         AND organizationunitpeo.effective_end_date   = organizationunittlpeo.effective_end_date
         AND
         (
           userenv('LANG')
         )
                                                                 = organizationunittlpeo.language
         AND itemorganizationparameterpeo.master_organization_id = masterorgunittlpeo.organization_id
         AND
         (
           userenv('LANG')
         )
         = masterorgunittlpeo.language
         AND
         (
           SYSDATE BETWEEN organizationunitpeo.effective_start_date AND organizationunitpeo.effective_end_date
         )
         AND
         (
           SYSDATE BETWEEN organizationunittlpeo.effective_start_date AND organizationunittlpeo.effective_end_date
         )
         AND
         (
           SYSDATE BETWEEN masterorgunittlpeo.effective_start_date AND masterorgunittlpeo.effective_end_date
         )
       )
       AND
       (
         (
           (
             itembasepeo.template_item_flag = 'N'
           )
         )
       )
       AND ITEMBASEPEO.INVENTORY_ITEM_ID = CRE.INVENTORY_ITEM_ID
   )
   item_number
 FROM
   CMR_ALL_TRANSACTIONS_V     CMT
 , CMR_RCV_EVENTS             CRE
 , CMR_RCV_EVENT_COSTS        CREC
 , CMR_RCV_DISTRIBUTIONS      CRD
 , XLA_CMR_RCV_EVNT_DSTRBNS_V CRX
 , CMR_PURCHASE_ORDER_DTLS   CRP
 WHERE
   CRD.ACCOUNTING_EVENT_ID      = CRX.ACCOUNTING_EVENT_ID(+)
   AND CRD.CMR_SUB_LEDGER_ID    = CRX.CMR_SUB_LEDGER_ID(+)
   AND CRE.ACCOUNTING_EVENT_ID  = CREC.ACCOUNTING_EVENT_ID(+)
   AND CREC.ACCOUNTING_EVENT_ID = CRD.ACCOUNTING_EVENT_ID(+)
   AND CREC.EVENT_COST_ID       = CRD.EVENT_COST_ID(+)
   AND CMT.PO_LINE_LOCATION_ID  = CRP.PO_LINE_LOCATION_ID(+)
   AND CMT.SOURCE_TABLE         = CRE.EVENT_TXN_TABLE_NAME(+)
   AND CMT.TRANSACTION_ID       = CRE.EVENT_TRANSACTION_ID(+)
   )