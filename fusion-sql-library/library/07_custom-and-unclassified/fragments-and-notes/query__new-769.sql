-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 769.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SET SERVEROUTPUT ON 
DECLARE
  V_NUM1  NUMBER(10):= 11;
  V_NUM2  NUMBER(10):= 22;
  V_NUM3  NUMBER(10):= 33;
  V_NUM4  NUMBER(10):= 44;
  V_SUM   NUMBER(20);
  V_SUB   NUMBER(20);
  V_MUL   NUMBER(20);
  V_MUL1   NUMBER(20);
  V_DIV   NUMBER(20);
  V_DIV1   NUMBER(20);
  V_Char1 VARCHAR2(20):='Training';
  V_Char2 VARCHAR2(20):='INSPIRAGE-ACN';
BEGIN
  --ARITHMETIC OPERATORS
  V_SUM:= V_NUM1 +V_NUM2+V_NUM3+V_NUM4;
  V_SUB:= V_NUM4 -V_NUM3-V_NUM2-V_NUM2;
  V_DIV:= V_NUM4 /2;
  V_DIV1:= V_DIV /V_NUM2;
  V_MUL:= V_NUM1 *V_NUM2;
  V_MUL1:= V_MUL *V_NUM2;
  --RELATIONAL OPERATORS	
 /*  IF V_NUM1 != V_NUM2 THEN
    DBMS_OUTPUT.PUT_LINE('IS NOT EQUAL');
  ELSIF V_NUM1 = V_NUM3 THEN
    DBMS_OUTPUT.PUT_LINE('IS EQUAL');
  ELSE
    DBMS_OUTPUT.PUT_LINE ('NOT SURE OF THE INPUT');
  END IF;
  IF V_NUM1>V_NUM2 THEN
    DBMS_OUTPUT.PUT_LINE ('NUM1 IS GREATER THAN NUM2');
  ELSE
    DBMS_OUTPUT.PUT_LINE ('NUM1 IS LESSER THAN NUM2');
  END IF;
  IF V_NUM2<V_NUM3 THEN
    DBMS_OUTPUT.PUT_LINE ('NUM2 IS LESSER THAN NUM3');
  ELSE
    DBMS_OUTPUT.PUT_LINE ('NUM2 IS GREATER THAN NUM3');
  END IF;
  IF V_NAME2 LIKE V_NAME1 THEN
    DBMS_OUTPUT.PUT_LINE ('TRUE');
  ELSE
    DBMS_OUTPUT.PUT_LINE ('FALSE');
  END IF; */
  DBMS_OUTPUT.PUT_LINE('SUM VALUE IS :' ||
  V_SUM);
  DBMS_OUTPUT.PUT_LINE('SUBTRACTION VALUE IS :' ||
  V_SUB);
  DBMS_OUTPUT.PUT_LINE('MULTIPLY VALUE IS :' ||
  V_MUL);
  DBMS_OUTPUT.PUT_LINE('DIV VALUE IS :' ||
  V_DIV);
    DBMS_OUTPUT.PUT_LINE('Super DIV VALUE IS :' ||
  V_DIV1);
    DBMS_OUTPUT.PUT_LINE('SUPER MULTIPLY VALUE IS :' ||
  V_MUL);
END;
/