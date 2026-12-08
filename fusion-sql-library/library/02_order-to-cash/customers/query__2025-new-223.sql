-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_PARTIES
-- PARAMS  : :P_CUST_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 223@2024-11-04_114541 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  party_name
from
  hz_parties hp
  , hz_cust_accounts hca
WHERE
  1              =1
AND hca.party_id = hp.party_id
-- AND hca.account_number in (:P_CUST_NUMBER)
AND (
    (
      hca.account_number ) IN (:P_CUST_NUMBER)
  OR COALESCE (:P_CUST_NUMBER,NULL) IS NULL )
order by
  1