-- ============================================================
-- REPORT  : Reconciliation (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_APPLICATION, FND_KF_SEGMENTS_VL, FND_KF_STRUCTURES_VL, FND_LOOKUP_VALUES, FND_VS_VALUE_SETS, FND_VS_VALUES_B, FND_VS_VALUES_TL
-- PARAMS  : :P_VALUE_SET
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 24.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : reconciliation
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH LOOKUP_VAL AS
  (
    SELECT
      FND.LOOKUP_CODE
      ,FND.MEANING
      ,FND.LOOKUP_TYPE
    FROM
      FND_LOOKUP_VALUES FND
    WHERE
      1=1
    and FND.LOOKUP_TYPE IN ('SFC_ACCOUNT_VALUE'
                           ,'SFC_COST_CENTER_VALUE'
                           ,'SFC_COM_VALUE')
      -- and FND.LOOKUP_TYPE = 'SFC_ACCOUNT_VALUE'
    AND FND.LANGUAGE='US')
  ,SET_VALUES AS
  (
    SELECT
      FVS.DESCRIPTION Segment_Name
      ,FVB.VALUE Segment_Value
      ,FVT.DESCRIPTION Segment_Value_Description
      ,FVB.ENABLED_FLAG ENABLED_FLAG
      ,to_char(FVB.START_DATE_ACTIVE,'dd-MM-yyyy') START_DATE
      ,to_char(FVB.END_DATE_ACTIVE,'dd-MM-yyyy') END_DATE
      ,to_char(FVB.LAST_UPDATE_DATE,'dd-MM-yyyy') LAST_UPDATE_DATE
      ,to_char(FVB.CREATION_DATE,'dd-MM-yyyy') CREATION_DATE
      ,FVB.SORT_ORDER
      , FVB.SUMMARY_FLAG
      , FVB.FLEX_VALUE_ATTRIBUTE1 Allow_Posting
      , FVB.FLEX_VALUE_ATTRIBUTE2 Allow_Budgeting
      , FVB.FLEX_VALUE_ATTRIBUTE3 Account_Type
      , FVB.FLEX_VALUE_ATTRIBUTE4 Third_Party_Control_Account
      , FVB.FLEX_VALUE_ATTRIBUTE5 Reconcile
      , fvb.FLEX_VALUE_ATTRIBUTE6 Financial_Category
      , fvb.EXTERNAL_DATA_SOURCE
      , FVB.CREATED_BY
      , FVB.LAST_UPDATED_BY
      , FVS.VALUE_SET_CODE
    FROM
      FND_VS_VALUE_SETS FVS
      ,FND_VS_VALUES_B FVB
      ,FND_APPLICATION FA
      ,FND_KF_STRUCTURES_VL FKSV
      ,FND_KF_SEGMENTS_VL FKSGV
      ,FND_VS_VALUES_TL FVT
      -- , MONITOR_PROCESS_DATE MPD
    WHERE
      FVS.VALUE_SET_ID           = FVB.VALUE_SET_ID
    AND FVT.VALUE_ID             = FVB.VALUE_ID
    AND FVS.MODULE_ID            = FA.MODULE_ID
    AND FKSV.APPLICATION_ID      = FA.APPLICATION_ID
    AND FVS.VALUE_SET_ID         = FKSGV.DEFAULT_VALUE_SET_ID
    AND FKSV.STRUCTURE_ID        = FKSGV.STRUCTURE_ID
    AND FA.APPLICATION_SHORT_NAME='GL'
    AND FKSV.STRUCTURE_CODE      = 'SFC_COA_STR'
      -- AND FVB.LAST_UPDATE_DATE BETWEEN nvl(mpd.PROCESSEND,sysdate-1)  AND SYSDATE
    AND FVS.VALIDATION_TYPE     = 'INDEP'
    AND FKSV.NAME               = 'SFC COA STRUCTURE'
    AND FVT.Language            = 'US'
    AND FKSV.KEY_FLEXFIELD_CODE = 'GL#'
    and FVS.VALUE_SET_CODE IN ('SFC_COMPANY'
                              ,'SFC_COSTCENTER'
                              ,'SFC_ACCOUNT')
    -- and FVS.VALUE_SET_CODE IN ('SFC_ACCOUNT')
  )
SELECT
  S_VAL.Segment_Name
  ,S_VAL.Segment_Value
  ,S_VAL.Segment_Value_Description
  ,S_VAL.ENABLED_FLAG
  ,S_VAL.START_DATE
  ,S_VAL.END_DATE
  ,S_VAL.LAST_UPDATE_DATE
  ,S_VAL.CREATION_DATE
  ,S_VAL.SORT_ORDER
  ,S_VAL.SUMMARY_FLAG
  ,S_VAL.Allow_Posting
  ,S_VAL.Allow_Budgeting
  ,S_VAL.Account_Type
  ,
  CASE
  WHEN
    S_VAL.VALUE_SET_CODE='SFC_ACCOUNT'
  THEN
    S_VAL.Third_Party_Control_Account
  ELSE
    null
  END AS Third_Party_Control_Account
  ,
  CASE
  WHEN
    S_VAL.VALUE_SET_CODE='SFC_ACCOUNT'
  THEN
    S_VAL.Reconcile
  ELSE
    null
  END AS Reconcile
  ,
  CASE
  WHEN
    S_VAL.VALUE_SET_CODE='SFC_ACCOUNT'
  THEN
    S_VAL.Financial_Category
  ELSE
    null
  END AS Financial_Category
  ,S_VAL.EXTERNAL_DATA_SOURCE
  ,S_VAL.CREATED_BY
  ,S_VAL.LAST_UPDATED_BY
  ,L_VAL.LOOKUP_CODE
FROM
  SET_VALUES S_VAL
  ,LOOKUP_VAL L_VAL
WHERE
  1=1
  -- S_VAL.Segment_Value!=L_VAL.LOOKUP_CODE
and S_VAL.Segment_Value=L_VAL.LOOKUP_CODE(+)
and L_VAL.LOOKUP_CODE is null
and S_VAL.SUMMARY_FLAG!='Y'
and S_VAL.ENABLED_FLAG!='N'
  -- and S_VAL.Segment_Value='888888'
  -- and S_VAL.Segment_Name='SFC COST CENTER'
AND (
    S_VAL.VALUE_SET_CODE IN (:P_Value_Set)
  OR Coalesce(:P_Value_Set, NULL) IS NULL )
order by
  S_VAL.Segment_Name