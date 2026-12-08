-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 980.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
DECLARE
  str1 VARCHAR2(20) := 'hello world';
  str2 VARCHAR2(20) := 'HELLO WORLD';
  str3 VARCHAR2(20) := '    whitespace    ';
  len1 INTEGER;
  len2 INTEGER;
  upper_str1 VARCHAR2(20);
  lower_str2 VARCHAR2(20);
  trimmed_str3 VARCHAR2(20);
  INITCAP_str1 VARCHAR2(20);
  substr_str1 VARCHAR2(6);
  INSTR_str1 VARCHAR2(6);
BEGIN
  -- LENGTH function
  len1 := LENGTH(str1);
  len2 := LENGTH(str2);
  DBMS_OUTPUT.PUT_LINE('Length of str1: ' || len1);
  -- UPPER function
  upper_str1 := UPPER(str1);
  DBMS_OUTPUT.PUT_LINE('Uppercase str1: ' || upper_str1);
  -- LOWER function
  lower_str2 := LOWER(str2);
  DBMS_OUTPUT.PUT_LINE('Lowercase str2: ' || lower_str2);
  -- TRIM function
  trimmed_str3 := TRIM(str3);
  DBMS_OUTPUT.PUT_LINE('Trimmed str3: ' || trimmed_str3);
  -- SUBSTR function
  substr_str1 := SUBSTR(str1, 1, 6);
  DBMS_OUTPUT.PUT_LINE('Substring of str1: ' || substr_str1);
  -- INSTR function
  INSTR_str1 := INSTR (str2, 'W');
  DBMS_OUTPUT.PUT_LINE('Instring of str1: ' || INSTR_str1);
  -- INITCAP function
  INITCAP_str1 := INITCAP(str1);
  DBMS_OUTPUT.PUT_LINE('INITCAP of str1: ' || INITCAP_str1);
END;