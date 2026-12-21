---
stylesheet: teaching
layout: default
title: teaching
permalink: /teaching/
nav: true
---

<article class="teaching">
<h1>Teaching</h1>
{% for group in site.data.teaching_groups %}
{% if group.schools.size > 0 %}
<section>
<h2>{{ group.title }}</h2>
<div>
{% for school in group.schools %}
<h3>{{ school.first.institution | escape }}</h3>
<small>{{ school.first.unit | escape }}</small>
<ul>
{% for m in school %}
<li><header><b>{{ m.title | escape }}{% if m.url %} <a href="{{ m.url | escape }}" target="_blank" rel="noopener noreferrer">{{ m.codes | join: ', ' | default: 'Module' | escape }}</a>{% elsif m.codes %} ({{ m.codes | join: ', ' | escape }}){% endif %}</b><span>{{ m.period }}</span></header>
{% if m.description %}<p>{{ m.description | escape }}</p>{% endif %}</li>
{% endfor %}
</ul>
{% endfor %}
</div>
</section>
{% endif %}
{% endfor %}
</article>
