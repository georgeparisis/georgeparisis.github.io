---
layout: research
title: Network observability and root cause analysis
permalink: /research/observability/
sitemap: true
research_order: 2
filter_name: Observability and diagnosis
topics: [Observability and diagnosis]
description: Using functional connectivity, temporal graphs and network tomography to detect anomalies and trace faults in distributed systems and communication networks.
---

When a service slows down, the first component to raise an alarm may be far from the source of the problem. My research asks how much we can learn about a fault from the timing and location of changes across a system.

Drawing on methods from neuroscience, I study **functional connectivity** between components. We use measurements collected over time to identify services whose behaviour changes together. By tracking how these relationships evolve, we can explore how a disturbance spreads through a microservice architecture and narrow the search for its cause.

A related problem arises when some parts of a network cannot be measured directly. In my work on in-vehicle networks, I use network tomography to investigate what measurements at the edges can reveal about delays and faults inside the network.
