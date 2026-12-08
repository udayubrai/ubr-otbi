-- ============================================================
-- REPORT  : Bank Statements (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_DEPRN_SUMMARY, FA_TRANSACTION_HEADERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 531.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct
  DS.DEPRN_RESERVE DEPRN_RESERVE1
  , DS.ASSET_ID
  , DS.BOOK_TYPE_CODE
from
  FA_DEPRN_SUMMARY DS
where
  1                     =1
and DS.DEPRN_SOURCE_CODE='BOOKS'
and exists
  (
    select
      1
    from
      fa_transaction_headers fth
    where
      1                           =1
    AND FTH.ASSET_ID              = DS.ASSET_ID
    AND fth.book_type_code        = DS.book_type_code
    AND fth.transaction_type_code != 'REINSTATEMENT'
    and fth.transaction_type_code in ('FULL RETIREMENT'
                                     ,'PARTIAL RETIREMENT')
    and fth.asset_id = 2333))
and ds.asset_id      = 2333
select
  *
from
  fa_transaction_headers
where
  ASSET_ID = 2333
select
  *
from
  FA_DEPRN_SUMMARY
where
  ASSET_ID = 2987
select
  *
from
  FA_ADDITIONS_B
where
  asset_id='2134' 
  -------------------------------------------
  select
    asset_id
  from
    fa_transaction_headers fth
  where
    1=1
	and fth.asset_id in (2134,2045
                        ,2333)
  AND fth.transaction_type_code in ('FULL RETIREMENT'
                                   ,'PARTIAL RETIREMENT')
  AND NOT EXists
    (
      select
        1
      from
        fa_transaction_headers fth1
      where
        1                            =1
      AND fth1.transaction_type_code = 'REINSTATEMENT'
      AND fth1.asset_id =FTH.ASSET_ID
    )
    