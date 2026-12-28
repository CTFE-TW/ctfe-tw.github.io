#!/usr/bin/env bash
set -euo pipefail
cat > site/ctfe-reading-diagrams.css <<'CTFE_DIAGRAM_CSS'
/* Widen figures without changing the article text column. */
body #mainContent .ctfe-reading-prose .ctfe-diagram-host.ctfe-reading-photo {
 width:100%;max-width:none;margin:1.6rem 0 2rem;
}
body #mainContent .ctfe-reading-prose .ctfe-diagram-host.ctfe-reading-photo > img {
 display:block;width:100%;max-width:none;height:auto;max-height:none;object-fit:contain;
}
body #mainContent .ctfe-reading-prose .ctfe-diagram-host > figcaption {
 font-size:1rem;line-height:1.5;text-align:start;margin:0 0 .6em;
}
body #mainContent .ctfe-reading-prose .ctfe-diagram-host.ctfe-reading-photo > figcaption {margin:.6em 0 0}
body #mainContent .ctfe-reading-prose .ctfe-diagram-host.reading-visual > svg {
 max-width:100%;max-height:none;
}
body #mainContent .ctfe-reading-prose .ctfe-diagram-host.reading-visual :is(li span, small, .reading-note) {
 font-size:1rem;
}
body #mainContent .ctfe-reading-prose .ctfe-diagram-host img[data-diagram-tap] {cursor:zoom-in}
body #mainContent .ctfe-reading-prose .ctfe-diagram-table:not(.asahi6-table) {
 overflow-x:auto;max-width:100%;margin-block:1.45rem;
}
body #mainContent .ctfe-reading-prose .ctfe-diagram-table table {font-size:1rem}
.ctfe-diagram-open,.ctfe-diagram-tools button {
 box-sizing:border-box;display:inline-flex;justify-content:center;align-items:center;
 min-height:44px;padding:.4em .8em;border:1px solid #91b7cc;border-radius:.55rem;
 background:#eaf4fa;color:#174764;font:inherit;font-size:1rem;line-height:1.2;font-weight:650;cursor:pointer;
}
.ctfe-diagram-open {margin:.55rem 0 .2rem}
.ctfe-diagram-open:focus-visible,.ctfe-diagram-tools button:focus-visible,.ctfe-diagram-scroll:focus-visible {
 outline:3px solid #22729b;outline-offset:2px;
}
.ctfe-diagram-dialog {
 box-sizing:border-box;position:fixed;inset:0;margin:auto;
 width:min(96vw,1100px);max-width:none;max-height:94vh;max-height:94dvh;
 padding:0;border:1px solid #aac9da;border-radius:.85rem;background:#fff;color:#203642;
}
.ctfe-diagram-dialog::backdrop {background:rgba(16,34,47,.68)}
.ctfe-diagram-tools {
 display:flex;justify-content:space-between;align-items:center;gap:.45rem;flex-wrap:wrap;
 padding:.55rem .85rem;border-bottom:1px solid #c9dce8;
}
.ctfe-diagram-tools p {margin:0!important;font-size:1rem!important;line-height:1.4!important;font-weight:650}
.ctfe-diagram-tools > div {display:flex;gap:.35rem;flex-wrap:wrap}
.ctfe-diagram-tools button[disabled] {opacity:.5;cursor:default}
body #mainContent .ctfe-reading-prose .ctfe-diagram-help {
 margin:0;padding:.42rem .85rem;font-size:.95rem;line-height:1.45;background:#f0f7fb;
}
.ctfe-diagram-scroll {box-sizing:border-box;overflow:auto;max-height:72vh;max-height:72dvh;padding:.6rem .75rem;overscroll-behavior:contain}
.ctfe-diagram-stage {box-sizing:border-box;width:var(--ctfe-diagram-width,100%);min-width:100%}
body #mainContent .ctfe-reading-prose .ctfe-diagram-stage > :is(.ctfe-diagram-host,svg),
body #mainContent .ctfe-reading-prose .ctfe-diagram-stage > [data-reading-visual] > .ctfe-diagram-host {
 margin:0!important;width:100%!important;max-width:none!important;height:auto;box-sizing:border-box;
}
body #mainContent .ctfe-reading-prose .ctfe-diagram-stage .ctfe-diagram-open {display:none}
body #mainContent .ctfe-reading-prose .ctfe-diagram-stage .ctfe-diagram-table {overflow:visible}
@media(max-width:600px) {
 body #mainContent .ctfe-reading-prose .ctfe-diagram-host:is(.reading-visual,.ctfe-reading-photo,.ctfe-diagram-table) {
 width:calc(100% + 16px);max-width:none;margin-inline:-8px;box-sizing:border-box;
 }
 body #mainContent .ctfe-reading-prose .ctfe-diagram-host.reading-visual {padding:10px 8px}
 body #mainContent .ctfe-reading-prose .ctfe-diagram-host > figcaption,.ctfe-diagram-host > .ctfe-diagram-open {margin-inline-start:7px}
 .ctfe-diagram-tools {padding:.45rem .55rem}
 .ctfe-diagram-scroll {padding:.45rem .35rem}
}
CTFE_DIAGRAM_CSS
cat > site/ctfe-reading-diagrams.js <<'CTFE_DIAGRAM_JS'
(() => {
 'use strict';
 const proseSelector = '#mainContent .ctfe-reading-prose';
 const done = new WeakSet();
 const dict = () => document.documentElement.lang.toLowerCase().startsWith('ja')
   ? ['図を拡大','図表を拡大','拡大表示','縮小','拡大','閉じる','指で上下左右に動かせます。']
   : ['放大圖片','放大圖表','放大檢視','縮小','放大','關閉','可上下左右滑動查看。'];
 function button(text, css) {
   const b = document.createElement('button'); b.type = 'button';
   b.textContent = text; if (css) b.className = css; return b;
 }
 function expand(host, trigger, imageLike) {
   if (document.querySelector('.ctfe-diagram-dialog[open]')) return;
   const lang = dict();
   const prose = host.closest(proseSelector);
   if (!prose || !host.isConnected) return;
   const dialog = document.createElement('dialog');
   if (typeof dialog.showModal !== 'function') return;
   dialog.className = 'ctfe-diagram-dialog';
   dialog.setAttribute('aria-label', lang[2]);
   const bar = document.createElement('div'); bar.className = 'ctfe-diagram-tools';
   const label = document.createElement('p'); label.textContent = lang[2];
   const controls = document.createElement('div');
   const smaller = button('−'), larger = button('＋'), close = button(lang[5]);
   smaller.setAttribute('aria-label', lang[3]); larger.setAttribute('aria-label', lang[4]);
   controls.append(smaller, larger, close); bar.append(label, controls);
   const help = document.createElement('p');
   help.className = 'ctfe-diagram-help'; help.textContent = lang[6];
   const scroll = document.createElement('div'); scroll.className = 'ctfe-diagram-scroll';
   scroll.tabIndex = 0; scroll.setAttribute('aria-label', lang[2]);
   const stage = document.createElement('div'); stage.className = 'ctfe-diagram-stage';
   const visual = host.closest('[data-reading-visual]');
   const content = visual && visual.closest(proseSelector) === prose ? visual : host;
   const anchor = document.createComment('diagram position');
   content.before(anchor);
   scroll.append(stage); dialog.append(bar, help, scroll); prose.append(dialog);
   stage.append(content);
   let width;
   const apply = () => {
     const base = Math.max(240, scroll.clientWidth - 24);
     if (width === undefined) width = imageLike ? Math.max(680, Math.round(base)) : Math.max(380, Math.round(base));
     const min = Math.round(base);
     const max = 1800;
     width = Math.max(min, Math.min(width, max));
     stage.style.setProperty('--ctfe-diagram-width', width + 'px');
     smaller.disabled = width <= min + 1;
     larger.disabled = width >= max;
   };
   smaller.onclick = () => { width = Math.round(width / 1.25); apply(); };
   larger.onclick = () => { width = Math.round(width * 1.25); apply(); };
   close.onclick = () => dialog.close();
   dialog.addEventListener('close', () => {
     if (anchor.isConnected) anchor.replaceWith(content);
     dialog.remove();
     if (trigger.isConnected) trigger.focus({preventScroll:true});
   }, {once:true});
   dialog.showModal(); apply(); close.focus();
 }
 function collect() {
   for (const prose of document.querySelectorAll(proseSelector)) {
     for (const f of prose.querySelectorAll('figure')) {
       if (f.closest('.ctfe-diagram-dialog') || (f.parentElement.closest('figure') && !f.classList.contains('reading-visual'))) continue;
       if (!f.classList.contains('reading-visual') && !f.querySelector('img,svg,canvas')) continue;
       add(f, !!f.querySelector('svg,canvas,img'));
     }
     for (const v of prose.querySelectorAll(':scope > svg,:scope > img,:scope > canvas')) if (!v.closest('.ctfe-diagram-host,.ctfe-diagram-dialog')) add(v, true);
     for (const t of prose.querySelectorAll('table')) {
       if (t.closest('.ctfe-diagram-host,.ctfe-diagram-dialog')) continue;
       let wrapper = t.parentElement;
       if (!wrapper.matches('.asahi6-table,.reading-table,.table-scroll')) {
         wrapper = document.createElement('div'); t.before(wrapper); wrapper.append(t);
       }
       wrapper.classList.add('ctfe-diagram-table'); add(wrapper, false);
     }
   }
 }
 function add(host, imageLike) {
   if (done.has(host)) return;
   done.add(host);
   host.classList.add('ctfe-diagram-host');
   const trigger = button(dict()[imageLike ? 0 : 1], 'ctfe-diagram-open');
   const standalone = /^(svg|img|canvas)$/i.test(host.tagName);
   if (standalone) host.after(trigger); else host.append(trigger);
   trigger.onclick = () => expand(host, trigger, imageLike);
   const preview = standalone && host.matches('img') ? host : host.querySelector(':scope > img');
   if (preview && !preview.closest('a')) {
     preview.dataset.diagramTap = '';
     preview.addEventListener('click', () => {
       if (!host.closest('.ctfe-diagram-dialog')) expand(host, trigger, imageLike);
     });
   }
 }
 let queued = false;
 function schedule() {
   if (queued) return;
   queued = true;
   requestAnimationFrame(() => { queued = false; collect(); });
 }
 function start() {
   collect();
   const main = document.querySelector('#mainContent');
   if (main) new MutationObserver(records => {
     if (records.some(r => [...r.addedNodes].some(n => n.nodeType === 1 && !n.closest('.ctfe-diagram-dialog')))) schedule();
   }).observe(main,{childList:true,subtree:true});
 }
 if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded',start,{once:true}); else start();
})();
CTFE_DIAGRAM_JS
python3 <<'CTFE_DIAGRAM_PATCH'
from pathlib import Path
root=Path('site')
links='<link rel="stylesheet" href="/ctfe-reading-diagrams.css?v=1"><script defer src="/ctfe-reading-diagrams.js?v=1"></script>'
count=[]
known=['koloko','shangxiang','tomson','impj','creo','asahi-hicook','upsc-taipei','classics']
for p in sorted((root/'readings').rglob('*.html')):
 s=p.read_text()
 if 'data-reading-page=' not in s: continue
 assert s.count('</head>')==1 and 'ctfe-reading-diagrams' not in s,p
 p.write_text(s.replace('</head>',links+'</head>',1))
 count.append(p.relative_to(root).as_posix())
assert {f'readings/{k}/index.html' for k in known if k!='classics'}.issubset(count),count
print('Story pages using shared figure tools:', ', '.join(count))
CTFE_DIAGRAM_PATCH
node --check site/ctfe-reading-diagrams.js
