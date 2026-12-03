# What is the Vertical Pod Autoscaler and how is it different from HPA

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-vertical-pod-autoscaler-and-how-is-it-different-from-hpa

#### **Interviewer:**

What is the Vertical Pod Autoscaler and how is it different from HPA?

#### **Himanshu:**

VPA adjusts a Pod's own CPU and memory requests based on observed usage rather than changing the replica count.

HPA changes how many Pods run. VPA changes how big each individual Pod is.

#### **Interviewer:**

Why would resizing individual Pods matter if you can just add more replicas through HPA instead?

#### **Himanshu:**

Because some workloads are simply mis sized from the start. Requesting far more or far less CPU and memory than they use.

Adding more replicas of an already oversized Pod wastes resources. VPA fixes the sizing itself rather than just multiplying the waste.

#### **Interviewer:**

How does VPA apply a new resource recommendation to a running Pod?

#### **Himanshu:**

- In recommendation only mode it just suggests values without changing anything automatically
- In auto mode it can evict and recreate the Pod with new resource values applied
- Resizing an already running Pod in place has historically not been possible which is why recreation was needed

#### **Interviewer:**

Can VPA and HPA be used together safely on the same workload?

#### **Himanshu:**

Only carefully. Using both on the exact same metric like CPU can cause the two controllers to fight each other.

A common safer pattern is using VPA on memory while using HPA on CPU or a custom metric so they are not both reacting to the exact same signal.

#### **Interviewer:**

Have you used VPA in production and what did it reveal about your workload sizing?

#### **Himanshu:**

Yes we ran VPA in recommendation only mode against a batch of services to see how their actual usage compared to their configured requests.

It revealed several services requesting nearly triple the memory they ever used. Wasting real cluster capacity for months without anyone noticing.

Right sizing those requests based on VPA's recommendations freed up enough capacity that we delayed a planned node pool expansion by several months.
