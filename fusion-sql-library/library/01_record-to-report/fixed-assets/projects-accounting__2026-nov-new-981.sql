-- ============================================================
-- REPORT  : Projects Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_B, FA_ADDITIONS_TL, FA_ADJUSTMENTS, FA_ASSET_INVOICES, FA_BOOK_CONTROLS, FA_BOOKS, FA_CATEGORIES_B, FA_DEPRN_PERIODS, FA_DEPRN_SUMMARY, FA_DISTRIBUTION_HISTORY, FA_LOCATIONS, FA_METHODS, FA_RETIREMENTS, GL_CODE_COMBINATIONS, GL_LEDGERS, PJC_COST_DIST_LINES_ALL, PJF_PROJECT_TYPES_TL, PJF_PROJECTS_ALL_VL
-- PARAMS  : :P_PERIOD_FROM, :P_PERIOD_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 981.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:EPM Asset Details Capital Planning Report /EPM Asset Details Capital Planning DM
DataSetName: FA Details DS
Purpose: EPM Asset Details Capital Planning Report to print asset value
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1.0  09/06/26    	Panibhushanam       EPM Asset Details Capital Planning Report
** 1.1  15/07/26        Anil                Added outer join on fds.period_counter(+) = prd.period_counter
************************************************************************
*/
WITH project_cte AS (
    SELECT
        fai.asset_id,
        fai.book_type_code,
        ppa.segment1              AS project_number,
        ppa.name                  AS project_name,
        ppt.project_type          AS project_type,
        ppa.project_status_code   AS project_status,
        ppa.start_date            AS project_start_date,
        ppa.completion_date       AS project_end_date,
        nvl(pc.total_raw_cost, 0) AS project_cost
    FROM
        fa_asset_invoices    fai,
        pjf_projects_all_vl  ppa,
        pjf_project_types_tl ppt,
        (
            SELECT
                project_id,
                SUM(project_raw_cost) AS total_raw_cost
            FROM
                pjc_cost_dist_lines_all
            WHERE
                transfer_status_code = 'A'
            GROUP BY
                project_id
        )                    pc
    WHERE
            ppa.project_id = fai.project_id
        AND ppt.project_type_id (+) = ppa.project_type_id
        AND ppt.language (+) = userenv('LANG')
        AND pc.project_id (+) = ppa.project_id
    GROUP BY
        fai.asset_id,
        fai.book_type_code,
        ppa.segment1,
        ppa.name,
        ppt.project_type,
        ppa.project_status_code,
        ppa.start_date,
        ppa.completion_date,
        nvl(pc.total_raw_cost, 0)
), period_cte AS (
    SELECT
        fdp.book_type_code,
        fdp.period_name,
        fdp.fiscal_year,
        fdp.period_num,
        fdp.period_counter,
        fdp.calendar_period_open_date,
        fdp.calendar_period_close_date
    FROM
        fa_deprn_periods fdp
)
SELECT 
    nvl((
        SELECT
            feeder_system_name
        FROM
            fa_asset_invoices
        WHERE
            asset_id = fab.asset_id
        GROUP BY
            feeder_system_name
    ), 'ORACLE ASSETS')                                                              source,
    prd.fiscal_year                                                                  AS year,
    prd.period_name                                                                  AS period,
    gcc.segment1                                                                     AS entity,
    fbc.book_type_code                                                               AS bu_asset_book,
    fcat.segment1
    || '_'
    || fcat.segment2                                                                 AS asset_category,
    CASE
        WHEN fab.asset_type = 'CIP' THEN
                CASE
                    WHEN prj.project_number IS NOT NULL THEN
                        'CIP_' || prj.project_number
                    ELSE
                        'CIP_No_Project'
                END
        ELSE
            'A_'
            || fcat.segment1
            || '_'
            || fcat.segment2 /* 'A_' || fab.asset_number */
    END                                                                              AS asset_number,
    prj.project_number                                                               AS project_id,
    prj.project_name                                                                 AS project_description,
    to_char(prj.project_start_date, 'MM/DD/YYYY', 'NLS_DATE_LANGUAGE=AMERICAN')      AS project_start_date,
    to_char(prj.project_end_date, 'MM/DD/YYYY', 'NLS_DATE_LANGUAGE=AMERICAN')        AS project_end_date,
    gcc.segment2                                                                     AS depreciation_location,
	--gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2)  AS depreciation_location,
    gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 3, gcc.segment3) AS depreciation_department,
    CASE
        WHEN fab.asset_type = 'CAPITALIZED' THEN
            'Y'
        ELSE
            'N'
    END                                                                              AS capitalized_flag,
    nvl(fb.cost, 0) - nvl(fds.deprn_reserve, 0)                                      AS net_book_value,
    fb.cost                                                                          asset_value,
    fds.system_deprn_amount                                                          AS deprec_amount_mtd,
    fds.deprn_reserve                                                                AS accum_deprec,
    fb.cost                                                                          AS asset_cost,
    nvl((
        SELECT
            SUM(fadda.adjustment_amount)
        FROM
            fa_adjustments fadda
        WHERE
                fadda.asset_id = fab.asset_id
            AND fadda.book_type_code = fb.book_type_code
            AND fadda.source_type_code = 'ADDITION'
            AND fadda.adjustment_type = 'COST'
            AND fadda.debit_credit_flag = 'DR'
            AND fadda.period_counter_created = prd.period_counter
    ),
        0)                                                                           AS asset_additions_cost,
    nvl(fret.cost_retired, 0)                                                        AS asset_reductions_cost
FROM
    fa_additions_b          fab,
    fa_additions_tl         fat,
    fa_books                fb,
    fa_methods              fm,
    fa_book_controls        fbc,
    gl_ledgers              gl,
    fa_categories_b         fcat,
    fa_distribution_history fdh,
    fa_locations            floc,
    gl_code_combinations    gcc,
    period_cte              prd,
    fa_deprn_summary        fds,
    project_cte             prj,
    (
        SELECT
            asset_id,
            book_type_code,
            SUM(cost_retired) AS cost_retired
        FROM
            fa_retirements
        WHERE
            status = 'PROCESSED'
        GROUP BY
            asset_id,
            book_type_code
    )                       fret
WHERE
        1 = 1
    AND fat.asset_id = fab.asset_id
    AND fat.language = userenv('LANG')
    AND fb.asset_id = fab.asset_id
    AND fb.date_ineffective IS NULL
    AND fm.method_id (+) = fb.method_id
    AND fbc.book_type_code = fb.book_type_code
    AND gl.ledger_id = fbc.set_of_books_id
    AND fcat.category_id = fab.asset_category_id
    AND fdh.asset_id = fab.asset_id
    AND fdh.book_type_code = fb.book_type_code
    AND fdh.date_ineffective IS NULL
    AND floc.location_id = fdh.location_id
    AND gcc.code_combination_id = fdh.code_combination_id
    AND prd.book_type_code = fb.book_type_code
    AND fds.asset_id(+) = fab.asset_id
    AND fds.book_type_code(+) = fb.book_type_code
    AND fds.period_counter(+) = prd.period_counter
    AND prj.asset_id (+) = fab.asset_id
    AND prj.book_type_code (+) = fb.book_type_code
    AND fret.asset_id (+) = fab.asset_id
    AND fret.book_type_code (+) = fb.book_type_code
    AND prd.period_name BETWEEN nvl(:p_period_from, prd.period_name) AND nvl(:p_period_to, prd.period_name)
ORDER BY
    prd.fiscal_year,
    prd.period_name,
    fab.asset_number