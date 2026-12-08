-- ============================================================
-- REPORT  : Banks Suppliers (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCOUNTS, FND_LOOKUP_VALUES, FUN_FIN_BUSINESS_UNITS_V, GL_PERIODS, POZ_SUPPLIERS_V
-- PARAMS  : :P_BANK_ACCOUNT_NAME, :P_BU_NAME, :P_PAYMENT_METHOD, :P_PERIOD_NAME, :P_SUPPLIER_NAME, :P_SUPPLIER_NUMBER, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1277.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : banks, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:Escrow Payment NS Report/Escrow Payment NS DM
DataSetName: Q_PARAMS_DS
Purpose: To print parameter values in the report
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    28/09/26        Anil                Initial Version 1.0
-- **************************************************************************
*/
SELECT CASE
           WHEN COALESCE(:P_BU_NAME, NULL) IS NULL
           THEN 'All'
           ELSE (
               SELECT LISTAGG(bu_name, ', ')
                      WITHIN GROUP (ORDER BY bu_name)
                 FROM fun_fin_business_units_v
                WHERE bu_id        IN (:P_BU_NAME)
			      AND status        = 'A'
                  AND SYSDATE BETWEEN NVL(date_from,SYSDATE-1) 
                                  AND NVL(date_to,SYSDATE+1)
           )
       END                                    AS bu_name_p
	  ,CASE
           WHEN COALESCE(:P_SUPPLIER_NAME, NULL) IS NULL
           THEN 'All'
           ELSE (
               SELECT LISTAGG(vendor_name, ', ')
                      WITHIN GROUP (ORDER BY vendor_name)
                 FROM poz_suppliers_v
                WHERE vendor_id IN (:P_SUPPLIER_NAME)
           )
       END                                    AS vendor_name_p
	  ,CASE
           WHEN COALESCE(:P_SUPPLIER_NUMBER, NULL) IS NULL
           THEN 'All'
           ELSE (
               SELECT LISTAGG(segment1, ', ')
                      WITHIN GROUP (ORDER BY segment1)
                 FROM poz_suppliers_v
                WHERE vendor_id IN (:P_SUPPLIER_NUMBER)
           )
       END                                    AS vendor_number_p
	  ,CASE
           WHEN COALESCE(:P_PERIOD_NAME, NULL) IS NULL
           THEN 'All'
           ELSE (
               SELECT LISTAGG(period_name, ', ')
                      WITHIN GROUP (ORDER BY period_name)
                 FROM gl_periods
                WHERE period_name        IN (:P_PERIOD_NAME)
           )
       END                                    AS period_name_p
	  ,CASE
           WHEN COALESCE(:P_BANK_ACCOUNT_NAME, NULL) IS NULL
           THEN 'All'
           ELSE (
               SELECT LISTAGG(bank_account_name, ', ')
                      WITHIN GROUP (ORDER BY bank_account_name)
                 FROM ce_bank_accounts
                WHERE bank_account_id IN (:P_BANK_ACCOUNT_NAME)
				  AND SYSDATE    BETWEEN NVL(start_date,SYSDATE-1)
                                     AND NVL(end_date,SYSDATE+1)
           )
       END                                    AS bank_ac_name_p
	  ,CASE
           WHEN COALESCE(:P_PAYMENT_METHOD, NULL) IS NULL
           THEN 'All'
           ELSE (
               SELECT LISTAGG( FLVPM.LOOKUP_CODE, ', ')
                      WITHIN GROUP (ORDER BY  FLVPM.LOOKUP_CODE)
                 FROM FND_LOOKUP_VALUES FLVPM 
                WHERE FLVPM.LOOKUP_CODE IN (:P_PAYMENT_METHOD)
           )
       END                                    AS payment_method_p
     , :xdo_user_name                         AS USER_name
     , TO_CHAR(sysdate,'mm-dd-yyyy HH:MM:SS') AS Rn_Date
  FROM dual