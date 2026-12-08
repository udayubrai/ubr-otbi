-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 1003.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
CREATE OR REPLACE PROCEDURE count_vowels
                                        (
                                          input_str IN VARCHAR2
                                        , vowel_count OUT NUMBER
                                        )
IS
  vowels       CONSTANT VARCHAR2(5) := 'aeiou';
  current_char CHAR(1);
BEGIN
  vowel_count := 0;
  FOR i IN 1..LENGTH(input_str)
  LOOP
    current_char := SUBSTR(input_str, i, 1);
    IF INSTR(vowels, LOWER(current_char)) > 0 THEN
      vowel_count := vowel_count + 1;
    END IF;
  END LOOP;
END;