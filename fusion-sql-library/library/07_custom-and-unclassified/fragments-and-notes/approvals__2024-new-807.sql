-- ============================================================
-- REPORT  : Approvals (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :P_START_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 807.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : approvals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct
  qs.ip_event_id
  ,qsr.user_sequence
  , qsr.ip_specification_id
  , NVL2(to_char(QSR.RESULT_VALUE_NUM),to_char(QSR.RESULT_VALUE_NUM),QSR.RESULT_VALUE_CHAR)AS result_value_num
  , qsr.result_value_char
  , qcb.characteristic_code
  , qct.name characteristic_name
  , qis.minimum_value
  , qis.maximum_value
  , qis.target_value
  -- qsr.result_value_num,
  -- ,qs.sample_id
from
  qa_samples qs
  , qa_sample_results qsr
  , qa_characteristics_b qcb
  , qa_characteristics_tl qct
  , qa_ip_specifications qis
where
  qs.ip_event_id          = qsr.ip_event_id
and qs.sample_id          = qsr.sample_id
and qsr.characteristic_id = qcb.characteristic_id
and qcb.characteristic_id = qct.characteristic_id
and qct.language          = 'US'
and QCT.NAME not in ('Conditional Approval'
                    ,'Meet Spec'||''''||'s')
and qsr.ip_specification_id = qis.ip_specification_id
and (trunc(QSR.INSPECTION_DATE)=:p_start_date or :p_start_date is null)
  -- AND qsr.INSPECTION_DATE  BETWEEN NVL(:p_start_date,qsr.INSPECTION_DATE ) AND NVL(:p_end_date,qsr.INSPECTION_DATE)
order by
  qsr.user_sequence