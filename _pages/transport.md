---
layout: research
title: AI-driven networking and data transport
permalink: /research/transport/
sitemap: true
research_order: 1
filter_name: AI-driven networking and data transport
topics: [AI-driven networking, Transport and congestion control, Satellite networks]
description: Research on fairness and generalisation in reinforcement learning for congestion control and on adapting transport protocols to low Earth orbit satellite networks.
---

<style>
.research-page .columns > div > p:first-of-type { font: inherit; line-height: 1.7; letter-spacing: normal; }
</style>

Congestion control algorithms trained using reinforcement learning can achieve high throughput and low delay in training yet share bandwidth unfairly when the number of competing flows or their round-trip times change. I investigate how the design of reward functions and the interactions between flows during training influence this behaviour. My aim is to develop congestion control policies that generalise across network conditions and coexist fairly with widely deployed algorithms. I combine simulation with experiments using real transport stacks and applications to assess how well these properties carry over to deployment.

In low Earth orbit satellite networks, handovers and route changes can interrupt transmission, cause packet loss and abruptly change the propagation delay. These effects can be difficult to distinguish from congestion. I investigate how transport protocols can use measurements of delay, loss and delivery rate to decide when to reduce their sending rate and how quickly to recover after a handover. The aim is to make effective use of available capacity as paths change while keeping queueing delays low and sharing bandwidth fairly among flows with different round-trip times.
