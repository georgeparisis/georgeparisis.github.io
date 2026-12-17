---
layout: ivory
title: about
permalink: /
profile:
  image: gp.jpg
  role: Professor of Computer Networks
  position: Head of the School of Engineering and Informatics
  institution: University of Sussex
  office: Room C1-011, Chichester Building
  postcode: Brighton BN1 9RH, UK
  university_url: https://profiles.sussex.ac.uk/p334868-george-parisis
news: true
news_limit: 5
---
## Background

I joined the University of Sussex as a Lecturer in Computer Science in 2013. I became Senior Lecturer in 2018, Reader in 2020 and Professor of Computer Networks in 2022. Before joining Sussex, I was a Research Associate at the University of Cambridge Computer Laboratory working with [Dirk Trossen](http://www.dirk-trossen.de/){:target="_blank" rel="noopener noreferrer"} and [Jon Crowcroft](https://www.cl.cam.ac.uk/~jac22/){:target="_blank" rel="noopener noreferrer"}. I received my PhD from the Athens University of Economics and Business in 2009.

## Research

I lead the [packets research lab](https://packets-lab.github.io/) at the University of Sussex. My research focuses on the design, modelling and management of large-scale communication networks and distributed systems. My current research interests include:

<style>
.iv-research-areas{padding:0;margin:18px 0 32px;list-style:none}
.iv-research-areas li{border-top:1px solid var(--rule);padding:13px 0 13px 35px;position:relative;font-size:15px;line-height:1.55;text-align:left}
.iv-research-areas li:last-child{padding-bottom:0}
.iv-research-areas b{display:block;font-size:16px;font-weight:600;margin-bottom:3px;line-height:1.4}
.iv-research-areas small{position:absolute;left:0;top:15px;color:var(--link);font-weight:600;font-size:13px;font-variant-numeric:tabular-nums}
@media(max-width:600px){.iv-research-areas li{padding-left:26px;font-size:14px}.iv-research-areas b{font-size:15px}.iv-research-areas small{font-size:12px}}
</style>

<ol class="iv-research-areas">
  <li><small aria-hidden="true">01</small><b>AI-driven networking and data transport</b>Machine learning and reinforcement learning for network optimisation and protocol design, with a particular focus on congestion control and multipath communication in data centres, and LEO satellite constellations.</li>
  <li><small aria-hidden="true">02</small><b>Network observability and root cause analysis</b>Functional connectivity, temporal graph analysis and machine learning to uncover dependencies, detect anomalies and identify root causes in large-scale distributed systems and microservice architectures.</li>
  <li><small aria-hidden="true">03</small><b>Network simulation and digital twins</b>Simulation and emulation platforms for the design, evaluation and validation of next-generation network protocols and learning-based systems.</li>
</ol>

<style>
#selected-publications .pick{display:block;padding:12px 0;border-bottom:1px solid var(--rule);font-size:16px;line-height:1.42;font-weight:550;color:#29251b;text-align:left}
#selected-publications .pick:hover{color:var(--link)}
#selected-publications .pick span{display:block;margin-top:4px;color:var(--link);font-size:13px;font-weight:500}
#selected-publications summary,#selected-publications .all{display:list-item;font-size:14px;font-weight:550;color:var(--link);cursor:pointer;margin:14px 0}
#selected-publications .all{display:inline-block;margin:0}
#selected-publications details[open] {margin-bottom:14px}
@media(max-width:600px){#selected-publications .pick{font-size:15px}}
#selected-publications .bibliography,#selected-publications .bibliography li{list-style:none;margin:0;padding:0}
</style>

{% capture additional %}{% bibliography --template selected-paper --query @*[selected=true,booktitle!=IEEE INFOCOM,booktitle!=INFOCOM,journal!=IEEE/ACM Transactions on Networking,journal!=IEEE Transactions on Networking] %}{% endcapture %}
{% assign additional_count = additional | split: 'class="pick"' | size | minus: 1 %}
<section id="selected-publications" aria-labelledby="selected-heading">
<h2 id="selected-heading">Selected publications</h2>
{% bibliography --template selected-paper --query @article[journal=IEEE/ACM Transactions on Networking || journal=IEEE Transactions on Networking] || @inproceedings[booktitle=IEEE INFOCOM || booktitle=INFOCOM] %}
{% if additional_count > 0 %}
<details>
<summary>More selected publications ({{ additional_count }})</summary>
{{ additional }}
</details>
{% endif %}
<a class="all" href="{{ '/publications/' | relative_url }}">View all publications →</a>
</section>

## Academic leadership

<style>
.iv-bio .iv-career {margin:1.1rem 0 1.6rem .28rem;padding:0;border-left:1px solid #dfca95;list-style:none}
.iv-career li {position:relative;display:grid;grid-template-columns:8rem 1fr;align-items:baseline;padding:0 0 .7rem 1.15rem;line-height:1.5;text-align:left}
.iv-career li:last-child {padding-bottom:0}
.iv-career li::before {content:"";position:absolute;left:-5px;top:.45rem;width:9px;height:9px;border:1.5px solid #ac790f;background:#fffcf4;border-radius:50%}
.iv-career li:first-child::before {background:#ac790f}
.iv-career span {font-size:.82rem;color:#805600;font-weight:600}
.iv-career small {display:block;color:#6d6149;font-size:.84rem;margin-top:.12rem}
@media(max-width:580px){.iv-career li {grid-template-columns:1fr;gap:.1rem}}
</style>

<ol class="iv-career">
  <li><span>2025–present</span><div><strong>Head of the School of Engineering and Informatics</strong><small>University of Sussex</small></div></li>
  <li><span>2024–2025</span><div>Head of the Department of Informatics<small>University of Sussex</small></div></li>
  <li><span>2021–2024</span><div>Director of Research and Knowledge Exchange<small>School of Engineering and Informatics, University of Sussex</small></div></li>
</ol>
