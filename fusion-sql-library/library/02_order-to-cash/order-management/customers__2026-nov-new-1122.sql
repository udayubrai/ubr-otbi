-- ============================================================
-- REPORT  : Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, HZ_PARTIES
-- PARAMS  : :P_CALENDAR_YEAR, :P_CUSTOMER_NAME, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1122.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================

select
       :xdo_user_name                         AS USER_name
     , TO_CHAR(sysdate,'mm-dd-yyyy HH:MM:SS') AS Rn_Date
     , nvl (
       (
              SELECT
                     LISTAGG(distinct  CUST_PARTY.PARTY_NAME  , ',') WITHIN GROUP (ORDER BY  CUST_PARTY.PARTY_NAME  )
              FROM    HZ_PARTIES          CUST_PARTY
              where  1 =1
              AND     CUST_PARTY.PARTY_NAME  in (:P_CUSTOMER_NAME)) , 'All') AS  CUST_NAME 
     , nvl(
       (
              SELECT
                     LISTAGG(distinct TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') , ',') WITHIN GROUP (ORDER BY TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') )
              FROM   DOO_FULFILL_LINES_ALL
              where  1 = 1
              and    TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') in (:P_CALENDAR_YEAR)),'All') AS CALENDAR_YEAR
   
from   Dual