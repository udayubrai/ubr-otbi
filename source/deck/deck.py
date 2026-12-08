# -*- coding: utf-8 -*-
"""15-slide advanced OTBI training deck, cross-referenced to the manual's pages."""
import sys, os
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR

OUT = sys.argv[1]
LOGOS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "logos")

NAVY = RGBColor(0x1F, 0x2A, 0x44)
TEAL = RGBColor(0x1F, 0x6F, 0x8B)
ICE = RGBColor(0xE9, 0xF1, 0xFA)
LIGHT = RGBColor(0xF3, 0xF6, 0xF9)
AMBER = RGBColor(0xA1, 0x5C, 0x00)
AMBERBG = RGBColor(0xFF, 0xF4, 0xE0)
GREEN = RGBColor(0x2E, 0x7D, 0x4F)
GREENBG = RGBColor(0xE8, 0xF4, 0xEC)
GREY = RGBColor(0x5B, 0x65, 0x73)
INK = RGBColor(0x1B, 0x1F, 0x24)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
PALE = RGBColor(0xCA, 0xDC, 0xFC)
FONT = "Calibri"
MONO = "Courier New"

prs = Presentation()
prs.slide_width, prs.slide_height = Inches(13.333), Inches(7.5)
BLANK = prs.slide_layouts[6]
W, H = 13.333, 7.5


def tb(slide, x, y, w, h, paras, size=16, color=INK, bold=False, font=FONT, align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP, name=None):
    s = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    if name:
        s.name = name
    tf = s.text_frame; tf.word_wrap = True
    tf.margin_left = tf.margin_right = Inches(0.05); tf.margin_top = tf.margin_bottom = Inches(0.03)
    tf.vertical_anchor = anchor
    if isinstance(paras, str):
        paras = [paras]
    for i, p in enumerate(paras):
        text, o = (p, {}) if isinstance(p, str) else p
        para = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        para.alignment = o.get("align", align)
        if o.get("bullet"):
            text = "•  " + text
        para.space_after = Pt(o.get("after", 6))
        r = para.add_run(); r.text = text
        f = r.font; f.name = o.get("font", font); f.size = Pt(o.get("size", size))
        f.bold = o.get("bold", bold); f.italic = o.get("italic", False)
        f.color.rgb = o.get("color", color)
    return s


def rect(slide, x, y, w, h, fill, line=None, shape=MSO_SHAPE.ROUNDED_RECTANGLE, name=None):
    s = slide.shapes.add_shape(shape, Inches(x), Inches(y), Inches(w), Inches(h))
    if name:
        s.name = name
    s.fill.solid(); s.fill.fore_color.rgb = fill
    if line is None:
        s.line.fill.background()
    else:
        s.line.color.rgb = line; s.line.width = Pt(1)
    if shape == MSO_SHAPE.ROUNDED_RECTANGLE:
        s.adjustments[0] = 0.08
    s.shadow.inherit = False
    return s


def arrow(slide, x, y, w, h=0.32, color=TEAL):
    s = slide.shapes.add_shape(MSO_SHAPE.RIGHT_ARROW, Inches(x), Inches(y), Inches(w), Inches(h))
    s.fill.solid(); s.fill.fore_color.rgb = color; s.line.fill.background(); s.shadow.inherit = False
    s.name = "Arrow"
    return s


def pill(slide, text, x=10.75, y=0.5):
    p_ = rect(slide, x, y, 2.0, 0.52, ICE, name="Manual pages")
    tf = p_.text_frame; tf.margin_left = tf.margin_right = Inches(0.05)
    p = tf.paragraphs[0]; p.alignment = PP_ALIGN.CENTER
    r = p.add_run(); r.text = text
    r.font.size = Pt(14); r.font.bold = True; r.font.color.rgb = TEAL; r.font.name = FONT


def header(slide, num, title, pages, sub=None):
    tx = 0.6
    if num != "":
        c = slide.shapes.add_shape(MSO_SHAPE.OVAL, Inches(0.6), Inches(0.45), Inches(0.62), Inches(0.62))
        c.fill.solid(); c.fill.fore_color.rgb = TEAL; c.line.fill.background(); c.shadow.inherit = False
        c.name = "Module number"
        tf = c.text_frame; tf.margin_left = tf.margin_right = 0
        p = tf.paragraphs[0]; p.alignment = PP_ALIGN.CENTER; r = p.add_run(); r.text = str(num)
        r.font.size = Pt(20); r.font.bold = True; r.font.color.rgb = WHITE; r.font.name = FONT
        tx = 1.4
    tb(slide, tx, 0.36, 10.6 - tx, 0.8, title, size=34, bold=True, color=NAVY, anchor=MSO_ANCHOR.MIDDLE, name="Title")
    pill(slide, "Manual " + pages)
    if sub:
        tb(slide, tx, 1.12, 12.7 - tx, 0.5, sub, size=16, color=GREY, name="Subtitle")


def footer(slide, n):
    tb(slide, 0.6, 7.0, 9, 0.3, "Advanced OTBI  |  Oracle Fusion Cloud 26A", size=10, color=GREY)
    tb(slide, 11.7, 7.0, 1.05, 0.3, str(n), size=10, color=GREY, align=PP_ALIGN.RIGHT)


def card(slide, x, y, w, h, title, lines, fill=LIGHT, tcolor=NAVY, size=14, tsize=17):
    rect(slide, x, y, w, h, fill, name="Card: " + title)
    tb(slide, x + 0.2, y + 0.15, w - 0.4, 0.45, title, size=tsize, bold=True, color=tcolor)
    tb(slide, x + 0.2, y + 0.65, w - 0.4, h - 0.8, [(l, {"bullet": True, "size": size}) for l in lines], size=size)


def code(slide, x, y, w, h, text, tag="V", size=13):
    col, lab = (GREEN, "Verified against Oracle 26A docs") if tag == "V" else (AMBER, "Validate in your pod (" + tag + ")")
    rect(slide, x, y, w, h, RGBColor(0xF6, 0xF8, 0xFA), line=RGBColor(0xC9, 0xD3, 0xDD), name="Code sample")
    tb(slide, x + 0.15, y + 0.08, w - 0.3, 0.3, lab, size=11, bold=True, color=col)
    tb(slide, x + 0.15, y + 0.4, w - 0.3, h - 0.5, [(l, {"after": 0}) for l in text.split("\n")], size=size, font=MONO, color=INK)


def exercise(slide, x, y, w, text, page):
    rect(slide, x, y, w, 0.58, GREENBG, name="Exercise")
    tb(slide, x + 0.2, y + 0.04, w - 0.4, 0.5, [("Hands-on:  " + text + "   (manual p. " + page + ")", {"size": 14, "bold": True, "color": GREEN})], anchor=MSO_ANCHOR.MIDDLE)


def flow(slide, x, y, labels, bw=2.0, bh=1.0, gap=0.45, fills=None, size=14):
    for i, lab in enumerate(labels):
        bx = x + i * (bw + gap)
        rect(slide, bx, y, bw, bh, (fills[i] if fills else ICE), name="Step " + str(i + 1))
        tb(slide, bx + 0.06, y + 0.05, bw - 0.12, bh - 0.1, [(l, {"after": 0}) for l in lab.split("\n")], size=size, color=NAVY, align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
        if i < len(labels) - 1:
            arrow(slide, bx + bw + 0.06, y + bh / 2 - 0.16, gap - 0.12)


def table(slide, x, y, w, rows, widths, size=13, h=0.4):
    gt = slide.shapes.add_table(len(rows), len(rows[0]), Inches(x), Inches(y), Inches(w), Inches(h * len(rows)))
    gt.name = "Table"
    t = gt.table
    for j, cw in enumerate(widths):
        t.columns[j].width = Inches(cw)
    for i, r in enumerate(rows):
        for j, v in enumerate(r):
            cell = t.cell(i, j); cell.text = ""
            cell.margin_left = cell.margin_right = Inches(0.08)
            cell.margin_top = cell.margin_bottom = Inches(0.04)
            p = cell.text_frame.paragraphs[0]; run = p.add_run(); run.text = v
            run.font.size = Pt(size); run.font.name = FONT
            run.font.bold = (i == 0); run.font.color.rgb = WHITE if i == 0 else INK
            cell.fill.solid(); cell.fill.fore_color.rgb = NAVY if i == 0 else (LIGHT if i % 2 == 0 else WHITE)
    return gt


def notes(slide, text):
    slide.notes_slide.notes_text_frame.text = text


slides = []
def new():
    s = prs.slides.add_slide(BLANK); slides.append(s); return s

# ------------------------------------------------------------------ 1 title
s = new()
rect(s, 0, 0, W, H, NAVY, shape=MSO_SHAPE.RECTANGLE, name="Background")
rect(s, 0, 0, W, 1.25, WHITE, shape=MSO_SHAPE.RECTANGLE, name="Logo band")
s.shapes.add_picture(os.path.join(LOGOS, "compass.jpg"), Inches(0.7), Inches(0.38), height=Inches(0.48)).name = "Compass logo"
s.shapes.add_picture(os.path.join(LOGOS, "automus.jpg"), Inches(10.55), Inches(0.25), height=Inches(0.75)).name = "Automus logo"
tb(s, 0.7, 1.9, 11, 0.4, "CLIENT TRAINING", size=16, bold=True, color=PALE)
tb(s, 0.7, 2.35, 11.5, 1.8, [("Advanced Oracle Transactional", {"after": 0}), "Business Intelligence (OTBI)"], size=44, bold=True, color=WHITE)
tb(s, 0.7, 4.3, 11.5, 0.9, "Formulas, prompts, logical SQL, dashboards, agents, security and performance", size=22, color=RGBColor(0xDC, 0xE6, 0xF0))
tb(s, 0.7, 5.5, 11.5, 0.5, "Oracle Fusion Cloud Applications Release 26A", size=18, bold=True, color=WHITE)
tb(s, 0.7, 6.1, 11.5, 0.5, "Companion to the Advanced OTBI Training Manual (80 pages). Page references on every slide.", size=14, color=PALE)
notes(s, "Welcome. This session builds on the basic OTBI training already delivered (creating, saving and searching analyses). Every slide shows the manual page range in the top-right box; open the manual there for the full steps and the hands-on exercise.")

# ------------------------------------------------------------------ 2 approach
s = new()
header(s, "", "How this training runs", "pp. 3-7", "Basics are done. Each block: concept on the slide, live demo from the manual, then a hands-on exercise.")
blocks = [("Block 1  Build", "Subject areas, cross-subject-area rules, formulas, variables, time series", "Slides 3-7"),
          ("Block 2  Interact", "Prompts and filters, set operations, logical SQL, views", "Slides 8-10"),
          ("Block 3  Deliver", "Dashboards, agents, catalog and migration", "Slides 11-12"),
          ("Block 4  Run safely", "Performance, troubleshooting, security, capstone", "Slides 13-15")]
for i, (t, d, sl) in enumerate(blocks):
    x = 0.6 + i * 3.1
    rect(s, x, 1.9, 2.85, 2.6, LIGHT, name="Block " + str(i + 1))
    tb(s, x + 0.2, 2.05, 2.5, 0.5, t, size=18, bold=True, color=TEAL)
    tb(s, x + 0.2, 2.6, 2.5, 1.4, d, size=14)
    tb(s, x + 0.2, 4.0, 2.5, 0.4, sl, size=13, bold=True, color=GREY)
tb(s, 0.6, 4.8, 6, 0.45, "Every topic follows the same rhythm", size=18, bold=True, color=NAVY)
flow(s, 0.6, 5.35, ["Concept\n(slide)", "Live demo\n(manual steps)", "Hands-on\n(exercise)", "Check expected\nresult"], bw=2.6, bh=0.95, gap=0.55)
notes(s, "Explain the rhythm: the slide gives the idea, the manual gives the exact steps (navigation path, fields, values), and the green exercise bar on each slide names the manual exercise. Before training, run the pod validation list in manual Appendix E (p. 69) and capture the screenshots listed in Appendix F (p. 72). Manual pp. 3-7 cover conventions, verification tags and pod preparation.")

# ------------------------------------------------------------------ 3 refresher
s = new()
header(s, 1, "Refresher: how a request runs", "pp. 8-11", "One slide on the basics, because every advanced behaviour follows from this flow.")
flow(s, 0.6, 1.85, ["Browser\nanalysis, dashboard", "Presentation\nServices", "BI Server\nlogical to physical", "ADF layer\nFusion security", "Fusion\ndatabase"], bw=2.05, bh=1.15, gap=0.47, size=14)
card(s, 0.6, 3.3, 3.9, 2.8, "Three layers", ["Presentation: subject areas you see", "Logical: facts, levels, time dimension", "Physical: view objects and tables"])
card(s, 4.72, 3.3, 3.9, 2.8, "Five basics to recall", ["Subject area and folders", "Fact vs dimension", "Grain: header, line, distribution", "My Folders vs Shared Folders", "Logical SQL"])
card(s, 8.84, 3.3, 3.9, 2.8, "Why it matters", ["No custom tables in OTBI", "Security runs before the query", "Same report, different rows per user"], fill=ICE)
exercise(s, 0.6, 6.3, 12.13, "Trace an analysis through the architecture", "11")
notes(s, "Keep this short: the audience knows the basics. Stress that the BI Server never sees tables you name; it maps subject-area columns to Fusion view objects, and Fusion data security is applied there. Grain example: a header amount of 300 with three lines shows 900 if summed at line level (manual p. 8). Navigation in 26A: Navigator > Tools > Reports and Analytics > Browse Catalog (p. 10).")

# ------------------------------------------------------------------ 4 subject areas
s = new()
header(s, 2, "Subject areas and cross-subject rules", "pp. 12-18")
table(s, 0.6, 1.45, 7.3, [["Business question", "26A subject area"],
                          ["Journal lines for a period", "General Ledger - Journals Real Time"],
                          ["Invoices, holds, approvals", "Payables Invoices - Transactions Real Time"],
                          ["What we owe and when", "Payables Invoices - Installments Real Time"],
                          ["Open receivables by due date", "Receivables - Payment Schedules Real Time"],
                          ["PO to receipt to invoice", "Procurement - Procure To Pay Real Time"],
                          ["On-hand by subinventory", "Inventory - Inventory Balance Real Time"],
                          ["Headcount", "Workforce Management - Worker Assignment Real Time"]], [2.9, 4.4], size=13, h=0.5)
card(s, 8.15, 1.45, 4.6, 2.55, "Read before you build", ["Grain: what one row means", "Time link: which date filters", "Duty role a user needs", "Special considerations"], fill=ICE)
card(s, 8.15, 4.2, 4.6, 1.9, "Cross-subject-area rules", ["Common dimension columns", "A measure from each subject area", "Local dimension: Advanced SQL option"])
exercise(s, 0.6, 6.3, 12.13, "Choose subject areas; build a cross-subject-area HCM analysis", "17-18")
notes(s, "Correction from the earlier course material: the AP subject area in 26A is 'Payables Invoices - Transactions Real Time' (manual p. 12 and Appendix G). Cross-subject-area analyses: same Oracle Cloud application, common dimensions, one measure from each subject area (hide it if needed); with a local dimension select 'Show Total value for all measures on unrelated dimensions' on the Advanced tab (pp. 15-16). The HCM guide says local dimensions give an ODBC error, so test it in your pod (register V-02). Subject-area tables per module: pp. 12-14; duty roles: p. 53.")

# ------------------------------------------------------------------ 5 formulas
s = new()
header(s, 3, "Column formulas: CASE and FILTER", "pp. 19-21")
code(s, 0.6, 1.45, 7.4, 2.75, "CASE\n WHEN TIMESTAMPDIFF(SQL_TSI_DAY,\n   \"Installment Details\".\"Due Date\",\n   CURRENT_DATE) <= 0  THEN '1. Current'\n WHEN ... <= 30 THEN '2. 1-30 days'\n ...\n ELSE '5. Over 90 days' END", tag="V-05", size=13)
code(s, 0.6, 4.35, 7.4, 1.75, "FILTER(\"Sales Measures\".\"Dollars\"\n  USING (\"Markets\".\"Region\" = 'EASTERN REGION'))", tag="V", size=13)
card(s, 8.25, 1.45, 4.5, 2.75, "Where it lives", ["Options > Edit Formula", "Custom Headings", "f(...), Filter..., Column, Variable", "Aggregation Rule list"], fill=ICE)
card(s, 8.25, 4.35, 4.5, 1.75, "Watch for", ["COUNT(DISTINCT) at distribution grain", "No ELSE gives NULL"])
exercise(s, 0.6, 6.3, 12.13, "AP aging analysis with buckets and a distinct invoice count", "25")
notes(s, "Demo the Edit Column Formula dialog (manual p. 19). The aggregation rule is set in Edit Column Formula, not Column Properties (correction, p. 19). CASE evaluates top-down; numeric prefixes keep buckets sorted (p. 20). FILTER computes a measure with a pre-aggregation filter: put the measure first; the condition must contain no measures (p. 21). EVALUATE (p. 21) works only if the pod allows it; check register V-07 first. The aging column path needs pod validation (V-05).")

# ------------------------------------------------------------------ 6 variables
s = new()
header(s, 4, "Variables: one report, many contexts", "pp. 22-23")
table(s, 0.6, 1.45, 12.13, [["Type", "Set by", "In formulas and filters", "In titles and narratives"],
                            ["Session", "Sign-in", 'VALUEOF(NQ_SESSION."var")', "@{biServer.variables['NQ_SESSION.var']}"],
                            ["Repository", "Server (static or dynamic)", 'VALUEOF("var")', "@{biServer.variables.var}"],
                            ["Presentation", "Column or variable prompt", "@{var}{default}", "@{variables.var}[format]{default}"],
                            ["Request", "Prompt, one request only", "@{var}{default}", "@{variables.var}"],
                            ["Global", "BI Service Administrator", "@{global.variables.var}", "@{global.variables.var}"]],
      [1.7, 2.8, 3.6, 4.03], size=14, h=0.55)
rect(s, 0.6, 5.0, 12.13, 1.1, GREENBG, name="Verified note")
tb(s, 0.8, 5.08, 11.8, 0.95, [("Verified against Oracle 26A docs (syntax).", {"bold": True, "color": GREEN, "size": 15, "after": 2}),
                              ("Text presentation variables in SQL need quotes or the multi-value form (@{var}['@']{'default'}). Use @{user.displayName} in titles.", {"size": 15})])
exercise(s, 0.6, 6.3, 12.13, "Variable prompt driving a projection formula", "29")
notes(s, "The syntax table is verified against Oracle's user guide (manual p. 22). Demo: a dashboard prompt that sets presentation variable pv_period and a FILTER column reading it (p. 23, register V-09). Common mistake: using NQ_SESSION syntax in a title view; titles need the @{biServer.variables[...]} form. Global variables need the BI Service Administrator role (p. 23).")

# ------------------------------------------------------------------ 7 time series
s = new()
header(s, 5, "Time series, ranking and running totals", "pp. 23-25")
code(s, 0.6, 1.45, 6.6, 1.95, "AGO(expr, time_level, offset)\nTODATE(expr, time_level)\nPERIODROLLING(measure, x [, y])", tag="V", size=15)
card(s, 0.6, 3.55, 6.6, 2.55, "Rules that make them work", ["Subject area must model a time dimension", "Insert via f(...) > Time Series", "Keep the period column in the analysis", "One ledger or calendar at a time"])
table(s, 7.45, 1.45, 5.3, [["Need", "Function"], ["Rank suppliers", "RANK(expr)"], ["Top 10", "TOPN or selection step"],
                           ["Running total", "RSUM(expr)"], ["Moving average", "MAVG(expr, n)"], ["Share of total", "AGGREGATE(m BY col)"],
                           ["Quartiles", "NTILE(expr, 4)"]], [2.4, 2.9], size=14, h=0.55)
exercise(s, 0.6, 6.3, 12.13, "Prior-year comparison with AGO and TODATE on GL balances", "25")
notes(s, "Correction: the earlier material said AGO and TODATE are always available; they only work where the subject area models a time dimension with levels (manual p. 23). Demo on General Ledger - Transactional Balances Real Time. Ties share a rank, so 'top 10' by rank can return more than ten rows; the Top/Bottom selection step controls the count (p. 24). Full function list: Appendix A (p. 62).")

# ------------------------------------------------------------------ 8 prompts
s = new()
header(s, 6, "Prompts and filters: wire them on purpose", "pp. 26-30")
flow(s, 0.6, 1.45, ["Dashboard prompt\nBusiness Unit", "Filter: is prompted\nvalue applied", "Analysis returns\nchosen BU only"], bw=3.0, bh=1.0, gap=0.6)
flow(s, 0.6, 2.7, ["Prompt 1\nBusiness Unit", "Prompt 2: Supplier\nlimited by BU", "Cascading list\nin the same prompt"], bw=3.0, bh=1.0, gap=0.6, fills=[LIGHT, LIGHT, LIGHT])
card(s, 10.95, 1.45, 1.8, 2.25, "5 methods", ["Auto wiring", "is prompted", "Constrained", "Step override", "Protected"], size=12, tsize=14)
table(s, 0.6, 4.0, 7.8, [["Technique", "Use it for"], ["Protected filter", "Values prompts must never change"],
                         ["Based on another analysis", "Dynamic value lists"], ["Convert this Filter to SQL", "Rolling date ranges"]], [3.6, 4.2], size=14, h=0.5)
code(s, 8.65, 4.0, 4.1, 2.1, '"OTBI Performance Real Time".\n"Time"."Report Start Date" >=\nTIMESTAMPADD(SQL_TSI_DAY,\n  -30, CURRENT_DATE)', tag="V", size=12)
exercise(s, 0.6, 6.3, 12.13, "Prompted AP analysis with cascading prompts", "30")
notes(s, "Five wiring methods (manual p. 27). Recommend 'is prompted' for reusable analyses. Cascading prompts must be in the same prompt object; confirm the option label in the pod (register V-11, p. 28). Filters based on another analysis run as subqueries and can be slow for big lists (p. 29). SQL filters cannot be edited in the dialog once converted (p. 30). The SQL filter on the slide is verified (OTBI Performance subject area).")

# ------------------------------------------------------------------ 9 set ops + logical sql
s = new()
header(s, 7, "Set operations and logical SQL", "pp. 31-34")
ops = [("Union", "A + B, no duplicates"), ("Union All", "keeps duplicates"), ("Intersect", "in A and in B"), ("Minus", "in A, not in B")]
for i, (o, d) in enumerate(ops):
    x = 0.6 + i * 1.62
    rect(s, x, 1.45, 1.5, 1.35, ICE, name="Set op " + o)
    tb(s, x + 0.05, 1.55, 1.4, 0.45, o, size=16, bold=True, color=TEAL, align=PP_ALIGN.CENTER)
    tb(s, x + 0.05, 2.05, 1.4, 0.7, d, size=13, align=PP_ALIGN.CENTER)
card(s, 0.6, 3.0, 6.35, 3.1, "Rules", ["Same number of columns, same types, same order", "Headings come from the result columns", "Each query filters its own data", "Use Union All for amounts"])
code(s, 7.2, 1.45, 5.55, 3.05, 'SELECT "OTBI Report"."Report Name" s_1,\n  "Derived metrics".\n    "Total Execution Time" s_2\nFROM "OTBI Performance Real Time"\nORDER BY 2 DESC\nFETCH FIRST 50 ROWS ONLY', tag="V", size=12)
card(s, 7.2, 4.65, 5.55, 1.45, "Issue SQL (BI administrator)", ["Administration > Issue SQL: logical SQL only"], fill=ICE)
exercise(s, 0.6, 6.3, 12.13, "Suppliers with open POs and no recent invoices (Minus)", "34")
notes(s, "Set operations: Criteria tab > 'Combine results based on union, intersection, and difference operations' (manual p. 31). Read logical SQL on the Advanced tab, SQL Issued box (p. 32); New Analysis from SQL needs admin rights and shows 'Invalid Subject Area' (expected). Issue SQL: Browse Catalog > Administration > Issue SQL, needs BI Administrator Role (p. 33). The SQL on the slide is verified against Oracle docs and safe to run in any pod with access to OTBI Performance Real Time.")

# ------------------------------------------------------------------ 10 views
s = new()
header(s, 8, "Views that let users explore", "pp. 35-39")
rect(s, 0.6, 1.45, 3.3, 1.5, ICE, name="Master view")
tb(s, 0.75, 1.55, 3.0, 1.3, [("Master: table", {"bold": True, "size": 16, "color": NAVY, "after": 2}), ("Send Master-Detail Events", {"size": 14, "after": 2}), ("channel BUChoice", {"size": 14, "font": MONO})])
arrow(s, 4.0, 2.04, 1.0)
rect(s, 5.1, 1.45, 3.3, 1.5, ICE, name="Detail view")
tb(s, 5.25, 1.55, 3.0, 1.3, [("Detail: graph", {"bold": True, "size": 16, "color": NAVY, "after": 2}), ("Listen to Master-Detail Events", {"size": 14, "after": 2}), ("same channel, case-sensitive", {"size": 14})])
card(s, 8.65, 1.45, 4.1, 1.5, "Selectors", ["Column selector regroups views", "View selector switches views"], tsize=16)
card(s, 0.6, 3.15, 3.9, 2.95, "Pivot tricks", ["Totals in the Layout pane", "Display as Running Sum", "Show Data As: Percent of"])
card(s, 4.72, 3.15, 3.9, 2.95, "Conditional format", ["Column Properties > Conditional Format", "Test any column", "First true condition wins"])
card(s, 8.84, 3.15, 3.9, 2.95, "Action links", ["Navigate to BI Content", "Target needs is prompted filters", "Narrative: @1, @2 placeholders"])
exercise(s, 0.6, 6.3, 12.13, "Supplier spend page: master-detail, formatting, action link", "39")
notes(s, "Master view: Column Properties > Interaction > Value > Send Master-Detail Events, then enter the channel (manual p. 37). Detail view: drag the master column to Prompts or Sections, then View Properties > Listen to Master-Detail Events (Table and Pivot: Style tab; Graph and Gauge: General tab). Running sum is display-only and conflicts with RSUM (p. 36). Action links need is prompted filters in the target or it opens unfiltered (p. 38).")

# ------------------------------------------------------------------ 11 dashboards
s = new()
header(s, 9, "Dashboards: layout, navigation, deployment", "pp. 40-43")
rect(s, 0.6, 1.45, 6.1, 4.65, WHITE, line=NAVY, name="Dashboard sketch")
rect(s, 0.8, 1.65, 5.7, 0.7, AMBERBG, name="Prompt section")
tb(s, 0.95, 1.72, 5.4, 0.55, "Prompt section: Ledger, Period", size=14, bold=True, color=AMBER, anchor=MSO_ANCHOR.MIDDLE)
rect(s, 0.8, 2.55, 2.75, 2.2, ICE, name="Column 1")
tb(s, 0.95, 2.65, 2.5, 2.0, [("Column 1", {"bold": True}), "GL summary", "(master)"], size=14, color=NAVY)
rect(s, 3.75, 2.55, 2.75, 2.2, ICE, name="Column 2")
tb(s, 3.9, 2.65, 2.5, 2.0, [("Column 2", {"bold": True}), "AP summary", "(detail)"], size=14, color=NAVY)
rect(s, 0.8, 4.95, 5.7, 0.95, LIGHT, name="Link section")
tb(s, 0.95, 5.0, 5.4, 0.85, "Action link menu: journal detail, AP aging, AR aging", size=14, color=NAVY, anchor=MSO_ANCHOR.MIDDLE)
card(s, 6.95, 1.45, 5.8, 2.1, "Users keep their choices", ["Page Options > Save Current Customization", "Hidden prompts fix page filters"], fill=ICE)
tb(s, 6.95, 3.75, 5.8, 0.45, "Deploy in five steps", size=18, bold=True, color=NAVY)
flow(s, 6.95, 4.35, ["Build in\nCustom", "Validate\n2 users", "Publish\npage", "Secure\nby role", "Archive\nto PROD"], bw=0.98, bh=1.2, gap=0.225, size=12)
exercise(s, 0.6, 6.3, 12.13, "Finance Controller Dashboard", "43")
notes(s, "Create: Browse Catalog > Create > Dashboard, and save under Shared Folders/Custom (manual p. 40). Guided navigation in 26A is built from action links, action link menus, drill, master-detail and bookmark links (p. 42); section display conditions are not in the 26A guide, so check them in the pod (V-15). Saved customizations p. 42. Publish Page to Dashboard and deployment steps pp. 42-43. Never save production content outside Shared Folders/Custom: updates can overwrite it.")

# ------------------------------------------------------------------ 12 agents + migration
s = new()
header(s, 10, "Agents, catalog and migration", "pp. 44-48")
flow(s, 0.6, 1.45, ["General", "Schedule", "Condition", "Delivery\nContent", "Recipients", "Destinations"], bw=1.75, bh=0.95, gap=0.326, size=14)
card(s, 0.6, 2.65, 6.0, 3.45, "Exception alert pattern", ["Condition: analysis returns rows", "Run as recipient for row security", "Test with Run Agent Now", "Up to 20 agents run at once", "Daily repeat minimum: 15 minutes"])
table(s, 6.85, 2.65, 5.9, [["Scenario", "Replace", "ACL"], ["First deploy to PROD", "None", "Inherit"],
                          ["Re-deploy a fix", "All / Old", "Inherit"], ["Copy with security", "All", "Preserve"]], [2.6, 1.65, 1.65], size=14, h=0.55)
tb(s, 6.85, 4.95, 5.9, 1.15, [("Archive: Catalog > Tasks > Archive (Keep Permissions, Keep Timestamps).", {"size": 14}),
                              ("Unarchive: target Custom folder > Tasks > Unarchive.", {"size": 14})])
exercise(s, 0.6, 6.3, 12.13, "Package and migrate the training dashboard", "48")
notes(s, "Agent steps (manual p. 44): Browse Catalog > Create > Agent; then condition, delivery content, recipients and destinations (Home Page and Dashboard, Devices). Run as recipient or select 'Only Return Rows Relevant to the User Running the Agent' to avoid leaking data. Catalog rules p. 45; permissions p. 46. Archive and unarchive, Replace and ACL options p. 47; unarchive progress is under My Account > Unarchive Jobs. Force overwrites newer content, so avoid it by habit.")

# ------------------------------------------------------------------ 13 performance
s = new()
header(s, 11, "Performance and troubleshooting", "pp. 49-52")
for i, (big, lab) in enumerate([("1", "subject area with the fewest facts"), ("Date", "filter on every transaction query"), ("Lean", "only the columns you show")]):
    x = 0.6 + i * 2.15
    rect(s, x, 1.45, 2.0, 1.9, ICE, name="Rule " + str(i + 1))
    tb(s, x + 0.1, 1.5, 1.8, 0.8, big, size=34, bold=True, color=TEAL, align=PP_ALIGN.CENTER)
    tb(s, x + 0.1, 2.3, 1.8, 1.0, lab, size=13, align=PP_ALIGN.CENTER)
card(s, 0.6, 3.55, 6.3, 2.55, "Find the slow ones", ["OTBI Performance Real Time: time, rows, errors", "Administration > Manage Sessions > View Log", "Look for missing date predicates"])
table(s, 7.15, 1.45, 5.6, [["Symptom", "First check"], ["No data", "Roles, data access, filters"],
                          ["View Display Error", "Too many rows: add filters"], ["Amounts are zero", "Currency exchange rates"],
                          ["Prompt ignored", "is prompted, protected"], ["Totals too high", "Grain, header measure"],
                          ["Extracts, bursting", "Move to BI Publisher"]], [2.5, 3.1], size=14, h=0.55)
exercise(s, 0.6, 6.3, 12.13, "Tune a slow analysis and measure before and after", "52")
notes(s, "Design rules from Oracle's administration guide (manual p. 49). Demo Oracle's execution-time histogram on OTBI Performance Real Time (p. 49; the formula is verified). Logs: Browse Catalog > Administration > Manage Sessions > View Log, which needs BI Administrator Role (p. 50). Error table p. 51; collect your pod's nQSError codes (V-16). When to switch to BI Publisher p. 52; service request evidence list p. 52.")

# ------------------------------------------------------------------ 14 security
s = new()
header(s, 12, "Security and the no-data problem", "pp. 53-57")
flow(s, 0.6, 1.45, ["Job role", "OBI duty role\nFBI_: subject area", "Module role\nORA_: data policies", "Data access\nBU, ledger", "Catalog\npermissions"], bw=2.05, bh=1.15, gap=0.47, size=14)
card(s, 0.6, 2.85, 6.0, 3.25, "Diagnose in this order", ["Remove filters and prompts", "Compare with a user who sees data", "Job role has the FBI_ duty and BI Author", "Data security policy with Report privilege", "Read on object and parent folders", "Sign out and in after role changes"], size=14)
rect(s, 6.85, 2.85, 5.9, 3.25, AMBERBG, name="Oracle example")
tb(s, 7.05, 2.95, 5.5, 3.05, [("Documented 26A example", {"bold": True, "size": 17, "color": AMBER}),
                              ("The seeded Accounts Payable Specialist role lacks the Report Payables privilege, so OTBI payables reports return no rows.", {"size": 15}),
                              ("Fix: a custom role with a Business Unit data security policy granting Report Payables.", {"size": 15})])
exercise(s, 0.6, 6.3, 12.13, "Diagnose three access complaints", "57")
notes(s, "Key rule from Securing ERP 26A: a custom job role needs BOTH the OBI Transaction Analysis Duty (FBI_ code, gives the subject area) and the module Transaction Analysis role (ORA_ code, carries data security). Duty role per subject area table: manual pp. 53-55. The AP Specialist example is from Oracle's 26A Financials subject area guide (p. 55). Decision path and checklist p. 56. The Security - Roles and Privileges Real Time subject area lists roles per user (p. 57).")

# ------------------------------------------------------------------ 15 capstone
s = new()
rect(s, 0, 0, W, H, NAVY, shape=MSO_SHAPE.RECTANGLE, name="Background")
tb(s, 0.6, 0.45, 9.5, 0.8, "Capstone and next steps", size=36, bold=True, color=WHITE, name="Title")
pill(s, "Manual pp. 58-61", y=0.55)
items = [("Analysis", "CASE, FILTER, presentation variable"), ("Analysis", "AGO / TODATE or a set operation"), ("Dashboard", "Cascading prompt, master-detail, action link"),
         ("Agent", "Delivers only on exceptions"), ("Security", "Two users, correct rows"), ("Migration", ".catalog archive unarchives cleanly")]
for i, (t, d) in enumerate(items):
    col, row = i % 3, i // 3
    x, y = 0.6 + col * 4.1, 1.55 + row * 1.6
    rect(s, x, y, 3.85, 1.4, RGBColor(0x2B, 0x3A, 0x5C), name="Capstone " + str(i + 1))
    tb(s, x + 0.2, y + 0.12, 3.5, 0.45, t, size=18, bold=True, color=PALE)
    tb(s, x + 0.2, y + 0.6, 3.5, 0.75, d, size=15, color=WHITE)
tb(s, 0.6, 4.95, 12, 0.45, "Before go-live", size=18, bold=True, color=WHITE)
tb(s, 0.6, 5.45, 12.1, 1.4, [("Run the 18 pod checks in Appendix E (p. 69) and add the screenshots listed in Appendix F (p. 72)", {"bullet": True, "size": 15, "color": WHITE}),
                             ("Validate every report with the sign-off checklist (p. 58); practise with scenarios S1-S7 (pp. 58-60)", {"bullet": True, "size": 15, "color": WHITE}),
                             ("Keep the FAQ (p. 68) and the function reference (p. 62) open while supporting users", {"bullet": True, "size": 15, "color": WHITE})])
notes(s, "Capstone requirements and pass criteria: manual p. 61. Each team presents its pack; the trainer unarchives it into a clean folder, runs the dashboard as two users and runs the agent once. Close with the go-live checklist. The References table with all Oracle links is Appendix H (p. 77).")

for i, sl in enumerate(slides):
    if 0 < i < len(slides) - 1:
        footer(sl, i + 1)

prs.core_properties.title = "Advanced OTBI Training - Oracle Fusion Cloud 26A"
prs.core_properties.author = "Automus"
prs.core_properties.subject = "Advanced OTBI training deck"
prs.save(OUT)
print("slides", len(slides))
