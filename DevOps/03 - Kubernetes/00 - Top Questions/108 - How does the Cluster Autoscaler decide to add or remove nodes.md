# How does the Cluster Autoscaler decide to add or remove nodes

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-does-the-cluster-autoscaler-decide-to-add-or-remove-nodes

#### **Interviewer:**

How does the Cluster Autoscaler decide when to add or remove nodes?

#### **Himanshu:**

It watches for Pods stuck pending because no existing node has enough capacity and adds nodes to fit them.

It also watches for underutilized nodes whose Pods could be safely rescheduled elsewhere and removes those nodes to save cost.

#### **Interviewer:**

What does it check before deciding a node is safe to remove?

#### **Himanshu:**

- Whether every Pod on that node could be rescheduled elsewhere without violating any PodDisruptionBudget
- Whether any Pod on the node has restrictions preventing it from being moved at all
- Whether removing the node would leave enough spare capacity across the rest of the cluster

#### **Interviewer:**

What kind of Pod would block the Cluster Autoscaler from ever removing the node it happens to be running on?

#### **Himanshu:**

A Pod with strict local storage dependencies or one explicitly annotated to prevent eviction by the autoscaler.

Certain system critical Pods are also protected by default since removing their node could destabilize the cluster itself.

#### **Interviewer:**

Does the Cluster Autoscaler ever make a scaling decision purely based on cost rather than actual scheduling need?

#### **Himanshu:**

Not directly. Its core logic is driven by pending Pods and underutilized nodes rather than cost targets on its own.

Cost reduction is really a side effect of correctly removing underutilized nodes. Not something it optimizes for as an independent goal.

#### **Interviewer:**

Have you observed the Cluster Autoscaler making a real scaling decision and did it behave the way you expected?

#### **Himanshu:**

Yes during a low traffic overnight period it gradually removed several nodes that had become underutilized after an earlier traffic spike subsided.

Watching the node count shrink automatically without anyone triggering it manually was honestly a satisfying confirmation that our autoscaling setup was working as intended.

It also meaningfully reduced our overnight infrastructure cost compared to when we ran a fixed node count around the clock regardless of actual load.
