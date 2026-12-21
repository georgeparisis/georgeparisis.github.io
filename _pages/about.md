---
stylesheet: about
layout: ivory
title: about
permalink: /
news: true
news_limit: 6
---
## Background

I joined the University of Sussex as a Lecturer in Computer Science in 2013. I became Senior Lecturer in 2018, Reader in 2020 and Professor of Computer Networks in 2022. Before joining Sussex, I was a Research Associate at the University of Cambridge Computer Laboratory working with [Dirk Trossen](http://www.dirk-trossen.de/){:target="_blank" rel="noopener noreferrer"} and [Jon Crowcroft](https://www.cl.cam.ac.uk/~jac22/){:target="_blank" rel="noopener noreferrer"}. I received my PhD from the Athens University of Economics and Business in 2009.

## Academic leadership

<ol class="iv-career">
{% for role in site.data.profile.leadership %}
<li><span>{{ role.period }}</span><div>{% unless role.end %}<strong>{% endunless %}{{ role.title | escape }}{% unless role.end %}</strong>{% endunless %}<small>{{ role.organisation | escape }}</small></div></li>
{% endfor %}
</ol>

## Research

My research focuses on the design, modelling and management of large-scale communication networks and distributed systems. My current research interests include:

<ul class="iv-research-areas">
{% for area in site.data.research_list %}
<li><b><a href="{{ area.url | relative_url }}">{{ area.title | escape }}&nbsp;<span aria-hidden="true">→</span></a></b>{{ area.summary | escape }}</li>
{% endfor %}
</ul>

<section id="selected-publications" aria-labelledby="selected-heading">
<h2 id="selected-heading">Selected publications</h2>
{% bibliography --template selected-paper --query @*[selected=true] %}
<a class="all" href="{{ '/publications/' | relative_url }}">View all publications →</a>
</section>
