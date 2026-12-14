"""Every non-ASCII character the addon prints must exist in its bundled font,
because WoW font strings do not fall back to another font for missing glyphs."""
from pathlib import Path
import re
r=Path(__file__).resolve().parents[1]
try:
 from fontTools.ttLib import TTFont
except ImportError:
 print('SKIP glyphs: fontTools not installed');raise SystemExit(0)
cmap=TTFont(r/'MobAtlas/Art/NotoSans-Regular.ttf').getBestCmap()
missing={}
for path in (r/'MobAtlas').glob('*.lua'):
 for number,line in enumerate(path.read_text(encoding='utf-8').splitlines(),1):
  code=re.sub(r'--.*$','',line) if not line.lstrip().startswith('A.') else line
  for ch in set(code):
   if ord(ch)>127 and ord(ch) not in cmap: missing.setdefault(ch,f'{path.name}:{number}')
assert not missing,'glyphs missing from the addon font: '+', '.join(f'{c!r} U+{ord(c):04X} at {w}' for c,w in missing.items())
print('PASS glyphs')
