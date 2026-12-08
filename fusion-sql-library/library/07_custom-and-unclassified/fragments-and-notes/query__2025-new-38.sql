-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :ROW_CNT, :SQL_TEXT, :XDO_CURSOR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 38@2024-11-22_130010 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
DECLARE
 	type refcursor is REF CURSOR;
 	xdo_cursor refcursor;
	sql_clob CLOB;
	sql_input varchar2(4000);
Begin
       
       sql_input := REGEXP_REPLACE (:sql_text, '(\W|^)?#slt(\W|$)' ,  '\1select\2',   1,    0,   'i')  ;
       sql_input := REGEXP_REPLACE (sql_input, '(\W|^)?#frm(\W|$)' ,  '\1from\2',   1,    0,   'i')  ;
       
       case 
          when :row_cnt is null then
	     sql_clob:= sql_input;
          when :row_cnt < 0  then
	     sql_clob:=  'select count(1) record_count from (' || sql_input || ')' ; 
          else
	      sql_clob:=  'select * from (' || sql_input || ') where rownum <= ' || :row_cnt ; 
       end case;

	OPEN :xdo_cursor FOR sql_clob;
END;