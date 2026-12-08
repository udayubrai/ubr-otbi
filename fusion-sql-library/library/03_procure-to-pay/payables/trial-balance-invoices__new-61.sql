-- ============================================================
-- REPORT  : Trial Balance Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_TRIAL_BALANCES, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 61.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : trial-balance, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select sum(total) from (
select
  nvl(ACCOUNTED_CR,0)-NVL(ACCOUNTED_DR,0) total
  -- - nvl(invoice_amt_paid,0) 
 ,PARTY_name
, party_id
, invoice_id
from
  (
    select
      sum(ACCOUNTED_CR) ACCOUNTED_CR
    , sum(ACCOUNTED_DR) ACCOUNTED_DR
	-- , sum(ACCOUNTED_CR)-sum(ACCOUNTED_DR) total
	-- , sum (APSA.amount_remaining) amount_remaining
    , hp.PARTY_name
	, hp.party_id
	, atb.invoice_id
	-- , aipa.invoice_amt_paid
    from
      AP_TRIAL_BALANCES ATB
	  , hz_parties hp 
	  -- , ap_payment_schedules_all  apsa
 -- , (
        -- SELECT
          -- SUM
            -- (
                -- (
                  -- CASE
                    -- when p.AMOUNT_INV_CURR is Null
                      -- then p.amount
                      -- else p.amount_inv_curr
                  -- end
                -- )
              -- + nvl(p.discount_taken, 0)
            -- )
          -- invoice_amt_paid
        -- , p.invoice_id
        -- FROM
          -- ap_invoice_payments_all p
        -- WHERE
          -- p.accounting_date <= :p_as_of_date
          -- and p.POSTED_FLAG  ='Y'
        -- GROUP BY
          -- p.invoice_id
      -- )
      -- aipa
	  
    where
      code_combination_id ='300000033696198'
	  and ATB.party_id = hp.party_id
	 
	  -- and apsa.invoice_id(+) = atb.invoice_id
    group by
      hp.PARTY_name
	  ,hp.party_id
	  ,atb.invoice_id
	  -- ,aipa.invoice_amt_paid
	   -- having sum(NVL(ACCOUNTED_CR,0)) <> sum(NVL(ACCOUNTED_DR,0))
  )
  where 1=1
  
 and  NVL(ACCOUNTED_CR,0)-NVL(ACCOUNTED_DR,0)  <>0
  --  - nvl(invoice_amt_paid,0)
  and PARTY_name in ('1st VISION INC.','ACOUSTICAL MATERIAL SERVICES')
  -- order by PARTY_name
  -- )