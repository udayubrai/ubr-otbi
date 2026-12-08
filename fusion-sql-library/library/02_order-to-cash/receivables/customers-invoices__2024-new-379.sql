-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 379.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        rct.bill_to_customer_id
        ,SUM(NVL(RCTLA.EXTENDED_AMOUNT,0))Cash_Diff_amount
		-- rctla.*
      FROM
        RA_CUSTOMER_TRX_ALL RCT
        , RA_CUSTOMER_TRX_LINES_ALL RCTLA
        -- , RA_CUSTOMER_TRX_LINES_ALL TAX
        , RA_CUST_TRX_TYPES_ALL RTT
        , RA_TERMS_TL RT
        -- , periodrange PR
      where
        1                    =1
      and rct.customer_trx_id= rctla.customer_trx_id
      and rct.term_id        =rt.term_id
      AND RCT.complete_flag  = 'Y'
      AND UPPER(RT.NAME) NOT IN('IMMEDIATE'
                                ,'PREPAYMENT')
      -- and rctla.line_type                                              ='LINE'
      -- and rctla.customer_trx_line_id                                   = Tax.link_to_cust_trx_line_id(+)
      -- and tax.line_type(                                            +) ='TAX'
      AND RTT.TYPE                                                     = 'INV'
      AND RCT.CUST_TRX_TYPE_SEQ_ID                                      = RTT.CUST_TRX_TYPE_SEQ_ID
      -- and rct.trx_date between pr.range_start_date and pr.range_end_date
	  and rct.trx_number='24519606' 
      GROUP BY
        rct.bill_to_customer_id