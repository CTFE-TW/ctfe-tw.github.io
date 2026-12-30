from pathlib import Path
import re
import sys

root = Path(sys.argv[1] if len(sys.argv) > 1 else 'site')
# Cloudflare's public beacon identifier for ctfe-tw.github.io. No cookies or API credentials.
snippet = b'''<!-- Cloudflare Web Analytics --><script type='module' src='https://static.cloudflareinsights.com/beacon.min.js' data-cf-beacon='{"token": "9ab4908863f848f08cc901f8ec80d9e8"}'></script><!-- End Cloudflare Web Analytics -->'''
beacon = b'static.cloudflareinsights.com/beacon.min.js'
closing = re.compile(rb'</body\s*>', re.I)
redirect = re.compile(rb'<meta\b[^>]*http-equiv\s*=\s*["\']?refresh["\']?', re.I)
excluded = {'assets', 'ctfe-assets', 'node_modules', 'japanese-e-learning'}
installed = []
for page in sorted(root.rglob('*.html')):
    if any(part in excluded or part.startswith('.') for part in page.relative_to(root).parts):
        continue
    data = page.read_bytes()
    if redirect.search(data) or not re.search(rb'<body\b', data, re.I):
        continue
    if beacon in data:
        assert data.count(beacon) == 1 and snippet in data, page
        installed.append(page)
        continue
    ends = list(closing.finditer(data))
    if not ends:
        continue
    i = ends[-1].start()
    changed = data[:i] + snippet + data[i:]
    assert changed.count(beacon) == 1
    page.write_bytes(changed)
    installed.append(page)
assert root/'index.html' in installed
assert root/'readings'/'upsc-taipei'/'index.html' in installed
print(f'Cloudflare Web Analytics installed on {len(installed)} CTFE HTML pages.')
