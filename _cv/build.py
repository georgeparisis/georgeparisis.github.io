"""Generate the editable CV from shared data and the original Word styles."""
from pathlib import Path
from copy import deepcopy
import datetime, json, re
import sys
from docx import Document
from docx.shared import Pt, RGBColor
from docx.text.paragraph import Paragraph
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.opc.constants import RELATIONSHIP_TYPE as RT

root=Path(__file__).resolve().parent
data=json.load(sys.stdin)
profile=data['profile']
history=data['cv']
projects=data['projects']
def dates(s):
    return re.sub(r'\s+-\s+', '–', s.replace(' - :','–present:')).strip()
def date(s):
    return datetime.datetime.strptime(s,'%Y-%m').strftime('%B %Y') if '-' in s else s
doc=Document(root/'template.docx')
if doc.paragraphs[0].text != profile['name']:
    doc.paragraphs[0].text=profile['name']
heading,body=doc.paragraphs[2:4]
for p in (heading,body):p._p.getparent().remove(p._p)
doc.core_properties.title=profile['name']+' | Curriculum Vitae'
doc.core_properties.author=profile['name']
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
email='mailto:'+profile['email']
website=data['url'].rstrip('/')+'/'
p=para()
href(p,profile["email"],email)
run(p,'   |   ')
href(p,website.split('//')[1].strip('/'),website)
run(p,'   |   ')
href(p,'ORCID','https://orcid.org/'+profile['orcid_id'])
title('Education')
for line in profile['education']:para(dates(line))
title('Employment')
for role in profile['appointments']:
    para(role['period']+': '+', '.join(role[k] for k in ('title','unit','institution') if role.get(k))+'.')
for category in data['project_settings']['categories']:
    group_projects=[x for x in projects if x['group']==category['id'] and x.get('cv',True)]
    if not group_projects:continue
    title(category['cv_heading'])
    for x in sorted(group_projects,key=lambda v:v.get('end') or '9999',reverse=True):
        a,b=x['start'],x.get('end') or ('TBC' if x['phase']=='upcoming' else 'present')
        precise=x.get('cv_dates')
        if precise:
            if precise[0].startswith(a):a=precise[0]
            if precise[1].startswith(b):b=precise[1]
        when=date(a)+(' – '+date(b) if a!=b else '')
        p=para()
        run(p,when+': '+x['title'],True)
        run(p,' ('+x['funder']+')')
        if x.get('amount') and x.get('cv_amount',True):run(p,', '+x['amount']).underline=True
        run(p,'.')
        if x.get('role'):run(p,' '+x['role']+'.',i=True)
        if x.get('summary') and x.get('cv_summary',True):run(p,' '+x['summary'])
        if x.get('cv_project_details'):run(p,' '+x['cv_project_details'])
title('Publications',True)
papers=[p for p in data['papers'] if p['type']!='misc']
written=[]
for kind,name in [('article','Journal Papers'),('conference','Conference Papers'),('workshop','Workshop Papers, Posters and Demonstrations')]:
    group=[x for x in papers if (x['type'] if x['type']=='article' else x['category'])==kind]
    if not group:continue
    para(name,sub=True)
    for x in sorted(group,key=lambda x:(int(x['year']),int(x['key'][1:])),reverse=True):
        label=x['key']
        written.append(label)
        p=para()
        p.alignment=0
        p.paragraph_format.space_after=Pt(8)
        href(p,'['+label+']',website+'publications/'+label+'/')
        run(p,' '+x['byline']+', “'+x["title"].replace("--","–")+"”, ")
        if kind=='article':
            run(p,x['journal'],i=True)
            run(p,x['venue'].removeprefix(x['journal']))
        else:
            run(p,'presented at ' if x.get('presentation')=='Presentation' else 'in Proc. of ')
            run(p,x['venue'],i=True)
            if x.get('presentation') not in (None,'Presentation'):run(p,' ('+x['presentation']+')')
        run(p,', '+x['year']+(' (Accepted)' if x.get('status')=='accepted' else '')+'.')
        if x.get('note'):run(p,' ('+x['note']+')',i=True)
        if x.get('rate'):run(p,' ('+('Full-paper acceptance rate' if x.get('ratetrack')=='full' else 'Acceptance rate')+' '+x['rate']+'%)')
        if x.get('doi'):href(p,' doi:'+x['doi'],'https://doi.org/'+x['doi'])
assert len(set(written))==len(papers)>0
for i,group in enumerate(data['cv_supervisions']):
    title(group.get('cv_heading',group['heading']),i==0)
    for x in group['items']:
        affiliation=', '+x['institution'] if x.get('institution') else ''
        row(x['period']+' · '+x['name']+affiliation,x['cv_topic']+'.')
title('Research Collaborations')
para(history['collaborations'],keep=False)
title('Teaching',True)
def teaching_projects():
    para(dates('\n'.join(history['student_projects']))).alignment=0
projects_written=False
for group in data.get('cv_teaching_groups', data['teaching_groups']):
    if group.get('custom'):
        if not projects_written:
            teaching_projects()
            projects_written=True
        para(group['title'],sub=True)
    for school in group['schools']:
        for m in school:
            for code in m.get('codes') or ['']:
                p=row(m['period'],m['title']+(' ('+code+')' if code else '')+', '+m['unit']+', '+m['institution']+'.')
                p.alignment=0
                notes=m.get('cv_notes',{}).get(code,[])
                for line in notes:run(p,'\n'+line,size=9.5)
                if not notes and m.get('description'):run(p,' '+m['description'].rstrip('.')+'.')
if not projects_written:
    teaching_projects()
sections=[section for section in data['service_sections'] if section.get('cv',True)]
def grouped(name):
    return [item for section in sections if section.get('cv_group')==name for item in section['items']]
def appointment(x):row(x['period'],x.get('role',x.get('title'))+', '+x['organisation']+'.')
title('Leadership and University Service')
roles=profile['leadership']+grouped('leadership')
def role_dates(x):
    start=x.get('sort_start',str(x['start'])+'-01')
    return start,str(x.get('end') or '9999-12')
for x in sorted(roles,key=role_dates,reverse=True):appointment(x)
title('Memberships, Networks and Professional Service',True)
para(history['membership'])
for x in grouped('memberships'):appointment(x)
honours=[]
for section in sections:
    if section.get('cv_group'):
        continue
    para(section['heading'],sub=True)
    items=section['items']
    kind=section['type']
    if kind=='list':
        for item in items:para(item.rstrip('.')+'.')
    elif kind=='appointments':
        for item in items:appointment(item)
    elif kind=='venues':
        para((', '.join(items[:-1])+' and ' if len(items)>1 else '')+items[-1].rstrip('.')+'.')
    elif kind=='conferences':
        for c in items:
            row(c['name'],'. '.join(x['role']+' · '+x['period'] for x in c['roles'])+'.')
            if c.get('honour'):honours.append(c['name']+' '+c['honour']+'.')
title('Prizes, Awards and Other Honours')
for honour in honours:para(honour)
for s in history['awards']:para(s)
assert len(roles)>0 and len(projects)>0
doc.save(root/'George-Parisis-CV.docx')
print(len(written),'publications,',len(projects),'projects')
