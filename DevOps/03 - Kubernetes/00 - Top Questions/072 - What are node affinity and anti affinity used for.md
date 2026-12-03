# What are node affinity and anti affinity used for

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-are-node-affinity-and-anti-affinity-used-for

#### **Interviewer:**

What are node affinity and anti affinity used for?

#### **Himanshu:**

Node affinity lets a Pod express a preference or requirement for specific kinds of nodes.

Anti affinity does the opposite. It lets a Pod avoid nodes matching certain criteria. Often used to spread replicas apart rather than group them together.

#### **Interviewer:**

Can you give a concrete example of node affinity being used in practice?

#### **Himanshu:**

- Requiring a Pod to run only on nodes with a specific hardware type like a GPU
- Preferring nodes in a specific availability zone without strictly requiring it
- Requiring nodes with a specific label applied for compliance or organizational reasons

#### **Interviewer:**

What is the actual difference between required and preferred affinity rules?

#### **Himanshu:**

Required rules are hard constraints. The Pod simply will not schedule at all unless a matching node exists.

Preferred rules are soft. The scheduler tries to honor them but will still schedule the Pod elsewhere if no matching node is available.

#### **Interviewer:**

Why would you use anti affinity specifically for spreading Pod replicas apart from each other?

#### **Himanshu:**

If every replica of a service landed on the exact same node a single node failure could take down every single replica at once.

Anti affinity between those replicas spreads them across different nodes instead. A single node failure then only affects a subset of replicas rather than all of them together.

#### **Interviewer:**

Have you used anti affinity for exactly this kind of resilience purpose in a real cluster?

#### **Himanshu:**

Yes for a critical service running three replicas we added anti affinity rules ensuring no two replicas ever landed on the same node.

A later real node failure took down exactly one replica out of three. The other two kept serving traffic completely normally the whole time.

Without that anti affinity rule that same node failure could have taken down more than one replica at once. It could possibly have even taken down all three if they had happened to land together.
