from pathlib import Path
import html,json,re,sys
root=Path(sys.argv[1])
p=root/'rice-manufacturers/index.html'
i18n=root/'rice-manufacturers/rice-guide-i18n.js'
home=root/'index.html'
ui=root/'ctfe-ui.js'
s=p.read_text()
assert 'data-id="ctfe-rice-plan-huamei"' not in s
def once(s,old,new):
    assert s.count(old)==1,old
    return s.replace(old,new,1)
def dump(d):
    return json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('<','\\u003c')
def get(s,k):
    m=re.search(r'(<script[^>]*\bid="'+k+r'"[^>]*>)(.*?)</script>',s,re.S)
    assert m,k
    return json.loads(m[2]),m[2]
trs={}
def local(ja,zh):
    trs[ja]=zh
    return ja
name='樺美食品股份有限公司（小美冰淇淋）'
role=local('新工場計画・星評価対象外','新廠規劃・不列入星級評估')
types=local('米飯製品・冷凍麺点（新工場の計画）','米食製品、冷凍麵點（新廠規劃）')
profile=local('台南・七股科技工業区に約6億元を投じ、米飯製品と冷凍麺点の生産ラインを設ける計画です。','規劃在臺南七股科技工業區投資約新臺幣6億元，設置米食與冷凍麵點產線。')
factory=local('計画地：台南市七股科技工業区。市の発表では約6,000坪を取得しています。','規劃地點：臺南市七股科技工業區。依市府公告，已取得約6,000坪產業用地。')
source=local('台南市政府・七股工場の計画','臺南市政府・七股新廠規劃')
hua='https://www.tainan.gov.tw/news_content.aspx?n=13370&s=8833376&sms=9748'
upsc='https://www.upsc.com.tw/busHist.php'
magic='https://findbiz.nat.gov.tw/fts/branch/27681280'
fin='https://www.mos.com.tw/upload/FinancialReport/2026%E5%B9%B4%E7%AC%AC1%E5%AD%A3-%E5%90%88%E4%BD%B5%E8%B2%A1%E5%8B%99%E5%A0%B1%E5%91%8A%E6%9A%A8%E6%9C%83%E8%A8%88%E5%B8%AB%E6%A0%B8%E9%96%B1%E5%A0%B1%E5%91%8A.pdf#page=46'
data,rawdata=get(s,'data'); meta,rawmeta=get(s,'company-meta'); full,rawfull=get(s,'company-full')
assert len(data['companies'])==len(meta)==len(full['rows'])==66
assert name not in meta and sum(m['stars']>0 for m in meta.values())==63
data['companies'].append(dict(name=name,types=types,areas=['臺南市'],site='https://www.shaomei.com.tw/',photo=None))
meta[name]={'stars':0,'role':role,'profile':profile}
row=[None]*len(full['fields']); row[0]=[name];row[1]=[types];row[3]=[factory];row[5]=[profile];row[11]=['HP','https://www.shaomei.com.tw/']; row[12]=[source,hua];row[13]=[local('経済部・会社登記','經濟部・公司登記'),'https://findbiz.nat.gov.tw/fts/company/28567961']
full['rows'][name]=row
r=full['rows']['統一超食代股份有限公司']
r[3]=[local(r[3][0]+'。台南第2工場（麻豆）は2025年3月21日に着工。単釜式炊飯機と画像認識を導入する計画です。','既有工廠：新北市土城區、臺南市麻豆區、高雄市大社區保社里中正路397號、花蓮縣吉安鄉南海八街206之1號。臺南二廠（麻豆）於2025年3月21日動土，規劃導入單鍋式炊飯機與影像辨識。'),upsc]
r=full['rows']['魔術食品工業股份有限公司']
r[2]=[local('モスバーガー向けのライスパティなどを製造。屏東では安心食品から工場の一部を賃借しています。','製造供摩斯漢堡使用的米板等產品。屏東據點由魔術食品向安心食品承租部分廠區。'),fin]
r[3]=[local('屏東県長治郷徳和村農園路26号（屏東支店は2026年2月26日登記）。既存工場は新北市樹林区。','屏東縣長治鄉德和村農園路26號（屏東分公司於2026年2月26日登記）。既有工廠位於新北市樹林區。'),magic]
r[15]=[local('経済部・屏東支店の登記','經濟部・屏東分公司登記'),magic]
for raw,d in [(rawdata,data),(rawmeta,meta),(rawfull,full)]:s=once(s,raw,dump(d))
s,n=re.subn(r'<section id="ctfe-rice-plan-huamei"[^>]*>.*?</section>','',s,count=1,flags=re.S);assert n==1
s,n=re.subn(r'\$\("ctfe-rice-plan-huamei"\)\.hidden=.*?;','',s,count=1);assert n==1
old='製造規模を評価済みの63社は星順に表示します。追加の関連企業3社は、その後に掲載しています。'
new=local('製造規模を評価済みの63社は星順です。新工場計画を含む関連企業4社は、その後に掲載しています。','已完成製造規模評估的63家企業依星級排序；其後列出4家相關企業，包含新廠規劃。')
assert s.count(old)==2
s=s.replace(old,new)
# Factory-plan discovery stays within the existing company-search mechanism.
s=once(s,'[a.name,a.types,...a.areas].join(" ")','[a.name,a.types,...a.areas,...(a.name.startsWith("樺美食品")?["七股 科技工業区 冷凍米飯 小美 米食 新廠 新工場"]:[])].join(" ")')
s,n=re.subn(r'(rice-guide-i18n\.js\?v=)[A-Za-z0-9.-]+',r'\g<1>ctfe-rice-factory-1229',s,count=1);assert n==1
l=i18n.read_text();m=re.search(r'(window\.RICE_GUIDE_ZH=Object\.freeze\()(\{.*?\})(\);)',l,re.S);assert m
zh=json.loads(m[2]);zh.update(trs);i18n.write_text(l[:m.start(2)]+dump(zh)+l[m.end(2):])
u=ui.read_text();ui.write_text(once(u,'companies:66,rated:63','companies:67,rated:63'))
h,n=re.subn(r'(src="ctfe-ui\.js\?v=)[A-Za-z0-9.-]+',r'\g<1>ctfe-rice-factory-1229',home.read_text(),count=1);assert n==1
home.write_text(h)
p.write_text(s)
