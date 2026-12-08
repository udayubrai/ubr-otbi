-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 963.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Table5 as
(
select column3 from table3 T3,table4 T4 where T4=t2 and t3=t4
)





select 

column1
column2
-- ,(select column3 from table3 T3,table4 T4 where T4=t2 and t3=t4) Column3
T5.column3
from 

Table1 T1
Table2 T2
, Table5 T5
-- (select column3,column4,column5 from table3 T3,table4 T4 where T4=t2 and t3=t4) T5


where 

T1=T2
T5=T2
