-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : ESS_REQUEST_HISTORY, FND_APPLICATION, FND_KF_SEGMENTS_VL, FND_KF_STRUCTURES_VL, FND_VS_VALUE_SETS, FND_VS_VALUES_B, FND_VS_VALUES_TL
-- PARAMS  : :P_USER_RUNDATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : COA.sql (last saved 2025-07-28)
-- FAMILY  : F439 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Monitor_Process_Date AS
  (
    SELECT
      PROCESSEND
	  ,PROCESSSTART
      , DEFINITION
    FROM
      (
        SELECT
          PROCESSEND
		  ,PROCESSSTART
          ,ROW_NUMBER() OVER
                             (
                               PARTITION BY DEFINITION
                               ORDER BY PROCESSEND DESC
                             )
          AS ROW_NUM
          ,DEFINITION
		  
        FROM
          ESS_REQUEST_HISTORY
        WHERE
          1                   =1
        AND UPPER(DEFINITION) LIKE '%CUSTOM/CUSTOM/XXSN_INTEGRATION_REPORTS/XXSNORACLETOMBICOAREPORT%'
        AND EXECUTABLE_STATUS = 'SUCCEEDED' )
    WHERE
      ROW_NUM=1 )
SELECT
  FVS.DESCRIPTION        Segment_Name
  ,FVB.VALUE             Segment_Value
  ,FVT.DESCRIPTION       Segment_Value_Description
  ,FVB.ENABLED_FLAG      ENABLED_FLAG
  ,to_char(FVB.START_DATE_ACTIVE,'dd-mon-yyyy hh.mi.ss AM') START_DATE         
  ,to_char(FVB.END_DATE_ACTIVE,'dd-mon-yyyy hh.mi.ss AM') END_DATE
  ,to_char(FVB.LAST_UPDATE_DATE,'dd-mon-yyyy hh.mi.ss AM') LAST_UPDATE_DATE
  
  
  --, mpd.PROCESSEND
FROM
  FND_VS_VALUE_SETS FVS
  ,FND_VS_VALUES_B FVB
  ,FND_APPLICATION FA
  ,FND_KF_STRUCTURES_VL FKSV
  ,FND_KF_SEGMENTS_VL FKSGV
  ,FND_VS_VALUES_TL FVT
  , MONITOR_PROCESS_DATE MPD
WHERE
  FVS.VALUE_SET_ID           = FVB.VALUE_SET_ID
AND FVT.VALUE_ID             = FVB.VALUE_ID
AND FVS.MODULE_ID            = FA.MODULE_ID
AND FKSV.APPLICATION_ID      = FA.APPLICATION_ID
AND FVS.VALUE_SET_ID         = FKSGV.DEFAULT_VALUE_SET_ID
AND FKSV.STRUCTURE_ID        = FKSGV.STRUCTURE_ID
AND FA.APPLICATION_SHORT_NAME='GL'
AND FKSV.STRUCTURE_CODE      = 'SN_JP_Ledger'
  -- AND TRUNC(FVB.LAST_UPDATE_DATE) = TRUNC(:P_lastrunDate)
  -- AND FVB.LAST_UPDATE_DATE >= :P_lastrunDate
AND FVB.LAST_UPDATE_DATE BETWEEN nvl(:P_User_RunDate,mpd.PROCESSEND)
AND SYSDATE
AND FVS.VALIDATION_TYPE = 'INDEP'
AND FKSV.NAME           = 'SN_COA'
AND FVT.Language        = 'US'
  -- AND FVB.ENABLED_FLAG <> 'Y'
  -- AND FVB.VALUE IN ('20218','20217')
AND FKSV.KEY_FLEXFIELD_CODE = 'GL#'
-- AND upper(fvs.value_set_code) = 'SPARE1 SN_JP_LEDGER'
-- AND upper(fvs.value_set_code)= 'ACCOUNT SN_JP_LEDGER'

UNION ALL

SELECT
  'NO DATA' Segment_Name
  ,'NO DATA' Segment_Value
  ,'NO DATA' Segment_Value_Description
  ,'NO DATA' ENABLED_FLAG
  , NULL START_DATE
  ,NULL  END_DATE
  ,NULL  LAST_UPDATE_DATE
--  , null PROCESSEND
from
  DUAL
where
  1=1
and not EXISTS
  (
    SELECT
      1
    FROM
      FND_VS_VALUE_SETS FVS
      ,FND_VS_VALUES_B FVB
      ,FND_APPLICATION FA
      ,FND_KF_STRUCTURES_VL FKSV
      ,FND_KF_SEGMENTS_VL FKSGV
      ,FND_VS_VALUES_TL FVT
      , MONITOR_PROCESS_DATE MPD
    WHERE
      FVS.VALUE_SET_ID            = FVB.VALUE_SET_ID
    AND FVT.VALUE_ID              = FVB.VALUE_ID
    AND FVS.MODULE_ID             = FA.MODULE_ID
    AND FKSV.APPLICATION_ID       = FA.APPLICATION_ID
    AND FVS.VALUE_SET_ID          = FKSGV.DEFAULT_VALUE_SET_ID
    AND FKSV.STRUCTURE_ID         = FKSGV.STRUCTURE_ID
    AND FA.APPLICATION_SHORT_NAME = 'GL'
    AND FKSV.STRUCTURE_CODE       = 'SN_JP_Ledger'
      -- AND TRUNC(FVB.LAST_UPDATE_DATE) = TRUNC(:P_lastrunDate)
      -- AND FVB.LAST_UPDATE_DATE >= :P_lastrunDate
    -- AND FVB.LAST_UPDATE_DATE BETWEEN nvl(:P_lastrunDate,mpd.PROCESSEND)
    -- AND SYSDATE
	AND FVB.LAST_UPDATE_DATE BETWEEN nvl(:P_User_RunDate,mpd.PROCESSEND)
    AND SYSDATE
    AND FVS.VALIDATION_TYPE = 'INDEP'
    AND FKSV.NAME           = 'SN_COA'
    AND FVT.Language        = 'US'
      -- AND FVB.ENABLED_FLAG <> 'Y'
      -- AND FVB.VALUE IN ('20218','20217')
    AND FKSV.KEY_FLEXFIELD_CODE = 'GL#'
    -- AND upper(fvs.value_set_code) = 'SPARE1 SN_JP_LEDGER'
    -- AND upper(fvs.value_set_code)= 'ACCOUNT SN_JP_LEDGER'
  )