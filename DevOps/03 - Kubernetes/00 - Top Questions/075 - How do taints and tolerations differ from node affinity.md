# How do taints and tolerations differ from node affinity

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-do-taints-and-tolerations-differ-from-node-affinity

#### **Interviewer:**

How do taints and tolerations differ from node affinity?

#### **Himanshu:**

Taints work as a repel mechanism. A node pushes Pods away unless they specifically tolerate it.

Node affinity works the opposite way as an attract mechanism. A Pod expresses which nodes it prefers or requires.

#### **Interviewer:**

Can you give a concrete example showing why that direction of the relationship matters practically?

#### **Himanshu:**

A taint requires the node owner to explicitly opt Pods in through a toleration. Nothing lands there by accident.

Affinity instead requires the Pod's own author to explicitly express a preference. Without that expressed preference the Pod could still land on any otherwise suitable node including one you might not want it on.

#### **Interviewer:**

Given they solve related problems would you ever use both together on the same workload?

#### **Himanshu:**

- Taints and tolerations restrict which nodes a Pod is even allowed onto at all
- Affinity further refines the actual preferred choice among whatever nodes remain eligible
- Combining both gives you both a hard restriction and a softer more nuanced preference layered on top of it

#### **Interviewer:**

Can you walk through a real concrete scenario where you would combine both together like that?

#### **Himanshu:**

A GPU node might be tainted so only Pods that need a GPU can land there at all.

Among those GPU tolerating Pods node affinity could then further express a preference for a specific GPU model better suited to a particular given workload.

The taint handles the hard restriction. The affinity handles the more nuanced softer preference layered right on top of it.

#### **Interviewer:**

Have you used both mechanisms together in a real cluster setup?

#### **Himanshu:**

Yes for exactly that GPU scenario. Taints kept non GPU workloads away from those specific nodes entirely.

Affinity then let us further express a preference for a specific GPU generation for workloads that benefited from the newer more capable hardware specifically.
