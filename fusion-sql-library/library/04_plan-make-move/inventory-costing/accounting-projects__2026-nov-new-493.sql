-- ============================================================
-- REPORT  : Accounting Projects (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_SERIAL_NUMBERS, INV_SERIAL_NUMBERS_TEMP, INV_UNIT_TRANSACTIONS
-- PARAMS  : :INVENTORY_ITEM_ID, :L_PARENT_SER_TXN_TEMP_ID, :LS_SER_TXN_ID, :PARENT_ITEM_ID, :PARENT_TXN_TEMP_ID, :TRANSACTION_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 493.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : accounting, projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* SELECT *
FROM all_procedures
WHERE object_name = 'INV_MO_PICK_SLIP'
ORDER BY procedure_name */
PACKAGE INV_MO_PICK_SLIP AUTHID CURRENT_USER AS
/*$Header: fusionapps/scm/inv/db/plsql/inv_mo_pick_slip.pkh /st_fusionapps_pt-v2mib/10 2025/03/04 21:33:43 mkhadari Exp $*/
P_ORG_ID NUMBER;
P_ITEM_FLEXNUM NUMBER;
P_DEST_LOCATOR_ID NUMBER;
P_SOURCE_LOCATOR_ID NUMBER;
P_REQUESTED_BY NUMBER;
P_SET_OF_BOOKS_ID NUMBER;
P_MOVE_ORDER_TYPE NUMBER;
P_PICK_SLIP_GROUP_RULE_ID NUMBER;
P_CONC_REQUEST_ID NUMBER;
P_CUSTOMER_ID NUMBER;
P_PICK_SLIP_NUMBER_LOW NUMBER;
P_PICK_SLIP_NUMBER_HIGH NUMBER;
P_DATE_REQD_HI DATE;
P_DATE_REQD_LO DATE;
P_SOURCE_SUBINV VARCHAR2(10 CHAR);
P_DEST_SUBINV VARCHAR2(10 CHAR);
CP_DATE_REQD_LO VARCHAR2(20 CHAR);
CP_DATE_REQD_HI VARCHAR2(20 CHAR);
P_SALES_ORDER_LOW VARCHAR2(150 CHAR);
P_SALES_ORDER_HIGH VARCHAR2(150 CHAR);
P_PICK_SLIP_GROUP_RULE_NAME VARCHAR2(30 CHAR);
P_FREIGHT_CODE VARCHAR2(30 CHAR);
P_MOVE_ORDER_LOW VARCHAR2(30 CHAR);
P_MOVE_ORDER_HIGH VARCHAR2(30 CHAR);
P_REQUESTED_BY_NAME VARCHAR2(50 CHAR);
P_CUSTOMER_NAME VARCHAR2(50 CHAR);
P_MOVE_ORDER_TYPE_MEANING VARCHAR2(80 CHAR);
P_PRINT_OPTION_MEANING VARCHAR2(80 CHAR);
P_ORG_NAME VARCHAR2(240 CHAR);
P_FROM_MMT VARCHAR2(1000 CHAR);
P_FROM_MMTT VARCHAR2(1000 CHAR);
P_FROM_MTRL VARCHAR2(1000 CHAR);
P_SOURCE_LOCATOR VARCHAR2(2000 CHAR);
P_DEST_LOCATOR VARCHAR2(2000 CHAR);
P_ALLOCATE_MOVE_ORDER VARCHAR2(32767 CHAR);
P_PRINT_OPTION VARCHAR2(32767 CHAR);
P_ALLOCATE_MOVE_ORDER_MEANING VARCHAR2(32767 CHAR);
P_PLAN_TASKS_MEANING VARCHAR2(32767 CHAR);
P_USERNAME VARCHAR2(100 CHAR);
P_WMS_INSTALL VARCHAR2(1) := 'N';
P_WHERE_MMT VARCHAR2(2000) := '1=1';
P_WHERE_MMTT VARCHAR2(2000) := '1=1';
P_WHERE_MTRL VARCHAR2(2000) := '1=1';
P_PJC_PROJECT_ID NUMBER(18,0);
P_PJC_TASK_ID NUMBER(18,0);
P_SORT_BY VARCHAR2(100 CHAR);
P_PJC_PROJECT_NUMBER VARCHAR2(25 CHAR);
P_PJC_TASK_NUMBER VARCHAR2(100 CHAR);
P_ITEM_FLEXSQL VARCHAR2(1000):= '(msi.segment1  || ''
'' || msi.segment2  || ''
'' || msi.segment3  || ''
'' ||   

msi.segment4  || ''
'' || msi.segment5  || ''
'' || msi.segment6  || ''
'' || msi.segment7  || ''
'' ||   

msi.segment8  || ''
'' || msi.segment9  || ''
'' || msi.segment10 || ''
'' || msi.segment11 || ''
'' ||   

msi.segment12 || ''
'' || msi.segment13 || ''
'' )';
P_TO_ACCOUNT_FLEXSQL VARCHAR2(1000):= 'gcc.segment1|| ''
'' || gcc.segment2|| ''
'' || gcc.segment3|| ''
'' ||   

gcc.segment4|| ''
'' || gcc.segment5|| ''
'' || gcc.segment6|| ''
'' || gcc.segment7|| ''
'' || gcc.segment8|| ''
'' ||   

gcc.segment9|| ''
'' || gcc.segment10|| ''
'' || gcc.segment11|| ''
'' || gcc.segment12|| ''
'' ||   

gcc.segment13|| ''
'' || gcc.segment14|| ''
'' || gcc.segment15|| ''
'' || gcc.segment16|| ''
'' ||   

gcc.segment17|| ''
'' || gcc.segment18|| ''
'' || gcc.segment19|| ''
'' || gcc.segment20|| ''
'' ||   

gcc.segment21|| ''
'' || gcc.segment22|| ''
'' || gcc.segment23|| ''
'' || gcc.segment24|| ''
'' ||   

gcc.segment25|| ''
'' || gcc.segment26|| ''
'' || gcc.segment27|| ''
'' || gcc.segment28|| ''
'' ||   

gcc.segment29|| ''
'' || gcc.segment30';
P_SER_PARENT_S_FROM VARCHAR2(3000):= '

SELECT       

lag(msn.serial_number,1) over(ORDER BY LENGTH(msn.serial_number),   msn.serial_number) prev_serial,       

msn.serial_number serial_number,       

lead(msn.serial_number,1) over(ORDER BY LENGTH(msn.serial_number),   msn.serial_number) next_serial

FROM       

inv_serial_numbers_temp msnt,       

inv_serial_numbers msn

WHERE      

msnt.transaction_temp_id  = :parent_txn_temp_id

AND  msn.inventory_item_id     = :parent_item_id

AND  LENGTH(msn.serial_number) = LENGTH(msnt.fm_serial_number)

AND  msn.serial_number BETWEEN msnt.fm_serial_number AND msnt.to_serial_number';
P_SER_CHILD_S_FROM VARCHAR2(3000):= '

SELECT        

lag(serial_number,1) over(ORDER BY LENGTH(serial_number), serial_number) prev_serial,        

serial_number,        

lead(serial_number,1) over(ORDER BY LENGTH(serial_number), serial_number) next_serial

FROM    inv_unit_transactions

WHERE   transaction_id = :transaction_id         

AND     receipt_issue_type = 2

UNION ALL

SELECT        

lag(msn.serial_number,1) over(ORDER BY LENGTH(msn.serial_number), msn.serial_number) prev_serial,        

msn.serial_number serial_number,        

lead(serial_number,1) over(ORDER BY LENGTH(serial_number), serial_number) next_serial

FROM    inv_serial_numbers_temp msnt,        

inv_serial_numbers msn

WHERE   msnt.transaction_temp_id  = :transaction_id

AND    msn.inventory_item_id     = :inventory_item_id

AND    LENGTH(msn.serial_number) = LENGTH(msnt.fm_serial_number)

AND    msn.serial_number BETWEEN msnt.fm_serial_number AND msnt.to_serial_number';
P_SER_PARENT_LS_FROM VARCHAR2(3000):= '

SELECT      

lag(msn.serial_number,1) over(ORDER BY LENGTH(msn.serial_number),   msn.serial_number) prev_serial,      

msn.serial_number serial_number,      

lead(msn.serial_number,1) over(ORDER BY LENGTH(msn.serial_number),   msn.serial_number) next_serial

FROM  inv_serial_numbers_temp msnt,      

inv_serial_numbers msn

WHERE msnt.transaction_temp_id  = :l_parent_ser_txn_temp_id

AND  msn.inventory_item_id     = :parent_item_id

AND  LENGTH(msn.serial_number) = LENGTH(msnt.fm_serial_number)

AND  msn.serial_number BETWEEN msnt.fm_serial_number AND msnt.to_serial_number';
P_SER_CHILD_LS_FROM VARCHAR2(3000):= '

SELECT      

lag(serial_number,1) over(ORDER BY LENGTH(serial_number), serial_number) prev_serial,      

serial_number,      

lead(serial_number,1) over(ORDER BY LENGTH(serial_number), serial_number) next_serial

FROM  inv_unit_transactions

WHERE transaction_id = :ls_ser_txn_id         

AND   receipt_issue_type = 2

UNION ALL

SELECT      

lag(msn.serial_number,1) over(ORDER BY LENGTH(msn.serial_number), msn.serial_number) prev_serial,      

msn.serial_number serial_number,      

lead(serial_number,1) over(ORDER BY LENGTH(serial_number), serial_number) next_serial

FROM  inv_serial_numbers_temp msnt,      

inv_serial_numbers msn

WHERE msnt.transaction_temp_id  = :ls_ser_txn_id

AND  msn.inventory_item_id     = :inventory_item_id

AND  LENGTH(msn.serial_number) = LENGTH(msnt.fm_serial_number)

AND  msn.serial_number BETWEEN msnt.fm_serial_number AND msnt.to_serial_number';
P_ORDER_BY VARCHAR2(100 CHAR);
CP_SO_ORDER_NUMBER VARCHAR2(150 CHAR);
CP_SO_LINE_NUMBER VARCHAR2(150 CHAR);
CP_SO_DELIVERY_NAME VARCHAR2(30 CHAR);
CP_CHART_OF_ACCOUNTS_NUM NUMBER;
CP_WO_ORDER_NUMBER WIE_WORK_ORDERS_VL.WORK_ORDER_NUMBER%TYPE;
CP_WO_OPERATION_SEQ_NUMBER WIE_WO_OPERATIONS_VL.OPERATION_SEQ_NUMBER%TYPE;
CP_WO_WORK_CENTER_CODE WIS_WORK_CENTERS_B.WORK_CENTER_CODE%TYPE;
CP_WO_WORK_AREA_CODE WIS_WORK_AREAS_B.WORK_AREA_CODE%TYPE;
/** --------------------------------------------**/
/** Variables that are Removed                  **/
/** --------------------------------------------**/
/*
P_TRACE_FLAG                         NUMBER;
P_CBO_FLAG                           NUMBER;
P_CONST_UNALLOCATED                  VARCHAR2(30);
P_PLAN_TASKS                         VARCHAR2(22);
CP_WIP_JOB VARCHAR2(500);
CP_WIP_DEPARTMENT VARCHAR2(20);
CP_WIP_LINE VARCHAR2(20);
CP_WIP_ENTITY_TYPE NUMBER;
CP_WIP_START_DATE VARCHAR2(20);
CP_WIP_OPERATION VARCHAR2(20);
*/
/** --------------------------------------------**/
/** FUNCTIONS AND PROCEDURES                    **/
/** --------------------------------------------**/
FUNCTION BEFOREREPORT RETURN BOOLEAN;

FUNCTION AFTERREPORT RETURN BOOLEAN;

FUNCTION AFTERPFORM RETURN BOOLEAN;

FUNCTION CF_SO_INFOFORMULA(P_LINE_ID IN NUMBER ,
  MOVE_ORDER_TYPE                    IN NUMBER) RETURN NUMBER;

FUNCTION CF_TASK_STATUSFORMULA(TASK_STATUS IN NUMBER) RETURN CHAR;
  /** --------------------------------------------**/
  /** Procedures **/
  /** --------------------------------------------**/
  PROCEDURE GET_CHART_OF_ACCOUNTS_ID;
  PROCEDURE INV_CALL_ALLOCATIONS_ENGINE;
  PROCEDURE POPULATE_PARAMETER_CODES; --New Procedure in V1.0