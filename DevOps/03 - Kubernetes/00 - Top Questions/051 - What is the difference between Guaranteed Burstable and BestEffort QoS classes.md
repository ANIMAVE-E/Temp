# What is the difference between Guaranteed Burstable and BestEffort QoS classes

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-guaranteed-burstable-and-besteffort-qos-classes

#### **Interviewer:**

What is the actual difference between Guaranteed Burstable and BestEffort QoS classes?

#### **Himanshu:**

Guaranteed means every container's requests exactly match its limits for both CPU and memory.

Burstable means at least some requests are set but do not exactly equal limits. BestEffort means no requests or limits are set at all.

#### **Interviewer:**

Why does that exact equality between requests and limits matter for the Guaranteed class specifically?

#### **Himanshu:**

Because it removes any ambiguity about how much of a resource that Pod might try to use.

Kubernetes can then confidently reserve exactly that amount on a node knowing the Pod will never legitimately try to exceed it.

#### **Interviewer:**

What real tradeoff does a Burstable Pod get in exchange for not being Guaranteed?

#### **Himanshu:**

- It can use more resources than its request when the node has spare capacity available
- It is not evicted as early as BestEffort Pods under resource pressure
- It is evicted before Guaranteed Pods if the node runs short

#### **Interviewer:**

Would a team ever intentionally run something as BestEffort rather than treating it as a mistake?

#### **Himanshu:**

Sometimes for low priority batch work where being evicted under pressure is an acceptable outcome.

But for most real workloads leaving requests and limits unset is usually an oversight rather than a deliberate choice.

#### **Interviewer:**

Have you audited a cluster's QoS classes and found something worth fixing?

#### **Himanshu:**

Yes we found a surprising number of internal tooling Pods running as BestEffort simply because nobody had ever set resource requests on them.

During a resource pressure incident those tools got evicted unpredictably which made debugging that incident harder than it needed to be.

Setting at least basic requests on all of them moved them into Burstable and gave us far more predictable behavior during the next similar incident.
