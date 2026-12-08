-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_CUST_ACCOUNTS_ROLES, HZ_PARTIES
-- PARAMS  : :FROM_DATE, :TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 257.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 
    AccountDetails.FULL_FRAGMENT_ID,
    ContactPersonParty.PARTY_ID AS CONTACT_PERSON_ID,
    ContactPersonParty.PARTY_NAME,
    ContactPersonParty.PERSON_FIRST_NAME,
    ContactPersonParty.PERSON_LAST_NAME,
    ContactPersonParty.PERSON_NAME_ALT_LANG,
    ContactPersonParty.PERSON_MIDDLE_NAME,
    ContactPersonParty.PERSON_TITLE,
    ContactPersonParty.PERSON_PREVIOUS_LAST_NAME,
    ContactPersonParty.PERSON_DEATH_DATE,
    ContactPersonParty.PERSON_BIRTH_DATE,
    ContactPersonParty.PERSON_MARITAL_STATUS,
    ContactPersonParty.PERSON_GENDER,
    ContactPersonParty.PERSON_MARITAL_STATUS_TYPE,
    ContactPersonParty.PERSON_MARITAL_STATUS_DATE,
    CustomerAccountContact.CUST_ACCOUNT_ID,
    CustomerAccountContact.PRIMARY_FLAG,
    CustomerAccountContact.CONTACT_TYPE,
    CustomerAccountContact.CONTACT_EFFECTIVE_START_DATE,
    CustomerAccountContact.CONTACT_EFFECTIVE_END_DATE,
    CustomerAccountContact.PRIMARY_CONTACT_FLAG
FROM
    HZ_CUST_ACCOUNTS_ROLES CustomerAccountContact,
    HZ_PARTIES ContactPersonParty,
    HZ_CUST_ACCOUNTS AccountDetails
WHERE
    CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
    AND CustomerAccountContact.CUST_ACCOUNT_ID = AccountDetails.CUST_ACCOUNT_ID
    AND CustomerAccountContact.PRIMARY_CONTACT_FLAG = 'Y'
    AND (AccountDetails.STATUS = 'A' OR AccountDetails.STATUS IS NULL)
    AND ContactPersonParty.PARTY_TYPE IN ('PERSON', 'ORGANIZATION')
    AND NVL(CustomerAccountContact.START_DATE, SYSDATE) <= SYSDATE
    AND NVL(CustomerAccountContact.END_DATE, SYSDATE+1) > SYSDATE
    AND CustomerAccountContact.LAST_UPDATE_DATE BETWEEN :FROM_DATE AND :TO_DATE
