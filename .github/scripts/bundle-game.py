"""Copies the game into the Android app (or the folder given, e.g. ios/web) and bundles its fonts so the app works offline."""
import pathlib, re, sys, urllib.request

root = pathlib.Path(__file__).resolve().parents[2]
assets = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else root / 'android/app/src/main/assets'
(assets / 'fonts').mkdir(parents=True, exist_ok=True)
html = (root / 'index.html').read_text(encoding='utf-8')

m = re.search(r'<link rel="stylesheet" href="(https://fonts\.googleapis\.com/[^"]+)">', html)
if not m:
    sys.exit('Font link not found in index.html')
UA = {'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Mobile Safari/537.36'}
get = lambda u: urllib.request.urlopen(urllib.request.Request(u.replace('&amp;', '&'), headers=UA), timeout=30).read()
css = get(m.group(1)).decode()
for i, url in enumerate(dict.fromkeys(re.findall(r'url\((https://fonts\.gstatic\.com/[^)]+)\)', css))):
    name = f'f{i}.woff2'
    (assets / 'fonts' / name).write_bytes(get(url))
    css = css.replace(url, name)
(assets / 'fonts/fonts.css').write_text(css, encoding='utf-8')

html = html.replace(m.group(0), '<link rel="stylesheet" href="fonts/fonts.css">')
html = re.sub(r'<link rel="preconnect"[^>]*>\n?', '', html)
(assets / 'index.html').write_text(html, encoding='utf-8')
# The 3D engine (three.js) for the Android app's 3D view
(assets / 'vendor').mkdir(exist_ok=True)
(assets / 'vendor/three.min.js').write_bytes((root / 'vendor/three.min.js').read_bytes())
print('Bundled', len(list((assets / 'fonts').glob('*.woff2'))), 'font files')
