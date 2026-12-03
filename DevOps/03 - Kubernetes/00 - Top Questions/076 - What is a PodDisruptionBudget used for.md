# What is a PodDisruptionBudget used for

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-poddisruptionbudget-used-for

#### **Interviewer:**

What is a PodDisruptionBudget used for?

#### **Himanshu:**

It limits how many Pods of a given workload can be voluntarily disrupted at once.

It protects availability during things like node drains or cluster upgrades that would otherwise remove too many replicas at the same time.

#### **Interviewer:**

Can you give a concrete example of how a PodDisruptionBudget changes behavior during a node drain?

#### **Himanshu:**

Say a Deployment has four replicas and its PodDisruptionBudget requires at least three to stay available at all times.

If draining a node would take down enough Pods to drop below that minimum the drain operation waits or fails at that specific Pod rather than proceeding and risking an outage.

#### **Interviewer:**

What are the two main ways you can configure a PodDisruptionBudget's threshold?

#### **Himanshu:**

- MinAvailable specifies the minimum number or percentage of Pods that must stay running
- MaxUnavailable specifies the maximum number or percentage of Pods that can be disrupted at once
- Only one of these two is set on any given PodDisruptionBudget

#### **Interviewer:**

Does a PodDisruptionBudget protect against every kind of Pod loss including a node just crashing unexpectedly?

#### **Himanshu:**

No it only applies to voluntary disruptions like drains and evictions initiated through the eviction API.

An involuntary disruption like a node hardware failure is not something a PodDisruptionBudget can prevent since nothing asked permission before it happened.

#### **Interviewer:**

Have you configured a PodDisruptionBudget for a real workload and seen it do something during an upgrade?

#### **Himanshu:**

Yes for a critical API service we set a PodDisruptionBudget requiring at least seventy percent of replicas to remain available at all times.

During a subsequent cluster node upgrade the drain operation on one node paused briefly exactly as expected because draining it further would have violated that budget.

It resumed automatically once enough replacement Pods came up elsewhere which meant the entire upgrade happened with zero measurable impact on real traffic.
