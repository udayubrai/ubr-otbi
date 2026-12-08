-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : ZMM_SR_PATTERN_DTLS, ZMM_SR_PATTERNS_VL, ZMM_SR_SCHEDULE_PATTERNS, ZMM_SR_SCHEDULES_VL, ZMM_SR_SHIFTS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 254@2025-01-07_213854 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ZSHIFT.SHIFT_NAME
  ,ZSCHEDULE.SCHEDULE_ID
  ,ZSCHEDULE.SCHEDULE_NAME
  ,ZSHIFT.DURATION_MS_NUM
  ,round((ZSHIFT.DURATION_MS_NUM/3600000),2) WORKING_DAYS
FROM
  ZMM_SR_SCHEDULES_vl ZSCHEDULE
  ,ZMM_SR_SCHEDULE_PATTERNS ZSCHEDULE_P
  ,ZMM_SR_SHIFTS_vl ZSHIFT
  ,ZMM_SR_PATTERNS_VL ZPATTERN
  ,ZMM_SR_PATTERN_DTLS ZPATTERN_D
WHERE
  1                           =1
AND ZSCHEDULE.SCHEDULE_ID     =ZSCHEDULE_P.SCHEDULE_ID
And ZSCHEDULE_P.PATTERN_ID    =ZPATTERN.PATTERN_ID
And ZPATTERN.PATTERN_ID       =ZPATTERN_D.PATTERN_ID
AND ZPATTERN_D.CHILD_SHIFT_ID = ZSHIFT.SHIFT_ID
AND ZSHIFT.SHIFT_NAME        LIKE '%Shift 1%'

90