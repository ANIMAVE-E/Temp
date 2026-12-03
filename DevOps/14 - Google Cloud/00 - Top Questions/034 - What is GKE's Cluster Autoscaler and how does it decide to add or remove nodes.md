# What is GKE's Cluster Autoscaler and how does it decide to add or remove nodes

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-gkes-cluster-autoscaler-and-how-does-it-decide-to-add-or-remove-nodes

#### **Interviewer:**

What is GKE's Cluster Autoscaler and how does it decide to add or remove nodes?

#### **Himanshu:**

Cluster Autoscaler adjusts the number of nodes in a GKE cluster automatically based on whether pods are unable to be scheduled.

It adds nodes when pods are pending due to insufficient capacity and removes nodes when they sit underutilized for a sustained period.

#### **Interviewer:**

Why does Cluster Autoscaler base its decision on pod scheduling failure rather than simply watching raw resource utilization directly?

#### **Himanshu:**

- Pod scheduling failure directly signals that current node capacity is truly insufficient for real demand
- Watching raw utilization alone might miss the specific signal of pods being unable to be placed
- That scheduling based signal ties the scaling decision directly to the real symptom that matters

#### **Interviewer:**

What would happen if Cluster Autoscaler was disabled on a cluster experiencing growing pod scheduling pressure?

#### **Himanshu:**

New pods would remain stuck pending indefinitely since nothing would automatically add the node capacity needed to schedule them.

That stuck state is exactly the problem Cluster Autoscaler exists to prevent through its automatic node capacity adjustment.

#### **Interviewer:**

Would you configure Cluster Autoscaler the same way for every node pool in a cluster regardless of the workload it hosts?

#### **Himanshu:**

Not necessarily since different node pools might warrant different minimum and maximum node count bounds based on their specific workload.

Matching those bounds to each pool's actual expected demand avoids either unnecessary cost or insufficient scaling headroom.

#### **Interviewer:**

Have you configured Cluster Autoscaler that successfully prevented pods from getting stuck pending during a real traffic spike?

#### **Himanshu:**

Yes a traffic spike triggered Cluster Autoscaler to add nodes automatically before pending pods ever became a visible problem for users.

Without that automatic scaling those pods would have remained stuck pending until someone manually added capacity to the cluster.

It was a clear demonstration of how well configured autoscaling prevents a capacity problem from ever becoming a visible incident.
