"""Convert RUNBOOK.md (headings, bullets, numbered lists, tables, bold, code) to PDF with reportlab."""
import re, sys
from xml.sax.saxutils import escape
from reportlab.lib.pagesizes import A4
from reportlab.lib import colors
from reportlab.lib.units import mm
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, ListFlowable, ListItem

src, out = sys.argv[1], sys.argv[2]
ss = getSampleStyleSheet()
body = ParagraphStyle('b', parent=ss['Normal'], fontSize=9.5, leading=13)
cell = ParagraphStyle('c', parent=body, fontSize=8.5, leading=11)
cellh = ParagraphStyle('ch', parent=cell, fontName='Helvetica-Bold', textColor=colors.white)
h1 = ParagraphStyle('h1', parent=ss['Title'], fontSize=20, spaceAfter=8, alignment=0)
h2 = ParagraphStyle('h2', parent=ss['Heading2'], fontSize=13, spaceBefore=10, spaceAfter=4, textColor=colors.HexColor('#1f3a5f'))

def inline(t):
    t = escape(t)
    t = re.sub(r'\*\*(.+?)\*\*', r'<b>\1</b>', t)
    t = re.sub(r'`(.+?)`', r'<font face="Courier" size="8.5">\1</font>', t)
    return t

def table(rows):
    rows = [r for r in rows if not re.match(r'^\|[\s\-|]+\|$', r)]
    data = [[Paragraph(inline(c.strip()), cellh if i == 0 else cell) for c in r.strip().strip('|').split('|')] for i, r in enumerate(rows)]
    n = len(data[0]); w = (A4[0] - 30 * mm) / n
    W = A4[0] - 30 * mm
    widths = [10 * mm, 60 * mm, W - 70 * mm] if rows[0].lstrip('| ').startswith('#') else [W / n] * n
    t = Table(data, colWidths=widths, repeatRows=1)
    t.setStyle(TableStyle([('BACKGROUND', (0, 0), (-1, 0), colors.HexColor('#1f3a5f')),
                           ('GRID', (0, 0), (-1, -1), 0.4, colors.HexColor('#9aa5b1')),
                           ('VALIGN', (0, 0), (-1, -1), 'TOP'),
                           ('ROWBACKGROUNDS', (0, 1), (-1, -1), [colors.white, colors.HexColor('#f3f6fa')])]))
    return t

story, lines, i = [], open(src, encoding='utf-8').read().splitlines(), 0
while i < len(lines):
    l = lines[i]
    if l.startswith('# '): story.append(Paragraph(inline(l[2:]), h1))
    elif l.startswith('## '): story.append(Paragraph(inline(l[3:]), h2))
    elif l.startswith('|'):
        j = i
        while j < len(lines) and lines[j].startswith('|'): j += 1
        story += [table(lines[i:j]), Spacer(1, 6)]; i = j; continue
    elif re.match(r'^(- |\d+\. )', l):
        ordered = bool(re.match(r'^\d+\. ', l)); j = i; items = []
        while j < len(lines) and re.match(r'^(- |\d+\. )', lines[j]):
            items.append(ListItem(Paragraph(inline(re.sub(r'^(- |\d+\. )', '', lines[j])), body))); j += 1
        story += [ListFlowable(items, bulletType='1' if ordered else 'bullet', leftIndent=14, bulletFontSize=8), Spacer(1, 4)]
        i = j; continue
    elif l.strip(): story.append(Paragraph(inline(l), body))
    i += 1

def foot(c, d):
    c.setFont('Helvetica', 8); c.setFillColor(colors.grey)
    c.drawString(15 * mm, 8 * mm, 'brickForge runbook'); c.drawRightString(A4[0] - 15 * mm, 8 * mm, f'Page {d.page}')

SimpleDocTemplate(out, pagesize=A4, leftMargin=15 * mm, rightMargin=15 * mm, topMargin=15 * mm, bottomMargin=16 * mm,
                  title='brickForge runbook').build(story, onFirstPage=foot, onLaterPages=foot)
print('ok', out)
