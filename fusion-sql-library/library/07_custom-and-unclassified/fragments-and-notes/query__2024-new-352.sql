-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_VS_VALUE_SETS, FND_VS_VALUES_B
-- PARAMS  : :P_LASTRUNDATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 352.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 
      FVS.VALUE_SET_CODE  Segment_Name 
     ,FVB.VALUE           Segment_Value 
     ,FVS.DESCRIPTION     Segment_Value_Description 


FROM
      FND_VS_VALUE_SETS	 FVS 
	 ,FND_VS_VALUES_B    FVB
	  
	  
WHERE 
       FVS.VALUE_SET_ID = FVB.VALUE_SET_ID 
 AND   FVS.LAST_UPDATE_DATE <= :P_lastrunDate
 AND (
                  FVS.LAST_UPDATE_DATE IN (:P_lastrunDate )
                OR COALESCE(:P_lastrunDate, NULL) IS NULL )
				
				= a
				in(a,b)