-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : ESS_REQUEST_HISTORY, ESS_REQUEST_PROPERTY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 688.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 
    erh.requestid,
    erh.username,
    -- Derives the Process Name from the last part of the job definition path
    SUBSTR(erh.definition, (INSTR(erh.definition, '/', -1) + 1)) AS process_name,
    -- Retrieves specific report names for BIP jobs if available
    (SELECT value 
     FROM fusion.ess_request_property 
     WHERE requestid = erh.requestid 
     AND name = 'reportName') AS bip_report_name,
    DECODE(erh.state, 
           1, 'Scheduled', 
           2, 'Waiting', 
           4, 'Running', 
           10, 'Error', 
           12, 'Succeeded', 
           erh.state) AS status,
    TO_CHAR(erh.scheduled, 'YYYY-MM-DD HH24:MI:SS') AS scheduled_time
FROM 
    fusion.ess_request_history erh
WHERE 
    1=1
    -- AND erh.state IN (1, 2, 4) -- Uncomment to filter for Active/Scheduled processes
ORDER BY 
    erh.scheduled DESC
 