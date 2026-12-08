-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 159.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 GSI Work Order Print Shipping Label

To pick only Released WO


View Basic Info
Oracle ATP invoke
What do you want to call your endpoint?
InitializeInterfaceRun
What does this endpoint do?
What operation do you want to perform?
Invoke a Stored Procedure

View Basic Info
Oracle ATP invoke
What do you want to call your endpoint?
UpdateInterfaceRunStatus
What does this endpoint do?
What operation do you want to perform?
Invoke a Stored Procedure

Summary
Oracle ATP invoke

Next Steps

Next Steps to be taken
Please ensure stored procedure gets completed by 4 minutes, inorder to avoid time outs.
For use cases involving long running Stored Procedures,Please follow the steps 3 and 4.
Model a wrapper procedure as fire-and-forget.
Invoke the actual procedure from the wrapper.
Selected API
Stored Procedures
Schema
XXOIC
Package
XXOIC_INTERFACE_UTILS_PKG
Procedure
UPDATE_INTERFACE_RUN_STATUS_PROCESSED




<xpathExpr xmlns:ns0="http://xmlns.oracle.com/adf/svc/types/" xmlns:ns1="http://xmlns.oracle.com/apps/scm/commonWorkExecution/workOrders/workOrdersService/"  xmlns:ns2="http://xmlns.oracle.com/apps/scm/commonWorkExecution/workOrders/workOrdersService/types/"> $eventPayload/ns2:result/ns1:WoStatusCode="ORA_RELEASED" </xpathExpr>



<xpathExpr xmlns:ns0="http://xmlns.oracle.com/adf/svc/types/" xmlns:ns1="http://xmlns.oracle.com/apps/scm/commonWorkExecution/workOrders/workOrdersService/"  xmlns:ns2="http://xmlns.oracle.com/apps/scm/commonWorkExecution/workOrders/workOrdersService/types/"> $eventPayload/ns2:result/ns1:WoStatusCode="ORA_COMPLETED" </xpathExpr>


Mapper

"/Custom/Supply Chain Management/Data Model/GSI Printed Shipping Labels DM.xdm"
"Shipping Label.rtf"