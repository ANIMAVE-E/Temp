# What is CoreDNS and its role in a Kubernetes cluster

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-coredns-and-its-role-in-a-kubernetes-cluster

#### **Interviewer:**

What is CoreDNS and what is its actual role in a Kubernetes cluster?

#### **Himanshu:**

The default DNS server for the cluster running as its own set of Pods.

It resolves Service and Pod names to their actual IPs so applications can reach each other by name instead of hardcoded addresses.

#### **Interviewer:**

How does CoreDNS stay up to date as Services and Pods come and go?

#### **Himanshu:**

It watches the Kubernetes API for changes to Services and Endpoints in real time.

As soon as a Service is created or a Pod's IP changes CoreDNS updates its records to reflect that new state automatically.

#### **Interviewer:**

What happens to DNS resolution across the cluster if CoreDNS itself goes down?

#### **Himanshu:**

- Every internal Service name lookup starts failing across the entire cluster
- Applications hardcoding IPs instead of names would be unaffected but that is rare in practice
- This makes CoreDNS availability a critical piece of cluster infrastructure

#### **Interviewer:**

Is CoreDNS itself deployed with any redundancy given how critical it is?

#### **Himanshu:**

Yes it typically runs as a Deployment with multiple replicas specifically so a single Pod failure does not take down cluster wide DNS.

It also usually has its own HPA configured on larger clusters since DNS query volume scales with the number of Pods actively running.

#### **Interviewer:**

Have you experienced a real CoreDNS related outage or performance issue?

#### **Himanshu:**

Yes on a large cluster CoreDNS started showing elevated query latency during a period of very high Pod churn.

Scaling up its replica count and tuning its cache settings resolved the latency and confirmed just how much load DNS resolution puts on the cluster at real scale.

It was a good reminder that DNS is easy to take for granted until it becomes the actual bottleneck under real load.
