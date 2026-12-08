-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_LAYER_COSTS, CST_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 565.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
          -- CCEV1.*, CLC1.TRANSACTION_ID
		  CT1.*
		  
        FROM
          CST_LAYER_COSTS CLC1
          -- ,CST_COST_ELEMENTS_VL CCEV1
          ,CST_TRANSACTIONS CT1
          -- ,CST_COST_BOOKS_vl CCBV1
          -- ,CST_COST_ORGS_V CCOV1
        WHERE
          1 =1
        -- AND CLC.LAYER_COST_ID= CLC1.LAYER_COST_ID
        -- AND CCEV1.COST_ELEMENT_CODE     = 'Mark-up'
        AND CLC1.TRANSACTION_ID         = CT1.TRANSACTION_ID
        -- AND CLC1.COST_ELEMENT_ID        = CCEV1.COST_ELEMENT_ID
        -- AND CLC1.COST_TRANSACTION_TYPE  <> 'ISSUE'
        -- AND CT1.TXN_SOURCE_REF_DOC_TYPE = 'TO'
        -- AND UPPER(CCOV1.COST_ORG_NAME)  = 'SN US OPS COST ORG'
        -- AND UPPER(CCBV1.COST_BOOK_CODE) = 'SN US OPS COST BOOK'
        -- AND CLC1.COST_BOOK_ID           = CCBV1.COST_BOOK_ID
        -- AND CLC1.COST_ORG_ID            = CCOV1.COST_ORG_ID
		-- AND CLC1.ADDITIONAL_PROCESSING_CODE= 'LAYER'
		and CT1.TXN_SOURCE_DOC_NUMBER IN  ('1003')
		 -- and clc1.TRANSACTION_ID=12398532
		-- and COST_ELEMENT_ID=(300000387775105, 300000379936883)(Mark-up)
		-- AND 76.72000- not available
		-- AND 74.22000 available