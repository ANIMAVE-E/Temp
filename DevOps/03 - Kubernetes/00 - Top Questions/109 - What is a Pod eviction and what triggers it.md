# What is a Pod eviction and what triggers it

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-pod-eviction-and-what-triggers-it

#### **Interviewer:**

What is a Pod eviction and what triggers it?

#### **Himanshu:**

The forced removal of a running Pod from a node before its normal lifecycle would have ended.

It is usually triggered by resource pressure on the node like running low on memory or disk.

#### **Interviewer:**

What happens on the node right before the kubelet decides to evict a Pod?

#### **Himanshu:**

The kubelet continuously monitors resource usage against configured eviction thresholds for things like available memory and disk.

Once usage crosses one of those thresholds it selects Pods to evict based on their QoS class and how far over their own requests they are using.

#### **Interviewer:**

Why does QoS class matter for which specific Pod gets evicted first during that kind of pressure?

#### **Himanshu:**

- BestEffort Pods are evicted first since they made no resource guarantees at all
- Burstable Pods using more than their request are evicted before ones staying within it
- Guaranteed Pods are evicted last since their usage was already tightly bounded

#### **Interviewer:**

Is Pod eviction the same thing as a Pod simply crashing on its own?

#### **Himanshu:**

No a crash is the container's own process failing. Eviction is the kubelet actively deciding to remove a healthy Pod to relieve node pressure.

An evicted Pod typically gets rescheduled elsewhere by its controller. A crashed container usually just restarts in place on the same node.

#### **Interviewer:**

Have you seen a real Pod eviction happen and traced it back to its actual root cause?

#### **Himanshu:**

Yes several BestEffort Pods on a node got evicted during a period of unusually high memory usage from an unrelated Burstable workload on the same node.

Checking the node's own events confirmed it was a memory pressure eviction rather than any kind of application crash.

Setting proper resource requests on that unrelated workload prevented it from crowding out other Pods on the same node the same way again.
