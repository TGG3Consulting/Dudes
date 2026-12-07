import argparse
import json
from pathlib import Path
from xml.sax.saxutils import escape

from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import Paragraph, SimpleDocTemplate, Spacer

DATE = {'hy': '8 դեկտեմբերի 2026 թ.', 'ru': '8 декабря 2026 г.', 'en': '8 December 2026'}
LANGUAGE = {'hy': 'Հայերեն', 'ru': 'Русский', 'en': 'English'}
PUBLIC_ROOT = 'https://ycwdiotwqirjjxzhggac.supabase.co/storage/v1/object/public/dudes-legal/v1'
EMAIL = 'tgevorgyan@g3.am'
INK = colors.HexColor('#171717')
GREY = colors.HexColor('#52504C')
GOLD = colors.HexColor('#6C4308')


def render(output, locale, kind, doc):
    def style(name, font, size, leading, color=INK):
        return ParagraphStyle(name, fontName=font, fontSize=size, leading=leading,
                              textColor=color, alignment=TA_LEFT, allowWidows=0, allowOrphans=0)
    title = style('Title', 'LegalBold', 25, 29)
    heading = style('Section', 'LegalBold', 12.5, 16, GOLD)
    body = style('Body', 'Legal', 11.3, 15)
    notes = style('Notes', 'Legal', 9.5, 14, GREY)
    nav = ' · '.join(
        f'<link href="{PUBLIC_ROOT}/{kind}-{lang}.pdf" color="#6C4308">{label}</link>'
        if lang != locale else label
        for lang, label in LANGUAGE.items()
    )
    parts = [Paragraph('DUDE’S BARBER', notes), Spacer(1, 18),
             Paragraph(escape(doc['title']), title), Spacer(1, 8),
             Paragraph(DATE[locale], notes), Spacer(1, 10),
             Paragraph(nav, notes), Spacer(1, 21)]
    for label, text in doc['sections']:
        rich = escape(text).replace(EMAIL, f'<link href="mailto:{EMAIL}" color="#6C4308">{EMAIL}</link>')
        parts.extend([Paragraph(escape(label), heading), Spacer(1, 4),
                      Paragraph(rich, body), Spacer(1, 10)])
    pdf = SimpleDocTemplate(str(output), pagesize=A4, title=doc['title'],
                            author='G3CONSULTING, LLC', leftMargin=53, rightMargin=53,
                            topMargin=52, bottomMargin=48)
    def footer(canvas, _):
        canvas.setStrokeColor(colors.HexColor('#D7D0C4'))
        canvas.line(57, 44, A4[0] - 57, 44)
        canvas.setFont('Legal', 8.5)
        canvas.setFillColor(GREY)
        canvas.drawString(57, 30, 'Dude’s Barber  /  G3CONSULTING, LLC')
        canvas.drawRightString(A4[0] - 57, 30, str(canvas.getPageNumber()))
    pdf.build(parts, onFirstPage=footer, onLaterPages=footer)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('output', type=Path)
    parser.add_argument('--regular', default='C:/Windows/Fonts/arial.ttf')
    parser.add_argument('--bold', default='C:/Windows/Fonts/arialbd.ttf')
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    docs = json.loads(Path(__file__).with_name('documents.json').read_text(encoding='utf-8'))
    for name, path in [('Legal', args.regular), ('LegalBold', args.bold)]:
        font = TTFont(name, path)
        missing = {character for character in json.dumps(docs, ensure_ascii=False)
                   if not character.isspace() and ord(character) not in font.face.charToGlyph}
        if missing:
            raise ValueError(f'{name} is missing required glyphs: {sorted(missing)}')
        pdfmetrics.registerFont(font)
    for locale, entries in docs.items():
        for kind, doc in entries.items():
            render(args.output / f'{kind}-{locale}.pdf', locale, kind, doc)


if __name__ == '__main__':
    main()
