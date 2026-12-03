# How does the scheduler decide which node to place a Pod on

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-does-the-scheduler-decide-which-node-to-place-a-pod-on

#### **Interviewer:**

How does the Kubernetes scheduler decide which node to place a Pod on?

#### **Himanshu:**

It works in two broad phases. Filtering. Scoring.

Filtering eliminates nodes that cannot run the Pod at all. Scoring ranks the remaining valid candidates to pick the actual best one.

#### **Interviewer:**

What kinds of things would eliminate a node during that filtering phase?

#### **Himanshu:**

- Not having enough free CPU or memory to satisfy the Pod's resource requests
- A taint the Pod does not have a matching toleration for
- A node selector or required affinity rule the node simply does not satisfy
- A port conflict if the Pod needs a specific host port already in use on that node

#### **Interviewer:**

Once filtering narrows things down to a set of valid candidate nodes how does the actual scoring phase pick between them?

#### **Himanshu:**

Multiple scoring factors get combined together. Things like how evenly balanced resource usage would be across the cluster after placing this Pod.

Preferred affinity and anti affinity rules also factor into that scoring rather than acting as an absolute pass or fail filter the way required rules do.

The node with the highest combined score ultimately wins and gets the Pod.

#### **Interviewer:**

Can this default scheduling behavior be customized for specific unusual needs?

#### **Himanshu:**

Yes. Kubernetes supports custom schedulers and scheduling profiles for more specialized real requirements.

You can run an entirely separate custom scheduler alongside the default one and specifically direct certain Pods to use it instead through a simple field in the Pod spec.

#### **Interviewer:**

Have you had to think carefully about scheduling behavior for a real workload?

#### **Himanshu:**

Yes for a set of latency sensitive Pods we used anti affinity rules to deliberately spread them across different nodes.

Preventing multiple replicas from accidentally landing on the exact same physical node where a single node failure could have taken out several replicas at once.

That deliberate spreading meaningfully improved our actual real resilience to any single node failure within the cluster.
