# -*- coding: utf-8 -*-
"""Layout engine for the OTBI training manual (reportlab platypus)."""
import re, os
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.lib import colors
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfbase.pdfmetrics import registerFontFamily
from reportlab.platypus import (BaseDocTemplate, PageTemplate, Frame, Paragraph, Spacer, Table,
                                TableStyle, PageBreak, KeepTogether, Flowable, CondPageBreak)
from reportlab.graphics.shapes import Drawing, Rect, String, Line, Polygon

FD = "C:/Windows/Fonts/"
pdfmetrics.registerFont(TTFont("Body", FD + "calibri.ttf"))
pdfmetrics.registerFont(TTFont("Body-Bold", FD + "calibrib.ttf"))
pdfmetrics.registerFont(TTFont("Body-Italic", FD + "calibrii.ttf"))
pdfmetrics.registerFont(TTFont("Body-BoldItalic", FD + "calibriz.ttf"))
pdfmetrics.registerFont(TTFont("Mono", FD + "consola.ttf"))
pdfmetrics.registerFont(TTFont("Mono-Bold", FD + "consolab.ttf"))
registerFontFamily("Body", normal="Body", bold="Body-Bold", italic="Body-Italic", boldItalic="Body-BoldItalic")
registerFontFamily("Mono", normal="Mono", bold="Mono-Bold", italic="Mono", boldItalic="Mono-Bold")

NAVY = colors.HexColor("#1F2A44"); TEAL = colors.HexColor("#1F6F8B"); LIGHT = colors.HexColor("#EEF3F7")
GREY = colors.HexColor("#5B6573"); LINE = colors.HexColor("#C9D3DD"); GREEN = colors.HexColor("#2E7D4F")
GREENBG = colors.HexColor("#E8F4EC"); AMBER = colors.HexColor("#A15C00"); AMBERBG = colors.HexColor("#FFF4E0")
RED = colors.HexColor("#A3302A"); REDBG = colors.HexColor("#FBEAEA"); BLUEBG = colors.HexColor("#E9F1FA")

SHORT = "OTBI Training Manual: Beyond the Basics"
RELEASE = "Oracle Fusion Cloud Applications 26A"
LOGOS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "logos")

ss = {}
def _ps(name, **kw):
    base = dict(fontName="Body", fontSize=10.4, leading=14, textColor=colors.HexColor("#1B1F24"), spaceAfter=4)
    base.update(kw); ss[name] = ParagraphStyle(name, **base)
_ps("Body"); _ps("Small", fontSize=8.6, leading=11)
_ps("Cell", fontSize=9, leading=11.4, spaceAfter=0)
_ps("CellB", fontName="Body-Bold", fontSize=9, leading=11.4, spaceAfter=0, textColor=colors.white)
_ps("CellMono", fontName="Mono", fontSize=7.8, leading=9.8, spaceAfter=0)
_ps("H1", fontName="Body-Bold", fontSize=22, leading=27, textColor=NAVY, spaceAfter=8, spaceBefore=4)
_ps("H2", fontName="Body-Bold", fontSize=14.5, leading=18, textColor=TEAL, spaceBefore=12, spaceAfter=5)
_ps("H3", fontName="Body-Bold", fontSize=11.6, leading=14.5, textColor=NAVY, spaceBefore=8, spaceAfter=3)
_ps("Bullet", leftIndent=14, bulletIndent=4, spaceAfter=2)
_ps("Step", leftIndent=20, bulletIndent=2, spaceAfter=3)
_ps("Code", fontName="Mono", fontSize=8.4, leading=10.6, spaceAfter=0, textColor=colors.HexColor("#14213D"))
_ps("Caption", fontName="Body-Italic", fontSize=8.6, leading=10.8, textColor=GREY, spaceBefore=3, spaceAfter=8)
_ps("NoteT", fontName="Body-Bold", fontSize=9.6, leading=12, spaceAfter=1)
_ps("Note", fontSize=9.6, leading=12.6, spaceAfter=1)
_ps("TOC0", fontName="Body-Bold", fontSize=10.6, leading=14, spaceBefore=5)
_ps("TOC1", fontSize=9.6, leading=12.4, leftIndent=16)

STORY, FIGS, POD, VER = [], [], [], []
C = {"ch": 0, "h2": 0, "pod": 0, "bk": 0, "fig": 0}
CUR = {"ch": ""}
TOTAL = {}


def esc(t):
    return t.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def md(t):
    t = esc(t)
    t = re.sub(r"`([^`]+)`", r'<font face="Mono" size="8.8">\1</font>', t)
    t = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", t)
    t = re.sub(r"(?<![\w*])\*([^*]+)\*(?!\w)", r"<i>\1</i>", t)
    return t


class Rule(Flowable):
    def wrap(self, aw, ah):
        self.aw = aw; return (aw, 8)
    def draw(self):
        self.canv.setStrokeColor(LINE); self.canv.setLineWidth(0.8); self.canv.line(0, 4, self.aw, 4)


class Band(Flowable):
    def __init__(self, label): super().__init__(); self.label = label
    def wrap(self, aw, ah): return (aw, 16)
    def draw(self):
        c = self.canv; c.setFillColor(TEAL); c.rect(0, 2, 36, 10, stroke=0, fill=1)
        c.setFillColor(GREY); c.setFont("Body-Bold", 8.5); c.drawString(42, 4, self.label)


def chapter(title, label="auto", appendix=False):
    STORY.append(PageBreak())
    if appendix:
        num, text, lab = label, "Appendix %s. %s" % (label, title), "APPENDIX " + label
    elif label is None:
        num, text, lab = "", title, ""
    else:
        C["ch"] += 1; num = str(C["ch"]); text = "%s. %s" % (num, title); lab = "CHAPTER " + num
    CUR["ch"] = num; C["h2"] = 0; C["fig"] = 0
    p = Paragraph(esc(text), ss["H1"]); p._toc = (0, text)
    if lab:
        STORY.append(Band(lab))
    STORY.append(p); STORY.append(Rule())


def h2(title):
    C["h2"] += 1
    text = ("%s.%d %s" % (CUR["ch"], C["h2"], title)) if CUR["ch"] else title
    p = Paragraph(esc(text), ss["H2"]); p._toc = (1, text)
    STORY.append(CondPageBreak(55 * mm)); STORY.append(p)


def h3(title):
    STORY.append(CondPageBreak(30 * mm)); STORY.append(Paragraph(esc(title), ss["H3"]))


def para(t, style="Body"): STORY.append(Paragraph(md(t), ss[style]))


def bullets(items):
    for it in items:
        STORY.append(Paragraph(md(it), ss["Bullet"], bulletText="\u2022"))


def steps(items, result=None, why_t=None):
    for n, it in enumerate(items, 1):
        STORY.append(Paragraph(md(it), ss["Step"], bulletText="%d." % n))
    if result: expected(result)
    if why_t: why(why_t)


def _box(title, items, fg, bg):
    flows = [Paragraph('<font color="%s">%s</font>' % (fg.hexval().replace("0x", "#"), esc(title)), ss["NoteT"])]
    if isinstance(items, str): items = [items]
    for t in items:
        if t.startswith("- "):
            flows.append(Paragraph(md(t[2:]), ParagraphStyle("nb", parent=ss["Note"], leftIndent=10, bulletIndent=1), bulletText="\u2022"))
        else:
            flows.append(Paragraph(md(t), ss["Note"]))
    tb = Table([[flows]], colWidths=[170 * mm])
    tb.setStyle(TableStyle([("BACKGROUND", (0, 0), (-1, -1), bg), ("LINEBEFORE", (0, 0), (0, -1), 3, fg),
                            ("LEFTPADDING", (0, 0), (-1, -1), 8), ("RIGHTPADDING", (0, 0), (-1, -1), 8),
                            ("TOPPADDING", (0, 0), (-1, -1), 5), ("BOTTOMPADDING", (0, 0), (-1, -1), 6)]))
    STORY.append(Spacer(1, 3)); STORY.append(tb); STORY.append(Spacer(1, 5))


def why(t): _box("Why this works", t, TEAL, BLUEBG)
def mistakes(t): _box("Common mistakes", t, RED, REDBG)
def note(t, title="Note"): _box(title, t, NAVY, LIGHT)
def conflict(t): _box("Correction to earlier course material (Oracle 26A documentation followed)", t, AMBER, AMBERBG)
def expected(t): _box("Expected result", t, GREEN, GREENBG)


def pod(item, test, expect):
    C["pod"] += 1; vid = "V-%02d" % C["pod"]; POD.append((vid, CUR["ch"], item, test, expect)); return vid


def code(text, status, item="", test="", expect="", source=""):
    raw = text.strip("\n").split("\n")
    fs = max(6.2, min(8.6, 462.0 / (0.55 * max(len(l) for l in raw) + 1)))
    cst = ParagraphStyle("cf", parent=ss["Code"], fontSize=fs, leading=fs * 1.27)
    cp = Paragraph("<br/>".join(esc(l).replace(" ", "&nbsp;") for l in raw), cst)
    if status == "V":
        badge, col, bg, ref = "VERIFIED AGAINST ORACLE 26A DOCS", GREEN, GREENBG, "Source: " + source
        VER.append((item, source))
    else:
        vid = pod(item, test, expect)
        badge, col, bg, ref = "VALIDATE IN YOUR POD BEFORE TRAINING  |  " + vid, AMBER, AMBERBG, "Test listed in Appendix C."
    head = Paragraph('<font name="Body-Bold" size="7.6" color="%s">%s</font><font size="7.6" color="#5B6573">&nbsp;&nbsp;%s</font>'
                     % (col.hexval().replace("0x", "#"), badge, md(ref)), ss["Small"])
    tb = Table([[head], [cp]], colWidths=[170 * mm])
    tb.setStyle(TableStyle([("BACKGROUND", (0, 0), (-1, 0), bg), ("BACKGROUND", (0, 1), (-1, 1), colors.HexColor("#F6F8FA")),
                            ("BOX", (0, 0), (-1, -1), 0.6, LINE), ("LEFTPADDING", (0, 0), (-1, -1), 7),
                            ("TOPPADDING", (0, 0), (-1, -1), 4), ("BOTTOMPADDING", (0, 0), (-1, -1), 5)]))
    STORY.append(Spacer(1, 2)); STORY.append(KeepTogether(tb)); STORY.append(Spacer(1, 6))


def table(rows, widths, mono_cols=(), zebra=True):
    data = []
    for i, r in enumerate(rows):
        data.append([Paragraph(md(str(c)), ss["CellB"]) if i == 0 else
                     Paragraph(esc(str(c)), ss["CellMono"]) if j in mono_cols else Paragraph(md(str(c)), ss["Cell"])
                     for j, c in enumerate(r)])
    t = Table(data, colWidths=[w * mm for w in widths], repeatRows=1)
    st = [("GRID", (0, 0), (-1, -1), 0.4, LINE), ("VALIGN", (0, 0), (-1, -1), "TOP"), ("BACKGROUND", (0, 0), (-1, 0), NAVY),
          ("LEFTPADDING", (0, 0), (-1, -1), 4), ("RIGHTPADDING", (0, 0), (-1, -1), 4),
          ("TOPPADDING", (0, 0), (-1, -1), 3), ("BOTTOMPADDING", (0, 0), (-1, -1), 3)]
    if zebra:
        st += [("BACKGROUND", (0, i), (-1, i), colors.HexColor("#F5F7FA")) for i in range(2, len(rows), 2)]
    t.setStyle(TableStyle(st)); STORY.append(Spacer(1, 2)); STORY.append(t); STORY.append(Spacer(1, 6))


def _fig():
    C["fig"] += 1; return "%s-%d" % (CUR["ch"] or "0", C["fig"])


def figure(d, caption, source):
    n = _fig(); FIGS.append((n, "Schematic", caption, source, "", ""))
    cap = Paragraph("<b>Figure %s.</b> %s Schematic drawn for this manual (not a screenshot). Source: %s" % (n, md(caption), md(source)), ss["Caption"])
    STORY.append(KeepTogether([Spacer(1, 4), d, cap]))


def placeholder(title, capture, nav, source):
    n = _fig(); FIGS.append((n, "Placeholder", title, source, capture, nav))
    body = [Paragraph('<font name="Body-Bold" color="#A15C00">SCREENSHOT PLACEHOLDER: %s</font>' % esc(title), ss["Note"]),
            Paragraph("<b>Navigation:</b> " + md(nav), ss["Note"]),
            Paragraph("<b>Capture exactly:</b> " + md(capture), ss["Note"]),
            Paragraph("<i>Replace this frame with a capture from your 26A training pod. Mask personal and financial data.</i>", ss["Small"])]
    tb = Table([[body]], colWidths=[170 * mm])
    tb.setStyle(TableStyle([("BOX", (0, 0), (-1, -1), 1, AMBER), ("BACKGROUND", (0, 0), (-1, -1), colors.HexColor("#FFFBF2")),
                            ("LEFTPADDING", (0, 0), (-1, -1), 10), ("TOPPADDING", (0, 0), (-1, -1), 8), ("BOTTOMPADDING", (0, 0), (-1, -1), 16)]))
    cap = Paragraph("<b>Figure %s.</b> %s (placeholder). Source for expected content: %s" % (n, esc(title), md(source)), ss["Caption"])
    STORY.append(KeepTogether([Spacer(1, 4), tb, cap]))


def exercise(title, objective, stps, result):
    h3("Exercise: " + title)
    para("**Objective:** " + objective)
    steps(stps)
    expected(result)


# --------------------------------------------------------------- drawing helpers
def drawing(h): return Drawing(170 * mm, h)


def box(d, x, y, w, h, title, sub=None, fill=LIGHT, stroke=NAVY, fs=8.6):
    d.add(Rect(x, y, w, h, fillColor=fill, strokeColor=stroke, strokeWidth=0.9, rx=4, ry=4))
    lines = title.split("\n"); sub = sub.split("\n") if sub else []
    cy = y + h / 2 + (len(lines) * (fs + 2) + len(sub) * fs) / 2 - fs
    for ln in lines:
        d.add(String(x + w / 2, cy, ln, fontName="Body-Bold", fontSize=fs, fillColor=NAVY, textAnchor="middle")); cy -= fs + 2
    for ln in sub:
        d.add(String(x + w / 2, cy, ln, fontName="Body", fontSize=fs - 1.2, fillColor=GREY, textAnchor="middle")); cy -= fs


def arrow(d, x1, y1, x2, y2, col=TEAL, label=None):
    import math
    d.add(Line(x1, y1, x2, y2, strokeColor=col, strokeWidth=1.2))
    a = math.atan2(y2 - y1, x2 - x1); s = 5
    d.add(Polygon([x2, y2, x2 - s * math.cos(a - 0.45), y2 - s * math.sin(a - 0.45), x2 - s * math.cos(a + 0.45), y2 - s * math.sin(a + 0.45)], fillColor=col, strokeColor=col))
    if label:
        d.add(String((x1 + x2) / 2, (y1 + y2) / 2 + 4, label, fontName="Body", fontSize=7.4, fillColor=GREY, textAnchor="middle"))


def text(d, x, y, s, fs=8, bold=False, col=GREY, anchor="start"):
    d.add(String(x, y, s, fontName="Body-Bold" if bold else "Body", fontSize=fs, fillColor=col, textAnchor=anchor))


def flowrow(d, labels, y=20, h=48, sub=None):
    n = len(labels); gap = 14; w = (482 - gap * (n - 1)) / n
    for i, lab in enumerate(labels):
        x = i * (w + gap)
        box(d, x, y, w, h, lab, sub[i] if sub else None)
        if i < n - 1:
            arrow(d, x + w, y + h / 2, x + w + gap, y + h / 2)


# --------------------------------------------------------------- document
def on_cover(c, doc): pass


def on_body(c, doc):
    c.saveState(); w, h = A4
    c.setStrokeColor(LINE); c.setLineWidth(0.6)
    c.line(20 * mm, h - 14 * mm, w - 20 * mm, h - 14 * mm)
    c.setFont("Body-Bold", 8); c.setFillColor(NAVY); c.drawString(20 * mm, h - 12 * mm, SHORT)
    c.setFont("Body", 8); c.setFillColor(GREY); c.drawRightString(w - 20 * mm, h - 12 * mm, doc.cur_chapter[:70])
    c.line(20 * mm, 15 * mm, w - 20 * mm, 15 * mm)
    c.drawString(20 * mm, 11 * mm, RELEASE + "  |  Client confidential: distribute per engagement terms")
    tot = TOTAL.get("n")
    c.drawRightString(w - 20 * mm, 11 * mm, ("Page %d of %d" % (doc.page, tot)) if tot else "Page %d" % doc.page)
    c.restoreState()


class ManualDoc(BaseDocTemplate):
    def __init__(self, fn, meta):
        super().__init__(fn, pagesize=A4, leftMargin=20 * mm, rightMargin=20 * mm, topMargin=20 * mm, bottomMargin=20 * mm, **meta)
        fr = Frame(self.leftMargin, self.bottomMargin, self.width, self.height, id="f", leftPadding=0, rightPadding=0)
        cf = Frame(0, 0, A4[0], A4[1], id="c", leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)
        self.addPageTemplates([PageTemplate("cover", [cf], onPage=on_cover), PageTemplate("body", [fr], onPageEnd=on_body)])
        self.cur_chapter = ""

    def afterFlowable(self, f):
        t = getattr(f, "_toc", None)
        if t:
            level, txt = t
            key = getattr(f, "_bk", None)
            if key is None:
                C["bk"] += 1; key = "bk%d" % C["bk"]; f._bk = key
            self.canv.bookmarkPage(key)
            self.canv.addOutlineEntry(txt, key, level=level, closed=(level > 0))
            self.notify("TOCEntry", (level, txt, self.page, key))
            if level == 0:
                self.cur_chapter = txt
        if getattr(f, "_hdr", None):
            self.cur_chapter = f._hdr
