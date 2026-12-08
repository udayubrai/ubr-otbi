import sys, re, fitz, pypdf, subprocess
f = sys.argv[1]
d = fitz.open(f); toc = d.get_toc()
# contents pages = pages before the first chapter
first = toc[1][2] if len(toc) > 1 else 3
rows = []
for pno in range(0, first - 1):
    lines = {}
    for w in d[pno].get_text("words"):
        lines.setdefault(round(w[1] / 3), []).append(w)
    for k in sorted(lines):
        txt = " ".join(w[4] for w in sorted(lines[k], key=lambda w: w[0]))
        m = re.match(r"(.*?)[\s.]*?(\d+)$", txt)
        if m and "Page" not in txt and " . ." in txt:
            rows.append((re.sub(r"[ .]+$", "", m.group(1)).strip(), int(m.group(2))))
printed = {t[:28]: n for t, n in rows}
bad = [(t, printed.get(t[:28]), pg) for lvl, t, pg in toc if t != "Document Control and How to Use This Manual" and
       (printed.get(t[:28]) != pg or t.split(" ", 1)[-1][:30] not in d[pg - 1].get_text().replace("\n", " "))]
print("pages", d.page_count, "| toc", len(toc), "| mismatches", bad)
full = " ".join(p.get_text() for p in d)
print("AI", len(re.findall(r"\bAI\b", full)), "| markers", re.findall(r"(?i)artificial|claude|anthropic|chatgpt|ai-generated", full))
print("time words", sorted(set(m.lower() for m in re.findall(r"(?i)\b(minutes?|hours?|days?|weeks?|duration)\b", full))))
print("meta", pypdf.PdfReader(f).metadata)
uris = set()
for p in pypdf.PdfReader(f).pages:
    for a in p.get("/Annots") or []:
        u = (a.get_object().get("/A") or {}).get("/URI")
        if u: uris.add(str(u))
bad_links = []
for u in sorted(uris):
    r = subprocess.run(["curl", "-s", "-o", "NUL", "-L", "-A", "Mozilla/5.0", "--max-time", "45", "-w", "%{http_code}|%{url_effective}", u], capture_output=True, text=True).stdout
    code, eff = r.split("|", 1)
    if code != "200" or eff != u:
        bad_links.append((code, u, eff))
print("links", len(uris), "| failing", bad_links)
print("verified", full.count("VERIFIED AGAINST ORACLE 26A DOCS"), "| pod ids", sorted(set(re.findall(r"V-\d\d", full))))
