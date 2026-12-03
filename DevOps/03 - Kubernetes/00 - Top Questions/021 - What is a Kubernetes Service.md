# What is a Kubernetes Service

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-kubernetes-service

#### **Interviewer:**

What is a Kubernetes Service?

#### **Himanshu:**

It is a stable networking abstraction giving a consistent way to reach a set of Pods.

Even as those individual Pods are created destroyed and replaced constantly underneath it.

#### **Interviewer:**

Why does that stability matter given how ephemeral Pods themselves are?

#### **Himanshu:**

Every time a Pod restarts or gets rescheduled it can get an entirely new internal IP address.

Without something providing a stable address on top of that churn other services would have no reliable way to find and reach it consistently.

A Service provides exactly that stable address regardless of how many times the underlying Pods change.

#### **Interviewer:**

How does a Service know which specific Pods it should route traffic to?

#### **Himanshu:**

Through a label selector. The Service defines which labels it is looking for.

Any Pod matching those labels automatically becomes a valid destination for that Service's traffic without needing any manual registration step at all.

#### **Interviewer:**

What happens mechanically when traffic hits a Service's stable address?

#### **Himanshu:**

- Kube-proxy running on each node intercepts traffic destined for the Service address
- It picks one of the currently healthy matching Pods to receive that traffic
- The traffic gets forwarded directly to that specific chosen Pod's real address

#### **Interviewer:**

Have you had to debug a real issue where a Service was not routing traffic correctly?

#### **Himanshu:**

Yes a Service appeared to exist correctly but traffic through it was consistently failing.

It turned out the Service's label selector had a small typo that did not match any of the actual running Pods at all.

Checking the Service's Endpoints directly and seeing it had zero populated entries confirmed the selector mismatch immediately.

Fixing that one small typo restored routing right away.
