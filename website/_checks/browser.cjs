const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require('playwright-core');
const axe = require('axe-core');
(async () => {
  const root = path.resolve('_site');
  const origin = 'https://georgeparisis.github.io';
  const browser = await chromium.launch({executablePath:process.env.BROWSER_PATH || '/usr/bin/google-chrome',args:['--disable-gpu']});
  try {
    const page = await browser.newPage();
    // Serve only built files. Do not send analytics or follow third-party scripts.
    await page.route('**/*',route=>{
      const url = new URL(route.request().url());
      if(url.origin!==origin) return route.abort();
      let file = path.resolve(root,'.'+decodeURIComponent(url.pathname));
      if(!file.startsWith(root+path.sep) && file!==root) return route.abort();
      if(url.pathname.endsWith('/')) file=path.join(file,'index.html');
      return fs.existsSync(file)?route.fulfill({path:file}):route.abort();
    });
    // Skip only root-level Google verification files with matching content.
    function isGoogleVerification(file) {
      return /^google[0-9a-f]+\.html$/i.test(file) &&
        fs.readFileSync(path.join(root,file),'utf8').trim() ===
          'google-site-verification: ' + file;
    }
    const pages = fs.readdirSync(root,{recursive:true})
      .filter(file => file.endsWith('.html') && !isGoogleVerification(file));
    const issues=new Map();
    function note(rule,where,what) {
      if(!issues.has(rule)) issues.set(rule,{where:new Set(),what});
      issues.get(rule).where.add(where);
    }
    page.on('pageerror',error=>note('Script error',page.url(),error.message));
    page.on('response',response=>{
      if(response.status()>=400 && response.url().startsWith(origin+'/'))
        note('Missing asset',page.url(),response.url());
    });
    for(const file of pages) {
      const url='/'+file.replace(/index\.html$/,'');
      const redirect=fs.readFileSync(path.join(root,file),'utf8').match(/<meta http-equiv="refresh" content="0; url=(\/publications\/[JCW]\d+\/)">/);
      if(redirect){
        await page.goto(origin+url,{waitUntil:'commit'});
        await page.waitForURL(origin+redirect[1]);
        continue;
      }
      await page.goto(origin+url);
      if(url==='/'){
        await page.setViewportSize({width:390,height:900});
        const menu=page.locator('.iv-menu');
        await menu.click();
        if(await menu.getAttribute('aria-expanded')!=='true') note('Mobile menu',url,'Failed to open');
        await page.keyboard.press('Escape');
        if(await menu.getAttribute('aria-expanded')!=='false') note('Mobile menu',url,'Failed to close');
        await page.selectOption('#appearance','dark');
        if(await page.getAttribute('html','data-theme')!=='dark') note('Theme',url,'Dark theme failed');
        await page.selectOption('#appearance','auto');
        await page.setViewportSize({width:1440,height:900});
      }
      const problems=await page.evaluate(()=>{
        const bad=[];
        for(const a of document.links){
          if(/^https?:$/.test(a.protocol) && a.hostname!==location.hostname &&
             (a.target!=='_blank'||!a.relList.contains('noopener'))) bad.push(a.href);
        }
        return bad;
      });
      if(problems.length) note('External link behaviour',url,problems[0]);
      if(url==='/publications/'){
        const result=await page.evaluate(()=>{
          const search=document.querySelector('#pf input[type=search]');
          if(!search) return false;
          const shown=()=>Array.from(document.querySelectorAll('.paper-entry')).filter(p=>p.offsetHeight>0);
          const total=shown().length;
          const query=t=>{search.value=t; search.dispatchEvent(new Event('input',{bubbles:true}));};
          query('zzzznonexistentpublicationzzzz');
          const zero=shown().length===0;
          query('');
          return zero && total>0 && shown().length===total;
        });
        if(!result) note('Search regression',url,'Check search and clear results');
      }
      await page.addScriptTag({content:axe.source});
      const failures = await page.evaluate(async()=>{
        const result=await axe.run(document,{runOnly:{type:'tag',values:['wcag2a','wcag2aa','wcag21a','wcag21aa']},resultTypes:['violations']});
        return result.violations.map(v=>[v.id,v.help+' — '+v.nodes[0].target.join(' ')]);
      });
      for(const [rule,what] of failures) note(rule,url,what);
      for(const width of [390,1440]){
        await page.setViewportSize({width,height:900});
        if(await page.evaluate(()=>document.documentElement.scrollWidth>innerWidth+1))
          note('Horizontal overflow at '+width+'px',url,'Check layout');
      }
    }
    const safe = t=>String(t).replace(/[<>&\r\n]/g,' ');
    const lines=['','### Accessibility and layout','',pages.length+' pages scanned with axe-core '+axe.version+'. Local assets only. Manual review is still needed.',''];
    for(const [rule,{where,what}] of issues)
      lines.push('- '+safe(rule)+' ('+where.size+' pages, e.g. '+safe([...where][0])+'): '+safe(what));
    if(!issues.size) lines.push('No automated findings.');
    fs.appendFileSync(process.env.GITHUB_STEP_SUMMARY||'report.md',lines.join('\n')+'\n');
    console.log(lines.join('\n'));
    if(issues.size) throw Error('Accessibility or layout findings. See job summary.');
  } finally {await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
