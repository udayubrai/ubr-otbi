-- ============================================================
-- REPORT  : Customers Flexfields (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : FUN_FIN_BUSINESS_UNITS_V, GL_PERIODS, HZ_PARTIES, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_ACCOUNTING_PERIOD, :P_BUSINESS_UNIT, :P_COMPASS_DEAL_ID, :P_CUST_NAME, :P_CUSTOMER_NUMBER, :P_FIN_YEAR, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 15.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName:Escrow  
DataSetName: Param DS
Purpose: To print parameter values in the report.
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     17/11/26        Uday                Initial Version 1.0
-- ***************************************************************************************
*/
select :XDO_USER_NAME run_by,
       to_char(sysdate,'MM-DD-YYYY HH24:MI:SS') run_date ,
	   
NVL(
             (SELECT
                     LISTAGG(bu_name , ',') WITHIN GROUP (ORDER BY bu_name )
              FROM   FUN_FIN_BUSINESS_UNITS_V 
              WHERE  bu_id in (:P_BUSINESS_UNIT)),'All') AS par_bu_name	,
			  
NVL(
					 (SELECT
							 LISTAGG(period_name , ',') WITHIN GROUP (ORDER BY period_name )
					  FROM   gl_Periods
					  WHERE  period_name in (:P_ACCOUNTING_PERIOD)
						AND  PERIOD_SET_NAME ='CORPORATE'
					 ),
				     'All'
					 ) AS par_period ,
NVL(
					 (SELECT
							 LISTAGG(distinct fiscal_year , ',') WITHIN GROUP (ORDER BY fiscal_year )
					  FROM   gl_Periods
					  WHERE  fiscal_year in (:P_FIN_YEAR)
						AND  PERIOD_SET_NAME ='CORPORATE'
					 ),
				     'All'
					 ) AS par_fiscal_year ,					 
					 
NVL(
             (SELECT
                     LISTAGG(PARTY_NAME , ',') WITHIN GROUP (ORDER BY PARTY_NAME )
              FROM   HZ_PARTIES
              WHERE  PARTY_NAME in (:P_CUST_NAME)),'All') AS par_cust_name,
NVL(
             (SELECT
                     LISTAGG(PARTY_NUMBER , ',') WITHIN GROUP (ORDER BY PARTY_NUMBER )
              FROM   HZ_PARTIES
              WHERE  PARTY_NUMBER in (:P_CUSTOMER_NUMBER)),'All') AS par_cust_number,			  
NVL(
             (SELECT
                     LISTAGG( ATTRIBUTE5,',') WITHIN GROUP (ORDER BY ATTRIBUTE5 )
              FROM   RA_CUSTOMER_TRX_ALL
              WHERE  ATTRIBUTE_CATEGORY='Platform' 
			    AND ATTRIBUTE5 in (:P_COMPASS_DEAL_ID)
			 ),
			 'All'
	) AS par_compass_deal_id
			  
			  
	  
FROM dual