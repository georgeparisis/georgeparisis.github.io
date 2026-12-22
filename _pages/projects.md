---
seo_description: "Explore funded research projects involving {name}, their research aims and related publications."
stylesheet: projects
layout: default
title: projects
permalink: /projects/
nav: true
---

{% assign view = site.data.project_view %}
{% capture panels %}
{% for section in view.groups %}
{% assign items = section.items %}
{% assign heading = section.heading %}
{% assign anchor = section.anchor %}
{% assign label = section.label %}
{% capture nav %}{{ nav }}<a href="#{{ anchor }}">{{ label | escape }} <span>({{ items.size }})</span></a>{% endcapture %}
<section id="{{ anchor }}">
<h2>{{ heading | escape }}</h2>
{% for p in items %}
{% assign start = p.start %}{% assign finish = p.end | default: 'present' %}
{% if p.phase == 'upcoming' and p.end == nil %}{% assign finish = 'TBC' %}{% endif %}
{% if start.size == 7 %}{% assign start = start | append: '-01' | date: '%b %Y' %}{% endif %}
{% if finish.size == 7 %}{% assign finish = finish | append: '-01' | date: '%b %Y' %}{% endif %}
<article id="{{ p.id }}">
<div class="facts">
<span class="dates">{{ start }}{% if finish != start %} – {{ finish }}{% endif %}</span>
<span>{{ p.funder | escape }}</span>
{% if p.amount and p.website_amount != false %}<span class="award">{{ p.amount | escape }}</span>{% endif %}
{% if p.role %}<span>{{ p.role | escape }}</span>{% elsif p.phase != 'past' %}<span>{{ p.category_label | escape }}</span>{% endif %}
</div>
<div>
<h3>{{ p.title | escape }}</h3>
{% if p.summary and p.website_summary != false %}<p>{{ p.summary | escape }}</p>{% endif %}
{% if p.resources.size > 0 %}<p>{% for link in p.resources %}<a href="{{ link.url | escape }}" target="_blank" rel="noopener noreferrer">{{ link.label | escape }} ↗</a>{% unless forloop.last %} · {% endunless %}{% endfor %}</p>{% endif %}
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
{% endfor %}
{% endcapture %}
<div class="gp-projects">
<h1>Projects</h1>
<nav aria-label="Project sections">{{ nav }}</nav>
{% if view.public_stats.size > 0 %}<p>{{ view.public_stats | join: " · " | escape }}</p>{% endif %}
{{ panels }}
</div>
