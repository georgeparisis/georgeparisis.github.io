---
seo_description: "Explore doctoral research and research associates supervised by {name} at Sussex, find theses and publications, and enquire about PhD opportunities."
stylesheet: supervisions
layout: page
permalink: /supervisions/
title: supervisions
nav: true
---
{% assign info = site.data.supervisions %}
{% assign totals = site.data.supervision_stats %}
{% if info.intro or info.email_label or info.apply_url %}
<p>{{ info.intro | escape }}{% if info.email_label %} <a href="mailto:{{ site.email | encode_email }}?subject={{ info.email_subject | url_encode | replace: '+', '%20' }}">{{ info.email_label | escape }}</a>{% endif %} {{ info.after_email | escape }}{% if info.apply_url %} <a class="iv-apply" href="{{ info.apply_url | escape }}" target="_blank" rel="noopener noreferrer">{{ info.apply_label | default: 'Apply to Sussex ↗' | escape }}</a>{% endif %}</p>
{% endif %}

{% if info.show_stats %}
<ul class="supervision-counts" aria-label="Supervision summary">
<li><strong>{{ totals.active }}</strong> Current PhD student{% if totals.active != 1 %}s{% endif %}</li>
<li><strong>{{ totals.completed }}</strong> Completed PhD{% if totals.completed != 1 %}s{% endif %}</li>
<li><strong>{{ totals.associates }}</strong> Research associate appointment{% if totals.associates != 1 %}s{% endif %}</li>
</ul>
{% endif %}

{% for group in site.data.website_supervisions %}
<h2 class="supervision-heading" id="{{ group.heading | slugify }}">{{ group.heading | escape }}</h2>

{% include supervision-rows.html rows=group.items %}
{% endfor %}
