# -*- coding: utf-8 -*-
"""Medium-level OTBI manual: beyond the basics, without the expert-only topics."""
import os
from engine import *
from reportlab.platypus import Paragraph, Spacer, Table, TableStyle, NextPageTemplate, PageBreak, Flowable
from reportlab.platypus.tableofcontents import TableOfContents
from reportlab.lib.utils import ImageReader

UG = "Oracle, *Creating Analyses and Dashboards in Oracle Transactional Business Intelligence* (F41281-21)"
AG = "Oracle, *Administering Oracle Transactional Business Intelligence* (F41280-23)"
SAF = "Oracle, *Subject Areas for Transactional Business Intelligence in Financials 26A*"
SAP = "Oracle, *Subject Areas for Transactional Business Intelligence in Procurement 26A*"
SAS = "Oracle, *Subject Areas for Transactional Business Intelligence in SCM 26A*"
SAH = "Oracle, *Subject Areas for Transactional Business Intelligence in HCM* (current edition)"
CAF = "Oracle, *Creating and Administering Analytics and Reports for Financials 26A*"
SER = "Oracle, *Securing ERP 26A*"
CHECKED = "1 Dec 2026"


class Cover(Flowable):
    def wrap(self, aw, ah): return A4
    def draw(self):
        c = self.canv; w, h = A4
        c.setFillColor(NAVY); c.rect(0, 0, w, h, stroke=0, fill=1)
        c.setFillColor(TEAL); c.rect(0, h * 0.40, w, 6, stroke=0, fill=1)
        band = 26 * mm
        c.setFillColor(colors.white); c.rect(0, h - band, w, band, stroke=0, fill=1)
        for fn, left, mh, mw in [("compass.jpg", True, 9 * mm, 70 * mm), ("automus.jpg", False, 14 * mm, 60 * mm)]:
            img = ImageReader(os.path.join(LOGOS, fn)); iw, ih = img.getSize(); s = min(mh / ih, mw / iw)
            x = 24 * mm if left else w - 24 * mm - iw * s
            c.drawImage(img, x, h - band / 2 - ih * s / 2, iw * s, ih * s)
        c.setFillColor(colors.HexColor("#DCE6F0")); c.setFont("Body-Bold", 11); c.drawString(24 * mm, h - 40 * mm, "CLIENT TRAINING MANUAL")
        c.setFillColor(colors.white); c.setFont("Body-Bold", 31)
        c.drawString(24 * mm, h - 62 * mm, "Oracle OTBI: Beyond the Basics")
        c.setFont("Body", 16); c.setFillColor(colors.HexColor("#DCE6F0"))
        c.drawString(24 * mm, h - 76 * mm, "Calculated columns, prompts, interactive views, dashboards,")
        c.drawString(24 * mm, h - 84 * mm, "agents, sharing and troubleshooting")
        c.setFont("Body-Bold", 13); c.setFillColor(colors.white)
        c.drawString(24 * mm, h - 102 * mm, "Oracle Fusion Cloud Applications Release 26A")
        y = h * 0.40 - 22 * mm
        for lab, val in [("Client", "[Client name]"), ("Prepared by", "[Consultant name], [Organisation]"), ("Version", "2.0"),
                         ("Date", "1 December 2026"), ("Level", "Intermediate: for users who already build basic analyses")]:
            c.setFont("Body-Bold", 11); c.setFillColor(colors.HexColor("#DCE6F0")); c.drawString(24 * mm, y, lab)
            c.setFont("Body", 11); c.drawString(62 * mm, y, val); y -= 8 * mm
        c.setFont("Body", 8.5); c.setFillColor(colors.HexColor("#AFC2D6"))
        c.drawString(24 * mm, 18 * mm, "Oracle, Oracle Fusion Cloud and OTBI are trademarks of Oracle and/or its affiliates. Product names are used for identification only.")


# ====================================================================== FRONT
def front():
    STORY.append(Cover()); STORY.append(NextPageTemplate("body"))
    chapter("Document Control and How to Use This Manual", label=None)
    table([["Item", "Value"],
           ["Document", "Oracle OTBI: Beyond the Basics. Client training manual"],
           ["Release", "Oracle Fusion Cloud Applications 26A (Financials, Procurement, SCM, HCM)"],
           ["Version / date", "2.0, 1 December 2026 (replaces the expert-level version 1.0)"],
           ["Level", "Intermediate. Participants can already create, save and search analyses and pick columns"],
           ["Audience", "Business report authors, power users and functional consultants"],
           ["Owner / client", "[Consultant name], [Organisation] / [Client name]"]], [40, 130])
    table([["Version", "Date", "Change"],
           ["1.0", "1 December 2026", "Expert-level edition (80 pages)"],
           ["2.0", "1 December 2026", "Re-levelled to intermediate; expert-only topics moved out (see Appendix C); shortened"]], [20, 32, 118])
    h3("What you will be able to do")
    bullets(["Pick the right subject area and combine two subject areas safely",
             "Add calculated columns: buckets with CASE, date differences, filtered measures, rankings",
             "Make one analysis serve many users with filters, prompts and cascading prompts",
             "Build interactive views: pivots with totals, graphs, highlights, selectors, drill to detail",
             "Build and share a dashboard, schedule an agent, and move reports between environments",
             "Fix the common problems: no data, wrong totals, slow reports"])
    h3("Conventions")
    table([["You see", "It means"],
           ["**Bold** in steps", "The exact name of a menu, tab, button or field"],
           ["Navigator > Tools > Reports and Analytics", "A click path; each `>` is one click"],
           ["`Mono text`", "Something you type exactly"],
           ["Green box", "Expected result: what you should see when you are done"],
           ["Blue box / red box", "Why this works / common mistakes"],
           ["Formula tag VERIFIED", "Syntax and every name come from Oracle documentation that applies to 26A"],
           ["Formula tag VALIDATE IN YOUR POD (V-nn)", "Syntax is Oracle's; one or more column names must be confirmed in your pod. Appendix C lists the test"],
           ["Amber frame", "A screenshot to capture in your own 26A pod"]], [62, 108])
    note("Prepare the pod first: each participant needs a user with BI Author Role and the duty roles for the class subject areas, a personal folder under `/Shared Folders/Custom/OTBI Training`, and two test users with different business units. Run the checks in Appendix C before the first session.", "Before you train")
    STORY.append(PageBreak())
    p = Paragraph("Contents", ss["H1"]); p._hdr = "Contents"; STORY.append(p); STORY.append(Rule())
    STORY.append(TableOfContents(levelStyles=[ss["TOC0"], ss["TOC1"]], dotsMinLevel=0))


# ====================================================================== 1
def ch1():
    chapter("Quick Recap: How OTBI Works")
    para("OTBI reports on live Fusion data through **subject areas**, never on tables. When you run an analysis, OTBI turns your columns into a query, applies your Fusion security, and returns only the rows you are allowed to see.")
    d = drawing(80)
    flowrow(d, ["You run an\nanalysis", "OTBI builds\nthe query", "Fusion security\nis applied", "Database\nreturns rows", "Results shown\nin views"], y=18, h=50)
    figure(d, "What happens when you run an analysis.", CAF + ", 'Overview of Transactional Business Intelligence'; " + AG + ", 'About Queries and Performance'.")
    h2("Five ideas to keep in mind")
    table([["Idea", "In one line", "If you forget it"],
           ["Subject area", "A set of folders and columns about one business topic", "You pick the wrong one and rebuild"],
           ["Fact vs dimension", "Facts are numbers you add up; dimensions describe them", "Odd combinations return nothing"],
           ["Grain", "What one row means: invoice, invoice line or distribution", "A header amount of 300 on three lines totals 900"],
           ["Security", "Two users can see different rows from the same report", "You think the report is wrong"],
           ["Shared folders", "Save shared work under `Shared Folders/Custom`", "Colleagues can't find your report"]], [32, 78, 60])
    h2("Where things are in 26A")
    table([["Task", "Path"],
           ["Open reporting", "Navigator > Tools > Reports and Analytics"],
           ["Open the catalog", "Reports and Analytics > **Browse Catalog**"],
           ["New analysis / dashboard / agent", "Browse Catalog > **Create** > **Analysis** / **Dashboard** / **Agent**"],
           ["See a user's roles (administrators)", "Navigator > Tools > **Security Console**"]], [62, 108])
    h2("OTBI or BI Publisher?")
    table([["Need", "Use"],
           ["Ad hoc analysis, dashboards, alerts on live data", "OTBI"],
           ["Formatted documents (invoices, statements, statutory forms), bursting", "BI Publisher"],
           ["Large data extracts or custom tables", "BI Publisher"]], [120, 50])


# ====================================================================== 2
def ch2():
    chapter("Choosing and Combining Subject Areas")
    h2("Pick the subject area from the question")
    steps(["Write the question as *a number by something for a period*, for example *invoice amount by supplier for March*.",
           "The number tells you the topic (invoices, payments, journals). Pick the subject area for that topic from the table below.",
           "Check what one row means (the grain) and which date the Time folder uses. Oracle's subject-area guides list both.",
           "In the analysis editor, open the folders and confirm the columns you need are there."],
          result="One subject area that holds both the number and the descriptions you need.")
    table([["Business question", "26A subject area", "One row is"],
           ["Journal lines for a period", "General Ledger - Journals Real Time", "Journal line (or import reference)"],
           ["Account balances, trial balance", "General Ledger - Transactional Balances Real Time", "GL balance"],
           ["Invoices, holds, approvals", "Payables Invoices - Transactions Real Time", "Invoice distribution"],
           ["What we owe and when (AP aging)", "Payables Invoices - Installments Real Time", "Payment schedule"],
           ["Payments made", "Payables Payments - Disbursements Real Time", "Payment distribution"],
           ["Open receivables by due date", "Receivables - Payment Schedules Real Time", "Payment schedule"],
           ["Purchase orders", "Procurement - Purchasing Real Time", "See Oracle guide"],
           ["Requisition to PO to receipt to invoice", "Procurement - Procure To Pay Real Time", "See Oracle guide"],
           ["On-hand stock", "Inventory - Inventory Balance Real Time", "See Oracle guide"],
           ["Order backlog", "Order Management - Order Lines Real Time", "Order line"],
           ["Headcount", "Workforce Management - Worker Assignment Real Time", "Current assignment"],
           ["Absences", "Workforce Management - Absence Real Time", "Absence record"]], [52, 72, 46])
    para("Sources: " + SAF + "; " + SAP + "; " + SAS + "; " + SAH + ".")
    conflict("Earlier course material called the AP subject area *Payables Invoices - Real Time*. In 26A it is **Payables Invoices - Transactions Real Time**. All OTBI subject areas in the 26A guides are *Real Time*.")
    h2("Combine two subject areas")
    para("Use a second subject area only when one subject area does not hold both numbers. Two simple rules make it work:")
    d = drawing(96)
    box(d, 0, 50, 140, 40, "Subject area A", "number: Head Count", fill=BLUEBG)
    box(d, 342, 50, 140, 40, "Subject area B", "number: # Of Absences", fill=BLUEBG)
    box(d, 171, 54, 140, 32, "Shared column", "for example Department", fill=GREENBG, stroke=GREEN)
    arrow(d, 140, 70, 171, 70); arrow(d, 342, 70, 311, 70)
    box(d, 96, 4, 290, 36, "Rule: use only shared columns, plus one number", "from each subject area (you can hide a number)", fill=colors.white)
    arrow(d, 241, 54, 241, 40)
    figure(d, "Two subject areas joined through a column they share.", UG + ", 'Combine Subject Areas in Analyses'.")
    steps(["Create the analysis on the first subject area and add the shared columns (for example Department).",
           "In the **Subject Areas** pane click **Add/Remove Subject Areas**, select the second subject area, click **OK**.",
           "Add one number from each subject area. To hide one: **Options** > **Column Properties** > **Column Format** > **Hide**.",
           "Click **Results** and compare each total with the same analysis run on one subject area."],
          result="One row per shared value with a number from each subject area; totals match the single-subject-area versions.",
          why_t="OTBI queries each subject area separately and joins the results on the shared columns. A number from each subject area tells it which data to read.")
    mistakes(["- Adding a column that only one subject area has: the analysis errors or repeats totals.",
              "- Joining when a single subject area already covers the process, such as *Procurement - Procure To Pay Real Time*."])
    exercise("Headcount and absences by department", "Combine two HCM subject areas.",
             ["Create an analysis on **Workforce Management - Worker Assignment Real Time** with a department name column.",
              "Add the headcount number shown below.",
              "Add **Workforce Management - Absence Real Time** and its absence count (second line below).",
              "Run, then add a column that exists in only one subject area and note what happens."],
             "Headcount and absence count per department. The extra column causes an error or repeated values, which shows why only shared columns can be used.")
    code('"Workforce Management - Worker Assignment Real Time"."Worker Assignment"."Head Count"\n"Workforce Management - Absence Real Time"."Assignment Absences"."# Of Absences"', "P",
         "HCM headcount and absence count columns", "Add both columns; open Edit Formula on each and compare the path.", "Both resolve; paths match exactly.")


# ====================================================================== 3
def ch3():
    chapter("Calculated Columns")
    h2("Open the formula editor")
    steps(["Open the analysis and go to the **Criteria** tab.",
           "Add any column twice if you want to keep the original. On the copy, click **Options** > **Edit Formula**.",
           "Select **Custom Headings** and type a clear **Column Heading**.",
           "Type the formula, or use **f(...)** to insert a function and **Column >** to insert a column (this avoids typing mistakes in names).",
           "Click **OK**, then **Results**."],
          result="The new column shows your heading and calculated values. The subject area itself does not change.")
    placeholder("Edit Column Formula dialog", "The Edit Column Formula dialog with Custom Headings selected, a CASE formula, the f(...), Filter..., Column and Variable buttons and the Aggregation Rule list.", "Criteria tab > column Options > Edit Formula", UG + ", 'Edit the Formula for a Column'.")
    bullets(["Columns are written `\"Folder\".\"Column\"`. Text values go in single quotes: `'Current'`.",
             "Simple maths works directly with plus, minus, multiply and divide; for example, multiplying an amount column by 1.1 shows a 10% uplift."])
    h2("Group values into buckets with CASE")
    para("CASE checks conditions from top to bottom and returns the first match. Oracle's own example groups report run times into buckets:")
    code("CASE\n  WHEN \"Derived metrics\".\"Total Execution Time\" <= 5 THEN 'Less than 5 seconds'\n  WHEN \"Derived metrics\".\"Total Execution Time\" BETWEEN 5 AND 30 THEN 'Between 5 and 30 seconds'\n  WHEN \"Derived metrics\".\"Total Execution Time\" BETWEEN 30 AND 60 THEN 'Between 30 and 60 seconds'\n  ELSE 'Greater than 60 seconds'\nEND", "V",
         "Run-time buckets (OTBI Performance Real Time)", source=AG + ", 'Analyze Query Performance' (shortened)")
    para("The same pattern builds AP aging buckets from the due date. `TIMESTAMPDIFF(SQL_TSI_DAY, start, end)` returns the days between two dates:")
    code("CASE\n  WHEN TIMESTAMPDIFF(SQL_TSI_DAY, \"Installment Details\".\"Due Date\", CURRENT_DATE) <= 0  THEN '1. Current'\n  WHEN TIMESTAMPDIFF(SQL_TSI_DAY, \"Installment Details\".\"Due Date\", CURRENT_DATE) <= 30 THEN '2. 1-30 days'\n  WHEN TIMESTAMPDIFF(SQL_TSI_DAY, \"Installment Details\".\"Due Date\", CURRENT_DATE) <= 60 THEN '3. 31-60 days'\n  ELSE '4. Over 60 days'\nEND", "P",
         "AP aging buckets on Payables Invoices - Installments Real Time (due date column)", "Insert the due-date column with Column >; run with three known installments.", "Each installment lands in the bucket that matches today minus its due date.")
    why("The numbers at the start of each label (1., 2., ...) make the buckets sort in the right order in tables and graphs.")
    mistakes(["- No ELSE: rows that match nothing show blank.", "- Measuring aging from the invoice date instead of the due date."])
    h2("Show a number for one condition only (FILTER)")
    para("FILTER calculates a number with its own condition, so you can show, for example, total invoices and invoices on hold side by side.")
    code('FILTER("Sales Measures"."Dollars" USING ("Markets"."Region" = \'EASTERN REGION\'))', "V", "FILTER syntax", source=UG + ", 'Edit the Formula for a Column' (Oracle sample)")
    steps(["In Edit Column Formula click **Filter...**.", "Start with the number column, then build the condition from descriptive columns.", "Click **OK** and give the column a heading."],
          result="The column shows the number for the condition only; other columns are not affected.")
    h2("Count correctly and set the aggregation rule")
    para("Some subject areas have one row per invoice *line* or *distribution*. Counting invoice numbers there counts lines. Use COUNT(DISTINCT):")
    code('COUNT(DISTINCT "Invoice Details"."Invoice Number")', "P", "Distinct invoice count (Payables Invoices - Transactions Real Time)", "Add the column; compare with the invoice count in the Payables work area for the same filters.", "Counts match.")
    para("The **Aggregation Rule** list in the Edit Column Formula dialog controls how a number rolls up (Sum, Average, Count, Count Distinct, Min, Max).")
    conflict("Earlier material placed the aggregation rule in Column Properties. In Oracle's documentation it is in the **Edit Column Formula** dialog; totals are added in the view's **Layout** pane.")
    h2("Rank and Top N")
    table([["Need", "Function (Oracle syntax)"],
           ["Rank, 1 = highest", "`RANK(expr)`"], ["Top or bottom n", "`TOPN(expr, n)`, `BottomN(expr, n)`"],
           ["Running total", "`RSUM(expr)`"], ["Moving average of n rows", "`MAVG(expr, n)`"]], [70, 100])
    para("For a Top 10 list without formulas: Criteria tab > **Show Selection Steps Pane** > on the supplier column click **Then, New Step** > **Apply a Condition** > **Top/Bottom** > Top `10` based on your number.")
    note("Ties share a rank (1, 1, 3, ...), so a rank filter of 10 or less can return more than ten rows. The Top/Bottom selection step returns exactly the number you ask for.")
    exercise("AP aging analysis", "Use CASE, COUNT(DISTINCT) and a pivot total.",
             ["Create an analysis on **Payables Invoices - Installments Real Time** with supplier, invoice number, due date and remaining amount.",
              "Add an **Aging Bucket** column with the CASE formula above.",
              "Filter to remaining amount greater than 0.",
              "Add a pivot table: rows = Aging Bucket, measures = remaining amount, with a grand total.",
              "Check three installments by hand."],
             "Four buckets in order 1 to 4; the grand total equals the unpaid total for the same filters in Payables.")


# ====================================================================== 4
def ch4():
    chapter("Filters and Prompts")
    h2("Filters with AND / OR")
    steps(["**Criteria** tab > **Filters** pane > **Create a filter for the current Subject Area** > choose a column.",
           "Pick an **Operator** (is equal to / is in, is between, is greater than) and a **Value**. Click **OK**.",
           "Add more filters. They join with **AND**; click the word **AND** to switch it to **OR**.",
           "Optional: select **Protect Filter** so a dashboard prompt can never change it.",
           "Save a filter for reuse: Filters pane > **More options** > **Save Filters** (it becomes a named filter in the catalog)."],
          result="Results show only rows that meet the conditions.")
    mistakes("- No date filter on a transaction subject area: the report reads all history and is slow.")
    h2("Let users choose: is prompted")
    para("Setting a filter's operator to **is prompted** tells OTBI the value will come from a prompt. One analysis then serves every business unit, period or supplier.")
    d = drawing(64)
    flowrow(d, ["Prompt: user picks\nBusiness Unit BU1", "Filter on Business Unit\nis prompted", "Analysis returns\nBU1 rows only"], y=8, h=48)
    figure(d, "A prompt passes its value to an is prompted filter.", UG + ", 'About Prompted Filters' and 'How Dashboard Prompts and Analysis Prompts Interact'.")
    h3("Create a prompt in the analysis")
    steps(["**Prompts** tab > **New** > **Column Prompt** > choose the column.",
           "Click **Custom Label** and type the label, for example `Business Unit`.",
           "Choose the **Operator** (is equal to / is in) and **User Input** (Choice List, Check Boxes, Radio Buttons, List Box, Text Field).",
           "Set a **Default selection** if users usually want the same value.",
           "Click **OK** and save. Preview it in the **Display** pane."],
          result="When the analysis opens, users pick a value and the results filter to it.")
    placeholder("New Prompt dialog", "The New Prompt dialog for Business Unit showing Custom Label, Operator, User Input = Choice List, Options and Default selection.", "Prompts tab > New > Column Prompt", UG + ", 'Create Column Prompts'.")
    h2("Cascading prompts")
    para("A cascading (constrained) prompt narrows its list based on another prompt: pick a business unit, and the supplier list shows only that unit's suppliers.")
    steps(["Create one prompt containing two column prompts: **Business Unit** first, then **Supplier**.",
           "Edit the Supplier prompt, open **Options**, and set it to limit its values by the Business Unit prompt.",
           "Preview: choose a business unit, then open the supplier list."],
          result="The supplier list shows only suppliers with data for the chosen business unit.")
    v = pod("Label of the option that limits prompt values by another prompt", "Open a column prompt's Options section and record the label.", "An option such as 'Limit values by'.")
    note("Both prompts must be in the same prompt. Confirm the option's label in your pod (%s)." % v)
    h2("Use the chosen value in a title or formula (presentation variable)")
    steps(["In the column prompt, set **Set a variable** to **Presentation Variable** and name it, for example `pv_bu`.",
           "In a title view or narrative, show the value with `@{pv_bu}{All business units}` (the text in the second braces is the default).",
           "In a formula, wrap text values in quotes, as below."],
          result="The title shows the business unit the user picked, or the default when nothing is picked.")
    code("'@{pv_bu}{All business units}'", "V", "Presentation variable with default value", source=UG + ", 'Syntax for Referencing Variables'")
    h2("Filter using another analysis")
    para("Operator **is based on the results of another analysis** filters a column to the values another saved analysis returns, for example only suppliers that have invoices on hold. Choose the saved analysis, the column to use and the relationship (for example *is equal to any*). Keep the list small: big lists slow the report.")
    exercise("One AP report for every business unit", "Use is prompted filters and a cascading prompt.",
             ["Add filters with **is prompted** on Business Unit, Supplier and Invoice Date in an analysis on **Payables Invoices - Transactions Real Time**.",
              "Add a protected filter for standard invoices.",
              "Create a prompt with Business Unit, Supplier (limited by Business Unit) and Invoice Date (is between).",
              "Test three combinations."],
             "The supplier list follows the business unit; results show only the chosen values; the standard-invoice filter never changes.")


# ====================================================================== 5
def ch5():
    chapter("Interactive Views")
    para("Add views on the **Results** tab with **New View**, change them with **Edit View**, and arrange them in the **Compound Layout**.")
    h2("Pivot tables with totals and percentages")
    steps(["**New View** > **Pivot Table**, then **Edit View**.",
           "In the **Layout** pane drag columns to **Rows**, **Columns** and **Measures**.",
           "Click the **Totals** button beside Rows or Columns and choose **After** for grand totals.",
           "Percent of total: on the measure click **More Options** > **Duplicate Layer**, then **Show Data As** > **Percent of** > **Column**.",
           "Running total: **More Options** > **Display as Running Sum**."],
          result="The pivot shows totals, a percent-of-total column and, if chosen, a running sum that ends at the total.")
    h2("Graphs")
    steps(["**New View** > **Graph** > choose a type, for example **Bar**.",
           "**Edit View**: drag the number to the bars and a column to group or colour by.",
           "To let users flip through values, drag a column to **Sections** and select **Display as Slider**."],
          result="A graph that updates with the same filters and prompts as the table.")
    h2("Highlight exceptions (conditional formatting)")
    steps(["Criteria tab > column **Options** > **Column Properties** > **Conditional Format** tab.",
           "**Add Condition** > choose the column to test, the operator and the value, for example amount **is greater than** `10000`.",
           "Choose the format (font colour, background, bold) and click **OK**."],
          result="Values that meet the condition stand out in tables and pivots.")
    h2("Let users switch columns or views")
    bullets(["**Column selector:** **New View** > **Column Selector**; add alternative columns (for example Business Unit, Supplier Type) so users regroup every view from one drop-down.",
             "**View selector:** **New View** > **View Selector**; move a table, a graph and a pivot into **Views Included** so users pick how to see the data."])
    h2("Click one view to filter another (master-detail)")
    d = drawing(70)
    box(d, 0, 12, 160, 50, "Master: pivot by Business Unit", "Send Master-Detail Events\non channel BUChoice")
    box(d, 322, 12, 160, 50, "Detail: graph", "Listen to Master-Detail Events\non channel BUChoice")
    arrow(d, 160, 37, 322, 37, label="user clicks BU1")
    figure(d, "Clicking a value in the master view filters the detail view.", UG + ", 'Link Views in Master-Detail Relationships'.")
    steps(["On the master column: **Column Properties** > **Interaction** > **Value** > **Primary Interaction** = **Send Master-Detail Events**; enter channel `BUChoice`.",
           "On the detail view: **Edit View**, drag the same column into its **Prompts** area, click **Done**.",
           "**View Properties** > select **Listen to Master-Detail Events** (Table and Pivot: Style tab; Graph: General tab) and enter `BUChoice`."],
          result="Clicking a business unit in the pivot redraws the graph for that unit only.")
    mistakes("- Channel names are case-sensitive: `BUChoice` is not `buchoice`.")
    h2("Drill to a detail report (action link)")
    steps(["On the column: **Column Properties** > **Interaction** > **Value** > **Primary Interaction** = **Action Links** > **Add Action Link**.",
           "Enter **Link Text**, click **Create New Action** > **Navigate to BI Content**, and select the detail analysis.",
           "In the detail analysis, add **is prompted** filters on the same columns."],
          result="Clicking a supplier opens the detail analysis filtered to that supplier.",
          why_t="The clicked value is passed as a prompt value; the detail analysis only uses it through an is prompted filter.")
    exercise("Supplier spend page", "Combine a pivot, a graph, a highlight and a drill link.",
             ["Build a pivot of amount by Business Unit and a bar graph of amount by month.",
              "Link them with master-detail on channel `BUChoice`.",
              "Highlight amounts above an agreed threshold.",
              "Add an action link on Supplier to a supplier detail analysis."],
             "Clicking a business unit filters the graph; large amounts are highlighted; clicking a supplier opens its filtered detail.")


# ====================================================================== 6
def ch6():
    chapter("Dashboards")
    h2("Build a dashboard")
    steps(["Browse Catalog > **Create** > **Dashboard**. Enter a name and choose a folder under `/Shared Folders/Custom/...`. Click **OK**.",
           "In the **Dashboard Builder**, drag **Column** objects onto the page and **Section** objects into the columns.",
           "From the **Catalog** pane, drag saved analyses into sections.",
           "Add a prompt: drag a saved dashboard prompt, or click **New** > **Dashboard Prompt**. Make sure each analysis has **is prompted** filters on the prompted columns.",
           "**Tools** > **Prompts Buttons on Current Page** to show **Apply** and **Reset**.",
           "Add an **Action Link Menu** for links to detail reports. Click **Save**, then **Preview**."],
          result="One prompt drives every analysis on the page; links open filtered detail.")
    d = drawing(118)
    from reportlab.graphics.shapes import Rect as R
    d.add(R(0, 0, 482, 114, fillColor=colors.white, strokeColor=NAVY, strokeWidth=1))
    box(d, 8, 84, 466, 24, "Prompt section: Ledger, Period", fill=AMBERBG, stroke=AMBER)
    box(d, 8, 36, 228, 42, "Column 1: GL summary")
    box(d, 246, 36, 228, 42, "Column 2: AP summary")
    box(d, 8, 6, 466, 24, "Action link menu: journal detail | AP aging | AR aging")
    figure(d, "A simple finance dashboard page.", UG + ", 'Add Content to Dashboard Pages'.")
    placeholder("Dashboard Builder", "The Dashboard Builder with the Dashboard Objects pane, the Catalog pane, a page with a prompt section and two analyses, and the Save and Preview buttons.", "Browse Catalog > Create > Dashboard", UG + ", 'Create Your First Dashboard'.")
    h2("Let users keep their choices")
    steps(["Open the dashboard, make your prompt selections and sorts.", "**Page Options** > **Save Current Customization**, give it a name, optionally make it your default.",
           "Later: **Page Options** > **Apply Saved Customization**."],
          result="The page reopens with the saved selections.")
    h2("Share it")
    bullets(["Save dashboards and their analyses under `Shared Folders/Custom`; Oracle updates do not change that folder.",
             "Give access to **roles**, not individual people (Chapter 8).",
             "To copy a finished page to the team's main dashboard: **Tools** > **Publish Page to Dashboard**.",
             "Test as a second user with different data access before telling users."])
    mistakes(["- Analyses on the page without is prompted filters: they ignore the prompt.", "- Too many analyses on one page: each one runs when the page opens."])
    exercise("Finance Controller Dashboard", "Build, wire and share a dashboard.",
             ["Create `Finance Controller` in your training folder with a Ledger and Period prompt.",
              "Add GL, AP and AR summary analyses (each with is prompted filters).",
              "Add an action link menu to three detail analyses.",
              "Save a customization for the last closed period; open the page as the second user."],
             "One prompt drives all three analyses; links open filtered detail; the second user sees only their own data.")


# ====================================================================== 7
def ch7():
    chapter("Agents: Scheduled Reports and Alerts")
    para("An agent sends an analysis or dashboard page to people on a schedule. With a condition, it sends only when something needs attention, for example when invoices are on hold.")
    d = drawing(68)
    flowrow(d, ["General", "Schedule", "Condition\n(optional)", "Delivery\nContent", "Recipients", "Destinations"], y=10, h=48)
    figure(d, "The agent editor tabs in the order you fill them.", UG + ", 'Create Agents to Deliver Content'.")
    h2("Create a scheduled agent")
    steps(["Browse Catalog > **Create** > **Agent**.",
           "**General**: choose whose data the agent runs as. Running as each recipient means people get only their own data.",
           "**Schedule**: frequency, start date and time, time zone.",
           "**Condition**: leave **Do not use a condition** to always send, or **Use a condition** > **Create**, based on an analysis returning rows.",
           "**Delivery Content**: subject, the analysis or dashboard page, and the format (for example PDF or Excel).",
           "**Recipients**: **Add Recipient** for users or roles, or **Add Email Recipient**.",
           "**Destinations**: **Home Page and Dashboard** for alerts in OTBI, **Devices** for email.",
           "Save it under `Shared Folders/Custom`, then click **Run Agent Now** to test."],
          result="Recipients receive the content now and then on schedule; with a condition, only when the condition analysis returns rows.",
          why_t="The agent runs the condition analysis first and sends content only when it returns rows, using the security of the user chosen on the General tab.")
    note(["- Oracle runs up to 20 agents at the same time; spread schedules out.",
          "- Pause a schedule from the agent's **More** menu > **Disable Schedule**."], "Good to know")
    mistakes(["- Running as an owner with wide access and sending to people with less access: they see data they shouldn't.",
              "- Scheduling an analysis with no date filter."])
    exercise("Invoices-on-hold alert", "Send an email only when there is something to act on.",
             ["Save an analysis listing invoices on hold above a threshold, with a rolling date filter.",
              "Create an agent: daily schedule; condition = that analysis returns rows; deliver it as Excel to the AP supervisor role.",
              "Click **Run Agent Now**."],
             "An alert appears on the Home page and the email arrives; on a day with no held invoices, nothing is sent.")


# ====================================================================== 8
def ch8():
    chapter("Organising, Sharing and Moving Reports")
    h2("Folder rules")
    table([["Do", "Why"],
           ["Save shared work under `Shared Folders/Custom`, private work in `My Folders`", "Oracle updates do not change these folders"],
           ["Use a clear structure, for example `Custom/Finance/AP/Dashboards`", "People find reports; permissions are set once per folder"],
           ["To change a delivered report, use its **Customize** option or copy it into Custom", "The original stays safe and keeps working"],
           ["Don't save in `My Folders/Temp` or `Draft`", "These are cleaned out automatically"]], [95, 75])
    h2("Give access with permissions")
    steps(["Browse Catalog > **Catalog** > find the folder.",
           "**More** > **Permissions** > **Add users/roles** > search for the role and add it.",
           "Choose the permission: **Open** (or Read) to run, **Modify** to change, **Full Control** for owners. Apply to the folder's contents.",
           "Click **OK** and test with a user in that role."],
          result="Users in the role can open everything in the folder; nobody else can.")
    h2("Move reports to another environment (archive and unarchive)")
    d = drawing(70)
    flowrow(d, ["TEST: select folder\n> Archive", ".catalog file\nsaved on your PC", "PROD: select Custom\nfolder > Unarchive"], y=10, h=48)
    figure(d, "Moving reports between environments.", UG + ", 'Migrate Content to Other Catalogs'.")
    steps(["Source: **Catalog** > select the folder > **Tasks** pane > **Archive**. Select **Keep Timestamps**; select **Keep Permissions** only if the same roles exist in the target. Click **OK** > **Save File**.",
           "Target: **Catalog** > select the target `Custom` folder > **Tasks** pane > **Unarchive** > **Browse** to the file.",
           "**Replace**: **None** the first time (never overwrite); **All** when you re-deploy a fix.",
           "**ACL**: **Inherit** so items take the target folder's permissions. Click **OK**.",
           "Check progress under your user menu > **My Account** > **Unarchive Jobs**."],
          result="The folder and its reports appear in the target and run there with the target folder's permissions.")
    mistakes("- Archiving a dashboard without the analyses and prompts it uses: links break in the target. Archive the whole project folder.")
    exercise("Move your dashboard", "Archive and unarchive a folder.",
             ["Archive your training folder (Keep Timestamps, no permissions).", "Unarchive it into `OTBI Training/Test` with Replace = None and ACL = Inherit.",
              "Open the copied dashboard and check its permissions."],
             "The copy runs and its permissions match the Test folder.")


# ====================================================================== 9
def ch9():
    chapter("Performance and Troubleshooting")
    h2("Five habits for fast reports")
    table([["#", "Habit", "Why"],
           ["1", "Filter every transaction report on a date or period", "Oracle: queries on large transaction tables must be time bound"],
           ["2", "Keep only the columns you show", "Unused columns still add work"],
           ["3", "Use one subject area when you can", "Each extra subject area is a separate query"],
           ["4", "Filter on key columns (business unit, ledger, period), not on calculated ones", "The database can use its indexes"],
           ["5", "Show summaries and drill to detail; move big extracts to BI Publisher", "Views have row limits; OTBI is not an extract tool"]], [8, 80, 82])
    para("Source: " + AG + ", 'Maximize Query Performance'.")
    h2("Common problems and the first thing to check")
    table([["Problem", "Likely cause", "First check"],
           ["No data, but a colleague sees data", "Data access (business unit, ledger) or a filter", "Remove filters; compare roles and data access"],
           ["Subject area not in the list", "Job role lacks the subject area's duty role", "Ask the administrator to check the role (below)"],
           ["Can't open a shared report", "Folder permissions", "Read/Open on the report and its folders"],
           ["Totals too high", "A header amount repeated on lines", "Use the line amount; check the grain; COUNT(DISTINCT)"],
           ["Prompt has no effect", "Filter not is prompted, or protected", "Change the filter operator"],
           ["'View Display Error. Exceed configured maximum number of allowed input records'", "Too many rows", "Add filters, summarise"],
           ["Amounts show as zero", "Missing currency exchange rate", "Check rates or your currency preference"],
           ["Report is slow", "No date filter, many columns, several subject areas", "Apply the five habits"]], [52, 58, 60])
    para("Sources: " + AG + ", 'Troubleshoot Issues with Analyses and Dashboards'; training guide attachment, Module 9.")
    h2("Security in plain terms")
    para("Two things must both be in place before a user sees rows:")
    table([["What", "Gives", "Example (Oracle 26A)"],
           ["Duty role for the subject area", "The subject area appears", "Payables Invoice Transaction Analysis Duty for Payables Invoices - Transactions Real Time"],
           ["Data security and data access", "The rows come back", "Access to the business unit, plus a policy granting the Report Payables privilege"]], [46, 40, 84])
    note("Oracle's 26A guide documents a real case: the seeded **Accounts Payable Specialist** role lacks the **Report Payables** privilege, so payables analyses return no data. The fix is a custom role with a Business Unit data security policy granting Report Payables. Users also need **BI Author Role** to create analyses.", "Documented no-data cause")
    para("Sources: " + SAF + " (Special Considerations); " + SER + ", 'Business Intelligence Roles'.")
    h2("Find slow reports")
    para("Administrators can analyse the **OTBI Performance Real Time** subject area (six months of history): add **Report Name** from the OTBI Report folder and **Total Execution Time** from Derived Metrics, sort descending, and bucket the times with the CASE formula in Section 3.2.")
    exercise("Fix a slow, wrong report", "Apply the habits and the problem table.",
             ["Take the trainer's report (no date filter, extra columns, header amount at line level).",
              "Add a period filter, remove unused columns, swap the header amount for the line amount.",
              "Run it again and compare the total with the Fusion page."],
             "The report runs faster and the total now matches the Fusion page.")


# ====================================================================== 10
def ch10():
    chapter("Practice Scenarios and Capstone")
    h2("Check before you share")
    d = drawing(64)
    flowrow(d, ["Agree the\nexpected total", "Match a\nFusion page", "Check sample\nrows", "Test two\nusers", "Sign off"], y=8, h=48)
    figure(d, "Validation before sharing a report.", "Training guide attachment, Module 9.")
    table([["Check", "Expected", "Actual", "OK"], ["Total vs Fusion page", "", "", ""], ["Sample rows vs source", "", "", ""], ["User A vs User B", "", "", ""], ["Empty and busy periods", "", "", ""]], [70, 40, 40, 20], zebra=False)
    h2("Practice scenarios")
    table([["#", "Module", "Question", "Subject area", "Skills"],
           ["S1", "GL", "Balance by account for a period", "General Ledger - Transactional Balances Real Time", "Period prompt, drill to journals"],
           ["S2", "AP", "What we owe by supplier and age", "Payables Invoices - Installments Real Time", "CASE buckets, pivot totals"],
           ["S3", "AR", "Open receivables by customer", "Receivables - Payment Schedules Real Time", "Date logic, prompts, agent"],
           ["S4", "Procurement", "Received but not invoiced", "Procurement - Procure To Pay Real Time", "Highlighting differences"],
           ["S5", "Inventory", "On hand by subinventory", "Inventory - Inventory Balance Real Time", "Pivot, master-detail"],
           ["S6", "Order Mgmt", "Order lines not yet shipped", "Order Management - Order Lines Real Time", "View selector, filters"],
           ["S7", "HCM", "Headcount and absences by department", "Worker Assignment + Absence Real Time", "Two subject areas, security"]], [10, 22, 44, 56, 38])
    h2("Capstone")
    para("Each participant builds a small reporting pack for one module and presents it:")
    table([["Item", "Must include"],
           ["Analysis 1", "A CASE bucket column, a prompted filter and a presentation variable in the title"],
           ["Analysis 2", "A pivot with totals and percent of total, and a highlight"],
           ["Dashboard", "A prompt (cascading if possible), master-detail and a drill link"],
           ["Agent", "Sends only when there are exceptions"],
           ["Sharing", "Saved in Custom, permission by role, archived to a .catalog file"],
           ["Validation", "The check table above, completed"]], [35, 135])
    expected("Correct totals, sensible filters, a secured folder, a working agent, and a short explanation of the choices made.")


# ====================================================================== APPENDICES
REFS = [
    ("OTBI library (all guides)", "https://docs.oracle.com/en/cloud/saas/otbi/", "Entry page"),
    ("Creating Analyses and Dashboards in OTBI (PDF)", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/creating-analyses-and-dashboards-oracle-transactional-business-intelligence.pdf", "Main user guide for Chapters 2-8"),
    ("Edit Formulas or Calculated Measures", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/edit-formulas-or-calculated-measures.html", "Edit Column Formula, FILTER"),
    ("Functions", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/functions.html", "Function reference (Appendix A)"),
    ("Combine Subject Areas in Analyses", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/combine-subject-areas-analyses.html", "Two subject areas"),
    ("Create Filters for Columns", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/create-filters-columns.html", "Filters, AND/OR"),
    ("How Dashboard Prompts and Analysis Prompts Interact", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/advanced-techniques-how-dashboard-prompts-analysis-prompts-interact.html", "is prompted, cascading prompts"),
    ("Create Prompts", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/create-prompts.html", "Column and variable prompts"),
    ("Reference Stored Values in Variables", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/advanced-techniques-reference-stored-values-variables.html", "Presentation variables"),
    ("Edit Various Types of Views", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/edit-various-types-views.html", "Pivots, selectors"),
    ("Modify the Layout of Data in Views", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/modify-layout-data-views.html", "Totals, running sums, percent of"),
    ("Link Views in Master-Detail Relationships", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/link-views-master-detail-relationships.html", "Master-detail"),
    ("Add Actions to Analyses", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/add-actions-analyses.html", "Action links"),
    ("Create Your First Dashboard", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/create-your-first-dashboard.html", "Dashboards"),
    ("Save and Restore Dashboard State", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/save-restore-dashboard-state.html", "Saved customizations"),
    ("Automate Business Processes with Agents", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/automate-business-processes-deliveries.html", "Agents"),
    ("Assign Access Permissions", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/assign-access-permissions.html", "Permissions"),
    ("Migrate Content to Other Catalogs", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/migrate-content-other-catalogs.html", "Archive and unarchive"),
    ("Administering OTBI (PDF)", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-admin/administering-oracle-transactional-business-intelligence.pdf", "Performance, troubleshooting"),
    ("Tune Query Performance", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-admin/tune-query-performance.html", "Performance habits"),
    ("Troubleshooting (administrator guide)", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-admin/troubleshooting.html", "Common problems"),
    ("Subject Areas for OTBI in Financials 26A (PDF)", "https://docs.oracle.com/en/cloud/saas/financials/26a/faofb/subject-areas-for-transactional-business-intelligence-in-financials.pdf", "Financials subject areas, duty roles"),
    ("Subject Areas for OTBI in Procurement 26A (PDF)", "https://docs.oracle.com/en/cloud/saas/procurement/26a/faopb/subject-areas-for-transactional-business-intelligence-in-procurement.pdf", "Procurement subject areas"),
    ("Subject Areas for OTBI in SCM 26A (PDF)", "https://docs.oracle.com/en/cloud/saas/supply-chain-and-manufacturing/26a/faosm/subject-areas-for-transactional-business-intelligence-in-scm.pdf", "SCM subject areas"),
    ("Subject Areas for OTBI in HCM (PDF, current)", "https://docs.oracle.com/en/cloud/saas/human-resources/faohb/subject-areas-for-transactional-business-intelligence-in-hcm.pdf", "HCM subject areas"),
    ("Creating and Administering Analytics and Reports for Financials 26A (PDF)", "https://docs.oracle.com/en/cloud/saas/financials/26a/occar/creating-and-administering-analytics-and-reports-for-financials.pdf", "Folders, saving content"),
    ("Securing ERP 26A (PDF)", "https://docs.oracle.com/en/cloud/saas/applications-common/26a/faser/securing-erp.pdf", "BI roles, duty roles"),
    ("Video: Get Started with Analyses and Dashboards (Oracle Learning)", "https://www.youtube.com/watch?v=vnus3RBZzrs", "Overview"),
    ("Video: Do More with Analyses (Oracle Learning)", "https://www.youtube.com/watch?v=_RGEFAL4VSk", "Formulas and more"),
    ("Video: Create Your First Dashboard (Oracle Learning)", "https://www.youtube.com/watch?v=qQfcCFG2ZAM", "Dashboards"),
    ("Oracle University: Oracle SCM Cloud: Reporting and Analytics using OTBI", "https://learn.oracle.com/ols/course/oracle-scm-cloud-reporting-and-analytics-using-otbi/88258/128790", "Oracle University course"),
]


def appendices():
    chapter("Function Cheat Sheet", label="A", appendix=True)
    para("Syntax from " + UG + ", 'Expression Editor Reference' (verified).")
    table([["Function", "Syntax", "Use"],
           ["CASE", "CASE WHEN cond THEN value ... ELSE value END", "Buckets, labels"],
           ["IFNULL", "IFNULL(expr, value)", "Replace blanks"],
           ["FILTER", "FILTER(measure USING condition)", "A number for one condition"],
           ["COUNT DISTINCT", "COUNT(DISTINCT expr)", "Count each value once"],
           ["SUM, AVG, MIN, MAX", "SUM(expr)", "Totals"],
           ["RANK / TOPN / BottomN", "RANK(expr); TOPN(expr, n)", "Rankings"],
           ["RSUM / MAVG", "RSUM(expr); MAVG(expr, n)", "Running total, moving average"],
           ["CURRENT_DATE", "CURRENT_DATE", "Today"],
           ["TIMESTAMPDIFF", "TIMESTAMPDIFF(SQL_TSI_DAY, d1, d2)", "Days (or MONTH, YEAR) between dates"],
           ["TIMESTAMPADD", "TIMESTAMPADD(SQL_TSI_MONTH, -3, CURRENT_DATE)", "Date three months ago"],
           ["YEAR / MONTH", "YEAR(expr); MONTH(expr)", "Parts of a date"],
           ["CAST", "CAST(expr AS CHAR(20))", "Change data type"],
           ["CONCAT / UPPER / SUBSTRING", "CONCAT(a, b); UPPER(expr)", "Text"],
           ["ROUND", "ROUND(expr, 2)", "Round numbers"],
           ["Presentation variable", "@{name}{default}", "Value chosen in a prompt"]], [36, 78, 56], mono_cols=(1,))
    chapter("Glossary", label="B", appendix=True)
    table([["Term", "Meaning"],
           ["Action link", "A link on a column value that opens another report or page"],
           ["Agent", "Sends reports on a schedule or when a condition is met"],
           ["Aggregation rule", "How a number rolls up: Sum, Count, Average"],
           ["Cascading prompt", "A prompt whose list depends on another prompt"],
           ["Catalog", "Where analyses, dashboards, prompts and agents are saved"],
           ["Duty role", "Security role that makes a subject area available"],
           ["Grain", "What one row represents"],
           ["is prompted", "Filter operator that takes its value from a prompt"],
           ["Master-detail", "Clicking one view filters another"],
           ["Presentation variable", "Holds a prompt value for titles and formulas"],
           ["Protected filter", "A filter prompts cannot change"],
           ["Subject area", "A set of folders and columns about one business topic"]], [45, 125])
    chapter("Pod Checks, Corrections and Next Level", label="C", appendix=True)
    para("Run each check in your 26A training pod before training and record the result.")
    table([["ID", "Ch.", "Item", "Test", "Confirms it"]] + [[a, b, c, d, e] for a, b, c, d, e in POD], [12, 9, 50, 55, 44])
    h3("Items verified against Oracle documentation")
    table([["Item", "Source"]] + [[i, s] for i, s in VER], [70, 100])
    h3("Corrections to the earlier course material")
    table([["Earlier material", "Oracle 26A position"],
           ["Subject area *Payables Invoices - Real Time*", "**Payables Invoices - Transactions Real Time**"],
           ["*Real Time vs Historical* subject areas", "All OTBI subject areas in the 26A guides are Real Time"],
           ["Navigator > Reports and Analytics", "Navigator > Tools > Reports and Analytics"],
           ["Aggregation rule in Column Properties", "In the Edit Column Formula dialog"],
           ["Trainer timings and day plans; draft markings", "Removed"]], [80, 90])
    h3("Topics kept for an expert follow-up session")
    para("These were in version 1.0 and are left out here because they need administrator rights or deep BI knowledge: time series functions (AGO, TODATE), EVALUATE, set operations (union, minus), writing logical SQL and the Issue SQL page, session, repository and global variables, reading BI Server logs, local-dimension joins, and security policy design. Oracle's user and administrator guides (Appendix D) cover them.")
    chapter("References", label="D", appendix=True)
    para("Only official Oracle pages and videos on Oracle's official YouTube channel (Oracle Learning). Every link was opened on %s." % CHECKED)
    data = [[Paragraph(x, ss["CellB"]) for x in ["Title", "URL", "Covers", "Checked"]]]
    for t, u, c in REFS:
        data.append([Paragraph(md(t), ss["Cell"]), Paragraph('<link href="%s" color="#1F6F8B">%s</link>' % (u, u), ss["CellMono"]), Paragraph(md(c), ss["Cell"]), Paragraph(CHECKED, ss["Cell"])])
    t = Table(data, colWidths=[46 * mm, 70 * mm, 38 * mm, 16 * mm], repeatRows=1)
    t.setStyle(TableStyle([("GRID", (0, 0), (-1, -1), 0.4, LINE), ("BACKGROUND", (0, 0), (-1, 0), NAVY), ("VALIGN", (0, 0), (-1, -1), "TOP")]))
    STORY.append(t)
