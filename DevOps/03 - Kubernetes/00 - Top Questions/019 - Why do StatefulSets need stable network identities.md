# Why do StatefulSets need stable network identities

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-why-do-statefulsets-need-stable-network-identities

#### **Interviewer:**

Why do StatefulSets specifically need stable network identities?

#### **Himanshu:**

Because the applications that use them usually depend on knowing exactly which peer they are talking to.

A random IP that changes every restart would break that kind of peer to peer coordination.

#### **Interviewer:**

How does Kubernetes give each StatefulSet Pod a stable network identity?

#### **Himanshu:**

Through a stable DNS name built from the Pod's fixed ordinal name and the StatefulSet's headless Service.

Something like app-0.app-headless resolves consistently to that exact Pod every time regardless of restarts or rescheduling.

#### **Interviewer:**

What role does the headless Service specifically play in making that DNS name work?

#### **Himanshu:**

- A headless Service has no single ClusterIP of its own
- DNS queries against it return the individual Pod IPs directly instead of one shared virtual IP
- Combined with the StatefulSet's fixed Pod names this gives each Pod its own resolvable DNS entry

#### **Interviewer:**

What would break if a distributed system's nodes did not have this kind of stable identity?

#### **Himanshu:**

Cluster membership and leader election protocols would struggle since peers could not reliably tell who they were reconnecting to after a restart.

A node that restarted might appear to the rest of the cluster as a completely new unknown member instead of the same one rejoining. Causing unnecessary rebalancing or data movement.

#### **Interviewer:**

Have you relied on this stable identity behavior for a real distributed system in Kubernetes?

#### **Himanshu:**

Yes running Elasticsearch as a StatefulSet the cluster formation depended entirely on each node being able to consistently reach its peers by that stable DNS name.

When a node restarted it came back with the same identity and rejoined the cluster automatically without needing a manual rebalance.

Before we understood this properly we tried running it as a plain Deployment once and cluster formation was unreliable because peer identity kept shifting on every restart.
