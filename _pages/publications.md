---
seo_description: "Search publications by {name} by research area, year and publication type. Find abstracts, PDFs, code, datasets and BibTeX."
stylesheet: publications
layout: page
permalink: /publications/
title: publications
description:
nav: true
---

<form id="pf" role="search" aria-label="Filter publications" hidden>
<div class="query">
<svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="10" cy="10" r="7"/><path d="M15 15L22 22"/></svg>
<input type="search" name="q" aria-label="Search by title, author, venue, year, DOI or paper ID" placeholder="Search titles, authors, venues…" autocomplete="off">
</div>
<button type="button" class="toggle" aria-controls="pf-fields" aria-expanded="false">Filters</button>
<div id="pf-fields" class="options">
<label>Type<select name="kind"><option value="">All types</option><option value="article">Journal</option><option value="inproceedings">Conference</option><option value="workshop">Workshop / poster / demo</option><option value="misc">Preprint</option></select></label>
<label class="area">Research area<select name="area"><option value="">All areas</option></select></label>
<label>Resource<select name="resource"><option value="">All resources</option><option value="text">PDF or preprint</option><option value="code">Code</option><option value="data">Data or archive</option></select></label>
<label>From<select name="from"><option value="">Any year</option></select></label>
<label>To<select name="to"><option value="">Any year</option></select></label>
<label class="with-rate"><input type="checkbox" name="rate" value="1">With acceptance rate</label>
</div>
<div class="status"><span role="status" aria-live="polite"></span><button type="reset">Clear filters</button></div>
</form>
<p id="empty-papers" hidden>No publications match. Try fewer keywords or clear the filters.</p>

<h4 id="preprints">Preprints</h4>

<div class="paper-list">
{% bibliography --template publication --query @misc[category=preprint] %}
</div>

<h4 id="journal-papers">Journal papers</h4>

<div class="paper-list">
{% bibliography --template publication --query @article %}
</div>

<h4 id="conference-and-workshop-papers">Conference Papers</h4>

<div class="paper-list">
{% bibliography --template publication --query @inproceedings[category!=workshop] %}
</div>

<h4 id="workshop-papers">Workshop Papers, Posters and Demos</h4>

<div class="paper-list">
{% bibliography --template publication --query @inproceedings[category=workshop] %}
</div>

<script type="application/json" id="research-filters">{{ site.data.research_list | jsonify | replace: '<', '\u003c' }}</script>
<script src="{{ '/assets/js/publications.js' | relative_url }}"></script>
