---
layout: announcement
title: "Paper accepted at ACM Transactions on Modeling and Computer Simulation"
date: 2024-01-16
paper_news: true
paper_key: "J15"
paper_title: "RayNet: A Simulation Platform for Developing Reinforcement Learning-Driven Network Protocols"
authors: "L. Giacomoni, B. Benny and G. Parisis"
venue: "ACM Transactions on Modeling and Computer Simulation, vol. 34, no. 3, article 15, pp. 1–25, 2024"
---

Reinforcement Learning (RL) has gained significant momentum in the development of network protocols. However, RL-based protocols are still in their infancy, and substantial research is required to build deployable solutions. Developing a protocol based on RL is a complex and challenging process that involves several model design decisions and requires significant training and evaluation in real and simulated network topologies. Network simulators offer an efficient training environment for RL-based protocols, because they are deterministic and can run in parallel. In this paper, we introduce RayNet, a scalable and adaptable simulation platform for the development of RL-based network protocols. RayNet integrates OMNeT++, a fully programmable network simulator, with Ray/RLlib, a scalable training platform for distributed RL. RayNet facilitates the methodical development of RL-based network protocols so that researchers can focus on the problem at hand and not on implementation details of the learning aspect of their research. We developed a simple RL-based congestion control approach as a proof of concept showcasing that RayNet can be a valuable platform for RL-based research in computer networks, enabling scalable training and evaluation. We compared RayNet with ns3-gym, a platform with similar objectives to RayNet, and showed that RayNet performs better in terms of how fast agents can collect experience in RL environments.
