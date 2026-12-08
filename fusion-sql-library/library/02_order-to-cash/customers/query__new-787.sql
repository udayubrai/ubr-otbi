-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_ORG_CONTACTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 787.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* Person source ref
if -Party_number then
  Party_number
else
  null
  case whe */
    select
      ORIG_SYSTEM_REFERENCE
    , SUBSTR(ORIG_SYSTEM_REFERENCE,-instr(REVERSE(ORIG_SYSTEM_REFERENCE),'-',1)) revins
	, case when SUBSTR(ORIG_SYSTEM_REFERENCE,-instr(REVERSE(ORIG_SYSTEM_REFERENCE),'-',1)) = CONCAT('-',Party_number)
then Party_number else Null
end	casetest
    from
      HZ_ORG_CONTACTS
    where
      ORIG_SYSTEM_REFERENCE= '37097-PartyRel-82088'