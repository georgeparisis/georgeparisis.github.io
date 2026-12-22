---
seo_description: "Academic service by {name} includes grant reviewing, conference organisation, programme committees, journal reviewing, advisory roles and university service."
stylesheet: service
layout: default
title: service
permalink: /service/
nav: true
---

<article class="service-page">
<h1>Academic service</h1>

{% for section in site.data.service_sections %}
<section>
<h2>{{ section.heading | escape }}</h2>
<ul{% if section.type == 'venues' %} class="venues"{% endif %}>
{% case section.type %}
{% when 'conferences' %}
{% for c in section.items %}
<li><b>{% if c.url %}<a href="{{ c.url | escape }}">{% endif %}{{ c.name | escape }}{% if c.url %}</a>{% endif %}</b>{% for role in c.roles %}<br>{{ role.role | escape }}&nbsp;<span class="date">· {{ role.period }}</span>{% endfor %}{% if c.honour %}<small class="review-note">{{ c.honour | escape }}</small>{% endif %}</li>
{% endfor %}

{% when 'appointments' %}
{% for item in section.items %}<li>{{ item.role | escape }}&nbsp;<span class="date">· {{ item.period }}</span><small class="affiliation">{{ item.organisation | escape }}</small></li>
{% endfor %}
{% else %}
{% for item in section.items %}<li>{{ item | escape }}</li>
{% endfor %}
{% endcase %}
</ul>
</section>
{% endfor %}
</article>
