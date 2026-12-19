"""Generate the editable CV from Jekyll output and the original Word styles."""
from pathlib import Path
from copy import deepcopy
import datetime, json, re
import yaml
from lxml import html
from docx import Document
from docx.shared import Pt, RGBColor
from docx.text.paragraph import Paragraph
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.opc.constants import RELATIONSHIP_TYPE as RT

root=Path(__file__).resolve().parent
site=root.parent/'_site'
def page(slug):
    return html.fromstring((site/slug/'index.html').read_text())
def txt(n):
    return ' '.join(n.text_content().split())
def dates(s):
    return re.sub(r'\s+-\s+', '–', s.replace(' - :','–present:')).strip()
def date(s):
    return datetime.datetime.strptime(s,'%Y-%m').strftime('%B %Y') if '-' in s else s
home=page('')
profile=yaml.safe_load((root.parent/'_pages/about.md').read_text().split('---',2)[1])['profile']
history=json.loads((root/'history.json').read_text())
projects=yaml.safe_load((root.parent/'_data/projects.yml').read_text())
doc=Document(root/'template.docx')
heading,body=doc.paragraphs[2:4]
for p in (heading,body):p._p.getparent().remove(p._p)
doc.core_properties.title='George Parisis | Curriculum Vitae'
doc.core_properties.author='George Parisis'
def run(p,s,b=False,i=False,size=10):
    r=p.add_run(s)
    r.font.name='Arial'
    r.font.size=Pt(size)
    r.bold=b
    r.italic=i
    return r
def href(p,s,url):
    if not url.startswith(('https://','http://','mailto:')):raise ValueError(url)
    link=OxmlElement('w:hyperlink')
    link.set(qn('r:id'),p.part.relate_to(url,RT.HYPERLINK,is_external=True))
    r=run(p,s)
    r.underline=True
    r.font.color.rgb=RGBColor.from_string('16456B')
    link.append(r._r)
    p._p.append(link)
def para(s='',head=False,sub=False,br=False,keep=True):
    node=deepcopy((heading if head else body)._p)
    doc._element.body.insert(-1,node)
    p=Paragraph(node,doc)
    f=p.paragraph_format
    f.keep_together=keep
    f.keep_with_next=head or sub
    f.page_break_before=br
    f.space_before=Pt(10 if head and not br else 4 if sub else 0)
    f.space_after=Pt(6)
    if s:run(p,s,head or sub,False,11 if head else 10)
    return p
def title(s,br=False):return para(s,head=True,br=br)
def row(label,content):
    p=para()
    run(p,label+': ',True)
    run(p,content)
    return p
table=doc.tables[0]
for i,s in enumerate(['',profile['role']+'\n'+profile['position'],profile['institution'],profile['office']+', '+profile['institution'],profile['postcode']]):
    if i:
        cell=table.cell(i,1).paragraphs[0]
        cell.alignment=0
        run(cell,s,True)
email=home.xpath('//a[@aria-label="Email"]/@href')[0]
from urllib.parse import unquote
website=home.xpath('//link[@rel="canonical"]/@href')[0]
p=para()
href(p,unquote(email)[7:],email)
run(p,'   |   ')
href(p,website.split('//')[1].strip('/'),website)
run(p,'   |   ')
href(p,'ORCID',home.xpath('//a[@aria-label="ORCID"]/@href')[0])
title('Education')
for line in history['education']:para(dates(line))
title('Employment')
for line in history['employment']:para(dates(line))
for group,name in [('lead','Research Projects (as Principal Investigator or Co-Principal Investigator)'),('associate','Research Projects (as Research Associate)'),('consultancy','Consultancy Projects')]:
    title(name)
    group_projects=[x for x in projects if x['group']==group]
    for x in sorted(group_projects,key=lambda v:v.get('end') or '9999',reverse=True):
        k=x['id']
        a,b=x['start'],x.get('end') or 'present'
        precise=history['dates'].get(k)
        if precise:
            if precise[0].startswith(a):a=precise[0]
            if precise[1].startswith(b):b=precise[1]
        when=date(a)+(' – '+date(b) if a!=b else '')
        p=para()
        run(p,when+': '+x['title'],True)
        run(p,' ('+x['funder']+')')
        if x.get('amount'):run(p,', '+x['amount']).underline=True
        run(p,'.')
        if x.get('role'):run(p,' '+x['role']+'.',i=True)
        if x.get('summary') and k!='pened':run(p,' '+x['summary'])
        if k in history['project_details']:run(p,' '+history['project_details'][k])
title('Publications',True)
papers=page('publications').find_class('paper-entry')
written=[]
for kind,name in [('article','Journal Papers'),('inproceedings','Conference Papers'),('workshop','Workshop Papers, Posters and Demonstrations'),('misc','Preprints')]:
    group=[n for n in papers if n.get('data-kind')==kind]
    if not group:continue
    para(name,sub=True)
    for n in group:
        label=n.get('data-label')
        written.append(label)
        p=para()
        p.alignment=0
        p.paragraph_format.space_after=Pt(8)
        entry=n.find_class('paper-tools')[0]
        bib=txt(entry.xpath('.//pre')[0])
        fields=dict(re.findall(r'(doi|url) = [{]([^}]+)[}]',bib))
        raw=n.text.lstrip()
        assert raw.startswith('['+label+']'),label
        href(p,'['+label+']',website.rstrip('/')+entry.xpath('.//a[starts-with(@aria-label,"Details for")]/@href')[0])
        run(p,raw[len(label)+2:])
        for tag in n:
            if tag==entry:break
            if tag.tag=='em' and kind=='misc' and fields.get('url'):href(p,txt(tag),fields['url'])
            elif tag.tag=='em':run(p,txt(tag),i=True)
            elif tag.tag=='a' and re.fullmatch(r'\d+(?:\.\d+)?%',txt(tag)):run(p,txt(tag))
            elif tag.tag=='a':href(p,txt(tag),tag.get('href'))
            else:raise ValueError(tag.tag)
            run(p,(tag.tail or '').replace('\n','').rstrip('\r'))
        if 'doi' in fields:href(p,' doi:'+fields['doi'],'https://doi.org/'+fields['doi'])
assert len(set(written))==len(papers)>0
sup=page('supervisions')
for ident,name in [('research-associates','Research Associates'),('phd-students','PhD Student Supervisions')]:
    title(name,ident=='research-associates')
    block=sup.get_element_by_id(ident).getnext()
    lines=[]
    while block is not None and block.tag=='p':
        # Omit web-only PDF labels while retaining punctuation and co-supervisors.
        for link in block.find_class('thesis-pdf'):
            link.drop_tree()
        for br in block.xpath('.//br'):br.tail='|'+(br.tail or '')
        lines.extend(s.strip() for s in txt(block).replace(' .', '.').split('|') if s.strip())
        block=block.getnext()
    assert lines
    for s in lines:
        year,rest=dates(s).split(': ',1)
        person,topic=rest.split(', ',1)
        row(year+' · '+person,topic)
title('Research Collaborations')
para(history['collaborations'],keep=False)
title('Teaching',True)
for h in page('teaching').xpath('//article//h3'):
    institution=txt(h)
    for li in h.getnext().getnext().xpath('./li'):
        module=txt(li.xpath('./header/b')[0])
        when=txt(li.xpath('./header/span')[0])
        codes=[k for k in history['teaching'] if k in module]
        for code in codes or ['']:
            m=module.split(' (')[0].replace(' '+code,'') if code else module
            p=row(when,m+(' ('+code+')' if code else '')+', '+txt(h.getnext())+', '+institution+'.')
            p.alignment=0
            if code:
                for line in history['teaching'][code]:
                    run(p,'\n'+line,size=9.5)
            elif li.find('p') is not None:run(p,' '+txt(li.find('p'))+'.')
para(dates('\n'.join(history['student_projects']))).alignment=0
service=page('service')
sections={txt(h):h.getnext().xpath('./li') for h in service.xpath('//article//h2')}
title('Leadership and University Service')
roles=[]
for n in home.xpath('//ol[@class="iv-career"]/li'):
    div=n.find('div')
    job=txt(div.find('strong')) if div.find('strong') is not None else div.text.strip()
    roles.append((txt(n.find('span')),job+', '+txt(div.find('small'))))
def appointment(li):
    return txt(li.find('span')).strip('· '),li.text.strip()+', '+txt(li.find('small'))
roles.extend(appointment(li) for li in sections['University service'])
for when,role in sorted(roles,key=lambda r:r[0],reverse=True):row(when,role+'.')
title('Memberships, Networks and Professional Service',True)
para(history['membership'])
for li in sections['Advisory roles']:
    when,role=appointment(li)
    row(when,role+'.')
para('Grant reviewing',sub=True)
for li in sections['Grant reviewing']:para(txt(li)+'.')
para('Conference service',sub=True)
for li in sections['Conference service']:
    for small in li.xpath('./small'):small.drop_tree()
    for br in li.xpath('./br'):br.tail='|'+(br.tail or '')
    name,*roles=txt(li).split('|')
    row(name,'. '.join(roles)+'.')
para('Journal and magazine reviewing',sub=True)
journals=[txt(li) for li in sections['Journal and magazine reviewing']]
para(', '.join(journals[:-1])+' and '+journals[-1]+'.')
title('Prizes, Awards and Other Honours')
for n in page('service').find_class('review-note'):para('IEEE INFOCOM '+txt(n)+'.')
for s in history['awards']:para(s)
assert len(roles)>0 and len(projects)>0
doc.save(root/'George-Parisis-CV.docx')
print(len(written),'publications,',len(projects),'projects')
