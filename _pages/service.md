---
stylesheet: service
layout: default
title: service
permalink: /service/
nav: true
---

<article class="service-page">
<h1>Academic service</h1>

{% assign service = site.data.service %}
<section>
<h2>Grant reviewing</h2>
<ul>
{% for item in service.grants %}<li>{{ item | escape }}</li>
{% endfor %}</ul>
</section>
<section>
<h2>Conference service</h2>
<ul>
{% for c in service.conferences %}
<li><b>{% if c.url %}<a href="{{ c.url | escape }}">{% endif %}{{ c.name | escape }}{% if c.url %}</a>{% endif %}</b>{% for role in c.roles %}<br>{{ role.role | escape }}&nbsp;<span class="date">· {{ role.period }}</span>{% endfor %}{% if c.honour %}<small class="review-note">{{ c.honour | escape }}</small>{% endif %}</li>
{% endfor %}
</ul>
</section>
<section>
<h2>Journal and magazine reviewing</h2>
<ul class="venues">
{% for journal in service.journals %}<li>{{ journal | escape }}</li>
{% endfor %}</ul>
</section>
{% assign groups = 'advisory,university' | split: ',' %}
{% for id in groups %}
<section>
<h2>{% if id == 'advisory' %}Advisory roles{% else %}University service{% endif %}</h2>
<ul>
{% for item in service[id] %}<li>{{ item.role | escape }}&nbsp;<span class="date">· {{ item.period }}</span><small class="affiliation">{{ item.organisation | escape }}</small></li>
{% endfor %}</ul>
</section>
{% endfor %}
</article>
