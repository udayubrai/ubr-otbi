# -*- coding: utf-8 -*-
"""V3 -> V4: polish Guided Development wording, align slide 2, add one-page training plan."""
import copy, io, sys
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.dml import MSO_THEME_COLOR
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE

SRC, OUT = sys.argv[1], sys.argv[2]
prs = Presentation(SRC)
s2, s4 = prs.slides[1], prs.slides[3]
by = lambda s, name: next(sh for sh in s.shapes if sh.name == name)


def set_paras(shape, texts):
    """Replace paragraph texts in place, keeping the formatting of existing runs."""
    tf = shape.text_frame
    paras = tf.paragraphs
    while len(paras) < len(texts):              # clone the last formatted paragraph
        tf._txBody.append(copy.deepcopy(paras[-1]._p)); paras = tf.paragraphs
    model = next(p for p in paras if p.runs)
    for i, t in enumerate(texts):
        p = paras[i]
        if not p.runs:
            new_r = copy.deepcopy(model.runs[0]._r)
            end = p._p.find("{http://schemas.openxmlformats.org/drawingml/2006/main}endParaRPr")
            if end is not None:
                end.addprevious(new_r)          # runs must come before the paragraph-end marker
            else:
                p._p.append(new_r)
        p.runs[0].text = t
        for r in p.runs[1:]:
            r.text = ""
    for p in paras[len(texts):]:
        p._p.getparent().remove(p._p)


# ---- slide 4: module 10 card and subtitle
set_paras(by(s4, "Text 1"), ["Security, tuning, dashboards, validation and guided development"])
set_paras(by(s4, "Text 26"), ["Build GL, AP and AR reports", "Trainer demo, then you build", "Validate before sign-off"])
set_paras(by(s4, "Outcome 39"), ["→ Build tested, client-ready GL, AP and AR reports with trainer support"])
# ---- slide 2: module 10 row now matches the new name
set_paras(by(s2, "Text 50"), ["Guided Development", "Build GL, AP and AR reports, step by step"])
set_paras(by(s2, "Text 1"), ["Ten modules, from foundations to guided development"])


def set_para(shape, idx, text):
    """Change one paragraph's text, keeping its formatting."""
    p = shape.text_frame.paragraphs[idx]
    p.runs[0].text = text
    for r in p.runs[1:]:
        r.text = ""


# ---- plain-language wording for a manager audience
s3 = prs.slides[2]
set_para(by(s2, "Text 10"), 1, "Navigation, level of detail, catalog")
set_para(by(s3, "Text 6"), 1, "Easy, business-ready data")
set_para(by(s3, "Text 11"), 2, "Level of detail in reports")
set_para(by(s3, "Outcome 35"), 0, "→ Navigate the catalog and pick the right level of detail to avoid double-counted totals")
set_para(by(s4, "Text 11"), 0, "Only the columns you need")

# ---- "module" -> "lesson" (AP, AR and GL are also called modules in Fusion)
s1 = prs.slides[0]
set_para(by(s1, "Text 4"), 1, "lessons")
set_paras(by(s2, "Text 1"), ["Ten lessons, from foundations to guided development; 1 to 4 are a quick recap"])
set_paras(by(s3, "Text 0"), ["Lesson highlights: 1 to 5"])
set_paras(by(s4, "Text 0"), ["Lesson highlights: 6 to 10"])
set_paras(by(s3, "Text 1"), ["Foundations, subject areas and report building; lessons 1 to 4 are a quick recap"])
# slide 2: tag lessons 1-4 as recap
for name in ["Text 6", "Text 11", "Text 16", "Text 21"]:
    set_para(by(s2, name), 0, "Recap")
    by(s2, name).text_frame.paragraphs[0].runs[0].font.color.theme_color = MSO_THEME_COLOR.ACCENT_3
# slide 3: "RECAP" badge on cards 1-4
for card_name in ["Module card 1", "Module card 2", "Module card 3", "Module card 4"]:
    c = by(s3, card_name)
    b = s3.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, c.left + c.width - Inches(1.05), c.top - Inches(0.15), Inches(0.85), Inches(0.3))
    b.adjustments[0] = 0.5; b.line.fill.background(); b.shadow.inherit = False
    b.fill.solid(); b.fill.fore_color.theme_color = MSO_THEME_COLOR.ACCENT_3; b.name = "Recap badge"
    tf = b.text_frame; tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    p = tf.paragraphs[0]; p.alignment = PP_ALIGN.CENTER
    r = p.add_run(); r.text = "RECAP"; r.font.size = Pt(10); r.font.bold = True; r.font.color.theme_color = MSO_THEME_COLOR.BACKGROUND_1
# slide 4: remove Delivery phases box and centre cards 9 and 10 in the bottom row
for name in ["Phases card", "Text 28", "Text 29"]:
    el = by(s4, name)._element; el.getparent().remove(el)
shift = Inches(2.065)
for name in ["Module card 9", "Module number 9", "Text 19", "Text 20", "Text 21", "Outcome 38",
             "Module card 10", "Module number 10", "Text 24", "Text 25", "Text 26", "Outcome 39"]:
    sh = by(s4, name); sh.left = sh.left + shift

# ---- new slide 5: training plan
s = prs.slides.add_slide(prs.slide_layouts[0])
for ph in list(s.placeholders):
    ph._element.getparent().remove(ph._element)
for name in ["Text 0", "Text 1"]:                # title and subtitle with the deck's own styling
    s.shapes._spTree.append(copy.deepcopy(by(s4, name)._element))
set_paras(by(s, "Text 0"), ["Recommended training plan"])
set_paras(by(s, "Text 1"), ["Our recommendation: 5 sessions of 1-2 hours, basics already covered"])
for name in ["Compass logo", "Automus logo"]:
    pic = by(s4, name)
    s.shapes.add_picture(io.BytesIO(pic.image.blob), pic.left, pic.top, pic.width, pic.height).name = name

rows = [("#", "Lesson", "Topics covered", "Why it is needed", "Session", "Time"),
        ("1", "Introduction", "Recap: what OTBI is and when to use it", "Picks the right tool for each need", "1", "10 min"),
        ("2", "Fundamentals", "Recap: report folders and level of detail", "Avoids double-counted totals", "1", "10 min"),
        ("3", "Subject Areas", "Recap: choosing the right data source", "Saves rework on every report", "1", "10 min"),
        ("4", "Report Development", "Recap: filters, user choices, report layouts", "Foundation for the topics that follow", "1", "10 min"),
        ("6", "Security", "Who can see which data", "Quickly resolves “I can’t see my data”", "1", "30 min"),
        ("7", "Performance", "Simple habits for faster reports", "Reports stay quick as data grows", "1", "30 min"),
        ("8", "Dashboards", "One-page views, drill-down, links into Fusion", "The full picture in one place", "2", "2 h"),
        ("9", "Validation", "Checking report numbers against Fusion", "Builds trust in the numbers", "3", "1 h"),
        ("5", "Advanced", "Groupings, top lists, trends, formatted reports", "Answers business questions without IT help", "4", "2 h"),
        ("10", "Guided Development", "Build GL, AP and AR reports together", "Team leaves with ready-to-use reports", "5", "2 h"),
        ("", "Total", "Lessons 1-4 are a quick recap; most time goes to lessons 5-10", "", "5", "8 h 40 min")]
ROWH = 0.29
widths = [0.45, 1.85, 3.9, 3.85, 0.8, 1.28]
gt = s.shapes.add_table(len(rows), 6, Inches(0.6), Inches(1.72), Inches(sum(widths)), Inches(ROWH * len(rows)))
gt.name = "Training plan table"
tbl = gt.table
tblPr = tbl._tbl.tblPr
for attr in ("bandRow", "firstRow"):
    tblPr.set(attr, "0")
for j, w in enumerate(widths):
    tbl.columns[j].width = Inches(w)
for i, r in enumerate(rows):
    tbl.rows[i].height = Inches(ROWH)
    head, total = i == 0, i == len(rows) - 1
    for j, v in enumerate(r):
        c = tbl.cell(i, j); c.text = ""
        c.margin_left = c.margin_right = Inches(0.06); c.margin_top = c.margin_bottom = Inches(0.02)
        c.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = c.text_frame.paragraphs[0]
        p.alignment = PP_ALIGN.CENTER if j in (0, 4, 5) else PP_ALIGN.LEFT
        run = p.add_run(); run.text = v
        f = run.font; f.size = Pt(10.5); f.bold = head or total or j == 1
        c.fill.solid()
        if head:
            c.fill.fore_color.theme_color = MSO_THEME_COLOR.TEXT_2; f.color.theme_color = MSO_THEME_COLOR.BACKGROUND_1
        elif total:
            c.fill.fore_color.theme_color = MSO_THEME_COLOR.BACKGROUND_2; f.color.theme_color = MSO_THEME_COLOR.ACCENT_1
        else:
            c.fill.fore_color.theme_color = MSO_THEME_COLOR.BACKGROUND_1 if i % 2 else MSO_THEME_COLOR.BACKGROUND_2
            f.color.theme_color = MSO_THEME_COLOR.TEXT_1
tbl.cell(len(rows) - 1, 2).merge(tbl.cell(len(rows) - 1, 3))


def card(x, w, title, body, dark=False):
    sh = s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(x), Inches(6.0), Inches(w), Inches(1.0))
    sh.adjustments[0] = 0.08; sh.line.fill.background(); sh.shadow.inherit = False
    sh.fill.solid(); sh.fill.fore_color.theme_color = MSO_THEME_COLOR.TEXT_2 if dark else MSO_THEME_COLOR.BACKGROUND_2
    sh.name = "Card: " + title
    tb = s.shapes.add_textbox(Inches(x + 0.15), Inches(6.08), Inches(w - 0.3), Inches(0.85))
    tb.name = title; tf = tb.text_frame; tf.word_wrap = True
    tf.margin_left = tf.margin_right = Inches(0.03); tf.margin_top = Inches(0.03)
    for k, (t, bold) in enumerate([(title, True), (body, False)]):
        p = tf.paragraphs[0] if k == 0 else tf.add_paragraph()
        p.space_after = Pt(3)
        r = p.add_run(); r.text = t; r.font.size = Pt(12.5 if bold else 11); r.font.bold = bold
        r.font.color.theme_color = (MSO_THEME_COLOR.ACCENT_2 if dark else MSO_THEME_COLOR.ACCENT_1) if bold else \
            (MSO_THEME_COLOR.BACKGROUND_1 if dark else MSO_THEME_COLOR.TEXT_1)


# ---- full-width "Recommended pace" band with three stats
band = s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.6), Inches(5.35), Inches(12.13), Inches(0.95))
band.adjustments[0] = 0.12; band.line.fill.background(); band.shadow.inherit = False
band.fill.solid(); band.fill.fore_color.theme_color = MSO_THEME_COLOR.TEXT_2; band.name = "Recommended pace band"


def btext(x, w, parts, anchor=MSO_ANCHOR.MIDDLE, align=PP_ALIGN.LEFT, name="Pace text"):
    tb = s.shapes.add_textbox(Inches(x), Inches(5.38), Inches(w), Inches(0.89)); tb.name = name
    tf = tb.text_frame; tf.word_wrap = True; tf.vertical_anchor = anchor
    tf.margin_left = tf.margin_right = Inches(0.03)
    for k, (t, size, bold, colr) in enumerate(parts):
        p = tf.paragraphs[0] if k == 0 else tf.add_paragraph(); p.alignment = align; p.space_after = Pt(0)
        r = p.add_run(); r.text = t; r.font.size = Pt(size); r.font.bold = bold; r.font.color.theme_color = colr


A2, W1 = MSO_THEME_COLOR.ACCENT_2, MSO_THEME_COLOR.BACKGROUND_1
btext(0.95, 3.4, [("Recommended pace", 20, True, A2), ("Basics already covered, so we focus on what's new", 11.5, False, W1)], name="Pace title")
for i, (big, lab) in enumerate([("5", "sessions"), ("1-2 h", "per session"), ("8 h 40 min", "in total")]):
    btext(4.75 + i * 2.65, 2.4, [(big, 26, True, A2), (lab, 12, False, W1)], align=PP_ALIGN.CENTER, name="Pace stat " + str(i + 1))

# ---- prerequisite note with links to the basic-training material
pre = s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.6), Inches(6.42), Inches(12.13), Inches(0.78))
pre.adjustments[0] = 0.15; pre.line.fill.background(); pre.shadow.inherit = False
pre.fill.solid(); pre.fill.fore_color.theme_color = MSO_THEME_COLOR.BACKGROUND_2; pre.name = "Prerequisite card"
tb = s.shapes.add_textbox(Inches(0.85), Inches(6.47), Inches(11.7), Inches(0.68)); tb.name = "Prerequisite text"
tf = tb.text_frame; tf.word_wrap = True; tf.vertical_anchor = MSO_ANCHOR.MIDDLE
tf.margin_left = tf.margin_right = Inches(0.03)
p = tf.paragraphs[0]; p.space_after = Pt(2)
r = p.add_run(); r.text = "Prerequisite: "; r.font.size = Pt(12.5); r.font.bold = True; r.font.color.theme_color = MSO_THEME_COLOR.ACCENT_1
r = p.add_run(); r.text = "before the advanced sessions, please review the material and recordings from the basic training."
r.font.size = Pt(12); r.font.color.theme_color = MSO_THEME_COLOR.TEXT_1
p = tf.add_paragraph(); p.space_after = Pt(0)
for k, (label, url) in enumerate([
        ("1. OTBI Report User Guide", "https://docs.google.com/document/d/13fLIo6I5AJmUh006ST3j3AnNZB2x23if/edit"),
        ("2. OTBI Training Recordings", "https://drive.google.com/drive/folders/1_MH5GPG9VUZm9KTpNZygn-B2y4uHHVY8?usp=sharing")]):
    if k:
        r = p.add_run(); r.text = "      "; r.font.size = Pt(12)
    r = p.add_run(); r.text = label; r.hyperlink.address = url
    r.font.size = Pt(12); r.font.bold = True; r.font.underline = True; r.font.color.theme_color = MSO_THEME_COLOR.ACCENT_3

NOTES = (
    "Plan: 14 sessions, 1-2 hours each (23 hours). No module is longer than 2 days. Modules 4, 5, 8 and 10 get two sessions "
    "because they are mostly hands-on. Deep links: Oracle 26A Financials guide 'Configure Deep Links' - register the BI Server "
    "as a third-party application (AnalyticsApp), then add an action link 'Navigate to a Web Page' to //<host>/fscmUI/faces/deeplink?objType=...&objKey=...&action=... "
    "OTBI to BIP: add a Publisher Report object to a dashboard page (OTBI user guide 'Add Content to Dashboard Pages'), or use the BI "
    "repository/subject areas as the data source of a BIP data model (Financials 26A guide 'How Data Is Structured for Analytics').")
try:
    s.notes_slide.notes_text_frame.text = NOTES
except AttributeError:
    print("notes placeholder missing in this deck; notes skipped")
prs.save(OUT)
print("saved", OUT, "slides", len(prs.slides))
