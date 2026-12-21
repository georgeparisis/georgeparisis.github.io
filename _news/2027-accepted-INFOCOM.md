---
layout: announcement
title: "Paper accepted at IEEE INFOCOM 2027"
date: 2026-12-08
paper_news: true
paper_key: "C25"
paper_title: "Olympus: A Modular Framework for Training Deployment-Ready Reinforcement Learning-Based Congestion Control"
authors: "M. Mazilu, J. Knowles, and G. Parisis"
venue: "IEEE INFOCOM, 2027"
---

Reinforcement learning-based congestion control has attracted sustained attention as a promising approach to adapting sending behaviour to diverse and changing network conditions. However, existing schemes are often embedded in bespoke training and deployment pipelines, making them difficult to extend and their experimental evaluations difficult to reproduce or compare. We present Olympus, a modular framework that separates the environment, state representation, action space, reward function, and learner into interchangeable components. Olympus supports single-agent and multi-agent training, parallel experience collection, simulated and real transport stacks, including controlled emulation, under a common orchestration model. It also decouples policy execution from the traffic generator used during training, allowing learnt schemes to operate with unchanged client and server applications. Using Olympus, we implemented and successfully reproduced the behaviour of single-agent (Orca) and multi-agent (Astraea) schemes. To demonstrate Olympus' extendability, we also implemented a model based DreamerV3-based scheme, further demonstrating Olympus' flexibility and fidelity using heterogeneous experience mixing, continuous simulation-to-emulation refinement, continual adaptation after deployment, and evaluation with off-the-shelf video-streaming and file-transfer applications.
