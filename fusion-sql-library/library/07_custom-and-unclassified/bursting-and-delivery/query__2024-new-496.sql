-- ============================================================
-- REPORT  : Query (bursting-and-delivery)
-- MODULE  : 07_custom-and-unclassified / bursting-and-delivery
-- TABLES  : ESS_REQUEST_HISTORY, FND_APPLICATION, FND_KF_SEGMENTS_VL, FND_KF_STRUCTURES_VL, FND_VS_VALUE_SETS, FND_VS_VALUES_B, FND_VS_VALUES_TL
-- PARAMS  : :P_LASTRUNDATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 496.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Monitor_Process_Date AS
  (
    SELECT
      PROCESSEND
      , DEFINITION
    FROM
      (
        SELECT
          PROCESSEND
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
select
  Segment_Name                           AS KEY           --Split by
  , 'COA_Report'                         AS TEMPLATE      --catalog
  , 'en-US'                              AS LOCALE        --English(es)
  , 'CSV'                                AS OUTPUT_FORMAT --PDF,HTML,CSV,RTF,EXCEL
  , 'FTP'                                AS DEL_CHANNEL   --EMAIL/FAX/FTP/FILE/SFTP/PRINT/WEBDEV
  , 'COA_Data'||' '||'.csv'              AS OUTPUT_NAME   --Output Name
  , 'FTP_OIC_INTEGRATION'                AS PARAMETER1
  , NULL                                 AS PARAMETER2
  , NULL                                 AS PARAMETER3
  ,'/home/users/Svc_OIC_Integration/COA' AS PARAMETER4
  , 'COA_Data'||' '||'.csv'              AS PARAMETER5
  , 'TRUE'                               AS PARAMETER6
  , 'NULL'                               AS PARAMETER7
FROM
  (
    SELECT
      FVS.DESCRIPTION Segment_Name
      ,FVB.VALUE Segment_Value
      ,FVT.DESCRIPTION Segment_Value_Description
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
    AND FVB.LAST_UPDATE_DATE BETWEEN nvl(:P_lastrunDate,mpd.PROCESSEND) AND SYSDATE
    AND FVS.VALIDATION_TYPE     = 'INDEP'
    AND FKSV.NAME               = 'SN_COA'
    AND FVT.Language            = 'US'
    AND FKSV.KEY_FLEXFIELD_CODE = 'GL#'
    
    UNION ALL
    
    SELECT
      'NO DATA' Segment_Name
      ,'NO DATA' Segment_Value
      ,'NO DATA' Segment_Value_Description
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
          FVS.VALUE_SET_ID           = FVB.VALUE_SET_ID
        AND FVT.VALUE_ID             = FVB.VALUE_ID
        AND FVS.MODULE_ID            = FA.MODULE_ID
        AND FKSV.APPLICATION_ID      = FA.APPLICATION_ID
        AND FVS.VALUE_SET_ID         = FKSGV.DEFAULT_VALUE_SET_ID
        AND FKSV.STRUCTURE_ID        = FKSGV.STRUCTURE_ID
        AND FA.APPLICATION_SHORT_NAME='GL'
        AND FKSV.STRUCTURE_CODE      = 'SN_JP_Ledger'
          -- AND TRUNC(FVB.LAST_UPDATE_DATE) = TRUNC(:P_lastrunDate)
          -- AND FVB.LAST_UPDATE_DATE    >= :P_lastrunDate
        AND FVB.LAST_UPDATE_DATE BETWEEN nvl(:P_lastrunDate,mpd.PROCESSEND) AND SYSDATE
        AND FVS.VALIDATION_TYPE     = 'INDEP'
        AND FKSV.NAME               = 'SN_COA'
        AND FVT.Language            = 'US'
        AND FKSV.KEY_FLEXFIELD_CODE = 'GL#' ) )