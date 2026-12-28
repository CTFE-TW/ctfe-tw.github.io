#!/usr/bin/env bash
set -euo pipefail
base64 -d <<'CTFE_MAP_ROUTING_PAYLOAD' | tar -xzf -
H4sIAJ6kMmsC/+1XWU8bVxT2M78CuVKfyOybkVCKCSh9y3sUocl4wG6xPbLHNVEUiWBCWAw4IY2h
LIW62ZrYLFFjYxL4MWbG43/Rc2fwjAdw+lA16nK/F99z5sw3Z79AkAT5zS158qYqR9RU4G8B5aDb
L0WxnHdGeppiaCbQOxn4AsikdTkFnw/8P8FIvXE9FlcHaDEkcRJN8RzB0SxPCXxPAOM/D0UfU6/F
Ze1aKpnRY4lxOOtqKiZPkIoc1zJpNU18l04m/vL8C5w947TIU52/CBw0XYDmWZrjGYZhhQB6KoiB
XupLzr88rib0z9j92fN/Ke739AZvUgwT7L8fTCczKUUN9gejuq6l+0kym80Sun5vgogno1liPPkD
oWdJLXN3Iqac/4wqSTIbjenqqCZraooUVV5gKI5TaVgigqRKbCRE82MKK3BjqqKMEVpk7CsNcjlA
C8G+YBreTAf7b98OmpvvWuu/NHLHzRcvjKd5OBtLU2BxhT5fB721cGCtVpq1UnN5vvU431qunNXK
1sqeVd3jOMla/zl4pw9Yn+9bc3MemSt24XAMrN1iiG9TWIV3xt4rl8IT/RTGXh5RzMw7BubWE6CD
A+TBdab+m7FSssrVZmH27GjRqHxALtnKRm6hkfvYmK42cu8b0/uN3AYSczu+L5Q+WQcF+ILzCnwB
IjYODiDis9qUWfmdp+wv3XnQZ9eU5a+sqa6pStSppRzT1BipaISc1iavJwaEkXCIlkYEWhCH6JHQ
0NfpAZoJU1KYH+Y4jpakQdZXM5Txjux6opOax3UjXzRq08avr4xCHmxaM2Wjug3+wqS3k3J2/NCc
2fA4XPEyR2UebBwD4DA2NiBmmmoTQXMYR+9dIk/0E4GTZrmEiNrtclbPAxHLukRvXhpHHz0iV+xC
1Hy5gqLaLdKMS3G6Y5S3PApXvBDUUtGs7YENSs9JFXyRxDZFa/2TubbsUnjiBYrSW3O7iHK78dp6
eIi8oNzcmlsnQOt1PxKvSsnpbvPkDdg49uAGS4Vcju2iWap4HK54KRvQiojDNgAl0PCsWx143pp9
C2Nsrs12xoXeyx/79H5iGCcoEyK2DewA/X0uhLruLkWPEsnUONpa1+VYZECgJP/Seb5v1Iud6+Fc
tH1Aou2Do3d6BmqOEiR4tYa2rHtJ9sQuHNbxglEuoCHgfWGIQtcwvtfHo4SSjKM40Jm8BQuU/DYR
USfJYVEYuiGO3BDZoUF6UGLEcJjnhEGWCo+ExTA97IvXKMDOWPB8dcV2zlE5wNfD9dbRqd2XyMBe
MDk0bIzbno6JlzlX7MIEh+azfRQ17XLATDefHXreuKKfw9GjQfuwamwuouwz7k5tTf3U2pwxHs0D
OzQYvI2GpUPZLD5ylNZi0dwpwh51njoXhrM+Jfe+aP1YbW09vbCiHeXnVvTlxNkrD5qVBxbUKrz5
etWrtURdWes4/LmViRMTsbtE4p6SIdRIxm5ddF+OQvuGQr5qWmtlWAvezeSKdv6MyiZo0L1hH5B3
O7vW3BKqgRDquCDN/SedE3AuduOwDezuZc7bt+cB/kcBAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwPj
n4M/AKdJmF4AKAAA
CTFE_MAP_ROUTING_PAYLOAD
python3 <<'CTFE_MAP_ROUTING_PATCH'
from pathlib import Path
import re,json
root=Path('site')
def one(s,a,b):
 assert s.count(a)==1,(a,s.count(a))
 return s.replace(a,b,1)
def dump(x):
 return json.dumps(x,ensure_ascii=False,separators=(',',':'))
campuses=json.loads(Path('ctfe-map-routing-material/campuses.json').read_text())
assert len(campuses)==5 and sum(len(v['sites']) for v in campuses.values())==22
for v in campuses.values():
 a=[r[2] for r in v['sites']]
 assert len(set(a))==len(a) and all(re.search(r'\d+號',x) for x in a)
p=root/'hospital-ui.js';s=p.read_text()
needle='function pt(t,e="map",a=document.activeElement){'
addon='const hospitalCampusMaps='+dump(campuses)+r''';
function hospitalCampusAction(t){
 if(!hospitalCampusMaps[t.id])return `<a href="${h($(t))}" target="_top" rel="noopener noreferrer">${hospitalUiText("Google 地圖","Google マップ")}</a>`;
 return `<button type="button" data-hospital-map="${h(t.id)}" data-hospital-view="map">${hospitalUiText("各院區地圖","院区別の地図")}</button>`;
}
function hospitalCampusPanel(t,e){
 const d=hospitalCampusMaps[t.id]; if(!d)return "";
 const street=e==="street";
 return `<div class="ctfe-street-view-panel hospital-campus-map-list"><p>${street?hospitalUiText("這筆資料含多個院區。請先選擇院區地址；未確認各院區的街景入口。","複数の院区があります。まず所在地を選んでください。各院区のストリートビュー入口は未確認です。"):hospitalUiText("請選擇要前往的院區。以下連結會用各院區的官方地址搜尋，並非已驗證的地圖圖釘。","院区を選んでください。各院区の公式住所で検索します。ピンの位置は未確認です。")}</p><ul>${d.sites.map(([zh,ja,address])=>`<li><a href="https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(address)}" target="_blank" rel="noopener noreferrer"><strong>${h(hospitalUiText(zh,ja))}</strong><br><span>${h(address)}</span> ↗</a></li>`).join("")}</ul><a href="${h(d.source)}" target="_blank" rel="noopener noreferrer">${hospitalUiText("官方院區地址","院区住所の公式出典")} ↗</a></div>`;
}
'''
s=one(s,needle,addon+needle)
s=one(s,'<a href="${h($(e))}" target="_top" rel="noopener noreferrer">${hospitalUiText("Google 地圖","Google マップ")}</a>','${hospitalCampusAction(e)}')
s=one(s,'const s=i?window.CTFEStreetViewURL?.(t):"";const n=$(t);','const campuses=hospitalCampusMaps[t.id];const s=i&&!campuses?window.CTFEStreetViewURL?.(t):"";const n=campuses?"":$(t);')
s=one(s,'×</button></header>${i?`<div class="ctfe-street-view-panel"><p>${l}</p>','×</button></header>${campuses?hospitalCampusPanel(t,e):i?`<div class="ctfe-street-view-panel"><p>${l}</p>')
s=one(s,'</iframe></div>`}<footer><p>${h(t.address||t.campus||"")}</p>${i&&!s?"":`<a href="${h(n)}" target="_top" rel="noopener noreferrer">${hospitalUiText("在 Google 地圖開啟 ↗","Google マップで開く ↗")}</a>`}</footer></section>',
'</iframe></div>`}${campuses?"":`<footer><p>${h(t.address||t.campus||"")}</p>${i&&!s?"":`<a href="${h(n)}" target="_top" rel="noopener noreferrer">${hospitalUiText("在 Google 地圖開啟 ↗","Google マップで開く ↗")}</a>`}</footer>`}</section>')
p.write_text(s)
p=root/'company-ui.js';s=p.read_text()
s=one(s,'const L=e=>$(b(e)?.mapUrl)||','const L=e=>b(e)?.id==="FAC-0125"?"https://www.google.com/maps?cid=16386729071989347798":$(b(e)?.mapUrl)||')
s=one(s,'const z=e=>`https://www.google.com/maps?q=${encodeURIComponent(x(e)||E(e))}','const z=e=>`https://www.google.com/maps?q=${encodeURIComponent(b(e)?.id==="FAC-0125"?"24.9663018,121.3288092":x(e)||E(e))}')
p.write_text(s)
p=root/'food-logistics/index.html';s=p.read_text()
m=re.search(r'{"id":"UPCC-18"[^{}]+}',s);assert m
d=json.loads(m[0])
d.update(n='台中大肚冷凍作業據點（統昶營運關係未確認）',j='台中大肚・冷凍作業拠点（統昶との運営関係は未確認）',
 statusJ='運営主体の関係未確認',statusZ='營運關係未確認',
 noteJ='採用情報に掲載された所在地です。同じ住所を盛立交通が自社の低温倉庫として案内しています。統昶の直接運営は確認できないため、施設への地図リンクは表示していません。',
 noteZ='徵才資料列出這個地址，盛立交通也將同址列為自家低溫倉庫。尚未確認統昶是否直接營運，因此不提供該設施的地圖連結。',
 source2='https://shengli-825.com/')
s=s[:m.start()]+dump(d)+s[m.end():]
old="const map='https://www.google.com/maps/search/?api=1&query='+encodeURIComponent((r.a.includes('未確認')?'':r.a)+' '+r.n);"
new=r"""const pinHold=r.id==='UPCC-18';const streetAddress=/(?:d+)(?:s*(?:之|-)s*d+)?s*號/.test(r.a);const regionOnly=!streetAddress||/計画|計畫/.test(r.statusJ+' '+r.statusZ);const map=pinHold?'':'https://www.google.com/maps/search/?api=1&query='+encodeURIComponent(r.a.trim());const mapName=regionOnly?T('周辺地域を見る（施設位置未確認）','查看周邊地區（設施位置未確認）'):T('Google マップで住所を検索','在 Google 地圖搜尋地址');"""
s=one(s,old,new)
s=one(s,"+E(D.companies[r.c].name)+'</div><h3>'+E(name)+'</h3>'+facilityChain(r)","+E(pinHold?T('運営関係未確認','營運關係未確認'):D.companies[r.c].name)+'</div><h3>'+E(name)+'</h3>'+(pinHold?'':facilityChain(r))")
s=one(s,"+A(map,T('地図','地圖'))+A(r.source","+(map?A(map,mapName):'')+A(r.source")
p.write_text(s)
count=0
for p in root.rglob('*.html'):
 s=p.read_text()
 if 'hospital-ui.js?v=ctfe-hospital-annex-ja-1' not in s and 'company-ui.js?v=ctfe-home-photo-nav-1' not in s:continue
 s=s.replace('hospital-ui.js?v=ctfe-hospital-annex-ja-1','hospital-ui.js?v=ctfe-campus-map-fix-1229')
 s=s.replace('company-ui.js?v=ctfe-home-photo-nav-1','company-ui.js?v=ctfe-bade-map-fix-1229')
 if 'hospital-ui.js?v=ctfe-campus-map-fix-1229' in s:
  s=one(s,'</head>','<style>.hospital-campus-map-list{box-sizing:border-box;max-height:65vh;max-height:65dvh;overflow:auto;overscroll-behavior:contain}.hospital-campus-map-list ul{list-style:none;padding:0;display:grid;gap:.55em;margin:.7em 0}.hospital-campus-map-list li a{box-sizing:border-box;display:block;min-height:44px;padding:.55em .7em;border:1px solid #b8d0df;border-radius:.55em;background:#f2f8fb}.hospital-campus-map-list a:focus-visible{outline:3px solid #397b9e;outline-offset:2px}</style></head>')
 p.write_text(s);count+=1
assert count>=1
CTFE_MAP_ROUTING_PATCH
node --check site/hospital-ui.js
node --check site/company-ui.js
rm -rf ctfe-map-routing-material
