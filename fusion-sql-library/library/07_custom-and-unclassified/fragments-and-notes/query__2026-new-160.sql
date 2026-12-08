-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 160.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Stored procedure invocation error.
Error while trying to prepare and execute the XXOIC.XXOIC_INTERFACE_UTILS_PKG.INITIALIZE_INTERFACE_RUN API.
An error occurred while preparing and executing the XXOIC.XXOIC_INTERFACE_UTILS_PKG.INITIALIZE_INTERFACE_RUN API. Cause: java.sql.SQLException: ORA-20101: Initialization of interface has failed due to an error : ORA-20104: Fetching interface id has failed due to ORA-01403: no data found
ORA-06512: at "XXOIC.XXOIC_INTERFACE_UTILS_PKG", line 172
ORA-06512: at line 1

Check to ensure that the database objects exists(stored procedures,table,view..etc) in the database and the parameters match the signature of the API-like not exceeding the column range or is not NULL or is already existing value.Please examine the error message carefully to determine a resolution. This exception is considered not retriable, likely due to a modelling mistake. To classify it as retriable instead add property nonRetriableErrorCodes with value "-20101" to your deployment descriptor (i.e. weblogic-ra.xml).
ORA-20101: Initialization of interface has failed due to an error : ORA-20104: Fetching interface id has failed due to ORA-01403: no data found
ORA-06512: at "XXOIC.XXOIC_INTERFACE_UTILS_PKG", line 172
ORA-06512: at line 1
Fault Details :
<err:serviceInvocationError xmlns:err="http://xmlns.oracle.com/cloud/generic/service/fault">
  <err:type>Stored procedure invocation error</err:type>
  <err:title>Error while trying to prepare and execute the XXOIC.XXOIC_INTERFACE_UTILS_PKG.INITIALIZE_INTERFACE_RUN API.</err:title>
  <err:detail>An error occurred while preparing and executing the XXOIC.XXOIC_INTERFACE_UTILS_PKG.INITIALIZE_INTERFACE_RUN API. Cause: java.sql.SQLException: ORA-20101: Initialization of interface has failed due to an error : ORA-20104: Fetching interface id has failed due to ORA-01403: no data found
    ORA-06512: at "XXOIC.XXOIC_INTERFACE_UTILS_PKG", line 172
    ORA-06512: at line 1
  </err:detail>
  <err:errorCode>serviceInvocationError</err:errorCode>
  <err:remedialAction>Check to ensure that the database objects exists(stored procedures,table,view..etc) in the database and the parameters match the signature of the API-like not exceeding the column range or is not NULL or is already existing value.Please examine the error message carefully to determine a resolution.</err:remedialAction>
</err:serviceInvocationError>

 <nstrgmpr:P_INTERFACE_CODE>GSI_WORK_ORDER_PRINT_SHIPP_LABEL</nstrgmpr:P_INTERFACE_CODE>
  <nstrgmpr:P_DESCRIPTION>GSI Work Order Print Shipping Label</nstrgmpr:P_DESCRIPTION>
  <nstrgmpr:P_ICS_RUN_ID>-ww9hqw2EfC80H8kzZCLUQ</nstrgmpr:P_ICS_RUN_ID>
</nstrgmpr:InputParameters>