-- ============================================================
-- REPORT  : Accounting Adjustments (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, FA_BOOK_CONTROLS, FA_BOOKS, FA_DEPRN_DETAIL, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, GL_CODE_COMBINATIONS
-- PARAMS  : :P_BOOK_TYPE, :P_PERIOD_CLOSE, :P_PERIOD_OPEN
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 675.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT asset_number,
       cost_center,
	   Main_Account,
	   Category,
	   deprn_amount,
	   description,
      substr(PERIOD_NAME,1,6)PERIOD_NAME,
	  substr(PERIOD_NAME,8,9)PERIOD_NUMBER,
	   PERIOD_OPEN_DATE,
      PERIOD_CLOSE_DATE,
	   -- DEPRN_ADJUSTMENT_AMOUNT,
	  Book_All
	   
	   
FROM   (SELECT distinct   fab.asset_number,
               (SELECT 
			            gcc1.segment2
                       FROM   gl_code_combinations gcc1,
                       fa_distribution_history fdh
                WHERE  fdh.asset_id = fab.asset_id
                       AND fdh.distribution_id = b.distribution_id
                       AND fdh.date_ineffective IS NULL
                       AND fdh.code_combination_id = gcc1.code_combination_id
                       AND fdh.book_type_code = b.book_type_code
                       AND rownum = 1)
               cost_center,
			          (SELECT 
                       gcc1.segment3
                FROM   gl_code_combinations gcc1,
                       fa_distribution_history fdh
                WHERE  fdh.asset_id = fab.asset_id
                       AND fdh.distribution_id = b.distribution_id
                       AND fdh.date_ineffective IS NULL
                       AND fdh.code_combination_id = gcc1.code_combination_id
                       AND fdh.book_type_code = b.book_type_code
                       AND rownum = 1)
              Main_Account,
			  b.deprn_amount deprn_amount,
			  b.DEPRN_ADJUSTMENT_AMOUNT DEPRN_ADJUSTMENT_AMOUNT,
		fab.ATTRIBUTE_CATEGORY_CODE  Category,
		-- b.deprn_amount deprn_amount,
		 -- (b.deprn_amount - b.DEPRN_ADJUSTMENT_AMOUNT)deprn_amount, 	 
		 fab.description,
		 nvl(:p_book_type,'All') Book_All,
		 (case when substr(fdp.PERIOD_NAME,1,3)='Jan'then 
        	   PERIOD_NAME||'-01'
			    when substr(fdp.PERIOD_NAME,1,3)='Feb'then 
        	   PERIOD_NAME||'-02'
			   when substr(fdp.PERIOD_NAME,1,3)='Mar'then 
        	   PERIOD_NAME||'-03'
			   			     when substr(fdp.PERIOD_NAME,1,3)='Apr'then 
        	   PERIOD_NAME||'-04'
			 			     when substr(fdp.PERIOD_NAME,1,3)='May'then 
        	   PERIOD_NAME||'-05'
					     when substr(fdp.PERIOD_NAME,1,3)='Jun'then 
        	   PERIOD_NAME||'-06'
					     when substr(fdp.PERIOD_NAME,1,3)='Jul'then 
        	   PERIOD_NAME||'-07'
			 			     when substr(fdp.PERIOD_NAME,1,3)='Aug'then 
        	   PERIOD_NAME||'-08'
			   			     when substr(fdp.PERIOD_NAME,1,3)='Sep'then 
        	   PERIOD_NAME||'-09'
						     when substr(fdp.PERIOD_NAME,1,3)='Oct'then 
        	   PERIOD_NAME||'-10'
						     when substr(fdp.PERIOD_NAME,1,3)='Nov'then 
        	   PERIOD_NAME||'-11'
			    			   	 when substr(fdp.PERIOD_NAME,1,3)='Dec'then 
        	   PERIOD_NAME||'-12' 
			   	when substr(fdp.PERIOD_NAME,1,3)<>'Jan'then 
        	   'Jan-23'||'-01'
			   when substr(fdp.PERIOD_NAME,1,3)<>'Feb'then 
        	   'Feb-23'||'-02'
			   when substr(fdp.PERIOD_NAME,1,3)<>'Mar'then 
        	   'Mar-23'||'-03'
			    when substr(fdp.PERIOD_NAME,1,3)<>'Apr'then 
        	   'Apr-23'||'-04'
			   	when substr(fdp.PERIOD_NAME,1,3)<>'May'then 
        	   'May-23'||'-05'
			   	when substr(fdp.PERIOD_NAME,1,3)<>'Jun'then 
        	   'Jun-23'||'-06'
			     when substr(fdp.PERIOD_NAME,1,3)<>'Jul'then 
        	   'Jul-23'||'-07'
			     when substr(fdp.PERIOD_NAME,1,3)<>'Aug'then 
        	   'Aug-23'||'-08'
			     when substr(fdp.PERIOD_NAME,1,3)<>'Sep'then 
        	   'Sep-23'||'-09'
			     when substr(fdp.PERIOD_NAME,1,3)<>'Oct'then 
        	   'Oct-23'||'-10'
			      when substr(fdp.PERIOD_NAME,1,3)<>'Nov'then 
        	   'Nov-23'||'-11'
			    when substr(fdp.PERIOD_NAME,1,3)<>'Dec'then 
        	   'Dec-23'||'-12' end )PERIOD_NAME,
			    TO_CHAR(fdp.PERIOD_OPEN_DATE,'DD-MON-YYYY')PERIOD_OPEN_DATE,
				 TO_CHAR(fdp.PERIOD_CLOSE_DATE,'DD-MON-YYYY')PERIOD_CLOSE_DATE
		
        FROM  
               fa_books fb,
               fa_deprn_summary ds,
			   fa_additions_vl fab,
               fa_deprn_detail b,
               fa_deprn_periods fdp,
               fa_book_controls fbc
        WHERE  1 = 1
               AND fb.asset_id = ds.asset_id
               AND fb.asset_id = fab.asset_id
               AND fb.asset_id = b.asset_id
               AND fdp.period_counter = ds.period_counter
               AND fdp.book_type_code = ds.book_type_code
               AND fdp.period_counter = b.period_counter
               AND fdp.book_type_code = b.book_type_code
               -- AND ds.deprn_source_code = 'DEPRN'
               -- AND b.deprn_source_code = 'D'
               AND fb.date_ineffective IS NULL
               AND fbc.book_type_code = fb.book_type_code
               AND fbc.book_type_code = b.book_type_code
			   and b.period_counter between NVL(:P_PERIOD_OPEN,b.period_counter) and NVL(:P_PERIOD_CLOSE,b.period_counter)
		       AND (
              fb.book_type_code   IN (:p_book_type)
                OR Coalesce(:p_book_type, NULL) IS NULL
				)
       )
where 1=1
AND Main_Account is not null
 ORDER BY
      to_number(ASSET_NUMBER)