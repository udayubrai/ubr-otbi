-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 985.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
DECLARE
  l_string1 VARCHAR2(30) := '*testing string function!!';
  l_string2 VARCHAR2(30) := 'ORACLE';
  l_string3 VARCHAR2(30);
  -- l_string3 varchar2(30);
BEGIN
  dbms_output.put_line(UPPER(l_string1));
  dbms_output.put_line(LOWER(l_string2));
  dbms_output.put_line(LENGTH(l_string2));
  dbms_output.put_line(INITCAP(l_string1));
  dbms_output.put_line ( SUBSTR (l_string1, 1, 8));
  dbms_output.put_line ( INSTR (l_string1, 'f'));
  dbms_output.put_line ( REPLACE( l_string1, 'string', 'replace string'));
  dbms_output.put_line ( RTRIM(l_string1,'!'));
  dbms_output.put_line ( TRIM(l_string1));
  dbms_output.put_line ( concat(l_string1,l_string2));
  dbms_output.put_line ( ASCII('A'));
  dbms_output.put_line ( NVL(l_string3,'MY PLSQL'));
  dbms_output.put_line ( nvl2(l_string2,'NOT NULL','NULL'));
  dbms_output.put_line ( LPAD(l_string2,7,'D'));
  dbms_output.put_line ( RPAD(l_string2,6));
END;
/
DECLARE
  str1 VARCHAR2(20) := 'hello world';
  str2 VARCHAR2(20) := 'HELLO WORLD@@';
  str3 VARCHAR2(40) := '    whitespace    ';
  len1 INTEGER;
  len2 INTEGER;
  upper_str1 VARCHAR2(20);
  lower_str2 VARCHAR2(20);
  trimmed_str3 VARCHAR2(20);
  INITCAP_str1 VARCHAR2(20);
  REPLACE_str1 VARCHAR2(20);
  substr_str1 VARCHAR2(6);
  RTRIM_str1 VARCHAR2(40);
  concat_str1 VARCHAR2(40);
  ASCII_str1 VARCHAR2(40);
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
  -- INITCAP function
  INITCAP_str1 := INITCAP(str1);
  DBMS_OUTPUT.PUT_LINE('INITCAP of str1: ' || INITCAP_str1);
  -- REPLACE function
  REPLACE_str1 := REPLACE( str1, 'hello', 'Bye');
  DBMS_OUTPUT.PUT_LINE('Replacing the string :' || REPLACE_str1);  
  -- RTRIM function
  RTRIM_str1 := RTRIM( str2,'@');
  DBMS_OUTPUT.PUT_LINE('RTRIM  :' || RTRIM_str1);  
  -- concat function
  concat_str1 := concat(str1,str2);
  DBMS_OUTPUT.PUT_LINE('concat  :' || concat_str1);  
  -- ASCII function
  ASCII_str1 := ASCII('A');
  DBMS_OUTPUT.PUT_LINE('ASCII  :' || ASCII_str1);  
  
  -- RTRIM function
  RTRIM_str1 := RTRIM( str2,'@');
  DBMS_OUTPUT.PUT_LINE('RTRIM  :' || RTRIM_str1);
END;