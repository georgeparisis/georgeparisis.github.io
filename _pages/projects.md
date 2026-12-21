---
stylesheet: projects
layout: default
title: projects
permalink: /projects/
nav: true
---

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
  {% when 'lead' %}{% assign heading = 'Projects as PI or Co-PI' %}{% assign label = 'PI or Co-PI' %}{% assign anchor = 'research-projects-as-pi-or-co-pi' %}
  {% when 'associate' %}{% assign heading = 'Projects as Research Associate' %}{% assign label = 'Research Associate' %}{% assign anchor = 'research-projects-as-research-associate' %}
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
