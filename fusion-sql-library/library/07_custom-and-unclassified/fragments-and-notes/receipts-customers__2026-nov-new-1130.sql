-- ============================================================
-- REPORT  : Receipts Customers (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1130.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : receipts, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Hi 
Uday Bhaskar Rao Dunna - your are including FGs as well - please include only RSPO ingredients. 591-3132 and 714-5300 are both FGs - so should not show in the report. You have Gross MT for FGs- as you are picking up FGs returned by customers - rather than just PO receipts - please fix this. Looks like you are treating cases as pounds and converting them to metric tons by dividing 72 with 2,204.623 for these customer returns. 
For PO receipts, please make sure to include PO receipt corrections (seems to be missing) and return to vendors ( not return to receiving) to get the correct receipt quantities
for RSPO Site - the site name needs to end with %RSPO - not contain it.
Also looks like you are checking for “RSPO Seggregated” as well instead of just for 'RSPO Segregated'.
Please fix the Item Number parameter to just have Ingredients satisfying the below condition - currently it includes FGs as well 
--------------------------

For %RSPO ---
 for FG 750-1141 - it has 2 RSPO ingredient items -  the calculation is shown below - the palm substance needs to come from IMO(as it is only in IMO) - but the rest needs to come from shipping org -if it has a structure - if not from IMO - the sums for each RSPO ingredient need to be added up - if the ingredient has a shortening category item as its parent - it needs to be multiplied as done for 305-00001 as 9-9015 is of category shortening - but 305-0420 does not have a shortening category item parent - the calculation here is .96* 0.06  + .76982*1*.04  
