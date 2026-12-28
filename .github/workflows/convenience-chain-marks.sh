#!/usr/bin/env bash
set -euo pipefail
python3 - site <<'CTFE_FOUR_0'
from pathlib import Path
import json
import sys

root=Path(sys.argv[1] if len(sys.argv)>1 else "site")
def once(s,b,a):
    assert s.count(b)==1,(b,s.count(b))
    return s.replace(b,a,1)

# The labels distinguish a current/disclosed tie, a dated supply example,
# a historical supplier and an ownership relationship.
# Keep TDF membership without independent chain evidence unbadged.
badges={
  "TDF-NET-001": ["seven","チェーン運営","通路營運"],
  "TDF-NET-002": ["seven","鮮食の製造","鮮食製造"],
  "TDF-NET-003": ["seven","初期の供給記録","早期供應紀錄"],
  "TDF-NET-004": ["seven","旧・永潤の供給記録","原永潤供應紀錄"],
  "TDF-NET-006": ["seven","初期の供給記録","早期供應紀錄"],
  "TDF-NET-007": ["seven","初期の供給記録","早期供應紀錄"],
  "TDF-NET-008": ["seven","鮮食製造の協業実績","鮮食製造合作紀錄"],
  "TDF-TL-002": ["seven","弁当の製造事例（2001年）","便當製造案例（2001年）"],
  "REL-0020": ["family","鮮食の供給（2025年資料）","鮮食供應（2025年資料）"],
  "REL-0021": ["family","グループの鮮食製造","集團鮮食製造"],
  "REL-0023": ["family","合弁で鮮食を製造","合資製造鮮食"],
  "REL-0024": ["seven","鮮食の製造事例（2025年）","鮮食製造案例（2025年）"],
  "REL-0025": ["seven","おにぎりの製造事例","飯糰製造案例"],
  "REL-0026": ["seven","過去の鮮食供給","過往鮮食供應"],
  "REL-0029": ["hilife","出資関係の記録","持股關係紀錄"],
  "REL-0040": ["family","出資関係の記録","持股關係紀錄"],
  "REL-0042": ["family","出資関係の記録","持股關係紀錄"],
  "REL-0044": ["family","出資関係の記録","持股關係紀錄"],
  "REL-0046": ["seven","初期の供給記録","早期供應紀錄"],
  "REL-0051": ["seven","過去の鮮食供給","過往鮮食供應"],
  "REL-0052": ["seven","旧・永潤の初期記録","原永潤早期紀錄"],
  "REL-0053": ["seven","初期の供給記録","早期供應紀錄"],
}
assets={
  "seven":["conbini-seven.png","7-ELEVEN","7-ELEVEN"],
  "family":["conbini-familymart.png","ファミリーマート","全家便利商店"],
  "hilife":["conbini-hilife.svg","Hi-Life（ハイライフ）","萊爾富 Hi-Life"],
}
for path,_,_ in assets.values():
    assert (root/"ctfe-assets"/path).stat().st_size>0,path
data=(root/"supply-network-data.js").read_text()
for key in badges:
    assert data.count('"id":"'+key+'"')==1,key
for key in ("REL-0020","REL-0024","REL-0025","REL-0029"):
    assert ('"'+key+'"') in data
ui=root/"supply-network-ui.js"
s=ui.read_text()
helper="""const snCaseBadgeData=BADGES;
const snCaseBadgeAssets=ASSETS;
function snCaseChainBadge(entry,ja){
  if(!entry)return "";
  const [key,jaRole,zhRole]=entry,[file,jaName,zhName]=snCaseBadgeAssets[key];
  return `<span class="sn-supplier-chain" data-chain="${e(key)}"><img src="/ctfe-assets/${e(file)}" alt="" width="135" height="26" decoding="async" loading="lazy"><span><strong>${e(ja?jaName:zhName)}</strong><small>${e(ja?jaRole:zhRole)}</small></span></span>`;
}
""".replace("BADGES",json.dumps(badges,ensure_ascii=False,separators=(",",":"))).replace("ASSETS",json.dumps(assets,ensure_ascii=False,separators=(",",":")))
s=once(s,"function c(t,n=false,s=false){",helper+"function c(t,n=false,s=false){")
# c's third argument is true only for the supply-network registry, not
# company-detail related cards or rice-page examples.
s=once(s,'<h3>${e(r?.title??t.title)}</h3><dl>',
       '<h3>${e(r?.title??t.title)}</h3>${s?snCaseChainBadge(snCaseBadgeData[t.id],n):""}<dl>')
# Both explicitly documented 2024 case cards name 7-ELEVEN as a sale route,
# not as the manufacturer. Early mass retail routes stay in the body.
s=once(s,'<p class="sn-launch-kind">${l(t,s,r)}</p><dl>',
       '<p class="sn-launch-kind">${l(t,s,r)}</p>${snCaseChainBadge(["seven","販売先の一つ（2024年）","銷售通路之一（2024年）"],t)}<dl>')
ui.write_text(s)
css=root/"supply-network.css"
s=css.read_text()
assert ".sn-supplier-chain{" not in s
css.write_text(s+"""
.sn-supplier-chain{display:inline-flex;box-sizing:border-box;align-items:center;gap:.5rem;max-width:100%;width:fit-content;margin:.15rem 0 .55rem;padding:.3rem .5rem;border:1px solid #b6ccd7;border-radius:.5rem;background:#fff;color:#163f52;font-size:.82rem;line-height:1.3;vertical-align:middle}
.sn-supplier-chain img{display:block;flex:0 1 4.3rem;max-width:38%;width:4.3rem;height:1.25rem;object-fit:contain}
.sn-supplier-chain span{min-width:0;overflow-wrap:anywhere}
.sn-supplier-chain strong,.sn-supplier-chain small{display:block}
.sn-supplier-chain small{color:#48626e;font-size:.86em}
""")
p=root/"index.html"
s=p.read_text()
s=once(s,"supply-network-ui.js?v=ctfe-company-relationships-ja-1","supply-network-ui.js?v=ctfe-rice-bento-chain-logos-1")
s=once(s,"supply-network.css?v=ctfe-rice-maker-logos-1","supply-network.css?v=ctfe-rice-bento-chain-logos-1")
p.write_text(s)

CTFE_FOUR_0
python3 - site <<'CTFE_FOUR_1'
import re
import sys
from html import escape
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv)>1 else 'site')
assets = {
 '7-ELEVEN': 'conbini-seven.png',
 '全家': 'conbini-familymart.png',
 '萊爾富': 'conbini-hilife.svg',
}
labels = {
 '7-ELEVEN': '7-ELEVEN',
 '全家': 'FamilyMart 全家',
 '萊爾富': 'Hi-Life 萊爾富',
 'OK mart': 'OK mart',
}
for img in assets.values():
 assert (root/'ctfe-assets'/img).stat().st_size, img

styles = """<style id="ctfe-bread-chain-logos-style">
.ctfe-bread-chain-badge{display:inline-flex;align-items:center;gap:.4rem;width:fit-content;max-width:100%;box-sizing:border-box;padding:.28rem .45rem;border:1px solid #b6ccd7;border-radius:.5rem;background:#fff;color:#163f52;font-size:.85rem;font-weight:700;line-height:1.35;vertical-align:middle}
.ctfe-bread-chain-badge img{display:block;flex:none;width:3.55rem;height:1.15rem;object-fit:contain}
.ctfe-bread-chain-badge small{display:block;color:#48626e;font-size:.78em;font-weight:600;line-height:1.3}
.ctfe-bread-chain-list{display:flex;align-items:flex-start;flex-wrap:wrap;gap:.4rem;margin:.45rem 0 .65rem;padding:0;list-style:none}
.ctfe-bread-chain-list li{margin:0;padding:0;max-width:100%}
#structure .ctfe-bread-chain-badge{min-width:7rem}
</style>"""
# Cards that only appear in the table or whose card sources do not establish a
# specific chain/product link are deliberately left untouched. Existing company
# logos remain separate from these convenience-chain badges.
common = {
 '福比': [('全家','専用製パン','專用烘焙')],
 '屏榮食品': [('全家','サンドイッチ認証','三明治驗證')],
 '統一超食代': [('7-ELEVEN','グループの鮮食製造','集團鮮食製造')],
 '統一企業': [
     ('7-ELEVEN','製パン供給（2024年報道）','麵包供應（2024年報導）'),
     ('萊爾富','製パン供給（2024年報道）','麵包供應（2024年報導）'),
     ('OK mart','製パン供給（2024年報道）','麵包供應（2024年報導）')],
 '天下食品興業': [('萊爾富','製パン供給','麵包供應')],
 '聖力糕王企業': [('全家','製パン商品認証','烘焙產品驗證')],
 '新興實業': [('全家','製パン商品認証','烘焙產品驗證')],
 '哈肯舖': [('全家','食パン認証','吐司驗證')],
}
def badge(brand,relation=None):
 logo = assets.get(brand)
 visual = f'<img src="/ctfe-assets/{logo}" alt="" decoding="async">' if logo else ''
 caption = f'<small>{escape(relation)}</small>' if relation else ''
 return (f'<span class="ctfe-bread-chain-badge">{visual}'
         f'<span>{labels[brand]}{caption}</span></span>')
def unique_replace(text, before, after):
 assert text.count(before)==1,(before,text.count(before))
 return text.replace(before,after,1)
for name, langidx in (('index',1),('zh',2)):
 p=root/'bread'/f'{name}.html'
 text=p.read_text()
 assert '<section id="structure">' in text and '<section id="companies">' in text
 assert 'ctfe-bread-chain-logos-style' not in text
 overview_name='関係するコンビニチェーン' if langidx==1 else '關聯便利商店通路'
 section_a, section_b = text.index('<section id="structure">'), text.index('<section id="companies">')
 table=text[section_a:section_b]
 for chain in labels:
  table=unique_replace(table,f'<tr><td>{chain}</td>',f'<tr><td>{badge(chain)}</td>')
 text=text[:section_a]+table+text[section_b:]
 cases = {
     **common,
     ('復空食品（旧・復興空廚）' if langidx==1 else '復空食品（原復興空廚）'):
        [('7-ELEVEN','ピザの実績（2021年）','披薩合作實績（2021年）')],
 }
 section_a, section_b = text.index('<section id="companies">'), text.index('<section id="equipment">')
 cards=text[section_a:section_b]
 for company, group in cases.items():
  items=''.join(f'<li>{badge(row[0],row[langidx])}</li>' for row in group)
  marker=f'<h3>{company}</h3></div>'
  cards=unique_replace(cards,marker,f'{marker}<ul class="ctfe-bread-chain-list" aria-label="{overview_name}">{items}</ul>')
 text=text[:section_a]+cards+text[section_b:]
 text=unique_replace(text,'</head>',styles+'</head>')
 p.write_text(text)

CTFE_FOUR_1
python3 - site <<'CTFE_FOUR_2'
"""Add CTFE chain labels only to documented cards on the two Salad pages.

Run from a working checkout with: python3 patch.py RELEASE_ROOT
Existing logo assets in the release are reused; a readable text mark is used
if one is not present. Verified names are maintained independently of CSS.
"""
import re
import sys
from html import escape
from pathlib import Path

root = Path(sys.argv[1])
marks = {
    'familymart': ('conbini-familymart.png', 'FamilyMart'),
    'seven': ('conbini-seven.png', '7-ELEVEN'),
    'hilife': ('conbini-hilife.svg', 'Hi-Life'),
}
# The certification registry for FamilyMart identifies products;
# the other two records verify a corporate link, not a SKU supply claim.
verified = (
    ('玉美生技', 'familymart', '全家のサラダ認証実績', '全家沙拉產品驗證', 'cgprdi.org.tw/Page?itemid=126'),
    ('屏榮食品', 'familymart', '全家のサラダ認証実績', '全家沙拉產品驗證', 'cgprdi.org.tw/Message/MessageView?'),
    ('統一超食代', 'seven', '7-ELEVENの運営会社が出資', '7-ELEVEN 經營公司轉投資', 'upsc.com.tw/busAbout.php'),
    ('樂金食品', 'hilife', 'Hi-Life（萊爾富）の関連企業', 'Hi-Life（萊爾富）關係企業', '1111.com.tw/corp/69433822'),
)
style = '''<style id="ctfe-salad-chain-marks">#companies .ctfe-salad-card-meta{display:flex;align-items:center;flex-wrap:wrap;gap:.35rem .65rem;margin:.3rem 0 .45rem}#companies .ctfe-salad-card-meta .kind{margin:0}#companies .ctfe-salad-chain-mark{display:inline-flex;align-items:center;gap:.38rem;min-width:0;max-width:100%;box-sizing:border-box;border:1px solid #cbdce5;border-radius:8px;background:#fff;padding:.24rem .4rem;line-height:1.35;color:#204558;font-size:.875rem;font-weight:650}#companies .ctfe-salad-chain-mark img{display:block;width:76px;height:24px;object-fit:contain;flex:0 0 auto}#companies .ctfe-salad-chain-mark b{white-space:nowrap}#companies .ctfe-salad-chain-mark span{min-width:0}</style>'''
updates = {}
for file_name, lang in [('index.html', 'ja'), ('zh.html', 'zh')]:
    page = root / 'salad' / file_name
    text = page.read_text(encoding='utf-8')
    assert 'id="ctfe-salad-chain-marks"' not in text and 'data-ctfe-salad-chain=' not in text, page
    match = re.search(r'(<section id="companies">)(.*?)(</section>)', text, flags=re.S)
    assert match, page
    contents = match[2]
    assert len(re.findall(r'<article(?:[ >])', contents)) == 7, page
    for company, chain, ja, zh, source in verified:
        pattern = re.compile(r'(<article\b[^>]*>(?:(?!</article>).)*?<h3>' + re.escape(company)
                             + r'</h3>\s*</div>\s*)(<span class="kind">[^<]*</span>)((?:(?!</article>).)*?</article>)',
                             flags=re.S)
        target = list(pattern.finditer(contents))
        assert len(target) == 1, (page, company)
        item = target[0]
        assert source in item[3], (page, company, source)
        filename, brand = marks[chain]
        relation = ja if lang == 'ja' else zh
        brandmark = (
            f'<img src="/ctfe-assets/{filename}" alt="{escape(brand, quote=True)}" width="76" height="24" decoding="async" loading="lazy">'
            if (root / 'ctfe-assets' / filename).is_file()
            else f'<b>{escape(brand)}</b>'
        )
        # The adjacent full label also stays meaningful if an image does not load.
        badge = f'<span class="ctfe-salad-chain-mark" data-ctfe-salad-chain="{chain}">{brandmark}<span>{escape(relation)}</span></span>'
        card = f'{item[1]}<div class="ctfe-salad-card-meta">{item[2]}{badge}</div>{item[3]}'
        contents = contents[:item.start()] + card + contents[item.end():]
    text = text[:match.start(2)] + contents + text[match.end(2):]
    assert text.count('</head>') == 1
    updates[page] = text.replace('</head>', style + '</head>', 1)
for page, text in updates.items():
    page.write_text(text, encoding='utf-8')

CTFE_FOUR_2
python3 - site <<'CTFE_FOUR_3'
from pathlib import Path
import sys
p=Path(sys.argv[1] if len(sys.argv)>1 else 'site')/'food-logistics/index.html'
s=p.read_text()
def once(a,b):
    global s
    assert s.count(a)==1,(a,s.count(a))
    s=s.replace(a,b,1)
# Keep the map/filter badge helper intact: only individual card labels change.
once('function card(r){',"""function facilityChain(r){
 const group=D.companies[r.c];
 const mark=(name,role,image='')=>'<span class="facility-chain-mark">'+(image?'<img src="'+E(image)+'" width="88" height="26" alt="" loading="lazy" decoding="async">':'')+'<span><strong>'+E(name)+'</strong><small>'+E(role)+'</small></span></span>';
 const sev='/ctfe-assets/conbini-seven.png', fam='/ctfe-assets/conbini-familymart.png';
 const operator=T('物流会社：','物流業者：')+group.name;
 let badges=[];
 switch(r.c){
  case 'rsi':
   if(r.id==='RSI-01') badges.push(mark('7-ELEVEN',T('配送先：セブンイレブン向け常温物流','配送通路：7-ELEVEN 常溫物流'),sev));
   else if(r.id==='RSI-03') badges.push(mark(T('康是美（COSMED）','康是美'),T('社史に記載された取扱先（2005年）','公司沿革記載的服務通路（2005 年）')));
   else if(r.id==='RSI-04') badges.push(mark(T('スターバックス','星巴克'),T('採用情報に記載された拠点名','徵才資訊所列據點名稱')));
   else if(r.id==='RSI-07') badges.push(mark(T('無印良品など','無印良品等'),T('社史に記載された取扱先（2014年）','公司沿革記載的服務通路（2014 年）')));
   else if(r.id==='RSI-16') badges.push(mark(T('統一超商グループの共同拠点','統一超商集團共同據點'),T('捷盟行銷・統昶行銷などが入居','捷盟行銷、統昶行銷等進駐'),sev));
   else badges.push(mark('7-ELEVEN',T('物流会社の主な配送先の一つ','物流業者的主要服務通路之一'),sev));
   if(r.id!=='RSI-16') badges.push(mark(group.name,T('掲載の物流会社','所列物流業者')));
   break;
  case 'upcc':
   badges.push(mark(T('統一超商グループ','統一超商集團'),operator,sev)); break;
  case 'tdc':
   badges.push(mark(T('ファミリーマート','FamilyMart 全家'),T('全台物流の主な配送先の一つ','全台物流的主要服務通路之一'),fam));
   badges.push(mark(group.name,T('掲載の物流会社','所列物流業者'))); break;
  case 'px': {
   const subId=Number(r.id.split('-')[1]);
   const org=subId<=4?'弘達流通':subId<=11?'台灣善美的':'';
   const role=org?(subId<=4||subId>=9?T('運営：','營運：')+org:T('採用情報：全聯／善美的','徵才資料：全聯／善美的')):T('旧資料の記載','舊資料所列');
   badges.push(mark(T('全聯系列','全聯體系'),role,D.media[group.logo].data)); break;
  }
 }
 return '<div class="facility-chain-marks" aria-label="'+E(T('関係するチェーン・物流会社','相關通路與物流業者'))+'">'+badges.join('')+'</div>';
}
function card(r){""")
once("""'<div class="body"><div class="atlas-card-brand">'+atlasBrand(r.c)+'</div><div class="id">'+r.id+' · '+E(D.companies[r.c].name)+'</div><h3>'+E(name)+'</h3>'+""",
     """'<div class="body"><div class="id">'+r.id+' · '+E(D.companies[r.c].name)+'</div><h3>'+E(name)+'</h3>'+facilityChain(r)+""")
once('</head>',"""<style id="ctfe-logistics-facility-chain">
.facility-chain-marks{display:flex;flex-wrap:wrap;gap:6px;margin:8px 0;align-items:stretch}
.facility-chain-mark{display:flex;align-items:center;gap:8px;border:1px solid #c3d8e3;background:#f1f7fa;color:#163c53;padding:5px 8px;border-radius:6px;min-width:0;max-width:100%;box-sizing:border-box;line-height:1.35;overflow-wrap:anywhere}
.facility-chain-mark img{display:block;width:clamp(60px,14vw,88px);height:26px;object-fit:contain;flex:none}
.facility-chain-mark strong,.facility-chain-mark small{display:block}
.facility-chain-mark strong{font-size:.92rem}
.facility-chain-mark small{font-size:.78rem;color:#32556a}
</style></head>""")
p.write_text(s)

CTFE_FOUR_3
python3 - site <<'CTFE_FOUR_4'
"""Append home company briefs without changing existing values or markup."""
import json
from pathlib import Path
import sys

ADDITIONS = {'TW-COMP-0028': ['台湾のモスバーガーを運営し、台湾米を使ったライスバーガーや朝食を提供します。', '經營台灣摩斯漢堡，供應使用台灣米的米漢堡及早餐。'], 'TW-COMP-0198': ['回転寿司や持ち帰り寿司を展開し、自社の食品工場から寿司や水産食材などを供給します。', '經營迴轉壽司與外帶壽司，透過自家食品工廠供應壽司及水產食材等產品。'], 'TW-COMP-0025': ['おにぎり専門店「傳香飯糰」の加盟事業を展開し、グループで電子レンジ対応の冷凍ご飯も供給します。', '經營傳香飯糰加盟事業，並透過關係企業供應可微波加熱的冷凍熟飯。'], 'TW-COMP-0037': ['台湾鉄路を運営し、駅などで「臺鐵便當」を販売します。オンライン注文や配達にも対応します。', '經營台灣鐵路，在車站等據點販售台鐵便當，也提供線上訂餐與外送。'], 'TW-COMP-0038': ['奮起湖大飯店を運営し、「奮起湖便當」や地元の味を生かした団体向けの食事を提供します。', '經營奮起湖大飯店，供應奮起湖便當，也提供地方風味餐及團體套餐。'], 'TW-COMP-0039': ['弁当チェーン「悟饕池上飯包」を展開し、ご飯を中心とした弁当やすぐに食べられる食事を提供します。', '經營悟饕池上飯包，提供以米飯為主的便當與即食餐點。'], 'TW-COMP-0040': ['台湾高速鉄道を運営し、車内や駅で「高鐵便當」を販売します。団体向けの予約にも対応します。', '經營台灣高鐵，在列車與車站販售高鐵便當，也提供團體便當預購。'], 'TW-COMP-0041': ['台湾のセブン‐イレブンを運営し、おにぎりや弁当、麺類などのコンビニ向け食品を販売します。', '經營台灣 7-ELEVEN，販售御飯糰、便當、麵食等超商鮮食。'], 'TW-COMP-0042': ['台湾のファミリーマートを運営し、「金飯糰」や「媽媽煮藝」などの惣菜・冷凍食品を販売します。', '經營台灣全家便利商店，販售金飯糰、媽媽煮藝等鮮食與冷凍食品。'], 'TW-COMP-0043': ['台湾で会員制量販店「Costco」を運営し、生鮮・冷凍食品から自社ブランドの生活用品まで販売します。', '在台灣經營會員制量販店 Costco，販售生鮮、冷凍食品及自有品牌生活用品。'], 'TW-COMP-0044': ['台湾で「DON DON DONKI」を展開し、日本の食品、生鮮品、惣菜、生活用品を販売します。', '在台灣經營 DON DON DONKI，販售日本食品、生鮮、熟食及生活用品。'], 'TW-COMP-0045': ['「全聯福利中心」と「大全聯」を運営し、生鮮食品や惣菜、焼きたてパン、冷凍食品などを販売します。', '經營全聯福利中心與大全聯，販售生鮮、熟食、現烤麵包及冷凍食品等。'], 'TW-COMP-0046': ['台湾のコンビニ「OK mart」を運営し、弁当、おにぎり、サンドイッチなどの軽食や温かい食品を販売します。', '經營 OK mart 便利商店，販售便當、飯糰、三明治等鮮食與熱食。'], 'TW-COMP-0048': ['「美廉社」や「心樸市集」などを運営し、食品、日用品、自社ブランド商品を販売します。', '經營美廉社、心樸市集等零售通路，販售食品、日用品及自有品牌商品。'], 'TW-COMP-0049': ['コンビニ「萊爾富」を運営し、軽食や冷凍食品を販売するほか、店舗間の荷物配送サービスを提供します。', '經營萊爾富便利商店，販售鮮食、輕食與冷凍食品，並提供店到店寄取件服務。'], 'TW-COMP-0050': ['通販サイト「PChome 24h購物」を運営し、生鮮・冷凍食品、飲料、日用品などを販売します。', '經營 PChome 24h 購物，線上販售生鮮、冷凍食品、飲料及日用品。'], 'TW-COMP-0051': ['「萬家福」「樂家康」「Mia C’bon」などの小売店を運営し、生鮮品、惣菜、輸入食品などを販売します。', '經營萬家福、樂家康及 Mia C’bon 等零售品牌，販售生鮮、熟食及進口食品。'], 'TW-COMP-0052': ['「momo購物網」やテレビ通販を運営し、生鮮食品、冷凍惣菜、飲料、日用品などを販売します。', '經營 momo 購物網及電視購物，販售生鮮、冷凍調理食品、飲料與日用品。'], 'TW-COMP-0053': ['量販店「愛買（a.mart）」を運営し、生鮮食材、惣菜、飲料、家庭用品などを販売します。', '經營愛買量販店，販售生鮮食材、熟食、飲料及家庭日用品。'], 'TW-COMP-0054': ['台湾で「楓康超市」を運営し、生鮮食品、惣菜、飲料、日用品を販売します。', '經營台灣楓康超市，販售生鮮食品、熟食、飲料與日用品。'], 'TW-COMP-0055': ['「裕毛屋」を運営し、生鮮食品や輸入食品、店頭の惣菜、日用品などを販売します。', '經營裕毛屋，販售生鮮、進口食品、熟食及日用品。'], 'TW-COMP-0056': ['食品スーパー「Breeze Super」を運営し、輸入・生鮮食品、惣菜、飲料などを販売します。', '經營微風超市 Breeze Super，販售進口食品、生鮮、熟食及飲料。'], 'TW-COMP-0057': ['「遠東SOGO」百貨店と食品売場「Fresh Mart」を運営し、生鮮品、惣菜、輸入食品を販売します。', '經營遠東 SOGO 百貨與 Fresh Mart 食品超市，販售生鮮、熟食及進口食品。'], 'TW-COMP-0061': ['台湾の航空会社「チャイナエアライン」で、国際線・地域路線の旅客輸送と航空貨物を手がけます。', '台灣的中華航空，經營國際及區域客運航線，也提供航空貨運服務。'], 'TW-COMP-0062': ['航空会社「UNI AIR」として、台湾国内線や離島路線、地域路線を運航します。', '經營立榮航空 UNI AIR，提供台灣國內、離島及區域航線的客運服務。'], 'TW-COMP-0063': ['台湾の航空会社「スターラックス航空」で、旅客輸送と機内での食事・飲料サービスを提供します。', '台灣的星宇航空 STARLUX AIRLINES，提供客運航班及機上餐飲服務。'], 'TW-COMP-0064': ['台湾の「エバー航空」として、国際旅客便と航空貨物を運航し、機内サービスも提供します。', '台灣的長榮航空 EVA Air，經營國際客運與航空貨運，並提供機上服務。'], 'TW-COMP-0171': ['ビュッフェ「饗食天堂」「饗饗」などを展開し、セントラルキッチンで店舗向け調理食品を製造します。', '經營饗食天堂、饗饗等餐飲品牌，以中央廚房製備餐廳用調理食品。'], 'TW-COMP-0172': ['「王品牛排」「石二鍋」など、ステーキや鍋料理のチェーンを展開し、店舗向けの青果加工品も製造します。', '經營王品牛排、石二鍋等排餐與火鍋品牌，也製備餐飲用蔬果加工品。'], 'TW-COMP-0183': ['焼き餃子の「八方雲集」や「梁社漢排骨」などを展開し、餃子や調理用食材、冷凍食品を供給します。', '經營八方雲集、梁社漢排骨等餐飲品牌，供應鍋貼、水餃、調理食材與冷凍食品。'], 'TW-COMP-0184': ['餃子チェーン「四海遊龍」を展開し、焼き餃子の皮、水餃子、麺などをまとめて各店に供給します。', '經營四海遊龍等餐飲品牌，集中供應鍋貼皮、水餃、麵食等餐飲用食材。'], 'TW-COMP-0205': ['「三商巧福」「福勝亭」などを展開し、食肉、スープの素、ソースを各店舗へまとめて供給します。', '經營三商巧福、福勝亭等餐飲品牌，集中供應肉品、湯底與醬料等食材。'], 'TW-COMP-0218': ['小籠包の「鼎泰豐」を展開し、餃子、炒飯、麺料理のほか、冷凍麺料理も販売します。', '經營以小籠包聞名的鼎泰豐，也供應水餃、炒飯、麵食及冷凍麵食料理。'], 'TW-COMP-0219': ['「鬍鬚張」で魯肉飯や鶏肉飯、弁当を提供し、家庭向けに常温の具材パックや冷凍惣菜も販売します。', '經營鬍鬚張，供應魯肉飯、雞肉飯與現做便當，也販售常溫料理包和冷凍熟食。'], 'TW-COMP-0220': ['「朱記餡餅粥店」を展開し、餃子や炸醤麺などの北方料理と、家庭向けの冷凍食品を提供します。', '經營朱記餡餅粥店，供應水餃、炸醬麵等北方麵食，也販售冷凍水餃與湯品。'], 'TW-COMP-0223': ['「漢來海港」などを展開し、店舗向け食材の供給に加え、冷凍の年節料理や点心を販売します。', '經營漢來海港等餐飲品牌，集中供應門市食材，也販售冷凍年菜與港式點心。'], 'TW-COMP-0224': ['焼肉店「乾杯」などを展開し、湿式熟成や部位別カット、急速冷凍を施した肉を自社店舗や外部に供給します。', '經營乾杯等餐飲品牌，提供濕式熟成、分切和急速冷凍肉品，供應自家門市及其他客戶。'], 'TW-COMP-0225': ['台湾ですかいらーくの「涮乃葉」「古拉爵」などを展開し、肉類やソース、鍋用スープを各店へ供給します。', '在台灣經營涮乃葉、古拉爵等餐飲品牌，集中供應門市所需的肉品、醬料與湯底。'], 'TW-COMP-0226': ['朝食チェーン「早安美芝城」を展開し、工場で仕込んだ肉や朝食用食材を低温で各店へ届けます。', '經營早餐品牌早安美芝城，由工廠集中備料，再將肉品及早餐用食材冷藏配送至門市。'], 'TW-COMP-0227': ['瓦城泰統グループの食品製造会社で、下処理した肉・魚介・青果や調理済み食品をグループ各店に供給します。', '瓦城泰統旗下食品製造公司，為集團門市集中供應肉品、水產、前處理蔬果與調理食品。'], 'TW-COMP-0228': ['「繼光香香雞」を展開し、セントラルキッチンからフライドチキンやイカの揚げ物用食材を店舗へ供給します。', '經營繼光香香雞等餐飲品牌，以中央廚房供應門市所需的炸雞用肉品及魷魚等炸物食材。'], 'TW-COMP-0229': ['「鼎王麻辣鍋」を展開し、看板の肉団子や鍋用食材、調味料を中央拠点で仕込んで各店へ供給します。', '經營鼎王麻辣鍋，集中製備招牌川丸子、火鍋食材及調味醬料，再供應各門市。'], 'TW-COMP-0231': ['「老四川麻辣燙」を展開し、中央工場で鍋用スープを製造します。他の外食企業向けの受託製造も手がけます。', '經營老四川麻辣燙等品牌，由中央工廠製作火鍋湯底，也為其他餐飲業者代工。']}

def patch(root):
    target = root / "ctfe-company-briefs.js"
    data = target.read_text()
    prefix = "window.CTFECompanyBriefs=Object.freeze("
    assert data.startswith(prefix)
    old, consumed = json.JSONDecoder().raw_decode(data[len(prefix):])
    assert len(old) >= 884 and len(ADDITIONS) == 43
    assert not set(old) & set(ADDITIONS)
    assert data[len(prefix)+consumed:].strip() == ");"
    index = root / "index.html"
    home = index.read_text()
    version = "ctfe-company-briefs.js?v=2"
    assert home.count(version) == 1
    packed = json.dumps(ADDITIONS, ensure_ascii=False, separators=(",", ":"))[1:-1]
    at = len(prefix) + consumed - 1
    assert data[at] == "}"
    target.write_text(data[:at] + "," + packed + data[at:])
    index.write_text(home.replace(version, "ctfe-company-briefs.js?v=3-home-43", 1))

if __name__ == "__main__":
    patch(Path(sys.argv[1] if len(sys.argv)>1 else "site"))

CTFE_FOUR_4
node --check site/supply-network-ui.js
