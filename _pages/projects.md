---
layout: default
title: projects
permalink: /projects/
nav: true
---
<style>
.gp-projects nav{display:flex;gap:8px 24px;flex-wrap:wrap;font-weight:550;font-size:14px}
.gp-projects nav span{font-weight:400;margin-left:4px}
.gp-projects section{margin-top:38px;scroll-margin-top:16px}
.gp-projects h2{font-size:29px;margin-bottom:12px}
.gp-projects article{display:grid;grid-template-columns:180px 1fr;gap:30px;padding:24px 0;border-top:1px solid var(--rule);scroll-margin-top:12px}
.gp-projects article:first-of-type{border-color:#ba923e}
.gp-projects .facts{font-size:14px;line-height:1.55;color:var(--muted,#655938)}
.gp-projects .dates{display:block;color:var(--link);font-weight:600;margin-bottom:7px}
.gp-projects .award{display:block;color:var(--ink);font-weight:600;margin-top:3px}
.gp-projects h3{font:600 18px/1.4 Inter,Arial,sans-serif;letter-spacing:-.018em;margin:0}
.gp-projects p{font-size:15px;line-height:1.65;margin:8px 0 0;text-align:left}
.gp-projects details,.gp-projects .record{font-size:14px;margin-top:10px;line-height:1.55}
.gp-projects summary{font-weight:550}
.gp-projects .bibliography{list-style:none;margin:4px 0 0;padding:0 0 0 15px;border-left:2px solid var(--rule)}
.gp-projects li{padding:5px 0}
@media(max-width:720px){
.gp-projects article{grid-template-columns:1fr;gap:9px;padding:19px 0}
.gp-projects .facts{display:flex;flex-wrap:wrap;gap:3px 12px;font-size:13px}
.gp-projects .facts span{margin:0}
.gp-projects h3{font-size:17px}
.gp-projects h2{font-size:25px}
.gp-projects nav{gap:8px 16px}
}
</style>
{% assign now = site.time | date: '%Y-%m' %}
{% assign current = '' | split: ',' %}
{% assign past = '' | split: ',' %}
{% assign ordered = site.data.projects | sort: 'start' | reverse %}
{% for project in ordered %}
  {% assign last = project.end | default: '9999-12' %}
  {% if last.size == 4 %}{% assign last = last | append: '-12' %}{% endif %}
  {% if last >= now %}{% assign current = current | push: project %}{% else %}{% assign past = past | push: project %}{% endif %}
{% endfor %}
{% assign past = past | sort: 'end' | reverse %}
{% assign categories = 'current,lead,associate,consultancy' | split: ',' %}
{% capture panels %}
{% for group in categories %}
  {% assign items = past | where: 'group', group %}
  {% case group %}
  {% when 'current' %}{% assign items = current %}{% assign heading = 'Ongoing projects' %}{% assign label = 'Ongoing' %}{% assign anchor = 'ongoing' %}
  {% when 'lead' %}{% assign heading = 'Completed research as PI or Co-PI' %}{% assign label = 'PI or Co-PI' %}{% assign anchor = 'research-projects-as-pi-or-co-pi' %}
  {% when 'associate' %}{% assign heading = 'Completed research as Research Associate' %}{% assign label = 'Research Associate' %}{% assign anchor = 'research-projects-as-research-associate' %}
  {% when 'consultancy' %}{% assign heading = 'Consultancy projects' %}{% assign label = 'Consultancy' %}{% assign anchor = 'consultancy-projects' %}
  {% endcase %}
  {% if items.size > 0 %}
  {% capture nav %}{{ nav }}<a href="#{{ anchor }}">{{ label }} <span>({{ items.size }})</span></a>{% endcapture %}
<section id="{{ anchor }}">
<h2>{{ heading }}</h2>
{% for p in items %}
{% assign start = p.start %}{% assign finish = p.end | default: 'present' %}
{% if start.size == 7 %}{% assign start = start | append: '-01' | date: '%b %Y' %}{% endif %}
{% if finish.size == 7 %}{% assign finish = finish | append: '-01' | date: '%b %Y' %}{% endif %}
<article id="{{ p.id }}">
<div class="facts">
<span class="dates">{{ start }}{% if finish != start %} – {{ finish }}{% endif %}</span>
<span>{{ p.funder | escape }}</span>
{% if p.amount %}<span class="award">{{ p.amount }}</span>{% endif %}
{% if p.role %}<span>{{ p.role }}</span>{% elsif group == 'current' %}<span>{% if p.group == 'lead' %}PI or Co-PI{% elsif p.group == 'associate' %}Research Associate{% else %}Consultancy{% endif %}</span>{% endif %}
</div>
<div>
<h3>{{ p.title | escape }}</h3>
{% if p.summary %}<p>{{ p.summary | escape }}</p>{% endif %}
{% if p.url %}<div class="record"><a href="{{ p.url | escape }}" target="_blank" rel="noopener noreferrer">Project record ↗</a></div>{% endif %}
{% if p.papers %}
<details><summary>Related publications ({{ p.papers.size }})</summary>
{% capture filter %}{% for k in p.papers %}@*[key={{ k }}]{% unless forloop.last %} || {% endunless %}{% endfor %}{% endcapture %}
{% bibliography --template project-paper --query {{filter}} %}
</details>
{% endif %}
</div>
</article>
{% endfor %}
</section>
{% endif %}
{% endfor %}
{% endcapture %}
<div class="gp-projects">
<h1>Projects</h1>
<nav aria-label="Project sections">{{ nav }}</nav>
{{ panels }}
</div>
