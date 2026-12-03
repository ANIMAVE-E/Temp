# What are taints and tolerations

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-are-taints-and-tolerations

#### **Interviewer:**

What are taints and tolerations in Kubernetes?

#### **Himanshu:**

A taint is applied to a node. It marks that node as generally unsuitable for Pods unless those Pods specifically say otherwise.

A toleration is applied to a Pod. It is what lets that specific Pod be scheduled onto a tainted node despite the taint.

#### **Interviewer:**

Why would you want to mark a node as generally unsuitable like that in the first place?

#### **Himanshu:**

- Reserving specific nodes for a particular specialized workload like GPU intensive jobs
- Keeping certain sensitive or critical workloads away from nodes shared with untrusted or less controlled workloads
- Marking a node as being under maintenance so new Pods stop landing on it

#### **Interviewer:**

What happens to a Pod without a matching toleration if it tries to schedule onto a tainted node?

#### **Himanshu:**

The scheduler simply skips that node entirely for that Pod.

It will look elsewhere for a node it can use instead. If no untainted or tolerated node exists at all the Pod stays Pending.

#### **Interviewer:**

Are there different effects a taint can apply? Does it always just outright block scheduling?

#### **Himanshu:**

There are a few distinct effects. NoSchedule blocks new Pods outright. PreferNoSchedule tries to avoid it but does not strictly forbid it.

NoExecute goes further still. It can evict existing Pods already running there that lack a matching toleration not just block new ones from landing there.

#### **Interviewer:**

Have you used taints and tolerations for a real practical purpose in a cluster you operated?

#### **Himanshu:**

Yes we tainted a specific set of GPU nodes so only Pods explicitly requesting and tolerating that taint could land there.

That kept regular everyday workloads from accidentally consuming expensive GPU capacity that was meant to be reserved specifically for machine learning jobs.

It was a simple change but it meaningfully improved how efficiently we were using that specific expensive hardware.
