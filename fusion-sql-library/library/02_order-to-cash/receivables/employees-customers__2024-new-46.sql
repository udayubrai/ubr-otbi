-- ============================================================
-- REPORT  : Employees Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CM_REQUESTS_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :BINDCUTOMERTRXID, :BINDREQUESTID, :BINDTRXNUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 46.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT						  W.IDENTIFICATIONKEY,
                              W.CREATEDDATE,
                              W.TASKNUMBER,
                              W.TASKID ,
                              W.TASKGROUPID ,
                              W.TASKDEFINITIONNAME,
                              W.ROOTTASKID,
                              W.AGGREGATIONTASKID,
                              W.VERSIONREASON,
                              W.ASSIGNEES,
                              W.APPROVERS,
                              W.UPDATEDBY ,
                              W.ACQUIREDBY,
                              W.UPDATEDDATE,
                              W.STATE,
                              W.OUTCOME,
                              W.STAGE,
                              W.PARTICIPANTNAME,
                              W.ASSIGNMENTCONTEXT ,
                    FROM FIN_FUSION_SOAINFRA.WFTASK W
                   WHERE W.IDENTIFICATIONKEY IN (:bindRequestId)
              ORDER BY W.CREATEDDATE DESC
			  
			  
			  SELECT 		cm.REQUEST_ID ,
                            cm.CUSTOMER_TRX_ID,
                            cm.TAX_AMOUNT ,
                            cm.LINE_AMOUNT ,
                            cm.CM_REASON_CODE ,
                            cm.COMMENTS ,
                            cm.STATUS ,
                            cm.APPROVAL_DATE ,
                            cm.TOTAL_AMOUNT ,
                            cm.ORIG_TRX_NUMBER
                   FROM RA_CM_REQUESTS_ALL cm
                 WHERE cm.CUSTOMER_TRX_ID = :bindCutomerTrxID
				 
				 SELECT ai.CUSTOMER_TRX_ID,
                        ai.TRX_NUMBER ,
                        ai.TRX_DATE ,
                        ai.BATCH_ID
              FROM RA_CUSTOMER_TRX_ALL ai
            WHERE ai.TRX_NUMBER= :bindTrxNumber