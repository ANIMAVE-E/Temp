# What is Quality of Service class in Kubernetes

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-quality-of-service-class-in-kubernetes

#### **Interviewer:**

What is Quality of Service class in Kubernetes?

#### **Himanshu:**

A classification Kubernetes assigns to every Pod based on how its resource requests and limits are configured.

It directly determines which Pods get evicted first when a node runs low on resources.

#### **Interviewer:**

What are the actual QoS classes and how does a Pod end up in each one?

#### **Himanshu:**

- Guaranteed when every container has requests exactly equal to its limits for both CPU and memory
- Burstable when at least one container has requests set but they do not exactly match limits
- BestEffort when no container specifies any requests or limits at all

#### **Interviewer:**

Why does Kubernetes care about this classification during a resource shortage?

#### **Himanshu:**

Because when a node runs low on memory something has to be evicted to relieve the pressure and Kubernetes needs a fair way to decide what.

BestEffort Pods get evicted first since they made no resource guarantees at all. Guaranteed Pods are evicted last since they were promised exactly what they asked for.

#### **Interviewer:**

Would you recommend every production workload aim for the Guaranteed class?

#### **Himanshu:**

Not universally. Guaranteed is right for something critical that cannot tolerate eviction under pressure.

For less critical or bursty workloads Burstable is often the more practical and resource efficient choice since it does not lock in the exact same request and limit values.

#### **Interviewer:**

Have you seen a real eviction driven by QoS class during a resource pressure event?

#### **Himanshu:**

Yes during a memory pressure incident on a shared cluster several BestEffort Pods from lower priority internal tools were evicted automatically.

Our production Guaranteed class services stayed completely untouched throughout that entire incident.

It was honestly the clearest real world demonstration of why properly setting requests and limits matters beyond just satisfying a linting rule.
