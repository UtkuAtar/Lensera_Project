#!/usr/bin/env python3
from __future__ import annotations

import argparse
import html
import os
import re
import shutil
import tempfile
import zipfile
from dataclasses import dataclass
from typing import Iterable, List, Optional, Tuple


@dataclass(frozen=True)
class Block:
    kind: str  # 'h1'|'h2'|'h3'|'p'|'li'
    text: str


def _strip_md_inline(text: str) -> str:
    # Minimal Markdown inline cleanup.
    text = re.sub(r"\*\*(.+?)\*\*", r"\1", text)
    text = re.sub(r"\*(.+?)\*", r"\1", text)
    text = re.sub(r"`(.+?)`", r"\1", text)
    text = re.sub(r"\[(.+?)\]\((.+?)\)", r"\1 (\2)", text)
    return text


def parse_markdown(md: str) -> List[Block]:
    blocks: List[Block] = []
    lines = md.splitlines()

    in_code = False
    paragraph: List[str] = []

    def flush_paragraph() -> None:
        nonlocal paragraph
        text = " ".join(s.strip() for s in paragraph).strip()
        paragraph = []
        if text:
            blocks.append(Block("p", _strip_md_inline(text)))

    for raw in lines:
        line = raw.rstrip("\n")

        if line.strip().startswith("```"):
            in_code = not in_code
            flush_paragraph()
            continue
        if in_code:
            continue

        # Headings
        m = re.match(r"^(#{1,3})\s+(.*)$", line)
        if m:
            flush_paragraph()
            level = len(m.group(1))
            text = _strip_md_inline(m.group(2).strip())
            blocks.append(Block(f"h{level}", text))
            continue

        # Bullets
        m = re.match(r"^\s*[-*+]\s+(.*)$", line)
        if m:
            flush_paragraph()
            text = _strip_md_inline(m.group(1).strip())
            blocks.append(Block("li", text))
            continue

        # Blank line => end paragraph
        if not line.strip():
            flush_paragraph()
            continue

        paragraph.append(line)

    flush_paragraph()
    return blocks


def _xml_escape(text: str) -> str:
    return html.escape(text, quote=False)


def build_paragraph_xml(text: str, style_id: Optional[str]) -> str:
    # Keep it simple: single run, no complex formatting.
    ppr = f"<w:pPr><w:pStyle w:val=\"{_xml_escape(style_id)}\"/></w:pPr>" if style_id else ""
    return (
        "<w:p>"
        f"{ppr}"
        "<w:r><w:t xml:space=\"preserve\">"
        f"{_xml_escape(text)}"
        "</w:t></w:r>"
        "</w:p>"
    )


def extract_last_sectpr(document_xml: str) -> str:
    # Take the last <w:sectPr ... </w:sectPr>
    matches = list(re.finditer(r"<w:sectPr[\s\S]*?</w:sectPr>", document_xml))
    if not matches:
        raise RuntimeError("sectPr not found in template document.xml")
    return matches[-1].group(0)


def build_document_xml(blocks: Iterable[Block], sectpr_xml: str, style_map: dict) -> str:
    body_parts: List[str] = []

    for b in blocks:
        if b.kind == "h1":
            body_parts.append(build_paragraph_xml(b.text, style_map.get("h1")))
        elif b.kind == "h2":
            body_parts.append(build_paragraph_xml(b.text, style_map.get("h2")))
        elif b.kind == "h3":
            body_parts.append(build_paragraph_xml(b.text, style_map.get("h3")))
        elif b.kind == "li":
            # Avoid Word numbering complexity; render as bullet character.
            body_parts.append(build_paragraph_xml(f"• {b.text}", style_map.get("p")))
        else:
            body_parts.append(build_paragraph_xml(b.text, style_map.get("p")))

    # Append a final paragraph that carries sectPr.
    body_parts.append(f"<w:p><w:pPr>{sectpr_xml}</w:pPr></w:p>")

    return (
        "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
        "<w:document "
        "xmlns:w=\"http://schemas.openxmlformats.org/wordprocessingml/2006/main\" "
        "xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\">"
        "<w:body>"
        + "".join(body_parts)
        + "</w:body></w:document>"
    )


def replace_document_xml(template_docx: str, new_document_xml: str, out_docx: str) -> None:
    with tempfile.TemporaryDirectory() as tmp:
        with zipfile.ZipFile(template_docx) as z:
            z.extractall(tmp)

        doc_path = os.path.join(tmp, "word", "document.xml")
        with open(doc_path, "w", encoding="utf-8") as f:
            f.write(new_document_xml)

        # Repack
        with zipfile.ZipFile(out_docx, "w", compression=zipfile.ZIP_DEFLATED) as z2:
            for root, _, files in os.walk(tmp):
                for file in files:
                    abs_path = os.path.join(root, file)
                    rel_path = os.path.relpath(abs_path, tmp)
                    z2.write(abs_path, rel_path)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--template", required=True, help="BAÜN yazım kılavuzu docx (şablon)")
    ap.add_argument("--input", required=True, help="Markdown rapor")
    ap.add_argument("--output", required=True, help="Çıktı docx")
    args = ap.parse_args()

    with open(args.input, "r", encoding="utf-8") as f:
        md = f.read()

    blocks = parse_markdown(md)

    with zipfile.ZipFile(args.template) as z:
        template_doc = z.read("word/document.xml").decode("utf-8", errors="replace")

    sectpr = extract_last_sectpr(template_doc)

    # Map our heading levels to the template's styleIds we discovered.
    # (Kılavuzda heading 1/2/3 => Balk1/Balk2/Balk3)
    style_map = {
        "h1": "Balk1",
        "h2": "Balk2",
        "h3": "Balk3",
        "p": "Normal",
    }

    new_doc_xml = build_document_xml(blocks, sectpr_xml=sectpr, style_map=style_map)
    replace_document_xml(args.template, new_doc_xml, args.output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
