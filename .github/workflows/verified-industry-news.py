from pathlib import Path
import json, re, hashlib, os, sys
from datetime import datetime, timezone
from urllib.parse import urlsplit, parse_qsl, unquote
root=Path(os.environ.get('CTFE_SITE_DIR','site'))
feed=root/'industry-news/news.json'
home=root/'index.html'
archive=root/'industry-news/index.html'
widget=root/'ctfe-review-news.js'
taxonomy=root/'industry-news/topic-labels.js'
items=[
("20261224-komai-frullo25","2026-12-24","product","科麥・SELMI","科麥、台北ベーカリー展で多機能調理機の実演を予定","科麥預告在台北烘焙展實演多功能甜點調理機","科麥は2027年3月の展示会で、加熱・冷却・攪拌・真空調理を組み合わせたSELMI FRULLO 25の実演を予定しています。メーカー仕様では1回最大20リットルです。","科麥預告於2027年3月台北烘焙展實演SELMI FRULLO 25。這款設備整合加熱、冷卻、攪拌與真空烹調等功能，原廠標示單批最大容量為20公升。","台北國際烘焙暨設備展","https://www.tibs.org.tw/visitorExNewsDetail.asp?id=22559","release",["bakery"],"food"),
("20261223-changhua-xizhou-tender","2026-12-23","logistics","彰化縣政府","彰化・溪州の農産物冷蔵物流センター、工事入札へ","彰化溪州農產冷鏈物流中心進入工程招標","彰化県は約3億7,300万台湾元を投じる計画を発表しました。事業は入札段階で、着工ではありません。県は2028年末の完成、2029年の稼働を目標にしています。","彰化縣府公布總投資約新台幣3.73億元的規劃。工程正在招標，尚非動工。縣府以2028年底完工、2029年營運為目標。","彰化縣政府","https://www.chcg.gov.tw/ch2/newsdetail.aspx?bull_id=443623","official",[],"logistics"),
("20261223-yunlin-family-rice","2026-12-23","product","全家・東遠糧業","全家、雲林の低炭素米を弁当に採用","全家採用雲林低碳米製作餐盒","雲林県は、東遠糧業などと連携して生産した低炭素米を、全家が弁当の原料に採用したと発表しました。東遠は同県で低温精米ラインを運用しています。","雲林縣府宣布，與東遠糧業等單位合作推動的低碳米，已用於全家便利商店餐盒。東遠在雲林設有低溫精米產線。","雲林縣政府","https://www.yunlin.gov.tw/News_Content.aspx?n=1244&s=617909&sms=9662","official",["rice"],"food"),
("20261222-mastermi-emergency-rice","2026-12-22","product","米大師","米大師、加熱せず食べられる常温米飯を紹介","米大師展示免加熱即食常溫飯","米大師は12月の防災用品交流会で、袋を開けてそのまま食べられる常温米飯を紹介しました。市販開始の発表ではありません。","米大師在12月的防災用品產業交流會上展示一款常溫米飯，開袋即可食用，不必加熱。此次是展示，並非宣布上市。","米大師","https://www.mastermi.tw/blog/posts/news-emergency-instant-rice","release",["rice"],"food"),
("20261218-hunya-bade-production","2026-12-18","factory","宏亞食品・可頌食品","宏亞食品、八德の新パンラインが量産段階へ","宏亞八德新麵包產線進入量產","宏亞食品は、八德工場の新しいパンラインが2026年に量産段階に入ったと説明しました。2025年に公表した計画の続報で、量産の開始日は公表していません。","宏亞食品在法說會說明，八德廠新麵包產線已於2026年進入量產階段，是2025年擴產規劃的後續。資料未列出量產起始日。","宏亞食品・法人説明会","https://www.hunya.com.tw/UploadFiles/editor/a6bc6d24-20a6-4aa1-8cff-a01a72df63cf.pdf#page=13","release",["bakery"],"food"),
("20261210-fatek-bread-line","2026-12-10","product","永宏電機","永宏電機、パン成形ラインの厚さ調整を自動化した事例を公開","永宏電機公開麵包成型線的厚度自動調整案例","永宏電機は、16軸のサーボを使って、生地の厚さを品目切り替え時に一括調整する事例を公開しました。製造工場の名称や所在地は公表していません。","永宏電機公開麵包成型線應用案例，以16軸伺服控制各段厚度，換產品時可依配方一次調整。案例未揭露使用工廠名稱或地點。","永宏電機","https://resource.fatek.com/index.php/success-stories/bread-forming-line-zh/","release",["bakery"],"food"),
("20261027-yujing-trial","2026-10-27","logistics","臺南市政府","台南・玉井の農産物冷蔵物流センターが試運転","台南玉井農產冷鏈物流中心啟動試運轉","台南市が、玉井の選別・保管・低温検疫をまとめるセンターの試運転を発表しました。本稼働とは別で、年8,500トンは計画上の処理量です。","台南市府宣布玉井農產加工及冷鏈物流中心進入試運轉。中心整合分級、保鮮與低溫檢疫，年處理量8,500公噸為規劃值，並非已達成的實績。","臺南市政府","https://www.tainan.gov.tw/News_Content.aspx?n=13370&s=8843569","official",[],"logistics"),
("20260729-kuaikuai-pingtung","2026-07-29","factory","乖乖・三地集團","乖乖、屏東・長治に菓子製造の新工場を計画","乖乖規劃在屏東長治增設零食工廠","親会社の三地集団は、屏東・長治で用地を確保し、製造ラインと見学機能を備えた工場を計画していると発表しました。工場の着工・稼働はこの発表では確認できません。","三地集團宣布，乖乖已在屏東長治取得用地，規劃增設結合零食產線與參觀空間的廠區。消息公布時尚未確認開工或投產。","三地集團","https://santigroup.com.tw/news-post/0yLm0kpzj8mrmTs5","release",["snack"],"food"),
("20260514-px-filled-bread","2026-05-14","product","全聯・大中華食品生技","全聯、具入り食パンの量産工程を公開","全聯公開包餡吐司的量產流程","全聯は大中華食品生技と手がける具入り食パンの工程を紹介しました。7台の対流式オーブンで焼き、二段階で冷やしてから切り分け、包装します。","全聯公開與大中華食品生技合作的包餡吐司製程：以7台對流烤箱烘烤，經兩段冷卻後再切片包裝。","全聯","https://www.pxmart.com.tw/about-us/news/%E5%85%A8%E8%81%AF%E6%96%B0%E8%81%9E/475","release",["bakery"],"food"),
("20260421-tainan-mango-puree","2026-04-21","export","臺南市政府","台南産の冷凍マンゴーピューレ9トンを日本へ出荷","台南9公噸冷凍愛文芒果泥出貨日本","台南市は、地元産の愛文マンゴーを加工した冷凍ピューレ9トンが日本へ出荷されたと発表しました。価格や今後の発注量は公表していません。","台南市府宣布，以在地愛文芒果加工製成的9公噸冷凍果泥已出貨日本；未公布價格或後續訂單數量。","臺南市政府","https://www.tainan.gov.tw/News_Content.aspx?n=13370&s=8809542","official",[],"food"),
("20260303-shinling-chiayi-factory","2026-03-03","factory","興霖食品","五木の興霖食品、嘉義の馬稠後産業園区で工場着工","五木品牌興霖食品嘉義馬稠後新廠動土","施工会社は、興霖食品の嘉義新工場が3月3日に着工したと発表しました。新工場の稼働日や導入する機械は公表していません。","承包商公布，興霖食品位於嘉義馬稠後產業園區的新廠於3月3日動土，尚未公布投產時間及設備細節。","桂田集團・三民營造","https://www.greaten.com.tw/newsdetail_tw.php?id=3362","release",[],"food"),
("20260123-mocca-keelung-plant","2026-01-23","factory","瑞昶貿易・摩卡咖啡","摩卡咖啡、基隆・大武崙で自動化工場を着工","摩卡咖啡基隆大武崙自動化新廠動土","基隆市によると、瑞昶貿易は約3億5,000万台湾元を投じ、コーヒー豆の焙煎とドリップバッグの生産を担う新工場に着工しました。2028年完成予定です。","基隆市府表示，瑞昶貿易投資約新台幣3.5億元，在大武崙動土興建自動化工廠，擴充咖啡豆烘焙及濾掛咖啡生產，預計2028年完工。","基隆市政府","https://www.klcg.gov.tw/tw/klcg1/3168-312300.html","official",[],"food"),
]
extra=[
("20261130-moea-food-registry-nov","2026-11-30","factory","經濟部產業發展署","11月の工場名簿に食品・飲料の登録36件。新築とは別に確認","11月食品、飲料工廠36筆登記，不能等同36座新廠","経済部の11月版名簿で、同月に登録が承認され、名簿上「生産中」とされる食品・飲料の施設は36件でした。新北・新店の台灣味、高雄・鳳山の莊記綠豆鑽、雲林・崙背の千巧谷乳業などが掲載されています。既存工場の登録変更もあり、36件すべてが新築・新規稼働ではありません。","經濟部11月版名錄中，食品及飲料製造業有36筆同月核准、狀態為「生產中」的工廠登記。包括新北新店的台灣味、高雄鳳山的莊記綠豆鑽與雲林崙背的千巧谷乳業。登記異動也可能出現在這份名錄，不等於有36座新廠落成或投產。","經濟部產業發展署・115年11月登記工廠名錄","https://data.gov.tw/dataset/6569","official",[],"food"),
("20261028-chinan-longtan-factory","2026-10-28","product","金鞍機械","金鞍機械、桃園・龍潭で蓄冷空調設備などをつくる新工場を開設","金鞍機械桃園龍潭新廠啟用，擴充儲冰空調設備製造","桃園市によると、金鞍機械の龍潭新工場が10月28日に開設式を行いました。電力需要の少ない時間帯に氷をつくる蓄冷空調設備などの製造拠点で、食品を生産する工場ではありません。","桃園市府指出，金鞍機械龍潭新廠於10月28日落成啟用。其中一項業務是製造利用離峰時段製冰的儲冰空調設備；這是設備工廠，不是食品工廠。","桃園市政府","https://news.tycg.gov.tw/News_Content.aspx?n=5016&s=1931053","official",[],"food"),
("20261020-central-livestock-pingtung","2026-10-20","factory","中央畜產","中央畜産、屏東で食品加工工場の開設式","中央畜產屏東食品加工新廠舉行啟用典禮","屏東の中央畜産は10月20日、食品加工の新工場で開設式を行いました。養豚・飼料などに続いて食品加工にも進出しており、新工場の品目別生産能力は確認できていません。","屏東中央畜產10月20日舉行食品加工新廠啟用典禮。業務由養豬、飼料等環節延伸至食品加工；目前公開資料未確認新廠各品項的產能。","屏東基督教醫院・開設式参加報告","https://www.ptch.org.tw/index.php/news_view?id=1582","release",[],"food"),
("20260818-tham-xinle-line","2026-08-18","factory","台畜","台畜、屏東・欣樂工場の豚肉加工を自動化","台畜公開屏東欣樂廠豬肉加工自動化產線","台畜は屏東・欣樂工場で、3Dスキャンや自動計量・仕分けを組み合わせた豚肉加工ラインを公開しました。30億台湾元規模の投資で、既存拠点のライン更新です。工場そのものの新設ではありません。","台畜公開屏東欣樂廠的豬肉加工新產線，整合3D掃描、自動秤重分級等設備。投資約新台幣30億元，屬既有廠區的產線升級，不是新設一座工廠。","台畜","https://www.tham.com.tw/edcontent_d.php?id=1435&lang=tw&tb=2","release",[],"food"),
("20260415-dahuang-tea-b-groundbreaking","2026-04-15","factory","大晃茶業","大晃茶業、B工場の着工を発表","大晃茶業公布B廠新建工程動土","大晃茶業は4月15日、B工場の新築工事の起工式を行ったと公表しました。稼働日や設備仕様は発表されていません。","大晃茶業4月15日公布B廠新建工程舉行動土典禮。公告未揭露投產日期或設備規格。","大晃茶業","https://dhteaexpo.com/archives/913","release",[],"food"),
("20260401-meide-bade-factory","2026-04-01","factory","美得食品・美德糕餅舖","美德糕餅舖、桃園・八德で新しい菓子工場が落成","美德糕餅舖桃園八德新廠落成","美德糕餅舖は3月28日、桃園・八德の指玄街で新しい菓子工場の落成式を行いました。経済部の工場登記は3月6日付です。製造量や最大能力は確認できていません。","美德糕餅舖3月28日在桃園八德指玄街舉行糕餅新廠落成典禮。經濟部工廠登記核准日為3月6日，公開資料未揭露實際產量與最大產能。","桃園電子報・経済部工場登記","https://tyenews.com/2026/04/1325941/","report",["bakery"],"food"),
("20260103-chihway-pingtung-groundbreaking","2026-01-03","product","期暉實業","期暉實業、屏東に冷蔵・冷凍設備の新工場を着工","期暉實業屏東六塊厝冷藏設備新廠動土","冷蔵・冷凍設備メーカーの期暉實業は、屏東・六塊厝産業園区で新工場に着工しました。第1段階の投資は4億5,000万台湾元で、2028年6月の完成・開設を目標にしています。","冷凍冷藏設備廠商期暉實業在屏東六塊厝產業園區舉行新廠動土。廠房投入新台幣4.5億元，目標於2028年6月完工啟用。","期暉實業・屏東縣政府發稿","https://chihway.co/news/","release",[],"food"),
("20250704-songxiang-yongkang-groundbreaking","2025-07-04","factory","菘香茶業","菘香茶業、台南・永康の工場建設に着工","菘香茶業台南永康廠新建工程動土","施工会社は2025年7月、台南・永康に建設する菘香茶業の工場で起工式を行ったと公表しました。この資料で確認できるのは着工までです。","承包商於2025年7月公布菘香茶業台南永康廠舉行新建工程動土典禮。這份資料僅確認已動土，未說明何時完工或營運。","華豐營造","https://hwa-fong.com.tw/news-single.php?id=98","release",[],"food"),
]

items+=extra

def canon(s):
 u=urlsplit(s)
 return (u.netloc.lower().removeprefix('www.'),unquote(u.path).rstrip('/'),tuple(sorted((k,v) for k,v in parse_qsl(u.query) if k.lower() not in ('sms','kind','menu_id','n','lang'))))
def dump(s):return json.dumps(s,ensure_ascii=False,separators=(',',':'))
def patch(s,pattern,replace):
 y,n=re.subn(pattern,replace,s,count=1,flags=re.S)
 if n!=1:raise RuntimeError('expected release marker missing')
 return y
base=json.loads(feed.read_text())
a0=base['articles']
rawjs=widget.read_text();rawidx=archive.read_text();rawhome=home.read_text()
patjs=r'(let data=)(.*?)(;const origin=)'
patar=r'(<script id="initial"[^>]*>)(.*?)(</script>)'
for raw, ptn in [(rawjs,patjs),(rawidx,patar)]:
 m=re.search(ptn,raw,re.S);assert m and json.loads(m[2])==base
oldids={v['id'] for v in a0}; urls={canon(v['url']) for v in a0}
new=[]
for id,date,cat,c,j,z,js,zs,source,url,kind,tp,sector in items:
 if id in oldids or canon(url) in urls: continue
 assert url.startswith('https://') and z and j and js and zs
 new.append({'id':id,'date':date,'category':cat,'company':c,'title':{'ja':j,'zh':z},'summary':{'ja':js,'zh':zs},'source':source,'url':url,'kind':kind,'topics':tp,'section':sector})
 oldids.add(id);urls.add(canon(url))
# Equipment-only stories share the existing factory/equipment category.
equipment={'20261224-komai-frullo25','20261210-fatek-bread-line',
           '20261028-chinan-longtan-factory','20260103-chihway-pingtung-groundbreaking',
           '20260916-mastermi-rice'}
merged=sorted(a0+new,key=lambda z:z['date'],reverse=True)
assert equipment.issubset(oldids)
assert len(merged)==len(oldids)==len(a0)+len(new)
assert {x['id']:x for x in merged if x['id'] in {o['id'] for o in a0}}=={o['id']:o for o in a0}
categories_changed=any(x['id'] in equipment and x['category']!='factory' for x in merged)
# Keep the existing category and expose it both on the home card and in the archive.
def replace_ui(text, previous, current):
 if text.count(previous)==1:
  return text.replace(previous,current,1)
 if text.count(current)==1:
  return text
 raise RuntimeError('expected news UI marker missing: '+previous[:70])
oldlabels=taxonomy.read_text()
nextlabels=replace_ui(oldlabels,"factory:['工場・設備','工廠・設備']","factory:['新工場・設備','新廠・設備']")
rawidx2=replace_ui(rawidx,"if(!taxonomy.order.includes(topic)||topic==='food')topic='';","if(topic==='factory'){cat='factory';topic='';}else if(!taxonomy.order.includes(topic)||topic==='food')topic='';")
rawidx2=replace_ui(rawidx2,"['',...Object.keys(names)]","['','factory',...Object.keys(names).filter(k=>k!=='factory')]")
rawidx2=replace_ui(rawidx2,"b.onclick=()=>{cat=k;limit=15;render()};","b.onclick=()=>{cat=k;limit=15;const u=new URL(location.href);if(k==='factory'&&!topic)u.searchParams.set('tab','factory');else if(u.searchParams.get('tab')==='factory')u.searchParams.delete('tab');history.replaceState(null,'',u);render()};")
rawidx2=replace_ui(rawidx2,"$('listTitle').textContent=topic?","$('listTitle').textContent=cat==='factory'?label(cat):topic?")
rawidx2=replace_ui(rawidx2,"/industry-news/topic-labels.js?v=2","/industry-news/topic-labels.js?v=3")
rawhome2=replace_ui(rawhome,"/industry-news/topic-labels.js?v=2","/industry-news/topic-labels.js?v=3")
rawjs2=replace_ui(rawjs,"taxonomy.includes(a,state.topic)","(state.topic==='factory'?taxonomy.includes(a,'food')&&a.category==='factory':taxonomy.includes(a,state.topic))")
rawjs2=replace_ui(rawjs2,"taxonomy.order.map(k=>","['food','factory',...taxonomy.order.filter(k=>k!=='food')].map(k=>")
rawjs2=replace_ui(rawjs2,"taxonomy.label(taxonomy.groups,k,l)","taxonomy.label(k==='factory'?taxonomy.categories:taxonomy.groups,k,l)")
ui_changed=(nextlabels!=oldlabels or rawidx2!=rawidx or rawjs2!=rawjs or rawhome2!=rawhome)
if not new and not categories_changed and not ui_changed: sys.exit(0)
base['articles']=[dict(x,category='factory') if x['id'] in equipment else x for x in merged]
base['revision']=max(int(base['revision'])+1,8)
base['updatedAt']=base['lastCheckedAt']='2026-12-29T09:15:00+08:00'
plain=dump(base); safe=plain.replace('<','\\u003c').replace('>','\\u003e').replace('&','\\u0026')
nextjs=patch(rawjs2,patjs,lambda m:m[1]+safe+m[3])
nextidx=patch(rawidx2,patar,lambda m:m[1]+safe+m[3])
nextHome=patch(rawhome2,r'(ctfe-review-news\.js\?v=)[A-Za-z0-9.-]+',lambda m:m[1]+hashlib.sha256(nextjs.encode()).hexdigest()[:12])
assert json.loads(re.search(patjs,nextjs,re.S)[2])==json.loads(re.search(patar,nextidx,re.S)[2])==base
for p,v in ((feed,plain+'\n'),(widget,nextjs),(archive,nextidx),(home,nextHome),(taxonomy,nextlabels)):p.write_text(v)
print(f'Validated CTFE industry news: {len(a0)} -> {len(base["articles"])}')
