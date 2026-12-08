-- ============================================================
-- REPORT  : Employees Shipments (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F, PER_PERSONS, PO_DISTRIBUTIONS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 595.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : employees, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
     , per_name2.display_name "Requester"
FROM   po_distributions_all   pda
     , per_all_people_f       ppf2
     , per_persons            per2
     , per_person_names_f     per_name2
WHERE  1=1AND pda.deliver_to_person_id = ppf2.person_id
AND    TRUNC(sysdate) between nvl(ppf2.effective_start_date, sysdate - 1) AND nvl(ppf2.effective_end_date, sysdate + 1)
AND    ppf2.person_id      = per2.person_id
AND    per2.person_id      = per_name2.person_id
AND    per_name2.name_type = 'GLOBAL'