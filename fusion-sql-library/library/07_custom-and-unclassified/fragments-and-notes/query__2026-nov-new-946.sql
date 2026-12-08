-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 946.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
1)	Need Line level start date and end date columns added. 
2)    After checking with Ryan - Need new search parameter called Status  with values 'BPAs with Open Quantities' ,  'Active BPAs',  
      'All' with default value of 'BPAs with Open Quantities'.  
      'BPAs with Open Quantities' means uncanceled BPAs with quantity open at the header level (if DFF specified) 
      or if not DFF not specified - BPAs with lines with open quantity at the line level.  
      'Active BPAs' should only include unexpired BPAs and BPA lines (based on dates) and BPAs with Open quantities. 
       All should include all BPAs (including canceled ones). I can update design document accordingly.
 

3)  Need Line number to have header number concatenated with line number
4)  Agreement quantity in item primary UOM, released quantity needs to have value. Open quantity in Item Primary UOM is wrong.
5)  Need % Remaining Line Agreement Quantity field added. Need search Parameter added for it as well.
6)  Header level Open Quantity should calculate the value if DFF is blank.

7)  % Remaining Agreement Quantity is showing 0 when it should be 100% - needs to calculate the value if the DFF field is blank
8)  Search by %Remaining Agreement Quantity and % Remaining Agreement Amount should bring back rows with blank values as well
9)	Need price formatted to 4 digits
10) Line level Open quantities have negative values which is wrong - for example for BPA 10698 in test