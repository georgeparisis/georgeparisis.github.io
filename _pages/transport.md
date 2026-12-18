---
layout: research
title: AI-driven networking and data transport
permalink: /research/transport/
sitemap: true
research_order: 1
filter_name: AI-driven networking and data transport
topics: [AI-driven networking, Transport and congestion control, Satellite networks]
description: How reinforcement learning, congestion control and multipath transport can improve data delivery in data centres and low Earth orbit satellite networks.
---

How fast should a sender transmit when the path to its destination keeps changing? In a data centre, many servers can send to the same receiver at once. In a low Earth orbit satellite network, the route itself can change during a transfer. Both situations make it difficult to tell when a sender should slow down.

My research explores how congestion control algorithms use measurements such as delay and packet loss to make that decision. I compare policies learned through reinforcement learning with algorithms designed by hand, examining how fairly they share capacity and how well they adapt to unfamiliar conditions.

I also study how to spread traffic across multiple paths and use coding to recover lost data. A recurring question is how to keep short transfers fast while allowing larger transfers to make good use of the available bandwidth.
