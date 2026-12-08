# -*- coding: utf-8 -*-
"""Build the practice workbook: py build_practice.py tmp.pdf final.pdf"""
import sys, subprocess, pypdf
import engine
from engine import STORY, ManualDoc, TOTAL

tmp, final = sys.argv[1], sys.argv[2]
if len(sys.argv) > 3:
    TOTAL["n"] = int(sys.argv[3])
import practice as p
p.front(); p.ready(); p.session1(); p.session2(); p.session3(); p.session4(); p.session5(); p.appendices()
doc = ManualDoc(tmp, dict(title="OTBI Trainer Practice Workbook"))
doc.multiBuild(STORY)
print("pages", doc.page)
if len(sys.argv) <= 3:
    sys.exit(subprocess.call([sys.executable, __file__, tmp, final, str(doc.page)]))
r = pypdf.PdfReader(tmp); w = pypdf.PdfWriter(clone_from=r); w.metadata = None
w.add_metadata({"/Title": "OTBI Trainer Practice Workbook", "/Author": "[Organisation]", "/Subject": "Oracle Fusion Cloud 26A - OTBI trainer preparation",
                "/Creator": "[Organisation]", "/Producer": "[Organisation]", "/CreationDate": "D:20261202000000Z", "/ModDate": "D:20261202000000Z"})
w.page_mode = "/UseOutlines"
with open(final, "wb") as f:
    w.write(f)
print("written", final)
