-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_APPLICATION, FND_KF_SEGMENTS_VL, FND_KF_STRUCTURES_VL, FND_VS_VALUE_SETS, FND_VS_VALUES_B, FND_VS_VALUES_TL
-- PARAMS  : :P_LASTRUNDATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 492.sql (last saved 2025-07-28)
-- FAMILY  : F441 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 
       FVS.DESCRIPTION         Segment_Name 
      ,FVB.VALUE               Segment_Value 
      ,FVT.DESCRIPTION         Segment_Value_Description
	  

FROM
       FND_VS_VALUE_SETS	   FVS 
	  ,FND_VS_VALUES_B         FVB
	  ,FND_APPLICATION         FA
	  ,FND_KF_STRUCTURES_VL    FKSV
	  ,FND_KF_SEGMENTS_VL      FKSGV
	  ,FND_VS_VALUES_TL		   FVT
	  
	  	  
WHERE 
       FVS.VALUE_SET_ID = FVB.VALUE_SET_ID 
	   AND FVT.VALUE_ID = FVB.VALUE_ID
	   AND FVS.MODULE_ID = FA.MODULE_ID
	   AND FKSV.APPLICATION_ID = FA.APPLICATION_ID
	   AND FVS.VALUE_SET_ID = FKSGV.DEFAULT_VALUE_SET_ID
	   AND FKSV.STRUCTURE_ID = FKSGV.STRUCTURE_ID
	   AND FA.APPLICATION_SHORT_NAME='GL'
	   AND FKSV.STRUCTURE_CODE = 'SN_JP_Ledger'
       -- AND TRUNC(FVB.LAST_UPDATE_DATE) = TRUNC(:P_lastrunDate)
       -- AND FVB.LAST_UPDATE_DATE >= :P_lastrunDate
	   AND FVB.LAST_UPDATE_DATE BETWEEN :P_lastrunDate AND SYSDATE
       AND FVS.VALIDATION_TYPE = 'INDEP'
	   AND FKSV.NAME = 'SN_COA'
	   AND FVT.Language = 'US'
	   -- AND FVB.ENABLED_FLAG <> 'Y'
	   -- AND FVB.VALUE IN ('20218','20217')
	   AND FKSV.KEY_FLEXFIELD_CODE = 'GL#'
	    -- AND upper(fvs.value_set_code) = 'SPARE1 SN_JP_LEDGER'
	   -- AND upper(fvs.value_set_code)= 'ACCOUNT SN_JP_LEDGER'
UNION ALL

SELECT 
       FVS.DESCRIPTION         Segment_Name 
      ,FVB.VALUE               Segment_Value 
      ,FVT.DESCRIPTION         Segment_Value_Description
	  

FROM
       FND_VS_VALUE_SETS	   FVS 
	  ,FND_VS_VALUES_B         FVB
	  ,FND_APPLICATION         FA
	  ,FND_KF_STRUCTURES_VL    FKSV
	  ,FND_KF_SEGMENTS_VL      FKSGV
	  ,FND_VS_VALUES_TL		   FVT
	  
	  	  
WHERE 
       FVS.VALUE_SET_ID = FVB.VALUE_SET_ID 
	   AND FVT.VALUE_ID = FVB.VALUE_ID
	   AND FVS.MODULE_ID = FA.MODULE_ID
	   AND FKSV.APPLICATION_ID = FA.APPLICATION_ID
	   AND FVS.VALUE_SET_ID = FKSGV.DEFAULT_VALUE_SET_ID
	   AND FKSV.STRUCTURE_ID = FKSGV.STRUCTURE_ID
	   AND FA.APPLICATION_SHORT_NAME='GL'
	   AND FKSV.STRUCTURE_CODE = 'SN_JP_Ledger'
       -- AND TRUNC(FVB.LAST_UPDATE_DATE) = TRUNC(:P_lastrunDate)
       -- AND FVB.LAST_UPDATE_DATE >= :P_lastrunDate
	   AND FVB.LAST_UPDATE_DATE BETWEEN :P_lastrunDate AND SYSDATE
       AND FVS.VALIDATION_TYPE = 'INDEP'
	   AND FKSV.NAME = 'SN_COA'
	   AND FVT.Language = 'US'
	   -- AND FVB.ENABLED_FLAG <> 'Y'
	   -- AND FVB.VALUE IN ('20218','20217')
	   AND FKSV.KEY_FLEXFIELD_CODE = 'GL#'
	    -- AND upper(fvs.value_set_code) = 'SPARE1 SN_JP_LEDGER'
	   -- AND upper(fvs.value_set_code)= 'ACCOUNT SN_JP_LEDGER'