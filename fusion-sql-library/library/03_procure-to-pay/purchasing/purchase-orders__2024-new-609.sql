-- ============================================================
-- REPORT  : Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 609.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH string AS
(
  SELECT
    -- lvl lvl
     REGEXP_SUBSTR(PLA.ITEM_DESCRIPTION, '[^,]+', 2,3) AS sstrings
  FROM
    PO_LINES_ALL PLA
    , PO_HEADERS_ALL PHA
    -- , (
      -- SELECT
        -- level lvl
      -- FROM
        -- dual
      -- CONNECT BY level < = 8 ) 
	  WHERE 1 =1
    AND PLA.ITEM_DESCRIPTION IS NOT NULL
    -- AND REGEXP_SUBSTR(PLA.ITEM_DESCRIPTION, ',^' || CHR(10) || ',+' , 1, lvl) IS NOT NULL
    AND PHA.COMMENTS LIKE'Transport%'
    AND PHA.PO_HEADER_ID =PLA.PO_HEADER_ID)
select
  *
from
  string
  where sstrings is not null 
  
  -- SELECT regexp_substr('003.023.20105.0.0.0.0.0.0.0.0.0','[^.]+',2,3) regexp_substr FROM dual