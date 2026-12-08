# -*- coding: utf-8 -*-
"""Build: py build_fin.py tmp.pdf final.pdf"""
import sys, subprocess, pypdf
import engine
from engine import STORY, ManualDoc, TOTAL

tmp, final = sys.argv[1], sys.argv[2]
if len(sys.argv) > 3:
    TOTAL["n"] = int(sys.argv[3])
import financials as f
f.front(); f.part1(); f.gl(); f.ap(); f.ar(); f.fa(); f.cm(); f.closing()
doc = ManualDoc(tmp, dict(title="OTBI Financials Report Workbook"))
doc.multiBuild(STORY)
print("pages", doc.page)
if len(sys.argv) <= 3:
    sys.exit(subprocess.call([sys.executable, __file__, tmp, final, str(doc.page)]))
r = pypdf.PdfReader(tmp); w = pypdf.PdfWriter(clone_from=r); w.metadata = None
w.add_metadata({"/Title": "OTBI Financials Report Workbook", "/Author": "[Organisation]", "/Subject": "Oracle Fusion Cloud 26A - OTBI Financials reports",
                "/Creator": "[Organisation]", "/Producer": "[Organisation]", "/CreationDate": "D:20261204000000Z", "/ModDate": "D:20261204000000Z"})
w.page_mode = "/UseOutlines"
with open(final, "wb") as fh:
    w.write(fh)
print("written", final)
