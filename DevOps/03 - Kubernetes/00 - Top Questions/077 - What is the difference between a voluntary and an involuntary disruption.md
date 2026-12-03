# What is the difference between a voluntary and an involuntary disruption

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-voluntary-and-an-involuntary-disruption

#### **Interviewer:**

What is the actual difference between a voluntary and an involuntary disruption?

#### **Himanshu:**

A voluntary disruption is something initiated deliberately like a node drain or a manual Pod eviction.

An involuntary disruption happens unexpectedly like a node crashing or running out of resources.

#### **Interviewer:**

Why does that distinction matter for how Kubernetes handles each kind of disruption?

#### **Himanshu:**

Because a voluntary disruption goes through the eviction API which respects any configured PodDisruptionBudget before proceeding.

An involuntary disruption has already happened by the time Kubernetes even notices it. There is nothing left to ask permission for at that point.

#### **Interviewer:**

What are some concrete examples that fall into each category?

#### **Himanshu:**

- Voluntary includes node drains for maintenance and manual kubectl delete on a Pod
- Voluntary includes cluster autoscaler removing an underutilized node
- Involuntary includes a node hardware failure or a kernel panic
- Involuntary includes a node running out of memory and being forcibly restarted

#### **Interviewer:**

Since a PodDisruptionBudget cannot prevent involuntary disruptions what protects a workload against those instead?

#### **Himanshu:**

Running enough replicas spread across enough different nodes and availability zones so a single involuntary failure never takes the whole workload down.

Topology spread constraints and anti affinity rules are what help here. A PodDisruptionBudget alone was never designed to cover this case.

#### **Interviewer:**

Have you experienced an involuntary disruption in production and how did the workload's design hold up?

#### **Himanshu:**

Yes a node in one availability zone had a hardware fault and went down without warning.

Because that workload was spread across multiple zones with anti affinity rules the remaining replicas in healthy zones absorbed the load without any noticeable customer impact.

If every replica had happened to be scheduled onto that same zone the outcome would have looked very different.
