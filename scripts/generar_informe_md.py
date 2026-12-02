import os, re, glob, zipfile
import xml.etree.ElementTree as ET

cands = [f for f in glob.glob(os.path.expanduser("~/**/*Informe_Reto4*.docx"), recursive=True) if "~$" not in f]
cands.sort(key=os.path.getmtime, reverse=True)
assert cands, "No se encontro Informe_Reto4*.docx en /home/therakere"
docx_path = cands[0]
print(f"[INFO] Procesando: {docx_path}")

W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
A = "http://schemas.openxmlformats.org/drawingml/2006/main"
R = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
out_dir = "evidencias/informe-figuras"
md, n = [], 0
with zipfile.ZipFile(docx_path) as z:
    rxml = ET.fromstring(z.read("word/_rels/document.xml.rels"))
    rels = {r.attrib["Id"]: r.attrib["Target"] for r in rxml if "image" in r.attrib.get("Type", "")}
    body = ET.fromstring(z.read("word/document.xml")).find(f"{{{W}}}body")
    for el in body:
        tag = el.tag.split("}")[-1]
        if tag == "p":
            for b in el.iter(f"{{{A}}}blip"):
                rid = b.attrib.get(f"{{{R}}}embed")
                if rid in rels:
                    n += 1
                    src = "word/" + rels[rid].lstrip("/")
                    fn = f"figura-{n:02d}{os.path.splitext(src)[1] or '.png'}"
                    open(f"{out_dir}/{fn}", "wb").write(z.read(src))
                    md.append(f"\n![Figura {n}](../{out_dir}/{fn})\n")
            txt = "".join(t.text for t in el.iter(f"{{{W}}}t") if t.text).strip()
            if not txt:
                continue
            if re.match(r"^(\d+\.\s+|Anexo\s+[A-Z]\.)", txt) and len(txt) < 110:
                md.append(f"\n## {txt}\n")
            elif re.match(r"^\d+\.\d+\s+", txt) and len(txt) < 110:
                md.append(f"\n### {txt}\n")
            elif re.match(r"^Figura\s+\d+\.", txt):
                md.append(f"*{txt}*\n")
            else:
                md.append(f"{txt}\n")
        elif tag == "tbl":
            rows = []
            for tr in el.findall(f"{{{W}}}tr"):
                cells = [" ".join("".join(t.text for t in p.iter(f"{{{W}}}t") if t.text).strip() for p in tc.iter(f"{{{W}}}p")).strip().replace("|", "\\|") for tc in tr.findall(f"{{{W}}}tc")]
                if any(cells):
                    rows.append(cells)
            if rows:
                w = max(len(r) for r in rows)
                rows = [r + [""] * (w - len(r)) for r in rows]
                md.extend(["", "| " + " | ".join(rows[0]) + " |", "| " + " | ".join([":---"] * w) + " |"] + ["| " + " | ".join(r) + " |" for r in rows[1:]] + [""])

open("docs/INFORME-COMPLETO-RETO4.md", "w", encoding="utf-8").write("\n".join(md))
print(f"[OK] Generado docs/INFORME-COMPLETO-RETO4.md con {n} imagenes.")
