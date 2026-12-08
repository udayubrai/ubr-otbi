-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 156.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<xpathExpr> $eventPayload/ns1:result/ns0:WoStatusCode='ORA_COMPLETED' </xpathExpr>
<xpathExpr> $eventPayload/ns2:result/ns1:WoStatusCode="ORA_RELEASED" </xpathExpr>

<xpathExpr
xmlns:ns0="http://xmlns.oracle.com/adf/svc/types/"
xmlns:ns1="http://xmlns.oracle.com/apps/scm/commonWorkExecution/workOrders/workOrdersService/" 
xmlns:ns2="http://xmlns.oracle.com/apps/scm/commonWorkExecution/workOrders/workOrdersService/types/">
$eventPayload/ns2:result/ns1:WoStatusCode="ORA_COMPLETED"
</xpathExpr>