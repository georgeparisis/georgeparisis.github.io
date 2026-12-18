---
layout: page
permalink: /publications/
title: publications
description:
areas:
  AI-driven networking: [P2, P3, J15, C45, C40, C39, C34, C30]
  Transport and congestion control: [P2, P3, J14, J11, C45, C44, C42, C40, C38, C27, C24, C19, C17, C16, C15]
  Satellite networks: [P2, C44, C42, C38, C31]
  Simulation and emulation: [J15, C44, C31, C27, C16]
  Observability and diagnosis: [C43, P4, P1, J16, J12, J7, C41, C39, C37, C36, C35, C34, C33, C32, C30, C25, C23, C21, C2]
  Graphs and complex systems: [P4, P1, J12, J10, J8, J7, C43, C41, C37, C35, C32, C25, C21]
  In-vehicle networks: [J16, C39, C36, C34, C33, C30, C22]
  Traffic analysis: [J13, C26, C23, C17]
  SDN: [C39, C29, C28, C22, C9]
  Network verification: [C29, C28]
  Information-centric networking: [J4, J3, J2, C18, C13, C12, C11, C10, C9, C8, C5]
  Mobile and opportunistic networks: [J9, J6, J1, C20, C7, C1]
  Storage and content delivery: [J6, J5, C18, C15, C14, C13, C10, C6, C4, C3]
nav: true
---

<style>
@import url("https://cdn.jsdelivr.net/gh/jpswalsh/academicons@1/css/academicons.min.css");
.paper-list .paper-tools a,.paper-list .paper-tools summary{white-space:nowrap}
.paper-list .paper-tools .ai,.paper-list .paper-tools svg{display:inline-block;color:inherit;width:1.1em;height:1.1em;vertical-align:-.16em;margin-right:.24em}
.paper-list .paper-tools .ai{font-size:1.1em;line-height:1;width:auto;height:auto;vertical-align:-.09em}
.paper-list .paper-tools summary:focus-visible{outline:2px solid currentColor;outline-offset:2px}
.paper-list ol,.paper-list ul{list-style:none;padding:0;margin:0}
.paper-list li{margin:0;padding:0}
.paper-list .paper-entry{margin:0 0 .62rem;scroll-margin-top:6rem}
.paper-list .paper-tools{font-size:.86em}
.paper-list details,.paper-list summary{display:inline}
.paper-list summary{cursor:pointer;text-decoration:underline}
.paper-list summary::-webkit-details-marker{display:none}
.paper-list pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:.93em;margin:.4rem 0}
@media print{.paper-list .paper-tools{display:none}}
</style>

<style>
#pf[hidden],.paper-list [hidden],.paper-list[hidden],.post h4[hidden],#empty-papers[hidden]{display:none!important}
#pf{border-block:1px solid var(--rule);padding:18px 0 12px;margin:20px 0 30px}
#pf .toggle{display:none}
#pf .query{position:relative}
#pf svg{position:absolute;left:15px;top:14px;color:var(--link)}
#pf input[type=search],#pf select{display:block;width:100%;font:inherit;font-size:14px;color:var(--ink);background-color:#fffef9;border:1px solid #d8cdb1;border-radius:6px;padding:0 10px;min-height:42px}
#pf input[type=search]{padding-left:44px;font-size:16px;min-height:48px}
#pf .options{display:grid;grid-template-columns:1.6fr 2fr 1.5fr 1fr 1fr;gap:12px;margin:12px 0 16px}
#pf .with-rate{grid-column:1/-1;display:flex;gap:9px;align-items:center;cursor:pointer;font-size:14px;font-weight:400;min-height:28px;width:fit-content}
#pf .with-rate input{margin:0;width:17px;height:17px;accent-color:var(--link);cursor:pointer}
#pf .with-rate input:focus-visible{outline:2px solid var(--link);outline-offset:3px}
#pf label{font-weight:550;font-size:13px;min-width:0;display:block;margin:0}
#pf select{font-weight:400;margin-top:4px}
#pf .status{display:flex;justify-content:space-between;gap:12px;flex-wrap:wrap;align-items:center;font-size:14px;color:#63573e}
#pf button,.bib-copy{background:none;border:none;color:var(--link);font:inherit;font-weight:550;padding:4px;cursor:pointer}
#pf button:hover,.bib-copy:hover{text-decoration:underline}
#pf button:disabled{color:#756d59;cursor:default;text-decoration:none}
.paper-list pre{overflow-wrap:anywhere}
.paper-entry{overflow-wrap:anywhere}
@media(max-width:850px){
#pf .toggle{display:block;padding:8px 0;font-size:14px}
#pf .toggle::after{content:" +"}
#pf .toggle[aria-expanded=true]::after{content:" −"}
#pf .toggle[aria-expanded=false] + .options{display:none}
#pf .options{grid-template-columns:repeat(2,minmax(0,1fr));gap:10px}
#pf .area{grid-column:1/-1;grid-row:1}
#pf select{font-size:16px}
#pf button{margin-left:auto}
}
@media print{#pf,.bib-copy{display:none!important}}
</style>

<form id="pf" role="search" aria-label="Filter publications" hidden>
<div class="query">
<svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="10" cy="10" r="7"/><path d="M15 15L22 22"/></svg>
<input type="search" name="q" aria-label="Search by title, author, venue, year, DOI or paper ID" placeholder="Search titles, authors, venues…" autocomplete="off">
</div>
<button type="button" class="toggle" aria-controls="pf-fields" aria-expanded="false">Filters</button>
<div id="pf-fields" class="options">
<label>Type<select name="kind"><option value="">All types</option><option value="article">Journal</option><option value="inproceedings">Conference</option><option value="workshop">Workshop / poster / demo</option><option value="misc">Preprint</option></select></label>
<label class="area">Research area<select name="area"><option value="">All areas</option></select></label>
<label>Resource<select name="resource"><option value="">All resources</option><option value="text">PDF or preprint</option><option value="code">Code</option><option value="data">Data or archive</option></select></label>
<label>From<select name="from"><option value="">Any year</option></select></label>
<label>To<select name="to"><option value="">Any year</option></select></label>
<label class="with-rate"><input type="checkbox" name="rate" value="1">With acceptance rate</label>
</div>
<div class="status"><span role="status" aria-live="polite"></span><button type="reset">Clear filters</button></div>
</form>
<p id="empty-papers" hidden>No publications match. Try fewer keywords or clear the filters.</p>

<h4 id="preprints">Preprints</h4>

<div class="paper-list">
{% bibliography --template publication --query @misc[category=preprint] %}
</div>

<h4 id="journal-papers">Journal papers</h4>

<div class="paper-list">
{% bibliography --template publication --query @article %}
</div>

<h4 id="conference-and-workshop-papers">Conference Papers</h4>

<div class="paper-list">
{% bibliography --template publication --query @inproceedings[category!=workshop] %}
</div>

<h4 id="workshop-papers">Workshop Papers, Posters and Demos</h4>

<div class="paper-list">
{% bibliography --template publication --query @inproceedings[category=workshop] %}
</div>

<script>
(() => {
  const form = document.getElementById('pf');
  const fields = form.elements;
  const empty = document.getElementById('empty-papers');
  const status = form.querySelector('[role=status]');
  const clean = s => s.normalize('NFKD').replace(/[\u0300-\u036f]/g,'').toLowerCase().replace(/[^a-z0-9]+/g,' ').trim();
  const toggle = form.querySelector('.toggle');
  toggle.onclick = () => toggle.setAttribute('aria-expanded',toggle.getAttribute('aria-expanded')==='false');
  const groups = Array.from(document.querySelectorAll('.paper-list'));
  const papers = Array.from(document.querySelectorAll('.paper-entry'), el => {
    const d = el.dataset;
    const pre = el.querySelector('pre');
    const copy = document.createElement('button');
    copy.className = 'bib-copy';
    copy.type = 'button';
    copy.textContent = 'Copy BibTeX';
    copy.setAttribute('aria-live','polite');
    copy.onclick = async () => {
      try {
        await navigator.clipboard.writeText(pre.textContent.trim());
        copy.textContent = 'Copied';
      } catch {
        window.getSelection().selectAllChildren(pre);
        copy.textContent = 'Text selected — copy manually';
      }
      setTimeout(() => copy.textContent = 'Copy BibTeX', 2500);
    };
    pre.before(copy);
    const areas = d.areas.split(';').map(t=>t.trim()).filter(Boolean);
    const text = clean([el.innerText.split('BibTeX')[0],pre.textContent,areas.join(' ')].join(' '));
    return {el, row:el.closest('li'), d, text, areas, year:Number(d.year)};
  });
  const years = [...new Set(papers.map(p=>p.year))].sort((a,b)=>b-a);
  for (const y of years) for (const k of ['from','to']) fields[k].add(new Option(y,y));
  const transportTheme = 'AI-driven networking and data transport';
  const transportAreas = ['AI-driven networking', 'Transport and congestion control', 'Satellite networks'];
  const options = new Set(papers.flatMap(p=>p.areas));
  options.add(transportTheme);
  const areaNames = {'Observability and diagnosis':'Network observability and root cause analysis','Simulation and emulation':'Network simulation and digital twins'};
  const nameOf = a => areaNames[a] || a;
  for (const a of [...options].sort((a,b)=>nameOf(a).localeCompare(nameOf(b)))) fields.area.add(new Option(nameOf(a),a));
  function update() {
    const terms = clean(fields.q.value).split(' ');
    const params = new URLSearchParams(location.search);
    const s = {};
    for(const f of fields) {
      if(!f.name) continue;
      s[f.name] = f.type==='checkbox' && !f.checked ? '' : f.value;
      if(s[f.name]) params.set(f.name,s[f.name]); else params.delete(f.name);
    }
    const selectedAreas = s.area===transportTheme ? transportAreas : [s.area];
    let count=0;
    for(const p of papers) {
      const match = (!s.kind || p.d.kind===s.kind) && (!s.area || selectedAreas.some(area=>p.areas.includes(area)))
        && (!s.rate || !!p.d.rate)
        && (!s.resource || p.d.resources.split(' ').includes(s.resource))
        && (!s.from || p.year>=Number(s.from)) && (!s.to || p.year<=Number(s.to))
        && terms.every(t=>/^[cjpw]\d+$/.test(t) ? t===p.d.label.toLowerCase() : p.text.includes(t));
      p.row.hidden = !match;
      if(match) count++;
    }
    for(const g of groups) {
      g.hidden = !g.querySelector('li:not([hidden])');
      g.previousElementSibling.hidden = g.hidden;
    }
    empty.hidden = count>0;
    status.textContent = count+' of '+papers.length+' publications';
    const active = [s.kind,s.area,s.resource,s.rate,s.from,s.to].filter(Boolean).length;
    toggle.textContent = active ? 'Filters ('+active+')' : 'Filters';
    form.querySelector('button[type=reset]').disabled = !Object.values(s).some(Boolean);
    const url = new URL(location.href);
    url.search = params.toString();
    const target = document.getElementById(url.hash.slice(1));
    if(target && target.closest('[hidden]')) url.hash='';
    if(url.href!==location.href) history.replaceState(null,'',url);
  }
  const params = new URLSearchParams(location.search);
  for(const f of fields) {
    if(!f.name || !params.has(f.name)) continue;
    if(f.type==='checkbox') f.checked=params.get(f.name)===f.value;
    else f.value=params.get(f.name);
  }
  form.oninput = e => {
    const {from,to}=fields;
    if(from.value && to.value && from.value>to.value){
      if(e.target===from) to.value=from.value; else from.value=to.value;
    }
    update();
  };
  form.onsubmit = e => e.preventDefault();
  form.onreset = () => setTimeout(update,0);
  if(fields.rate.checked || ['kind','area','resource','from','to'].some(k=>fields[k].value)) toggle.setAttribute('aria-expanded','true');
  form.hidden=false;
  update();
})();
</script>
