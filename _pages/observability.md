---
layout: research
title: Network observability and root cause analysis
permalink: /research/observability/
sitemap: true
research_order: 2
filter_name: Observability and diagnosis
topics: [Observability and diagnosis]
description: Detecting anomalies and identifying likely causes of failures in networks and microservices using functional connectivity, production data and causal inference.
---
 
<style>
.research-page .columns > div > p:first-of-type { font: inherit; line-height: 1.7; letter-spacing: normal; }
</style>

In large-scale networks and microservice architectures, a single fault can trigger alarms across many components. The challenge is to distinguish the source of a failure from its downstream effects as dependencies between components change over time. I study how these dependencies evolve using real-world datasets. Drawing on the concept of functional connectivity from neuroscience, our <a href="https://arxiv.org/abs/2512.00844" target="_blank" rel="noopener noreferrer">FC-ADL</a> approach tracks changes in the statistical relationships between microservice metrics to detect anomalies and identify likely sources of failure.

Establishing which of these candidates caused an incident requires further evidence. I investigate how functional connectivity can narrow the scope of causal inference, reducing the cost of root cause analysis in large deployments. Recent work on <a href="https://dl.acm.org/doi/10.1145/3789240.3829126" target="_blank" rel="noopener noreferrer">agentic AI</a> for diagnosing failures across devices from different vendors suggests a complementary approach. My interest is in how AI agents could use the candidate causes identified by FC-ADL to decide which measurements to examine next and test competing explanations against operational data.
