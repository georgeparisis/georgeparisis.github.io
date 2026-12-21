---
title: Network simulation and digital twins
order: 3
topics:
- simulation
summary: Combining simulation, emulation and operational measurements to assess how
  reliably network models predict the effects of protocol changes.
description: Combining network simulation, emulation and operational measurements
  to evaluate transport protocols and assess the reliability of network digital twins.
---

Network simulations make it possible to evaluate transport protocols across a wide range of workloads and network configurations. Yet differences in how simulators and operating systems implement packet pacing and loss recovery can change how a congestion control algorithm behaves. I investigate which of these mechanisms a model needs to capture by comparing simulations with experiments that run real transport protocols in emulated networks. With **RayNet**, we also use simulation to train and evaluate reinforcement learning agents under controlled, repeatable conditions.

A network digital twin must remain a useful model of a particular network as traffic patterns, routes and available capacity change. I am interested in how measurements from the operational network can guide model updates and reveal when predictions become unreliable. For example, before deploying a new congestion control algorithm, I want to establish how accurately the twin can predict changes in throughput and delay, and which predictions need further validation through emulation.
