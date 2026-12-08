-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_LOCATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 86.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
          SUBSTR(hl.ADDRESS1,1,35) ADDRESS1
         ,instr( SUBSTR(hl.ADDRESS1,1,35),chr(32),lvl)  F_space
         ,instr( SUBSTR(hl.ADDRESS1,1,35),chr(32),-lvl)  Last_space
      , SUBSTR(hl.ADDRESS1,36,35) ADDRESS2

       , SUBSTR(hl.ADDRESS1,71,35) ADDRESS3
        , SUBSTR(hl.ADDRESS1,106,35) ADDRESS4
-- address1 LIKE '%'||CHR(10)||'%'

from
        hz_locations hl
		,(SELECT
                                        level lvl
                                FROM
                                        dual
                                CONNECT BY level < = 4 ) 
where
        length(hl.address1) > 35
		and address1 like '%Ward, Thuan%'
		
		-- connect by level <5
		-- and address1 LIKE CHR(13)
		-- regexp_like (address1, chr(10))
		
-- The third and fourth floors of the
-- The third and fourth floors of complex
-- complex building of SF South China
-- Transfer Center, No. 1111, Hangzha
-- n 4th Road, Shenzhen Airport, Caow
-- ei Community, Hangcheng Street, Bao'an District