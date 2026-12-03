# How does Pod to Pod networking work across different nodes

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-does-pod-to-pod-networking-work-across-different-nodes

#### **Interviewer:**

How does Pod to Pod networking work across different nodes?

#### **Himanshu:**

Every Pod gets a unique IP address from the cluster's Pod network regardless of which node it lands on.

The CNI plugin sets up routing so traffic between Pods on different nodes gets delivered correctly across the underlying physical or virtual network.

#### **Interviewer:**

What does that routing look like at a conceptual level when a Pod on one node sends a packet to a Pod on another node?

#### **Himanshu:**

- The packet leaves the source Pod's network namespace through a virtual interface
- It gets routed by the node's networking stack toward the destination node
- Depending on the CNI plugin it may be encapsulated in an overlay or routed natively
- The destination node's networking stack delivers it into the target Pod's own network namespace

#### **Interviewer:**

Why does Kubernetes require every Pod to have a unique cluster wide IP rather than relying on per node private IPs with port mapping?

#### **Himanshu:**

Because that flat addressing model is what lets every Pod reach every other Pod directly by IP without needing any port translation.

It simplifies how applications and Services communicate compared to something like Docker's traditional per host port mapping model.

#### **Interviewer:**

Does this Pod to Pod networking model change at all when Pods are running across multiple availability zones rather than just multiple nodes?

#### **Himanshu:**

The core mechanism stays the same. The CNI plugin still routes traffic between Pod IPs regardless of zone.

What changes is latency and cost. Cross zone traffic is typically slower and sometimes billed differently by cloud providers even though it works exactly the same way logically.

#### **Interviewer:**

Have you had to reason carefully about cross node or cross zone Pod networking for a real performance sensitive workload?

#### **Himanshu:**

Yes for a latency sensitive service we used topology aware routing so traffic preferred staying within the same zone whenever a healthy Pod was available there.

Without that awareness traffic was sometimes routed to a Pod in a different zone adding meaningful latency for no real benefit.

That single change measurably improved our p99 latency once traffic started staying local to the same zone whenever it reasonably could.
