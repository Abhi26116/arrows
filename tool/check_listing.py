"""Checks the texts in store/listing.md against the stores' limits.

Every text to paste sits in a fenced block under a heading that ends in
"(limit N)". This counts each one, and looks for keywords that repeat a word
the name or the subtitle already has: Apple indexes those anyway, so a repeat
is wasted room.

Run from the project root:  python3 tool/check_listing.py
"""
import os
import re
import sys
import unicodedata

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LISTING = os.path.join(ROOT, 'store/listing.md')

BLOCK = re.compile(
    r'^(?:## (?P<locale>[^\n]+)|### (?P<field>[^\n]+?) \(limit (?P<limit>\d+)\)\s*'
    r'```\n(?P<text>.*?)\n```)$',
    re.M | re.S)


def _words(text):
    """The words of [text], without case, accents or a plural s."""
    plain = ''.join(c for c in unicodedata.normalize('NFD', text.lower())
                    if unicodedata.category(c) != 'Mn' or ord(c) > 0x900)
    plain = plain.replace('\u093c', '')  # Hindi is often typed without nukta
    return {w[:-1] if len(w) > 3 and w.endswith('s') else w
            for w in re.split(r'[^\w\u0900-\u097f]+', plain) if w}


def main():
    with open(LISTING, encoding='utf-8') as f:
        source = f.read()

    problems, locale, name, texts = [], '', '', {}
    for m in BLOCK.finditer(source):
        if m['locale']:
            locale = m['locale']
            continue
        text, limit = m['text'], int(m['limit'])
        texts[locale, m['field']] = text
        size = len(text)
        print(f"{locale:22} {m['field']:18} {size:5} / {limit}")
        if size > limit:
            problems.append(f"{locale}: {m['field']} is {size - limit} over")
        if m['field'] == 'Name':
            name = text

    for (locale, field), text in texts.items():
        if field != 'Keywords':
            continue
        taken = _words(name) | _words(texts[locale, 'Subtitle'])
        seen = set()
        for word in text.split(','):
            key = _words(word)
            if word != word.strip() or not key:
                problems.append(f'{locale}: stray space or comma at "{word}"')
            if key & taken:
                problems.append(f'{locale}: "{word}" is in the name or subtitle')
            if key & seen:
                problems.append(f'{locale}: "{word}" comes twice')
            seen |= key

    for p in problems:
        print('PROBLEM', p)
    return 1 if problems or not texts else 0


if __name__ == '__main__':
    sys.exit(main())
