-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :P_FROM_SHIP_DATE, :P_TO_SHIP_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 13.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
AND
(
  (
    TRUNC(DFLA.SCHEDULE_SHIP_DATE) between NVL(:P_From_Ship_Date,DFLA.SCHEDULE_SHIP_DATE)
    and
    NVL(:P_To_Ship_Date,DFLA.SCHEDULE_SHIP_DATE)
  )
  OR
  (
    :P_From_Ship_Date IS NULL
    AND
    :P_To_Ship_Date IS NULL
    and
    DFLA.SCHEDULE_SHIP_DATE is null
    or
    DFLA.SCHEDULE_SHIP_DATE is not null
  )
  OR
  (
    :P_From_Ship_Date IS NULL
    AND
    DFLA.SCHEDULE_SHIP_DATE <:P_To_Ship_Date
  )
  OR
  (
    :P_To_Ship_Date IS NULL
    AND
    DFLA.SCHEDULE_SHIP_DATE >= :P_From_Ship_Date
  )
)