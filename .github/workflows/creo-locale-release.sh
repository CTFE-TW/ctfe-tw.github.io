#!/bin/bash
set -euo pipefail
python3 <<'CTFE_CREO_LOCALE'
from pathlib import Path
import json, re
r=Path('site')
def one(s,a,b):
 assert s.count(a)==1,(a,s.count(a))
 return s.replace(a,b,1)
p=r/'ctfe-reading-creo.js';s=p.read_text()
prefix='window.CTFEReadingCreo=Object.freeze('
assert s.startswith(prefix) and s.endswith(');\n')
data=json.loads(s[len(prefix):-3])
zh=data['html']['zh']
for a,b in [
 ('再清洗、沖洗，再把水分去掉','接著清洗、沖洗，最後去掉水分'),
 ('問題從「怎麼洗乾淨」延伸到「洗完怎麼把水去掉」','除了要洗得乾淨，還得想辦法去掉水分'),
 ('工業用容器的搬運方式、污垢特性及處理量，皆不同於一般餐具。深入了解使用現場並開發專用設備，成為日後發展的基礎。','工業用容器和餐具的搬運方式不同，沾上的污垢、每次要洗的數量也不一樣。CREO 從現場需求出發，開發專用設備。'),
 ('1985年，容器清洗機市場占有率首次突破50%','據公司沿革，1985 年，CREO 的容器清洗機市占率首次超過 50%'),
 ('Concentration（清潔劑的化學作用）','Concentration（清潔劑濃度）'),
 ('重心與旋轉中心若有偏差','如果重心偏離旋轉中心'),
 ('換算後平均每分鐘約 33 個，換算的平均處理間隔約 1.8 秒。','換算下來，每分鐘約 33 個，平均每 1.8 秒就能處理一個。'),
 ('力）','力）'), # ignored same-value sentinel
 ('水流噴射','噴嘴的出水狀況'),
 ('油脂乳化與分散、蛋白質污垢的化學作用、礦物質水垢的去除，就得選用不同特性的清潔劑。','油污、蛋白質殘渣和礦物質形成的水垢，得用不同的清潔劑處理。'),
 ('若乾淨容器供應不足，也可能影響食品工廠的空箱回收與配送能力。','如果乾淨的箱子不夠用，食品工廠就可能趕不上下一趟配送。'),
 ('這些工作不會隨著商品上架而結束。','商品上架了，這些器具還得洗好，才能投入下一輪生產與配送。'),
 ]:
 if a!=b: zh=one(zh,a,b)
assert len(re.findall(r'<h2',zh))==33 and len(re.findall(r'<figure',zh))==3
data['html']['zh']=zh
p.write_text(prefix+json.dumps(data,ensure_ascii=False,separators=(',',':'))+');\n')
p=r/'ctfe-readings.js';s=p.read_text()
s=one(s,'{"id":"creo","title":{"ja":"弁当を降ろした箱は、どこへ行くのか","zh":"便當上架後，空箱去了哪裡？"}}','{"id":"creo","title":{"ja":"クレオの洗浄機｜弁当を降ろした箱は、どこへ行くのか","zh":"CREO 清洗機｜便當上架後，空箱去了哪裡？"}}')
a='<div class="ctfe-reading-language" role="group" aria-label="${r.language}"><button type="button" data-reading-language="zh" lang="zh-Hant" aria-pressed="${s==="zh"}">繁體中文</button><button type="button" data-reading-language="ja" lang="ja" aria-pressed="${s==="ja"}">日本語</button></div>'
b='<div class="ctfe-reading-language ctfe-creo-locales" role="group" aria-label="${r.language}"><a class="ctfe-reading-locale-link" href="/readings/creo/?lang=zh-TW" data-reading-language="zh" lang="zh-Hant" hreflang="zh-Hant" aria-current="${s==="zh"?"page":"false"}">繁體中文</a><a class="ctfe-reading-locale-link" href="/readings/creo/?lang=ja" data-reading-language="ja" lang="ja" hreflang="ja" aria-current="${s==="ja"?"page":"false"}">日本語</a></div>'
s=one(s,a,'${n==="creo"?`'+b+'`:`'+a+'`}')
a='if(a&&a.dataset.readingLanguage!==o())window.CTFELang?.setSite(a.dataset.readingLanguage)'
b='if(a&&a.dataset.readingLanguage!==o()&&window.CTFELang?.setSite){if(a.tagName==="A"){if(e.button||e.metaKey||e.ctrlKey||e.shiftKey||e.altKey)return;e.preventDefault()}window.CTFELang.setSite(a.dataset.readingLanguage)}'
s=one(s,a,b);p.write_text(s)
p=r/'index.html';s=p.read_text();p.write_text(one(s,'ctfe-readings.js?v=ctfe-upsc-taipei-reading-1','ctfe-readings.js?v=ctfe-creo-zh-2'))
p=r/'readings/creo/index.html';s=p.read_text()
s=one(s,'ctfe-reading-creo.js?v=1','ctfe-reading-creo.js?v=2')
s=one(s,'ctfe-readings.js?v=ctfe-creo-reading-1','ctfe-readings.js?v=ctfe-creo-zh-2')
assert 'ctfe-creo-locales' not in s
p.write_text(one(s,'</head>','<style>.ctfe-creo-locales a{display:inline-flex;align-items:center;justify-content:center;min-height:44px;padding:0 1em;border:1px solid #a6c5d5;border-radius:.6rem;background:#f4f9fc;color:#194a66;font-weight:750;text-decoration:none}.ctfe-creo-locales a[aria-current="page"]{background:#d8eaf5;border-color:#78a8c1;text-decoration:underline}.ctfe-creo-locales a:focus-visible{outline:2px solid #194a66;outline-offset:2px}</style></head>'))
CTFE_CREO_LOCALE
node --check site/ctfe-reading-creo.js
node --check site/ctfe-readings.js
