# -*- coding: utf-8 -*-
"""Build: py build.py out.pdf final.pdf  (two passes for Page X of Y, then clean metadata)."""
import sys, subprocess, pypdf
import engine
from engine import STORY, ManualDoc, TOTAL

tmp, final = sys.argv[1], sys.argv[2]
if len(sys.argv) > 3:
    TOTAL["n"] = int(sys.argv[3])
import content as c
c.front(); c.ch1(); c.ch2(); c.ch3(); c.ch4(); c.ch5(); c.ch6(); c.ch7(); c.ch8(); c.ch9(); c.ch10(); c.appendices()
doc = ManualDoc(tmp, dict(title="Oracle OTBI: Beyond the Basics - Client Training Manual"))
doc.multiBuild(STORY)
print("pages", doc.page)
if len(sys.argv) <= 3:
    sys.exit(subprocess.call([sys.executable, __file__, tmp, final, str(doc.page)]))
r = pypdf.PdfReader(tmp); w = pypdf.PdfWriter(clone_from=r); w.metadata = None
w.add_metadata({"/Title": "Oracle OTBI: Beyond the Basics - Client Training Manual", "/Author": "[Organisation]",
                "/Subject": "Oracle Fusion Cloud Applications 26A - OTBI intermediate training", "/Keywords": "OTBI, Oracle Fusion Cloud, 26A",
                "/Creator": "[Organisation]", "/Producer": "[Organisation]", "/CreationDate": "D:20261201000000Z", "/ModDate": "D:20261201000000Z"})
w.page_mode = "/UseOutlines"
with open(final, "wb") as f:
    w.write(f)
print("written", final)
