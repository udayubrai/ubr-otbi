# -*- coding: utf-8 -*-
"""Trainer practice workbook: build every demo yourself before the sessions."""
import os, sys
import engine
from engine import *
from reportlab.platypus import Paragraph, Spacer, Table, TableStyle, NextPageTemplate, PageBreak, Flowable
from reportlab.platypus.tableofcontents import TableOfContents
from reportlab.lib.utils import ImageReader

engine.SHORT = "OTBI Trainer Practice Workbook"
UG = "Oracle, *Creating Analyses and Dashboards in Oracle Transactional Business Intelligence* (F41281-21)"
AG = "Oracle, *Administering Oracle Transactional Business Intelligence* (F41280-23)"
CAF = "Oracle, *Creating and Administering Analytics and Reports for Financials 26A*, 'Configure Deep Links'"
DL = "Oracle, *Implementing Applications 26A*, 'Deep Links'"
MAN = "the training manual *Oracle OTBI: Beyond the Basics* (v2.0)"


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
        c.setFillColor(colors.HexColor("#DCE6F0")); c.setFont("Body-Bold", 11); c.drawString(24 * mm, h - 40 * mm, "TRAINER PREPARATION")
        c.setFillColor(colors.white); c.setFont("Body-Bold", 30)
        c.drawString(24 * mm, h - 62 * mm, "OTBI Trainer Practice Workbook")
        c.setFont("Body", 15); c.setFillColor(colors.HexColor("#DCE6F0"))
        c.drawString(24 * mm, h - 76 * mm, "Build every demo yourself, step by step, before each session")
        c.drawString(24 * mm, h - 84 * mm, "including deep links and the OTBI-to-BI Publisher link")
        c.setFont("Body-Bold", 13); c.setFillColor(colors.white)
        c.drawString(24 * mm, h - 102 * mm, "Oracle Fusion Cloud Applications Release 26A")
        y = h * 0.40 - 22 * mm
        for lab, val in [("Companion to", "Oracle OTBI: Beyond the Basics (manual v2.0) and the training outline V7"),
                         ("Version", "1.0"), ("Date", "2 December 2026"), ("For", "The trainer, before the 5 advanced sessions")]:
            c.setFont("Body-Bold", 11); c.setFillColor(colors.HexColor("#DCE6F0")); c.drawString(24 * mm, y, lab)
            c.setFont("Body", 11); c.drawString(62 * mm, y, val); y -= 8 * mm


def lab(code_, title, goal, show, prep, stps, result, say, wrong, ref):
    """One practice lab: what to build, the steps, what you should see, what to say, what to do if it fails."""
    h2("Lab %s: %s" % (code_, title))
    table([["Goal", goal], ["You will show", show], ["Before you start", prep], ["Manual reference", ref]], [34, 136], zebra=False)
    steps(stps)
    expected(result)
    engine._box("Say this in the session", say, TEAL, BLUEBG)
    mistakes(wrong)


# ====================================================================== FRONT
def front():
    STORY.append(Cover()); STORY.append(NextPageTemplate("body"))
    chapter("How to Use This Workbook", label=None)
    para("This workbook turns the training manual into hands-on practice. Work through each lab in your own pod before the session it belongs to. By the end you will have built, saved and tested every demo you will show, and you will know where each step can go wrong.")
    h3("Each lab gives you")
    table([["Part", "What it is for"],
           ["Goal / You will show", "What you build and the point it proves to participants"],
           ["Steps", "Exact clicks and values, in order"],
           ["Expected result (green)", "What you should see; if you don't, check the red box"],
           ["Say this (blue)", "One or two sentences to explain the idea in plain business words"],
           ["Common mistakes (red)", "What usually goes wrong and the quick fix"]], [50, 120])
    h3("Sessions and the labs that prepare them")
    table([["Session", "Lessons", "Time", "Practise these labs"],
           ["1", "Recap of 1-4, 6 Security, 7 Performance", "1 h 40 min", "0, 1, 2, 3"],
           ["2", "8 Dashboards (with deep links)", "2 h", "4, 5"],
           ["3", "9 Validation", "1 h", "6"],
           ["4", "5 Advanced (with OTBI to BI Publisher)", "2 h", "7, 8, 9, 10"],
           ["5", "10 Guided Development: GL, AP, AR", "2 h", "11, 12"]], [18, 72, 26, 54])
    h3("About column and folder names")
    para("Folder names inside a subject area can differ slightly between pods. In every lab, find a column by typing part of its name in the search box at the top of the **Subject Areas** pane, then drag it in. In formulas, never type a column path: in **Edit Formula** click **Column >** and pick it, so OTBI writes the exact name for you. Formulas tagged *VALIDATE IN YOUR POD* show the expected shape; confirm them the first time you build the lab.")
    note("Keep a practice log as you go (template in Appendix B): what you built, where you saved it, anything that behaved differently from this workbook. That log becomes your session crib sheet.", "Tip")
    STORY.append(PageBreak())
    p = Paragraph("Contents", ss["H1"]); p._hdr = "Contents"; STORY.append(p); STORY.append(Rule())
    STORY.append(TableOfContents(levelStyles=[ss["TOC0"], ss["TOC1"]], dotsMinLevel=0))


# ====================================================================== READY
def ready():
    chapter("Get Your Pod Ready", label=None)
    h2("Readiness checklist")
    table([["Check", "How", "Tick"],
           ["You can open reporting", "Navigator > Tools > Reports and Analytics > **Browse Catalog**", ""],
           ["You can create analyses", "Browse Catalog > **Create** shows **Analysis**, **Dashboard**, **Agent** (needs BI Author Role)", ""],
           ["You see the class subject areas", "Create > Analysis lists Payables, Receivables, General Ledger, Supplier and Procurement subject areas", ""],
           ["Two test users with different business units", "Ask your security administrator; note their names in your log", ""],
           ["Deep Links work area opens", "Navigator > Tools > **Deep Links** (needs the View Administration Link privilege)", ""],
           ["Data exists", "Payables invoices, Receivables transactions and GL balances for at least two recent periods", ""],
           ["Basic material shared", "Participants have the OTBI Report User Guide and the basic-training recordings (prerequisite on slide 5)", ""]], [52, 104, 14], zebra=False)
    lab("0", "Create your practice folders", "A tidy place to save every demo.", "Where shared reports belong.",
        "None.",
        ["Navigator > Tools > Reports and Analytics > **Browse Catalog**.",
         "In the **Folders** pane open **Shared Folders** > **Custom**.",
         "Click **New** > **Folder**, name it `OTBI Training`, click **OK**.",
         "Inside it create `Trainer Demos`, `Dashboards` and `Participant Work`.",
         "On `Trainer Demos` click **More** > **Permissions**; add the training participants' role with **Open** (Read) access."],
        "Shared Folders > Custom > OTBI Training shows three subfolders; a test user can open `Trainer Demos` but not change it.",
        "Shared work always goes under Custom. Oracle's updates never touch it, and we give access to roles, not to individual people.",
        ["- Saving in My Folders: nobody else can see it.", "- Creating folders outside Custom: Oracle updates may change them."],
        "Manual Chapter 8 (p. 20)")


# ====================================================================== SESSION 1
def session1():
    chapter("Session 1: Recap, Security and Performance", label=None)
    lab("1", "Quick recap build: AP invoice listing", "Rebuild the core skills from the basic course in one go.",
        "Subject area, filters, a prompt, a pivot with totals and formatting.",
        "Pick a business unit with invoices in the last three months.",
        ["Browse Catalog > **Create** > **Analysis** > select **Payables Invoices - Transactions Real Time**.",
         "Search for and add: **Business Unit Name**, **Supplier Name**, **Invoice Number**, **Invoice Date** and an invoice amount column.",
         "In the **Filters** pane add: Invoice Date **is between** two dates covering the last three months; Business Unit **is prompted**.",
         "**Prompts** tab > **New** > **Column Prompt** > Business Unit; **Custom Label** `Business Unit`; **User Input** Choice List.",
         "**Results** tab > **New View** > **Pivot Table**: rows Supplier Name, measures the amount; **Totals** after rows.",
         "Column Properties on the amount > **Conditional Format**: amount **is greater than** a value you choose (for example 10,000) > bold red.",
         "Save as `Shared Folders/Custom/OTBI Training/Trainer Demos/01 AP Invoice Listing`."],
        "Choosing a business unit filters the results; the pivot shows each supplier with a grand total; large invoices are red.",
        "This is everything from the basic course in one report. Today we build on it: who sees what, how to keep reports fast, then dashboards and smarter calculations.",
        ["- No date filter: the report reads all history and is slow.",
         "- Header amount repeated on line rows: totals look too high. Use the line or distribution amount for totals."],
        "Manual Chapters 2-4 (pp. 6-13)")
    lab("2", "Security: why two people see different numbers", "See data security working before you explain it.",
        "The same report giving different rows to two users, and the checks for “I can't see my data”.",
        "Two test users with different business units.",
        ["Sign in as test user A and run `01 AP Invoice Listing` with no prompt value. Note the row count and total.",
         "Sign out; sign in as test user B and run it. Note the row count and total.",
         "As yourself, open Navigator > Tools > **Security Console** > **Users**, open each test user, and compare their roles.",
         "Write the three-step check from the right column of the table below on your slide notes."],
        "User A and user B get different rows and totals from the same report, with no change to the report.",
        "OTBI uses the same security as Fusion. If a user can't see a business unit in Fusion, they won't see it in a report. Different totals for different people are expected, not an error.",
        ["- Testing only as yourself: as an administrator you may see everything.",
         "- Forgetting to sign out and in after a role change: new roles apply to a new session."],
        "Manual Chapter 9.3 (p. 23)")
    table([["Complaint", "First check"],
           ["“I can't see the subject area”", "The user's job role lacks the duty role for that subject area"],
           ["“My report is empty but my colleague's isn't”", "Filters first; then the user's data access (business unit, ledger)"],
           ["“I can't open the shared report”", "Folder permissions on the report's folder"]], [70, 100])
    lab("3", "Performance: before and after", "Show how one filter changes the speed.",
        "A slow report becoming fast with a date filter and fewer columns.",
        "Lab 1 saved.",
        ["Open `01 AP Invoice Listing`, **Save As** `03 Slow Version`, remove the date filter and add five extra columns you don't need.",
         "Run it and note how long it takes to appear (count roughly or use a stopwatch).",
         "Put the date filter back and remove the extra columns. Run again and compare.",
         "Optional, if you can open **OTBI Performance Real Time**: create an analysis with **Report Name** (OTBI Report folder) and **Total Execution Time** (Derived Metrics), sort by execution time descending."],
        "The filtered, lean version returns noticeably faster. The optional analysis lists your two runs with their execution times.",
        "Three habits keep reports fast: always filter on a date or period, show only the columns you need, and use one subject area when you can.",
        ["- Measuring only once: the second run can be faster because of caching. Run each version twice."],
        "Manual Chapter 9.1 and 9.4 (pp. 22-23)")
    code('SELECT "OTBI Report"."Report Name" s_1, "Derived metrics"."Total Execution Time" s_2\nFROM "OTBI Performance Real Time"\nORDER BY 2 DESC', "V",
         "Slowest reports (optional, for administrators)", source=AG + ", 'Analyze Query Performance'")


# ====================================================================== SESSION 2
def session2():
    chapter("Session 2: Dashboards and Deep Links", label=None)
    lab("4", "Finance dashboard with a shared prompt and drill to detail", "Build the dashboard you will demonstrate.",
        "One prompt driving two reports, click-to-filter between them, and a link to detail.",
        "Lab 1 saved. Create a second analysis `04 AP by Month` (Business Unit, invoice month or period, amount; Business Unit **is prompted**) and a detail analysis `04 Supplier Detail` (Supplier Name **is prompted**, invoice lines).",
        ["Browse Catalog > **Create** > **Dashboard**; name `Finance Demo`; location `Shared Folders/Custom/OTBI Training/Dashboards`; **OK**.",
         "In the Dashboard Builder drag two **Column** objects; drag a **Section** into each.",
         "From the **Catalog** pane drag `01 AP Invoice Listing` into column 1 and `04 AP by Month` into column 2.",
         "Click **New** > **Dashboard Prompt**, choose the Payables subject area, add a Business Unit column prompt, save it in the Dashboards folder and drag it above the columns.",
         "**Tools** > **Prompts Buttons on Current Page** > show **Apply** and **Reset**. **Save**, then **Preview**.",
         "Edit `01 AP Invoice Listing`: on Supplier Name, **Column Properties** > **Interaction** > **Value** > **Action Links** > **Add Action Link** > **Create New Action** > **Navigate to BI Content** > select `04 Supplier Detail`. Save.",
         "Back on the dashboard: **Page Options** > **Save Current Customization** with your favourite business unit."],
        "Choosing a business unit refreshes both reports; clicking a supplier opens its detail filtered to that supplier; the saved customization reopens your choice.",
        "A dashboard puts the reports a manager checks every week on one page. One choice at the top drives everything, and any number can be clicked for the detail behind it.",
        ["- A report ignores the prompt: its filter isn't set to **is prompted**.",
         "- The detail opens unfiltered: the detail analysis needs an **is prompted** filter on Supplier Name."],
        "Manual Chapters 5.6 and 6 (pp. 15-17)")
    h2("Deep links: how they work")
    para("A deep link is a web address that opens a specific Fusion page directly, for example a supplier's record, without clicking through menus. In OTBI you put a deep link behind a column value, so a user clicks a supplier name in a report and lands on that supplier in Fusion.")
    d = drawing(78)
    flowrow(d, ["OTBI report:\nuser clicks a supplier", "Action link builds the\ndeep-link address", "Fusion opens that\nsupplier's page"], y=14, h=52)
    figure(d, "From a value in a report straight to the Fusion record.", DL + "; " + CAF + ".")
    table([["Part of the address", "Meaning (Oracle)", "Example"],
           ["`https://<pod-name>/.../faces/deeplink`", "Your pod's host name and the deep-link entry point", "Copy it from the Deep Links work area"],
           ["`objType`", "The kind of object or page", "`SUPPLIER`"],
           ["`objKey`", "Which record, as name=value", "`SupplierNumber=1001`"],
           ["`action`", "What to open: NONE (overview), VIEW, CREATE or EDIT", "`VIEW`"],
           ["`returnApp`, `returnAppParams`", "Optional: adds a Return button back to the report", "`AnalyticsApp` (needs BI registered as a third-party application)"]], [52, 70, 48])
    para("Source: " + DL + " (URL pattern, parameters, Deep Links work area); " + CAF + " (action link steps). If the action doesn't match the page, or the user lacks the privilege, Fusion opens the high-level page instead.")
    lab("5", "Deep link from a supplier report to the supplier record", "Make a supplier name clickable so it opens that supplier in Fusion.",
        "A report value opening the exact Fusion record in a new window.",
        "Access to Navigator > Tools > **Deep Links**; a supplier you can open in Fusion.",
        ["Open Navigator > Tools > **Deep Links**. Search for the supplier entry (object type `SUPPLIER`) and copy its URL into your practice log.",
         "Browse Catalog > **Create** > **Analysis** > **Supplier - Supplier Real Time**. Add **Supplier Name** and **Supplier Number**. Save as `05 Supplier Deep Link`.",
         "On **Supplier Name**: **Column Properties** > **Interaction** > **Value** > **Primary Interaction** = **Action Links**; select **Do not display in a pop-up if only one action link is available at runtime**.",
         "**Add Action Link** > **Link Text** `Open supplier in Fusion` > **Create New Action** > **Navigate to a Web Page**.",
         "Paste the URL from step 1 and change it to the pattern below, with `@{1}` where the supplier number goes.",
         "Click **Define Parameters** > **Add Parameter**: name `1`, prompt `Supplier Number`, type **Column Value**, value = the Supplier Number column; select **Hidden**.",
         "Click **Options** > select **Open in New Window**. **OK**, **OK**, save.",
         "Run it and click a supplier name."],
        "A new browser tab opens that supplier's page in Fusion. If you hide the Supplier Number column, the link still works.",
        "Reports tell you what needs attention; deep links take you straight to the record to act on it, with no searching.",
        ["- The page opens blank or on a search page: check the host name, the object type spelling, the key name (SupplierNumber) and the action. Oracle says a wrong or unavailable action falls back to the overview page.",
         "- The user lacks access to the supplier page: they land on a high-level page or get no access. Deep links respect Fusion security."],
        "Manual Chapter 5.6 (p. 15); Oracle deep-link guides above")
    code("https://<pod-name>/fscmUI/faces/deeplink?objType=SUPPLIER&objKey=SupplierNumber=@{1}&action=VIEW", "P",
         "Supplier deep-link URL (host path and object entry)", "Compare with the URL copied from Navigator > Tools > Deep Links; keep the host and path exactly as Oracle shows them.",
         "Clicking a supplier opens its record; Oracle's pattern is .../faces/deeplink?objType=...&objKey=...&action=...")
    note("Oracle's Financials guide also shows deep links into transaction pages with a Return button. That version needs the BI Server registered once in Setup and Maintenance (**Manage Third Party Applications** > Create > application name `AnalyticsApp`, partner name `Analytics Server`). Ask your administrator if you want the Return button; the simple version above works without it.", "Optional: Return button")


# ====================================================================== SESSION 3
def session3():
    chapter("Session 3: Validation", label=None)
    lab("6", "Prove the numbers match Fusion", "Reconcile a report total before you trust it.",
        "Matching an OTBI total to a Fusion page, checking sample rows and testing two users.",
        "Lab 1 saved; access to the Payables work area.",
        ["Run `01 AP Invoice Listing` for one business unit and one month. Write down the total and the invoice count.",
         "In Fusion, open the Payables invoices page, search with the same business unit and dates, and note the count and total.",
         "Pick three invoices and compare supplier, date and amount between the report and the Fusion page.",
         "Run the report as test user A and test user B (Lab 2) and note who sees what.",
         "Try a month with no invoices and your busiest month.",
         "Fill in the check table below."],
        "Report and Fusion totals match (or you can explain the difference, for example cancelled invoices or a different date); the three sample invoices match.",
        "We never share a report until its numbers match a Fusion screen. Five quick checks, written down, give everyone confidence in the figures.",
        ["- Totals too high: amounts at a lower level of detail than the header repeat the header amount. Use line amounts, or count invoices with COUNT(DISTINCT).",
         "- A small difference: check the date used (invoice date versus accounting date) and cancelled or unvalidated invoices."],
        "Manual Chapter 10.1 (p. 24)")
    table([["Check", "Expected", "Actual", "OK"], ["Total vs Fusion page", "", "", ""], ["Invoice count", "", "", ""], ["Three sample invoices", "", "", ""],
           ["User A vs user B", "", "", ""], ["Empty month / busy month", "", "", ""]], [70, 40, 40, 20], zebra=False)


# ====================================================================== SESSION 4
def session4():
    chapter("Session 4: Advanced Calculations and the BI Publisher Link", label=None)
    lab("7", "Aging buckets with CASE", "Group open invoices into age bands.",
        "A calculated column that turns dates into Current / 1-30 / 31-60 / Over 60 days.",
        "Unpaid invoices exist.",
        ["Create an analysis on **Payables Invoices - Installments Real Time**: Supplier Name, Invoice Number, the installment **Due Date** and the remaining (unpaid) amount.",
         "Filter remaining amount **is greater than** 0.",
         "Add the Due Date column a second time, then **Options** > **Edit Formula** > **Custom Headings** > heading `Aging Bucket`.",
         "Delete the formula text, type the CASE formula below, and replace each due-date reference using **Column >** so the path is exact.",
         "Add a pivot: rows Aging Bucket, measures remaining amount, grand total after. Save as `07 AP Aging`."],
        "Four buckets in order 1 to 4, with a grand total equal to the open amount for the same filters.",
        "With one formula we turn dates into age bands, so managers see straight away how much is overdue and by how long, without exporting to Excel.",
        ["- Buckets in the wrong order: start each label with a number (1., 2., ...).", "- Using the invoice date: aging must start from the due date."],
        "Manual Chapter 3.2 (p. 8)")
    code("CASE\n  WHEN TIMESTAMPDIFF(SQL_TSI_DAY, \"Installment Details\".\"Due Date\", CURRENT_DATE) <= 0  THEN '1. Current'\n  WHEN TIMESTAMPDIFF(SQL_TSI_DAY, \"Installment Details\".\"Due Date\", CURRENT_DATE) <= 30 THEN '2. 1-30 days'\n  WHEN TIMESTAMPDIFF(SQL_TSI_DAY, \"Installment Details\".\"Due Date\", CURRENT_DATE) <= 60 THEN '3. 31-60 days'\n  ELSE '4. Over 60 days'\nEND", "P",
         "Aging CASE formula (due-date column path)", "Insert the due-date column with Column > and run against three installments.", "Each installment lands in the right bucket.")
    lab("8", "A number for one condition (FILTER) and a correct count", "Show total invoices and invoices on hold side by side; count invoices, not lines.",
        "FILTER and COUNT(DISTINCT).",
        "Lab 1 saved; some invoices on hold.",
        ["Open `01 AP Invoice Listing`, **Save As** `08 Holds and Counts`.",
         "Add the amount column again; **Edit Formula** > **Filter...**; choose the amount, then build the condition on the hold-status column (pick the value from the list). Heading `Amount on Hold`.",
         "Add the invoice number column again; **Edit Formula**; wrap it as `COUNT(DISTINCT ...)`. Heading `Invoices`.",
         "Remove Invoice Number and Invoice Date from the table so each row is one supplier."],
        "Each supplier row shows total amount, amount on hold and the number of invoices; the count matches Fusion, not the number of lines.",
        "FILTER answers “how much of this is on hold?” in the same report. COUNT(DISTINCT) makes sure we count invoices, not invoice lines.",
        ["- FILTER condition built on a number column: the condition must use descriptive columns only.",
         "- Counting without DISTINCT on a line-level subject area: the count is too high."],
        "Manual Chapters 3.3 and 3.4 (p. 9)")
    code('FILTER("Sales Measures"."Dollars" USING ("Markets"."Region" = \'EASTERN REGION\'))', "V", "FILTER pattern (Oracle sample)", source=UG + ", 'Edit the Formula for a Column'")
    lab("9", "Top 10 suppliers", "Rank suppliers by spend and keep the top ten.",
        "Rankings without Excel.",
        "Lab 8 saved.",
        ["Open `08 Holds and Counts`, **Save As** `09 Top Suppliers`.",
         "Criteria tab > **Show Selection Steps Pane** > on Supplier Name click **Then, New Step** > **Apply a Condition**.",
         "Choose **Top/Bottom** > Top `10` based on the amount > **OK**.",
         "Optional: add a column with `RANK(` amount `)` to show the rank number. Sort descending by amount."],
        "Exactly ten suppliers, largest first.",
        "Top lists focus attention: the ten suppliers that matter most this period, refreshed every time the report runs.",
        ["- Using a rank filter of 10 or less: ties share a rank, so you can get more than ten rows. The selection step gives exactly ten."],
        "Manual Chapter 3.5 (p. 9)")
    lab("10", "OTBI to BI Publisher: show a formatted report on the dashboard", "Put a BI Publisher (formatted) report next to OTBI analyses.",
        "Where OTBI stops and BI Publisher takes over, on one page.",
        "Any BI Publisher report you can run (for example a delivered Payables report).",
        ["Open the `Finance Demo` dashboard > **Page Options** > **Edit Dashboard**.",
         "Add a new page: **Add Dashboard Page** > name `Formatted Reports`.",
         "From the **Catalog** pane find the BI Publisher report and drag it into a section.",
         "Click the section object's **Properties** and choose whether to show it embedded on the page or as a link. **Save** and **Preview**."],
        "The page shows the BI Publisher report (or its link) with its own toolbar to change layout, format and export.",
        "Use OTBI to explore and analyse; use BI Publisher when you need a formatted document such as a statement, or to send many copies automatically. Both can sit on the same dashboard.",
        ["- Expecting OTBI to print pixel-perfect documents or burst to many recipients: that is BI Publisher's job.",
         "- If an agent will deliver this page, Oracle requires the BI Publisher report output and the agent format to be PDF."],
        "Manual Chapter 1.3 (p. 5); " + UG + ", 'Add Content to Dashboard Pages'")


# ====================================================================== SESSION 5
def session5():
    chapter("Session 5: Guided Development (GL, AP, AR)", label=None)
    para("In the final session participants build one report per area with you. Build each one yourself first, using the steps below, so you can guide them and spot problems quickly.")
    lab("11", "GL: balance by account for a period, drilling to journals", "A trial-balance style view with a link to journal detail.",
        "Period prompt, pivot, and drill from an account to its journals.",
        "A ledger with posted journals in the last two periods.",
        ["Create `11 GL Balances` on **General Ledger - Transactional Balances Real Time**: Ledger, Fiscal Period, the natural account segment and the period activity and ending balance columns.",
         "Filters: Ledger **is equal to** your ledger; Fiscal Period **is prompted**; add a period prompt.",
         "Create `11 GL Journal Detail` on **General Ledger - Journals Real Time** with the account, period, journal name and amounts; account and period **is prompted**.",
         "On the account column of `11 GL Balances` add an action link **Navigate to BI Content** to `11 GL Journal Detail`.",
         "Optional trend: add a prior-period column with **f(...)** > **Time Series** > AGO (if the function list offers time series for this subject area)."],
        "Choosing a period shows balances by account; clicking an account opens its journals for that period; totals match the Fusion trial balance.",
        "Finance teams can check any balance and see the journals behind it in two clicks.",
        ["- Mixing ledgers with different calendars: filter on one ledger.", "- AGO missing from the list: this subject area doesn't support it; skip the optional step."],
        "Manual Chapter 10.2, scenario S1 (p. 24)")
    lab("12", "AR: open receivables by customer with an alert", "Open amounts by customer and an email when items are overdue.",
        "A prompted report and an agent that sends only when needed.",
        "Open receivables exist.",
        ["Create `12 AR Open Items` on **Receivables - Payment Schedules Real Time**: Business Unit, Customer Name, Transaction Number, Due Date, remaining amount. Filter remaining amount > 0; Business Unit **is prompted**.",
         "Save a copy `12 AR Overdue` with an extra filter Due Date **is less than** today (use the CURRENT_DATE option or a SQL filter).",
         "Browse Catalog > **Create** > **Agent**: **Schedule** weekly; **Condition** > **Use a condition** > based on `12 AR Overdue` returning rows; **Delivery Content** `12 AR Overdue` as Excel; **Recipients** yourself.",
         "Save the agent in `Trainer Demos` and click **Run Agent Now**."],
        "You receive the overdue list by email (and as a Home page alert); with no overdue items the agent sends nothing.",
        "The report shows what customers owe; the alert makes sure the collections team hears about overdue items without having to look.",
        ["- Agent sends to everyone the owner's data: on the **General** tab run the agent as each recipient so they get only their own data."],
        "Manual Chapters 7 and 10.2, scenario S3 (pp. 18, 24)")
    h2("AP report for the session")
    para("For AP, reuse Labs 1, 7 and 8: participants build the invoice listing, add aging buckets and the on-hold amount. You already have finished versions to show if anyone falls behind.")


# ====================================================================== APPENDICES
def appendices():
    chapter("Likely Questions and Short Answers", label="A", appendix=True)
    table([["Question", "Answer"],
           ["Why does my colleague see different numbers?", "OTBI uses Fusion security; each person sees only the data they are allowed to see."],
           ["Can I join my own table or spreadsheet?", "Not in OTBI. Use BI Publisher or ask IT."],
           ["Why is my total too high?", "The report mixes header amounts with line rows. Use line amounts or COUNT(DISTINCT)."],
           ["Why didn't the prompt change my report?", "The report's filter must be set to is prompted on the same column."],
           ["Why is my report slow?", "Add a date filter, remove unused columns, use one subject area."],
           ["Can a report open the Fusion record?", "Yes, with a deep link behind a column value (Lab 5)."],
           ["Can I get the report by email?", "Yes, with an agent; add a condition so it sends only when needed (Lab 12)."],
           ["When do I need BI Publisher?", "Formatted documents, sending many personalised copies, very large extracts."],
           ["Where should I save my reports?", "Shared Folders/Custom for shared work; My Folders for private drafts."],
           ["My deep link opens a blank page?", "Check the host name, object type, key name and action; check you can open that page in Fusion."]], [62, 108])
    chapter("Practice Log", label="B", appendix=True)
    table([["Lab", "Saved as (catalog path)", "Worked first time?", "Notes for the session"]] + [[str(i), "", "", ""] for i in range(0, 13)], [12, 70, 28, 60], zebra=False)
    chapter("Pod Checks and References", label="C", appendix=True)
    table([["ID", "Item", "Test", "Confirms it"]] + [[a, c, d, e] for a, b, c, d, e in POD], [12, 52, 58, 48])
    h3("Oracle references")
    refs = [("Deep Links (Implementing Applications 26A)", "https://docs.oracle.com/en/cloud/saas/applications-common/26a/facia/deep-links.html"),
            ("Creating and Administering Analytics and Reports for Financials 26A (Configure Deep Links)", "https://docs.oracle.com/en/cloud/saas/financials/26a/occar/creating-and-administering-analytics-and-reports-for-financials.pdf"),
            ("Creating Analyses and Dashboards in OTBI", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/creating-analyses-and-dashboards-oracle-transactional-business-intelligence.pdf"),
            ("Add Actions to Analyses", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/add-actions-analyses.html"),
            ("Create Your First Dashboard", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/create-your-first-dashboard.html"),
            ("Automate Business Processes with Agents", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/automate-business-processes-deliveries.html"),
            ("Refine Selections of Data (Top/Bottom steps)", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/refine-selections-data.html"),
            ("Administering OTBI", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-admin/administering-oracle-transactional-business-intelligence.pdf")]
    data = [[Paragraph(x, ss["CellB"]) for x in ["Title", "URL"]]] + [[Paragraph(md(t), ss["Cell"]), Paragraph('<link href="%s" color="#1F6F8B">%s</link>' % (u, u), ss["CellMono"])] for t, u in refs]
    t = Table(data, colWidths=[62 * mm, 108 * mm], repeatRows=1)
    t.setStyle(TableStyle([("GRID", (0, 0), (-1, -1), 0.4, LINE), ("BACKGROUND", (0, 0), (-1, 0), NAVY), ("VALIGN", (0, 0), (-1, -1), "TOP")]))
    STORY.append(t)
