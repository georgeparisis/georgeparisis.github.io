---
seo_description: "Explore current and previous university teaching by {name}, including module descriptions and course links."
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
<h2>{{ group.title | escape }}</h2>
<div>
{% for school in group.schools %}
<h3>{{ school.first.institution | escape }}</h3>
<small>{{ school.first.unit | escape }}</small>
<ul>
{% for m in school %}
<li><header><b>{{ m.title | escape }}{% if m.code_links %} ({% for entry in m.code_links %}{% if entry.link %}<a href="{{ entry.link | escape }}" target="_blank" rel="noopener noreferrer">{{ entry.label | escape }}</a>{% else %}{{ entry.label | escape }}{% endif %}{% unless forloop.last %}, {% endunless %}{% endfor %}){% elsif m.url %} <a href="{{ m.url | escape }}" target="_blank" rel="noopener noreferrer">{{ m.codes | join: ', ' | default: 'Module' | escape }}</a>{% elsif m.codes %} ({{ m.codes | join: ', ' | escape }}){% endif %}</b><span>{{ m.period }}</span></header>
{% if m.description %}<p>{{ m.description | escape }}</p>{% endif %}</li>
{% endfor %}
</ul>
{% endfor %}
</div>
</section>
{% endif %}
{% endfor %}
</article>
