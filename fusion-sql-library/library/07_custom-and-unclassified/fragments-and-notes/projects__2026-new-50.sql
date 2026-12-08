-- ============================================================
-- REPORT  : Projects (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 50.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
CASE 
    WHEN DAYOFMONTH("GL Accounting Date"."Accounting Date") <= 15 THEN 
        CAST("GL Accounting Date"."Accounting Date" AS DATE) - DAYOFMONTH("GL Accounting Date"."Accounting Date") + 1
    ELSE 
        CAST("GL Accounting Date"."Accounting Date" AS DATE) - DAYOFMONTH("GL Accounting Date"."Accounting Date") + 16
END


CASE 
    WHEN DAYOFMONTH("GL Accounting Date"."Accounting Date") <= 15 THEN 
        "GL Accounting Date Fiscal Calendar"."Accounting Period"||'-1st Half'
    ELSE 
   "GL Accounting Date Fiscal Calendar"."Accounting Period"||'-2nd Half'
END

Uday Rao is inviting you to a scheduled Zoom meeting.

Topic: My Meeting
Time: Aug 22, 2025 03:00 PM Universal Time UTC
Join Zoom Meeting
https://us04web.zoom.us/j/79904751806?pwd=<REDACTED>

Meeting ID: 799 0475 1806
Passcode: <REDACTED>

/shared/Custom/Automus Custom Reports/Projects

101261991117
