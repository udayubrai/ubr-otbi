-- ============================================================
-- REPORT  : Employees (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : ZMM_SR_PATTERN_DTLS, ZMM_SR_PATTERNS_B, ZMM_SR_PATTERNS_VL, ZMM_SR_SCHEDULE_DTLS, ZMM_SR_SHIFTS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/Work Schedules query.sql@2024-10-29_204119 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Data in the Work Schedules, Work Patterns, and Work Shifts pages is pulled from the following tables:

ZMM_SR_SCHEDULES_B
ZMM_SR_SCHEDULES_TL
ZMM_SR_SCHEDULE_DTLS
ZMM_SR_SHIFTS_B
ZMM_SR_SHIFTS_TL
ZMM_SR_SHIFT_DTLS
ZMM_SR_PATTERNS_B
ZMM_SR_PATTERNS_TL
ZMM_SR_PATTERN_DTLS
ZMM_SR_SCHEDULE_PATTERNS
PER_SCHEDULE_ASSIGNMENTS
PER_SCHEDULE_EXCEPTIONS
PER_SCHEDULE_ELIGIBILITY

select * from ZMM_SR_SCHEDULES_vl where schedule_name='Combe Rantoul-Manufacturing'
select * from ZMM_SR_SCHEDULE_DTLS-- where schedule_name='Combe Rantoul-Manufacturing'
select * from ZMM_SR_SHIFTS_vl where Shift_name = 'COMBE USMFG001 Shift 1'
select * from ZMM_SR_PATTERNS_VL where pattern_name='Combe 001 Pattern'
select * from ZMM_SR_PATTERNS_B, ZMM_SR_PATTERN_DTLS, ZMM_SR_SHIFTS_vl where ZMM_SR_PATTERNS_B.PATTERN_ID=ZMM_SR_PATTERN_DTLS.PATTERN_ID AND ZMM_SR_PATTERN_DTLS.CHILD_SHIFT_ID = ZMM_SR_SHIFTS_vl.SHIFT_ID