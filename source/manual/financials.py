# -*- coding: utf-8 -*-
"""OTBI Financials Report Workbook: GL, AP, AR, FA, CM. Original wording; facts from Oracle 26A guides."""
import os
import engine
from engine import *
from reportlab.platypus import Paragraph, Spacer, Table, TableStyle, NextPageTemplate, PageBreak, Flowable
from reportlab.platypus.tableofcontents import TableOfContents
from reportlab.lib.utils import ImageReader

engine.SHORT = "OTBI Financials Report Workbook"
SAF = "Oracle, *Subject Areas for Transactional Business Intelligence in Financials 26A*"
UG = "Oracle, *Creating Analyses and Dashboards in Oracle Transactional Business Intelligence* (F41281-21)"
CAF = "Oracle, *Creating and Administering Analytics and Reports for Financials 26A*"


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
            c.drawImage(img, 24 * mm if left else w - 24 * mm - iw * s, h - band / 2 - ih * s / 2, iw * s, ih * s)
        c.setFillColor(colors.HexColor("#DCE6F0")); c.setFont("Body-Bold", 11); c.drawString(24 * mm, h - 40 * mm, "PRACTICAL REPORT WORKBOOK")
        c.setFillColor(colors.white); c.setFont("Body-Bold", 30)
        c.drawString(24 * mm, h - 62 * mm, "OTBI Financials Reports")
        c.setFont("Body", 15); c.setFillColor(colors.HexColor("#DCE6F0"))
        c.drawString(24 * mm, h - 76 * mm, "15 ready-to-build reports for General Ledger, Payables,")
        c.drawString(24 * mm, h - 84 * mm, "Receivables, Fixed Assets and Cash Management")
        c.setFont("Body-Bold", 13); c.setFillColor(colors.white)
        c.drawString(24 * mm, h - 102 * mm, "Oracle Fusion Cloud Applications Release 26A")
        y = h * 0.40 - 22 * mm
        for lab, val in [("Version", "1.0"), ("Date", "4 December 2026"), ("For", "Report users and trainers who already know the OTBI basics"),
                         ("Companion to", "Oracle OTBI: Beyond the Basics (manual v2.0) and the Trainer Practice Workbook")]:
            c.setFont("Body-Bold", 11); c.setFillColor(colors.HexColor("#DCE6F0")); c.drawString(24 * mm, y, lab)
            c.setFont("Body", 11); c.drawString(62 * mm, y, val); y -= 8 * mm


def report(code_, title, question, sa, row, timecol, duty, cols, filters, extra_steps, result, check, tip):
    """One report card."""
    h2("%s: %s" % (code_, title))
    table([["Business question", question], ["Subject area (26A)", "**%s**" % sa], ["One row is", row],
           ["Time folder follows", timecol], ["Users need", duty]], [38, 132], zebra=False)
    h3("Columns to add")
    para("Search for each name in the **Subject Areas** pane; labels can differ slightly in your pod. " + "; ".join(cols) + ".")
    h3("Filters")
    para(filters)
    h3("Build it")
    steps(["Navigator > Tools > Reports and Analytics > **Browse Catalog** > **Create** > **Analysis** > select **%s**." % sa,
           "Add the columns above (drag or double-click). Put descriptive columns first and amounts last.",
           "In the **Filters** pane add the filters above; set the ones users will change to **is prompted**."] + extra_steps +
          ["Click **Results**, check the rows and totals, then save under `Shared Folders/Custom/...` with a clear name."])
    expected(result)
    note(check, "Check before you share")
    if tip:
        why(tip)


# ====================================================================== FRONT
def front():
    STORY.append(Cover()); STORY.append(NextPageTemplate("body"))
    chapter("How to Use This Workbook", label=None)
    para("This workbook gives you fifteen practical Financials reports to build in OTBI: three each for General Ledger, Payables, Receivables, Fixed Assets and Cash Management. Each report card tells you which question it answers, which 26A subject area to use, what one row means, which columns and filters to add, what you should see and what to check before sharing it.")
    table([["Area", "Reports"],
           ["General Ledger (GL)", "Journal Lines, Account Balances, Period Status"],
           ["Payables (AP)", "Invoice Register, Unpaid Installments, Invoices on Hold"],
           ["Receivables (AR)", "Transaction Register, Open Receivables, Receipt Applications"],
           ["Fixed Assets (FA)", "Asset Balances, Depreciation, Asset Transactions"],
           ["Cash Management (CM)", "Bank Statements, Statement Balances, External Cash Transactions"]], [45, 125])
    note(["- Subject area names, row levels, time links and duty roles come from Oracle's 26A Financials subject-area guide.",
          "- Column names are given as you will see them in most pods; search for them rather than relying on exact folder paths.",
          "- Practise in a test environment and follow your company's data rules."], "About the facts in this workbook")
    STORY.append(PageBreak())
    p = Paragraph("Contents", ss["H1"]); p._hdr = "Contents"; STORY.append(p); STORY.append(Rule())
    STORY.append(TableOfContents(levelStyles=[ss["TOC0"], ss["TOC1"]], dotsMinLevel=0))


# ====================================================================== PART 1
def part1():
    chapter("OTBI Essentials")
    h2("What OTBI does")
    para("OTBI lets you build reports on live Fusion data by picking columns from Oracle's prepared **subject areas**, with no SQL for everyday reports. You see only the rows your Fusion security allows. If a column you need is not in any subject area, OTBI cannot add it; that is when a BI Publisher report is considered.")
    d = drawing(70)
    flowrow(d, ["Subject area\n(a business topic)", "Folder\n(a group of related columns)", "Column\n(one field in your report)"], y=10, h=50)
    figure(d, "How a subject area is organised.", UG + ", 'Create Your First Analysis'; " + CAF + ", 'How Data Is Structured for Analytics'.")
    h2("Three ideas that prevent most mistakes")
    table([["Idea", "What it means", "Why it matters"],
           ["Numbers vs descriptions", "Amounts and counts add up; names, dates and codes describe them", "Graphs and totals need at least one number"],
           ["What one row means", "Each subject area returns rows at one level: invoice distribution, payment schedule, journal line and so on", "If a header amount repeats on several rows, the total is too high"],
           ["Security", "The same report can show different rows to different people", "Different totals for different users are expected, not an error"]], [36, 72, 62])
    h2("The standard build path")
    steps(["Navigator > Tools > Reports and Analytics > **Browse Catalog**.",
           "**Create** > **Analysis** > choose the subject area.",
           "Add columns from the folders (drag or double-click).",
           "Add filters: always a date or period, plus business unit, ledger or book.",
           "**Results**: check rows, totals and column order.",
           "Title view > **Edit**: give the report a clear title.",
           "Column **Options** > **Column Properties**: number formats, highlights.",
           "**Save**: `Shared Folders/Custom/...` to share, `My Folders` for yourself."],
          result="A saved report that answers one business question and runs quickly.")
    h2("OTBI or BI Publisher?")
    table([["Need", "Use"],
           ["Explore live data, filter, total, chart, dashboards, alerts", "OTBI"],
           ["A column that no subject area offers, or complex custom logic", "BI Publisher (with your technical team)"],
           ["Formatted documents such as statements, or one report split and sent to many people", "BI Publisher"]], [120, 50])


# ====================================================================== GL
def gl():
    chapter("General Ledger Reports")
    table([["Subject area", "Answers questions like (Oracle)"],
           ["General Ledger - Journals Real Time", "What journals were created for a given account by source for this period?"],
           ["General Ledger - Transactional Balances Real Time", "What is the balance of an account for a period, and which journals make it up?"],
           ["General Ledger - Period Status Real Time", "What are the period statuses for a given set of ledgers?"]], [70, 100])
    para("All three need the **General Ledger Transaction Analysis Duty** (Oracle 26A). Source: " + SAF + ".")
    report("GL1", "Journal Lines", "Which journals hit an account in a period, from which source, and for how much?",
           "General Ledger - Journals Real Time", "A journal line (or the subledger reference behind it)", "GL Effective Date",
           "General Ledger Transaction Analysis Duty",
           ["Ledger Name", "Period Name", "Journal Batch Name", "Journal Name", "Journal Source", "Journal Category", "Accounting Date",
            "account segments (for example Natural Account, Cost Center)", "Entered Debit, Entered Credit", "Accounted Debit, Accounted Credit"],
           "Ledger **is equal to** your ledger; Period **is prompted**; optionally Journal Source or Category.",
           ["Add a pivot table with account in rows and Accounted Debit and Credit as measures, with a grand total."],
           "One row per journal line for the chosen period; accounted debits equal accounted credits in total.",
           "Compare the period total for one account with the account inquiry in General Accounting.",
           "Because subledger journals can show one row per subledger reference, add only the columns you need to keep the list readable.")
    report("GL2", "Account Balances by Period", "What is the opening balance, activity and closing balance for each account?",
           "General Ledger - Transactional Balances Real Time", "A GL balance (account, period, currency)", "Fiscal Period",
           "General Ledger Transaction Analysis Duty",
           ["Ledger", "Fiscal Period", "Currency", "Balancing Segment", "Natural Account", "Cost Center", "beginning balance, period activity and ending balance amounts"],
           "Ledger **is equal to** your ledger; Fiscal Period **is prompted**; currency to your ledger currency.",
           ["Add a pivot by natural account with totals; add an action link on the account to the GL1 report (Navigate to BI Content)."],
           "Balances by account for the chosen period; clicking an account opens its journal lines.",
           "Totals match the trial balance or Inquire and Analyze Balances for the same ledger, period and currency.",
           "Oracle also offers *General Ledger - Balances Real Time*, which reads balances from the Essbase cube; the transactional version used here works at GL balance level and links naturally to journals.")
    report("GL3", "Period Status", "Which periods are open, closed or future for each ledger?",
           "General Ledger - Period Status Real Time", "A fiscal date in the ledger's calendar", "Fiscal Period",
           "General Ledger Transaction Analysis Duty",
           ["Ledger Name", "Period Name", "Period Start Date", "Period End Date", "Period Status", "Accounting Calendar"],
           "Ledger **is in** the ledgers you close; fiscal year **is prompted**.",
           ["Because rows are at fiscal-date level, remove date columns you don't need, or count distinct periods, to get one line per period."],
           "A list of periods per ledger with their status, ready for the month-end checklist.",
           "Compare with the Period Status page in General Accounting.",
           None)


# ====================================================================== AP
def ap():
    chapter("Payables Reports")
    table([["Subject area", "Answers questions like (Oracle)"],
           ["Payables Invoices - Transactions Real Time", "Which invoices are on hold and preventing period close? Which are pending approval?"],
           ["Payables Invoices - Installments Real Time", "What is the total unpaid invoice amount by supplier for a period?"],
           ["Payables Payments - Disbursements Real Time", "What invoices were included in this payment? Total paid by bank account?"]], [70, 100])
    conflict("Some learning material lists a *Payables Invoices - Holds Real Time* subject area. It is not in Oracle's 26A Financials subject-area guide; invoice holds are reported from **Payables Invoices - Transactions Real Time**, which Oracle documents for questions such as *Which invoices or invoice lines are placed on hold?*")
    note("Oracle 26A: the seeded **Accounts Payable Specialist** role lacks the **Report Payables** privilege, so its users see no data in OTBI Payables reports until a custom role adds a Business Unit data security policy with that privilege.", "Known no-data cause")
    report("AP1", "Invoice Register", "Which invoices did we receive, from whom, for how much and in what status?",
           "Payables Invoices - Transactions Real Time", "An invoice distribution", "Invoice Date",
           "Payables Invoice Transaction Analysis Duty",
           ["Business Unit Name", "Supplier Name", "Supplier Site", "Invoice Number", "Invoice Date", "Invoice Type", "Invoice Currency", "Invoice Amount", "validation or approval status", "Accounting Date"],
           "Invoice Date **is between** a date range (or prompted); Business Unit **is prompted**; optional status.",
           ["Because rows are distributions, set the invoice amount column to show once per invoice: remove line and distribution columns, or count invoices with COUNT(DISTINCT) on Invoice Number."],
           "One row per invoice with its supplier, amount and status for the chosen dates and business unit.",
           "Invoice count and total match a search with the same filters in the Payables Invoices work area.",
           "If the total looks too high, a header amount is repeating on distribution rows: keep only invoice-level columns.")
    report("AP2", "Unpaid Installments by Due Date", "How much do we owe, to whom, and when is it due?",
           "Payables Invoices - Installments Real Time", "An invoice payment schedule (installment)", "Invoice Date (filter separately on Due Date)",
           "Payables Invoice Transaction Analysis Duty",
           ["Business Unit Name", "Supplier Name", "Invoice Number", "Invoice Date", "Installment Number", "Due Date", "Gross Amount", "Remaining Amount", "Payment Status"],
           "Remaining Amount **is greater than** 0; Business Unit **is prompted**; Due Date range optional.",
           ["Sort by Due Date ascending; add an aging column with CASE (see the training manual, Chapter 3.2) and a pivot of remaining amount by bucket."],
           "Open installments sorted by due date, with overdue ones at the top; the total equals the unpaid amount.",
           "Remaining total matches the Payables aging or unpaid invoices view for the same business unit and date.",
           None)
    report("AP3", "Invoices on Hold", "Which invoices are on hold, why, and since when?",
           "Payables Invoices - Transactions Real Time", "An invoice distribution (hold details are attached to the invoice)", "Invoice Date",
           "Payables Invoice Transaction Analysis Duty",
           ["Business Unit Name", "Supplier Name", "Invoice Number", "Invoice Date", "Invoice Amount", "hold name, hold reason, hold date and release status (from the holds folder)"],
           "Hold release status **is equal to** not released (pick the value from the list); Business Unit **is prompted**.",
           ["Remove amount totals or use COUNT(DISTINCT) on Invoice Number: an invoice with several holds appears on several rows."],
           "A list of invoices currently on hold with the reason, ready for follow-up.",
           "Spot-check three invoices in the Payables invoice page to confirm the hold and its reason.",
           "Turn this into an agent that emails the AP supervisor only when the list is not empty (training manual, Chapter 7).")


# ====================================================================== AR
def ar():
    chapter("Receivables Reports")
    table([["Subject area", "Answers questions like (Oracle)"],
           ["Receivables - Transactions Real Time", "What is the total of all transactions for the period by business unit or customer?"],
           ["Receivables - Payment Schedules Real Time", "What is the original and remaining amount due by customer and due date? Which invoices are disputed?"],
           ["Receivables - Standard Receipts Application Details Real Time", "What receipts are not applied? What is the total of receipt applications for the period?"]], [70, 100])
    report("AR1", "Transaction Register", "What invoices, credit memos and debit memos did we raise, for whom and for how much?",
           "Receivables - Transactions Real Time", "A transaction distribution", "Receivables Transaction Date",
           "Receivables Transaction Analysis Duty",
           ["Business Unit Name", "Customer Name", "Customer Account Number", "Transaction Number", "Transaction Date", "Transaction Type", "Transaction Class", "Currency", "transaction amount"],
           "Transaction Date range (prompted); Business Unit **is prompted**; optional Transaction Type.",
           ["Pivot by Transaction Class (invoice, credit memo, debit memo) to see the mix, with totals."],
           "One line per transaction (keep line and distribution columns out) with totals by class.",
           "The period total by business unit matches the Receivables transaction search or the AR to GL reconciliation.",
           "Rows are distributions: adding line or account columns multiplies rows. Keep the register at transaction level.")
    report("AR2", "Open Receivables by Due Date", "What does each customer still owe, and how overdue is it?",
           "Receivables - Payment Schedules Real Time", "A payment schedule of a transaction (receipts excluded)", "Payment Due Date",
           "Receivables Transaction Analysis Duty",
           ["Business Unit Name", "Customer Name", "Transaction Number", "Transaction Date", "Due Date", "Original Amount Due", "Remaining Amount Due", "Currency", "dispute amount (if used)"],
           "Remaining Amount Due **is greater than** 0; Business Unit and Customer **is prompted** (cascading).",
           ["Add an aging bucket column with CASE on Due Date and a pivot by customer and bucket."],
           "Open items per customer with aging buckets; the grand total equals open receivables.",
           "Total matches the Receivables aging report for the same business unit and date.",
           "Add an agent that emails collectors only the overdue items (training manual, Chapter 7).")
    report("AR3", "Receipt Applications", "How were receipts applied, and which receipts are still unapplied?",
           "Receivables - Standard Receipts Application Details Real Time", "A receipt distribution (cash receipts)", "Receipt Application Date",
           "Receivables Receipts Transaction Analysis Duty",
           ["Business Unit Name", "Customer Name", "Receipt Number", "Receipt Date", "Receipt Method", "Receipt Amount", "applied transaction number", "Applied Amount", "Application Date", "application status"],
           "Receipt Date or Application Date range (prompted); Business Unit **is prompted**.",
           ["Make a second version filtered to unapplied status to list receipts that still need applying."],
           "Each receipt with the transactions it paid and the amounts applied.",
           "Compare one receipt with its Applications tab in Manage Receipts.",
           "For receipt life-cycle dates (remitted, cleared), Oracle provides *Receivables - Receipts Details Real Time*.")


# ====================================================================== FA
def fa():
    chapter("Fixed Assets Reports")
    table([["Subject area", "Answers questions like (Oracle)"],
           ["Fixed Assets - Asset Balances Real Time", "What is the cost or reserve balance for an asset, book or period?"],
           ["Fixed Assets - Asset Depreciation Real Time", "What are year-to-date depreciation amounts for all assets in a book?"],
           ["Fixed Assets - Asset Transactions Real Time", "Which assets were transferred, retired or reinstated in a period?"]], [70, 100])
    conflict("Before any Fixed Assets report shows data, the scheduled process **Extract Asset Reporting Data** must have run. Oracle's 26A guide explains that balances, depreciation and transactions are copied into reporting extract tables for speed, and OTBI reads those tables. If figures look old or empty, check when the process last ran.")
    para("Fixed Assets subject areas need the **Fixed Depreciation Transaction Analysis Duty** (balances and depreciation) or the **Fixed Asset Transaction Analysis Duty** (transactions); Oracle lists Asset Accountant and Asset Accounting Manager as the job roles. Source: " + SAF + ".")
    report("FA1", "Asset Balances", "What is the cost, reserve and net book value of assets by book, category and location?",
           "Fixed Assets - Asset Balances Real Time", "An asset transaction distribution line (from the balances extract)", "Asset Depreciation Period Name",
           "Fixed Depreciation Transaction Analysis Duty",
           ["Asset Book", "Asset Number", "Asset Description", "Asset Category", "Location", "Cost Center", "cost, depreciation reserve and net book value amounts"],
           "Asset Book **is equal to** your book; Period **is prompted**; optional Category.",
           ["Pivot by Category with cost, reserve and net book value totals."],
           "Assets grouped by category with cost, reserve and net book value for the chosen period.",
           "Totals match the asset register or cost and reserve reports for the same book and period.",
           None)
    report("FA2", "Depreciation", "How much depreciation did we charge this period and year to date, by cost center?",
           "Fixed Assets - Asset Depreciation Real Time", "An asset depreciation distribution (from the depreciation extract)", "Asset Depreciation Period Name",
           "Fixed Depreciation Transaction Analysis Duty",
           ["Asset Book", "Asset Number", "Asset Description", "Asset Category", "Cost Center", "Period Name", "period depreciation", "year-to-date depreciation", "depreciation reserve"],
           "Asset Book; Period **is prompted**; optional Category or Cost Center.",
           ["Pivot by Cost Center and Category with period and year-to-date depreciation."],
           "Depreciation by cost center for the period, with year-to-date figures.",
           "Period depreciation agrees with the depreciation journal posted to the general ledger for that book and period.",
           None)
    report("FA3", "Asset Transactions", "Which additions, transfers, adjustments and retirements happened in a period?",
           "Fixed Assets - Asset Transactions Real Time", "An asset transaction distribution line (from the transactions extract)", "Asset Transaction Period Name",
           "Fixed Asset Transaction Analysis Duty",
           ["Asset Book", "Asset Number", "Asset Description", "Transaction Type", "Transaction Date", "Asset Category", "Location", "Cost Center", "transaction cost or amount"],
           "Asset Book; Transaction Period **is prompted**; Transaction Type **is in** the types you need.",
           ["Pivot by Transaction Type to see counts and amounts; use COUNT(DISTINCT) on Asset Number to count assets, not distribution lines."],
           "Every transaction in the period, by type, with its amounts and locations.",
           "Pick two transactions and compare with Asset Inquiry > Transactions.",
           None)


# ====================================================================== CM
def cm():
    chapter("Cash Management Reports")
    table([["Subject area", "Answers questions like (Oracle)"],
           ["Cash Management - Bank Statements Real Time", "What are the statement amounts per bank account? What is the reconciliation status of the latest statement lines?"],
           ["Cash Management - Bank Statement Balances Real Time", "What is the statement balance for each bank account in a period?"],
           ["Cash Management - External Cash Transactions Real Time", "Which external cash transactions were recorded per legal entity or bank account?"]], [70, 100])
    para("All three need the **Cash Management Transaction Analysis Duty**; Oracle lists Cash Manager as the job role. Bank data is only as current as the last statement loaded or entered. Source: " + SAF + ".")
    report("CM1", "Bank Statement Lines and Reconciliation", "Which statement lines are reconciled and which still need work?",
           "Cash Management - Bank Statements Real Time", "Three levels: statement header, statement line, line availability", "Cash Statement Line Booking Date",
           "Cash Management Transaction Analysis Duty",
           ["Bank Account Name", "Bank Name", "Statement Number", "Statement Date", "Line Number", "Transaction Type", "Line Amount", "Reconciliation Status", "Currency"],
           "Bank Account **is prompted**; Booking Date range; optional Reconciliation Status **is equal to** unreconciled.",
           ["Decide the level first: keep only header columns for a statement list, or add line columns for line detail."],
           "Statement lines per account with their reconciliation status; unreconciled lines stand out (add a highlight).",
           "Compare one statement with Bank Statements and Reconciliation for the same account and date.",
           "Mixing header totals with line rows repeats the header amount. Report at one level at a time.")
    report("CM2", "Statement Balances", "What balance did the bank report for each account and date?",
           "Cash Management - Bank Statement Balances Real Time", "A balance per account and date (or its availability detail)", "Bank Statement Balance Date",
           "Cash Management Transaction Analysis Duty",
           ["Bank Account Name", "Balance Date", "Balance Code", "Balance Code Description", "Credit or Debit Indicator", "Balance Amount", "Currency"],
           "Bank Account **is prompted**; Balance Date range; Balance Code **is equal to** the closing balance code your bank uses.",
           ["Add a line graph of balance amount by date for each account."],
           "Daily closing balances per bank account, with a trend graph.",
           "The latest balance matches the bank statement and the Cash Balances page.",
           None)
    report("CM3", "External Cash Transactions", "Which bank charges, interest and other external transactions were recorded, and where were they accounted?",
           "Cash Management - External Cash Transactions Real Time", "An external cash transaction", "External Cash Transaction Date",
           "Cash Management Transaction Analysis Duty",
           ["Bank Account Name", "Business Unit", "Legal Entity", "Transaction Date", "Transaction Type", "Description", "Amount", "Currency", "accounting or offset account"],
           "Transaction Date range (prompted); Legal Entity or Bank Account **is prompted**.",
           ["Pivot by Legal Entity and Transaction Type with totals."],
           "External transactions per legal entity and type for the period.",
           "Totals for one account match Manage Transactions in Bank Statements and Reconciliation.",
           None)


# ====================================================================== CLOSING
def closing():
    chapter("Troubleshooting and Quality Checks")
    table([["Problem", "Likely cause", "What to do"],
           ["Subject area not listed", "Job role lacks the subject area's duty role", "Ask the administrator to check the roles named on the report card"],
           ["Column not found", "Different folder or subject area", "Search the column name; check the related subject areas listed in each chapter"],
           ["No rows", "Filters, data access (business unit, ledger, book), or no data", "Remove filters one at a time; compare with a colleague; check the Payables Specialist note"],
           ["Repeated rows", "Rows are at line, distribution, installment or application level", "Remove lower-level columns or use COUNT(DISTINCT)"],
           ["Totals too high", "A header amount repeats on lower-level rows", "Use amounts at the report's row level"],
           ["Fixed Assets figures old or empty", "Extract Asset Reporting Data has not run", "Run or schedule the process"],
           ["Bank data looks old", "Latest statement not loaded", "Check the statement load date"],
           ["Report is slow", "No date filter or too many columns", "Filter on a date or period; remove unused columns"]], [40, 62, 68])
    h3("Before you share any report")
    table([["Check", "Done"], ["Total matches the matching Fusion page or standard report", ""], ["Three sample rows checked against the source", ""],
           ["Run by two users with different access", ""], ["Tried an empty period and a busy one", ""], ["Saved in Shared Folders/Custom with role permissions", ""]], [150, 20], zebra=False)
    chapter("Practice Checklist and Quick Questions")
    table([["Area", "Build", "Done"]] + [[a, b, ""] for a, b in [
        ("GL", "GL1 Journal Lines; GL2 Account Balances with drill to GL1"), ("AP", "AP1 Invoice Register; AP2 Unpaid Installments with aging"),
        ("AP", "AP3 Invoices on Hold, then an alert agent"), ("AR", "AR2 Open Receivables with cascading prompts"),
        ("AR", "AR3 Receipt Applications (unapplied version)"), ("FA", "FA1 Asset Balances after confirming the extract has run"),
        ("FA", "FA2 Depreciation by cost center"), ("CM", "CM1 Statement lines with unreconciled highlight"), ("CM", "CM2 Statement balances trend graph")]], [20, 130, 20], zebra=False)
    table([["Question", "Short answer"],
           ["Can I add a column that isn't in the subject area?", "No. Check related subject areas; otherwise BI Publisher."],
           ["Why do two people get different totals?", "Fusion security: each sees only the data they are allowed to see."],
           ["Which subject area for AP holds in 26A?", "Payables Invoices - Transactions Real Time."],
           ["Why are Fixed Assets figures empty?", "Run Extract Asset Reporting Data first."],
           ["Is Real Time instant?", "It reads current transactions, subject to processing, security and filters; FA reads its extract tables."],
           ["Does saving in Shared Folders give everyone access?", "No. Folder permissions still decide who can open it."]], [70, 100])
    h3("Oracle references")
    refs = [("Subject Areas for OTBI in Financials 26A (PDF)", "https://docs.oracle.com/en/cloud/saas/financials/26a/faofb/subject-areas-for-transactional-business-intelligence-in-financials.pdf"),
            ("Creating and Administering Analytics and Reports for Financials 26A (PDF)", "https://docs.oracle.com/en/cloud/saas/financials/26a/occar/creating-and-administering-analytics-and-reports-for-financials.pdf"),
            ("Creating Analyses and Dashboards in OTBI (PDF)", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/creating-analyses-and-dashboards-oracle-transactional-business-intelligence.pdf"),
            ("Create Your First Analysis", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/create-your-first-analysis.html"),
            ("Create Filters for Columns", "https://docs.oracle.com/en/cloud/saas/otbi/otbi-user/create-filters-columns.html"),
            ("Securing ERP 26A (PDF)", "https://docs.oracle.com/en/cloud/saas/applications-common/26a/faser/securing-erp.pdf")]
    data = [[Paragraph(x, ss["CellB"]) for x in ["Title", "URL"]]] + [[Paragraph(md(t), ss["Cell"]), Paragraph('<link href="%s" color="#1F6F8B">%s</link>' % (u, u), ss["CellMono"])] for t, u in refs]
    t = Table(data, colWidths=[62 * mm, 108 * mm], repeatRows=1)
    t.setStyle(TableStyle([("GRID", (0, 0), (-1, -1), 0.4, LINE), ("BACKGROUND", (0, 0), (-1, 0), NAVY), ("VALIGN", (0, 0), (-1, -1), "TOP")]))
    STORY.append(t)
