-- ============================================================
-- REPORT  : Query (bursting-and-delivery)
-- MODULE  : 07_custom-and-unclassified / bursting-and-delivery
-- TABLES  : FND_APPLICATION, FND_KF_SEGMENTS_VL, FND_KF_STRUCTURES_VL, FND_LOOKUP_VALUES_VL, FND_VS_VALUES_B, FND_VS_VALUES_TL
-- PARAMS  : :P_LASTRUNDATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 481.sql (last saved 2025-07-28)
-- FAMILY  : F438 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  Segment_Name   AS KEY      --Split by
  , 'COA_Report' AS TEMPLATE --catalog
  , 'en-US' LOCALE           --English(es)
  , 'CSV' OUTPUT_FORMAT      --PDF,HTML,CSV,RTF,EXCEL
  , 'EMAIL' DEL_CHANNEL      --EMAIL/FAX/FTP/FILE/SFTP/PRINT/WEBDEV
  , 'COA_Data' OUTPUT_NAME   --Output Name
  ,  (select description from
  fnd_lookup_values_vl
  where upper(lookup_type) ='EMAIL_COUPA') PARAMETER1
  ,'user@example.com' PARAMETER3
  ,'COA_DETAILS'PARAMETER4
  ,'HI TEAM'PARAMETER5
  , 'TRUE' PARAMETER6
  , 'Reply-To' Paramater7
FROM
  (
    SELECT
      FVS.VALUE_SET_CODE Segment_Name
      ,FVB.VALUE Segment_Value
      ,FVT.DESCRIPTION Segment_Value_Description
    FROM
      FND_VS_VALUE_SETS FVS
      ,FND_VS_VALUES_B FVB
      ,FND_APPLICATION FA
      ,FND_KF_STRUCTURES_VL FKSV
      ,FND_KF_SEGMENTS_VL FKSGV
      ,FND_VS_VALUES_TL FVT
    WHERE
      FVS.VALUE_SET_ID           = FVB.VALUE_SET_ID
    AND FVT.VALUE_ID             = FVB.VALUE_ID
    AND FVS.MODULE_ID            = FA.MODULE_ID
    AND FKSV.APPLICATION_ID      = FA.APPLICATION_ID
    AND FVS.VALUE_SET_ID         = FKSGV.DEFAULT_VALUE_SET_ID
    AND FKSV.STRUCTURE_ID        = FKSGV.STRUCTURE_ID
    AND FA.APPLICATION_SHORT_NAME='GL'
    AND FKSV.STRUCTURE_CODE      = 'SN_JP_Ledger'
    AND FVB.LAST_UPDATE_DATE >= :P_lastrunDate
    AND FVS.VALIDATION_TYPE      = 'INDEP'
    AND FKSV.NAME                = 'SN_COA'
    AND FVT.Language             = 'US'
	AND FVB.ENABLED_FLAG         = 'Y'
    AND FKSV.KEY_FLEXFIELD_CODE  = 'GL#'
    -- AND upper(fvs.value_set_code) = 'SPARE1 SN_JP_LEDGER'
    -- AND upper(fvs.value_set_code)= 'ACCOUNT SN_JP_LEDGER'
  )