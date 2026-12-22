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
  const themes = JSON.parse(document.getElementById('research-filters').textContent);
  const options = new Set(papers.flatMap(p=>p.areas));
  const groupsById = new Map(themes.map(t=>[t.id,new Set(t.papers)]));
  const labels=new Map(themes.map(t=>[t.id,t.title]));
  for (const t of themes) { options.delete(t.filter); options.add(t.id); }
  for (const a of [...options].sort((a,b)=>(labels.get(a)||a).localeCompare(labels.get(b)||b))) fields.area.add(new Option(labels.get(a)||a,a));
  function update() {
    const terms = clean(fields.q.value).split(' ');
    const params = new URLSearchParams(location.search);
    const s = {};
    for(const f of fields) {
      if(!f.name) continue;
      s[f.name] = f.type==='checkbox' && !f.checked ? '' : f.value;
      if(s[f.name]) params.set(f.name,s[f.name]); else params.delete(f.name);
    }
    const theme = groupsById.get(s.area);
    let count=0;
    for(const p of papers) {
      const match = (!s.kind || p.d.kind===s.kind) && (!s.area || (theme ? theme.has(p.d.label) : p.areas.includes(s.area)))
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
    else {
      const value=params.get(f.name);
      const match=f.name==='area' && themes.find(t=>[t.id,t.title,t.filter].includes(value));
      f.value=match ? match.id : value;
    }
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
