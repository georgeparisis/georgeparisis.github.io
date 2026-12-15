---
layout: page
permalink: /publications/
title: publications
description:
years:
nav: true
---

<style>
@import url("https://cdn.jsdelivr.net/gh/jpswalsh/academicons@1/css/academicons.min.css");
.paper-list .paper-tools a,.paper-list .paper-tools summary{white-space:nowrap}
.paper-list .paper-tools .ai,.paper-list .paper-tools svg{display:inline-block;color:inherit;width:1.1em;height:1.1em;vertical-align:-.16em;margin-right:.24em}
.paper-list .paper-tools .ai{font-size:1.1em;line-height:1;width:auto;height:auto;vertical-align:-.09em}
.paper-list .paper-tools summary:focus-visible{outline:2px solid currentColor;outline-offset:2px}
.paper-list ol,.paper-list ul{list-style:none;padding:0;margin:0}
.paper-list li{margin:0;padding:0}
.paper-list .paper-entry{margin:0 0 .62rem;scroll-margin-top:6rem}
.paper-list .paper-tools{font-size:.86em}
.paper-list details,.paper-list summary{display:inline}
.paper-list summary{cursor:pointer;text-decoration:underline}
.paper-list summary::-webkit-details-marker{display:none}
.paper-list pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:.93em;margin:.4rem 0}
@media print{.paper-list .paper-tools{display:none}}
</style>

<h4 id="preprints">Preprints</h4>

<div class="paper-list">
{% bibliography --template publication --query @misc[category=preprint] %}
</div>

<h4 id="journal-papers">Journal papers</h4>

<div class="paper-list">
{% bibliography --template publication --query @article %}
</div>

<h4 id="conference-and-workshop-papers">Conference and Workshop Papers</h4>

<div class="paper-list">
{% bibliography --template publication --query @inproceedings %}
</div>
