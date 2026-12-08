-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 927.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
DECLARE​ i number(3);
​ j        number(3);
​ BEGIN​
 i := 2;
​ LOOP​ j  := 2;
​ LOOP​
exit WHEN​ (( mod(i, j) = 0 )
or(j = i));
​ j := j +1;​
END LOOP;​
IF (j = i ) THEN​ dbms_output.put_line(i ||
  ' is prime');
  ​END IF;
​ i := i + 1;
​exit WHEN i = 100;
​END LOOP;
​END;
​