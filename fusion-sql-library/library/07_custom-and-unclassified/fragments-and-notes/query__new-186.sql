-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_DF_SEGMENTS_VL
-- PARAMS  : :FROM_DATE, :P_SEGMENT_CODE, :P_TABLE, :TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 186.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  fds.application_id
, FDS.DESCRIPTIVE_FLEXFIELD_CODE
, FDS.CONTEXT_CODE
, FDS.segment_code
, FDS.NAME
, replace(replace(FDS.description,chr(13)),chr(10)) description
, fds.prompt
, fds.short_prompt
, FDS.COLUMN_NAME
, FDS.sequence_number
, FDS.ENABLED_FLAG
, FDS.REquired_flag
, to_char(FDS.CREATION_DATE,'YYYY-MM-DD HH24:MI:SS') creation_date
, fds.created_by
, to_char(FDS.LAST_UPDATE_DATE ,'YYYY-MM-DD HH24:MI:SS') LAST_UPDATE_DATE
, fds.last_updated_by
, to_number(to_char(sysdate,'YYYYMMDDHH24MISS')) extract_date_time
, fds.application_id               ||
  '~'                              ||
    FDS.DESCRIPTIVE_FLEXFIELD_CODE ||
  '~'                              ||
    FDS.CONTEXT_CODE               ||
  '~'                              ||
    FDS.COLUMN_NAME Integration_id
FROM
  FND_DF_SEGMENTS_VL FDS
where
  1 =1
  -- and FDS.ENABLED_FLAG               ='Y'
  -- and FDS.DESCRIPTIVE_FLEXFIELD_CODE = 'EGO_ITEM_EFF'
  and
  (
    FDS.LAST_UPDATE_DATE between :From_Date and
    (
      :To_Date+1
    )
    or FDS.LAST_UPDATE_DATE between :From_Date and
    (
      :To_Date +1
    )
  )
AND
  (
    :P_segment_code IS NULL
    OR
    (
      UPPER( segment_code) LIKE UPPER('%' ||
        :P_segment_code                    ||
      '%')
    )
  )
  AND
  (
    :P_Table IS NULL
    OR
    (
      UPPER( FDS.DESCRIPTIVE_FLEXFIELD_CODE) LIKE UPPER('%' ||
        :P_Table                    ||
      '%')
    )
  )
order by
  fds.application_id
, FDS.DESCRIPTIVE_FLEXFIELD_CODE
, FDS.CONTEXT_CODE
, FDS.sequence_number