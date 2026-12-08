-- ============================================================
-- REPORT  : Tax Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AR_SYSTEM_PARAMETERS_ALL, EGP_SYSTEM_ITEMS, FUN_ALL_BUSINESS_UNITS_V, GL_PERIODS, INV_UNITS_OF_MEASURE, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, ZX_LINES
-- PARAMS  : :P_LEGAL_ENTITY, :P_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 455.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with trx_amount as 
(SELECT         
   to_char(decode( c2.line_number, null, c.line_number, null)) line_number,  
		  -- (SELECT to_char(extended_amount,fnd_currency.get_format_mask(trx.invoice_currency_code,40)) amount 
             -- FROM ra_customer_trx_lines_all 
             -- WHERE line_type = 'TAX'
               -- AND LINK_TO_CUST_TRX_LINE_ID=c.customer_trx_line_id) c_extended_amount_tax,			   
			 -- ( to_char(c.extended_amount,fnd_currency.get_format_mask(trx.invoice_currency_code,40))+
			   -- (SELECT to_char(extended_amount,fnd_currency.get_format_mask(trx.invoice_currency_code,40)) amount 
             -- FROM ra_customer_trx_lines_all 
             -- WHERE line_type = 'TAX'
               -- AND LINK_TO_CUST_TRX_LINE_ID=c.customer_trx_line_id) )total_amount,			  
			  -- to_char(c.extended_amount,fnd_currency.get_format_mask(trx.invoice_currency_code,40))    extended_amount ,      
         -- (select sum(extended_amount)
		                     -- from  ra_customer_trx_lines_All 
							 -- where customer_trx_id= trx.customer_trx_id
							 -- group by customer_trx_id)total_amount_tax,
							 (select sum(extended_amount)
		                     from  ra_customer_trx_lines_All 
							 where customer_trx_id= trx.customer_trx_id
							   AND line_type = 'LINE'
							 group by customer_trx_id)Amount,
							 (select sum(extended_amount)
		                     from  ra_customer_trx_lines_All 
							 where customer_trx_id= trx.customer_trx_id
							   AND line_type = 'TAX'
							 group by customer_trx_id)Tax_amt, 
          trx.trx_number line_trx_number,
		  trx.customer_trx_id,
		  trx.trx_date
 
FROM  ra_customer_trx_lines_all   c,             
      ra_customer_trx_lines_all  c2,             
      inv_units_of_measure       uom,
      ra_customer_trx_all        trx,
      egp_system_items           eitem,
      ar_system_parameters_all   sysp,
      fun_all_business_units_v   fbu,
      gl_periods                 glp	  
where     1=1
AND        trx.customer_trx_id = c.customer_trx_id
AND      trx.org_id = c.org_id
AND        trx.complete_flag = 'Y'
and       c.link_to_cust_trx_line_id     = c2.customer_trx_line_id(+)
and       c.org_id                = c2.org_id(+)
and       c.uom_code                            = uom.uom_code(+)
and       c.inventory_item_id = eitem.inventory_item_id (+)
and       c.org_id = sysp.org_id
and       ( (c.inventory_item_id is not null
             and sysp.item_validation_org_id = eitem.organization_id)
          or c.inventory_item_id is null) 
AND   c.line_type = 'LINE'
AND trx.org_id = fbu.bu_id
AND trx.trx_date BETWEEN glp.start_date and glp.end_date
)
, aia_amount as
     (
              select  
                       sum(aila.Amount)amount
                     , aia.INVOICE_ID
                     , aia.invoice_date
                     , aia.INVOICE_NUM
              from
                       ap_invoices_all      aia
                     , AP_INVOICE_LINES_ALL aila
              where
                       1                         =1
                       and aia.INVOICE_ID        = aila.INVOICE_ID
                       and aila.LINE_TYPE_LOOKUP_CODE ='ITEM'
              group BY
                       aia.INVOICE_ID
                     , aia.invoice_date
                     , aia.INVOICE_NUM
     )
   , Line_tax as
     (
              select sum(b.amount)Tax_amt
							 ,ZL.TAX_RATE_CODE
							 , aia.invoice_num
							 ,aia.invoice_id
	      FROM ap_invoice_distributions_all b,
		   ap_invoices_all  aia,
		    AP_INVOICE_LINES_ALL aila,
			  zx_lines zl
		  WHERE b.LINE_TYPE_LOOKUP_CODE='REC_TAX'
		  AND aia.invoice_id        =aila.invoice_id
		  AND aia.invoice_id=zl.trx_id(+)
AND zl.TRX_NUMBER(+)=aia.invoice_num
 AND aila.invoice_id=zl.trx_id(+)
AND  zl.TAX_LINE_NUMBER(+)=aila.line_number
AND zl.trx_line_id(+) = aila.line_number
group by
ZL.TAX_RATE_CODE
,aia.invoice_num
,aia.invoice_id
)
select
         I_Name
       , sum(Tax_amt)Tax_amt
       , TAX_RATE_CODE
       , sum(amount)amount
       , period_name
       , nvl(:p_period_name,'ALL') C
       , nvl(:p_Legal_entity,'ALL')D
	   -- ,x.Status
	   
from
  (
              select
                       'Input VAT' I_Name
					 -- , 'Summary' Status
                     , sum(tax.Tax_amt)Tax_amt
                     , zl.TAX_RATE_CODE
                     , sum(aia.amount)amount
                     , glp.period_name
                     , nvl(:p_period_name,'ALL') C
                     , nvl(:p_Legal_entity,'ALL')D
                from
                       zx_lines   zl
                     , gl_periods glp
                     , aia_amount aia
                     , Line_tax   tax
                where
                       1                  =1
                       AND aia.invoice_id = tax.invoice_id
                       AND aia.invoice_id(+) =zl.trx_id
                       AND tax.invoice_id(+) =zl.trx_id
                       AND aia.invoice_date BETWEEN glp.start_date and glp.end_date
                       AND
                       (
                              glp.period_name IN (:p_period_name)
                              OR Coalesce(:p_period_name, NULL) IS NULL
                       )
					   group by
					   zl.TAX_RATE_CODE
					   ,glp.period_name
					    -- AND
                           -- (
                                 -- Status IN (:P_status)
                                  -- OR Coalesce(:P_status, NULL) IS NULL
                           -- )
                Union
         select
                       'Output VAT' I_Name
					   -- ,'Summary' Status
                     , sum(ttx.Tax_amt)Tax_amt
                     , zl.TAX_RATE_CODE
                     , sum(ttx.Amount)Amount
                     , glp.period_name
                     , nvl(:p_period_name,'ALL') C
                     , nvl(:p_Legal_entity,'ALL')D
                from
                      trx_amount    ttx
                     , zx_lines   zl
                     , gl_periods glp
                where
                       1=1
                       AND zl.TRX_ID          =ttx.customer_trx_id
					   	AND ttx.customer_trx_id  =zl.trx_id(+)
	                    AND ttx.line_number = zl.trx_line_number(+)	
                       AND ttx.trx_date BETWEEN glp.start_date and glp.end_date
					    group by
					   zl.TAX_RATE_CODE
					   ,glp.period_name
					    -- AND
                           -- (
                                 -- Status IN (:P_status)
                                  -- OR Coalesce(:P_status, NULL) IS NULL
                           -- )
        ) 
		 where 1=1
		 
group BY
         I_Name
       , TAX_RATE_CODE
       , period_name
	  
	   
/*
Union ALL   
	
select
         y.I_Name
       , y.TAX_AMT
       , y.TAX_RATE_CODE
       , sum(y.amount)amount
       , y.period_name
       , nvl(:p_period_name,'ALL') C
       , nvl(:p_Legal_entity,'ALL')D
	   ,y.Status
	   
from
  (
                select
                       'Input VAT' I_Name
					 , 'Details' Status
                     , tax.Tax_amt
                     , zl.TAX_RATE_CODE
                     , aia.amount
                     , glp.period_name
                     , nvl(:p_period_name,'ALL') C
                     , nvl(:p_Legal_entity,'ALL')D
                from
                       zx_lines   zl
                     , gl_periods glp
                     , aia_amount aia
                     , Line_tax   tax
                where
                       1                  =1
                       AND aia.invoice_id = tax.invoice_id
                       AND aia.invoice_id =zl.trx_id
                       AND tax.invoice_id =zl.trx_id
                       AND aia.invoice_date BETWEEN glp.start_date and glp.end_date
                       AND
                       (
                              glp.period_name IN (:p_period_name)
                              OR Coalesce(:p_period_name, NULL) IS NULL
                       )
					  AND
                           (
                                 Status IN (:P_status)
                                  OR Coalesce(:P_status, NULL) IS NULL
                           )
                Union ALL
         select
                       'Output VAT' I_Name
					  ,'Details'Status				  ,
                     , ttx.Tax_amt
                     , zl.TAX_RATE_CODE
                     , ttx.Amount
                     , glp.period_name
                     , nvl(:p_period_name,'ALL') C
                     , nvl(:p_Legal_entity,'ALL')D
                from
                      trx_amount    ttx
                     , zx_lines   zl
                     , gl_periods glp
                where
                       1=1
                       AND zl.TRX_ID          =ttx.customer_trx_id
					   	AND ttx.customer_trx_id  =zl.trx_id(+)
	                    AND ttx.line_number = zl.trx_line_number(+)	
                       AND ttx.trx_date BETWEEN glp.start_date and glp.end_date
					     AND
                           (
                                 Status IN (:P_status)
                                  OR Coalesce(:P_status, NULL) IS NULL
                           )
        ) 
		 where 1=1
		 
group BY
         y.I_Name
       ,y.TAX_RATE_CODE
       ,y.period_name
	   ,y.TAX_AMT
	   ,Status
	   
	   */