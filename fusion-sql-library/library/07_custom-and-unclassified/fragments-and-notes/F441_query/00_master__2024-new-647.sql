-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_APPLICATION, FND_KF_SEGMENTS_VL, FND_KF_STRUCTURES_VL, FND_VS_VALUE_SETS, FND_VS_VALUES_B, FND_VS_VALUES_TL
-- PARAMS  : :P_USER_RUNDATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 647.sql (last saved 2025-07-28)
-- FAMILY  : F441 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Monitor_Process_Date AS
  (
	  SELECT --MAX(rh.completedtime) 
to_date(to_char(MAX(rh.completedtime),'MM-DD-YYYY HH24:MI:SS'), 'MM-DD-YYYY HH24:MI:SS')AS PROCESSEND,
--to_date('01-01-2018 00:00:00', 'MM-DD-YYYY HH24:MI:SS') from_date,
to_date(to_char(sysdate,'MM-DD-YYYY HH24:MI:SS'), 'MM-DD-YYYY HH24:MI:SS') to_date1
FROM   fusion_ora_ess.request_history_view rh, fusion_ora_ess.request_property_view rp
WHERE  rh.requestid = rp.requestid
AND    rp.name = 'report_url'
and EXECUTABLE_STATUS='SUCCEEDED'
AND    rp.value ='/Custom/Savola Reports/General Ledger/SFC COA Changes Notification Report.xdo')
	  
SELECT
FVS.DESCRIPTION        Segment_Name
  ,FVB.VALUE             Segment_Value
  ,FVT.DESCRIPTION       Segment_Value_Description
  ,FVB.ENABLED_FLAG      ENABLED_FLAG
  ,to_char(FVB.START_DATE_ACTIVE,'dd-mon-yyyy hh.mi.ss AM') START_DATE         
  ,to_char(FVB.END_DATE_ACTIVE,'dd-mon-yyyy hh.mi.ss AM') END_DATE
  ,to_char(FVB.LAST_UPDATE_DATE,'dd-mon-yyyy hh.mi.ss AM') LAST_UPDATE_DATE 
FROM
  FND_VS_VALUE_SETS FVS
  ,FND_VS_VALUES_B FVB
  ,FND_APPLICATION FA
  ,FND_KF_STRUCTURES_VL FKSV
  ,FND_KF_SEGMENTS_VL FKSGV
  ,FND_VS_VALUES_TL FVT
  , MONITOR_PROCESS_DATE MPD
WHERE FVS.VALUE_SET_ID           = FVB.VALUE_SET_ID
AND FVT.VALUE_ID             = FVB.VALUE_ID
AND FVS.MODULE_ID            = FA.MODULE_ID
AND FKSV.APPLICATION_ID      = FA.APPLICATION_ID
AND FVS.VALUE_SET_ID         = FKSGV.DEFAULT_VALUE_SET_ID
AND FKSV.STRUCTURE_ID        = FKSGV.STRUCTURE_ID
AND FA.APPLICATION_SHORT_NAME='GL'
AND FKSV.STRUCTURE_CODE      = 'SFC_COA_STR'
  -- AND TRUNC(FVB.LAST_UPDATE_DATE) = TRUNC(:P_lastrunDate)
  -- AND FVB.LAST_UPDATE_DATE >= :P_lastrunDate
AND FVB.LAST_UPDATE_DATE BETWEEN nvl(:P_User_RunDate,mpd.PROCESSEND) AND SYSDATE
AND FVS.VALIDATION_TYPE = 'INDEP'
AND FKSV.NAME           = 'SFC COA STRUCTURE'
AND FVT.Language        = 'US'
  -- AND FVB.ENABLED_FLAG <> 'Y'
  -- AND FVB.VALUE IN ('20218','20217')
AND FKSV.KEY_FLEXFIELD_CODE = 'GL#'