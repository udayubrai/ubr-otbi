-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, HZ_CUST_ACCOUNTS, RA_BATCH_SOURCES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_CALENDAR_MONTH, :P_PROGRAM_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 792.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH sales_attributes AS (
    SELECT
        inventory_item_id,
        organization_id,
        attribute_char1,
        attribute_char4
    FROM ego_item_eff_b
    WHERE context_code = 'Sales Attributes'

),
brand AS (
    SELECT vb.value,
           vb.description
    FROM   fnd_vs_value_sets  vs,
           fnd_vs_values_vl   vb
    WHERE  vs.value_set_id  = vb.value_set_id
      AND  vb.enabled_flag  = 'Y'
      AND  vs.value_set_code = 'KCO Formula Brands'
)
--------------------Main Select------------------------
SELECT
    esiv.item_number,
    esiv.description,
	br.description brand_name,
    CASE
        WHEN TO_NUMBER(TO_CHAR(rcta.trx_date, 'MM')) >= 9
        THEN TO_CHAR(rcta.trx_date, 'YYYY')
             || 'to'
             || TO_CHAR(ADD_MONTHS(rcta.trx_date, 12), 'YYYY')
        ELSE TO_CHAR(ADD_MONTHS(rcta.trx_date, -12), 'YYYY')
             || 'to'
             || TO_CHAR(rcta.trx_date, 'YYYY')
    END                                             AS program_period,
    CASE TO_CHAR(rcta.trx_date, 'MM')
        WHEN '01' THEN 'Jan'
        WHEN '02' THEN 'Feb'
        WHEN '03' THEN 'Mar'
        WHEN '04' THEN 'Apr'
        WHEN '05' THEN 'May'
        WHEN '06' THEN 'Jun'
        WHEN '07' THEN 'Jul'
        WHEN '08' THEN 'Aug'
        WHEN '09' THEN 'Sep'
        WHEN '10' THEN 'Oct'
        WHEN '11' THEN 'Nov'
        WHEN '12' THEN 'Dec'
    END                        AS calendar_month_label,
	SUM(
    CASE 
        WHEN rctla.description = esiv.description 
        THEN rctla.quantity_invoiced 
        ELSE 0 
    END
       )  AS quantity_in_cases,
    SUM(rctla.extended_amount)                      AS sales_amount,
    0.75/100 * SUM(rctla.extended_amount)           AS accrual_earnings
FROM
    ra_customer_trx_all        rcta,
    ra_customer_trx_lines_all  rctla,
    egp_system_items_vl        esiv,
    hz_cust_accounts           hca,
	sales_attributes           satt,
	brand                      br,
	ra_batch_sources_all       rbs
WHERE 1 = 1
    AND rctla.customer_trx_id  = rcta.customer_trx_id
    AND esiv.inventory_item_id = rctla.inventory_item_id
    AND esiv.organization_id   = rctla.warehouse_id
	AND satt.inventory_item_id(+)    = esiv.inventory_item_id
    AND satt.organization_id (+)     = esiv.master_org_id
	AND br.value    (+)              = satt.attribute_char4
    AND hca.cust_account_id    = rcta.bill_to_customer_id
    AND hca.account_name       LIKE 'GORDON FOODSERVICE%'
	AND rcta.batch_source_seq_id = rbs.batch_source_seq_id 
    AND rbs.name='Distributed Order Orchestration'
AND (
           CASE
               WHEN TO_NUMBER(TO_CHAR(rcta.trx_date, 'MM')) >= 9
               THEN TO_CHAR(rcta.trx_date, 'YYYY')
                    || 'to'
                    || TO_CHAR(ADD_MONTHS(rcta.trx_date, 12), 'YYYY')
               ELSE TO_CHAR(ADD_MONTHS(rcta.trx_date, -12), 'YYYY')
                    || 'to'
                    || TO_CHAR(rcta.trx_date, 'YYYY')
           END

        IN (   :P_PROGRAM_PERIOD   --'2025to2026','2026to2027'
             
       )
	)	
				
     AND (

		TO_CHAR(rcta.trx_date, 'MM') IN (:P_CALENDAR_MONTH)
		OR 'ALL' In (:P_CALENDAR_MONTH || 'ALL')
    )  
--	AND rcta.trx_number = '400062'
GROUP BY
    esiv.item_number,
    esiv.description,
	br.description ,
    CASE
        WHEN TO_NUMBER(TO_CHAR(rcta.trx_date, 'MM')) >= 9
        THEN TO_CHAR(rcta.trx_date, 'YYYY')
             || 'to'
             || TO_CHAR(ADD_MONTHS(rcta.trx_date, 12), 'YYYY')
        ELSE TO_CHAR(ADD_MONTHS(rcta.trx_date, -12), 'YYYY')
             || 'to'
             || TO_CHAR(rcta.trx_date, 'YYYY')
    END,
   CASE TO_CHAR(rcta.trx_date, 'MM')
        WHEN '01' THEN 'Jan'
        WHEN '02' THEN 'Feb'
        WHEN '03' THEN 'Mar'
        WHEN '04' THEN 'Apr'
        WHEN '05' THEN 'May'
        WHEN '06' THEN 'Jun'
        WHEN '07' THEN 'Jul'
        WHEN '08' THEN 'Aug'
        WHEN '09' THEN 'Sep'
        WHEN '10' THEN 'Oct'
        WHEN '11' THEN 'Nov'
        WHEN '12' THEN 'Dec'
    END
ORDER BY
    esiv.item_number,
    CASE
        WHEN TO_NUMBER(TO_CHAR(rcta.trx_date, 'MM')) >= 9
        THEN TO_CHAR(rcta.trx_date, 'YYYY')
             || 'to'
             || TO_CHAR(ADD_MONTHS(rcta.trx_date, 12), 'YYYY')
        ELSE TO_CHAR(ADD_MONTHS(rcta.trx_date, -12), 'YYYY')
             || 'to'
             || TO_CHAR(rcta.trx_date, 'YYYY')
    END