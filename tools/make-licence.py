#!/usr/bin/env python3
"""Write resources/jsonData/licence.json from the typeface's licence, or check it (--check).

The SIL Open Font License asks that each copy of the font carry its copyright notice and the
licence, so the build carries the whole text, which the About page opens. This rejoins the
file's hard line breaks and marks its headings: [1, text] for a heading, [0, text] for a
paragraph, in the file's order, every word kept but the rules of dashes. It also holds the About
page's copyright line to the licence's first. Pure Python, no SDK.
"""
import json
import re
import sys

SOURCE = 'resources/fonts/OFL-SpaceMono.txt'
OUT = 'resources/jsonData/licence.json'
STRINGS = 'resources/strings/strings.xml'

text = open(SOURCE, encoding='utf-8').read()
blocks = []
for paragraph in re.split(r'\n\s*\n|\n?-{5,}\n?', text):
    lines = [line.strip() for line in paragraph.strip().splitlines()]
    if not lines:
        continue
    # A paragraph's all-capital first line, or the licence's own title, is a heading.
    if lines[0].startswith('SIL OPEN FONT LICENSE') or (len(lines) > 1 and re.fullmatch(r'[A-Z &]+', lines[0])):
        blocks.append([1, lines.pop(0)])
    if lines:
        blocks.append([0, ' '.join(lines)])

want = json.dumps(blocks, ensure_ascii=False, indent=1) + '\n'
if sys.argv[1:] != ['--check']:
    open(OUT, 'w', encoding='utf-8').write(want)
    print(f"Wrote {OUT}: {len(blocks)} blocks.")
problems = []
if open(OUT, encoding='utf-8').read() != want:
    problems.append(f"{OUT} is not {SOURCE}'s text: run make licence.")
if ' '.join(t for _, t in blocks).split() != re.sub(r'-{5,}', ' ', text).split():
    problems.append(f"{OUT} would lose words of {SOURCE}.")
if f'<string id="AboutFontCopyright">{blocks[0][1]}</string>' not in open(STRINGS, encoding='utf-8').read():
    problems.append(f"{STRINGS}: AboutFontCopyright must be {SOURCE}'s first line, word for word.")
if problems:
    sys.exit('\n'.join(problems))
print("The licence in the build is the typeface's, word for word.")
