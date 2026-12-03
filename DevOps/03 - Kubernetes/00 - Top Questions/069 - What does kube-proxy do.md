# What does kube-proxy do

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-does-kube-proxy-do

#### **Interviewer:**

What does kube-proxy do?

#### **Himanshu:**

It runs on every node and implements the actual network rules that make a Service's virtual IP work.

It watches Services and Endpoints and configures the node to route traffic destined for a Service IP to one of the actual backing Pods.

#### **Interviewer:**

How does kube-proxy implement that routing under the hood?

#### **Himanshu:**

Traditionally through iptables rules programmed directly on the node.

Newer clusters increasingly use an IPVS based mode instead which scales better with a very large number of Services.

#### **Interviewer:**

Why would iptables based routing struggle to scale as the number of Services grows large?

#### **Himanshu:**

- Every Service adds more iptables rules that need to be evaluated
- Rule evaluation in iptables is roughly linear which gets slower as the rule count grows
- IPVS uses hash based lookups that stay fast regardless of how many Services exist

#### **Interviewer:**

If a Service's traffic is load balanced by kube-proxy rather than some separate central load balancer does that change anything about failure behavior?

#### **Himanshu:**

Yes it means load balancing happens locally on each node rather than through one centralized bottleneck.

Every node independently knows how to route Service traffic which avoids a single point of failure for that layer of routing entirely.

#### **Interviewer:**

Have you had to debug an issue that traced back to kube-proxy's routing rules?

#### **Himanshu:**

Yes a Service intermittently failed to reach one specific backend Pod even though that Pod looked perfectly healthy.

Checking the node's iptables rules directly showed a stale rule still referencing a Pod IP that had already been recycled and reassigned.

Restarting kube-proxy on that specific node forced it to resync its rules against current state and the issue disappeared immediately.
