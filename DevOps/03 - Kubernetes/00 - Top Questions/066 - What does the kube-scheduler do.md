# What does the kube-scheduler do

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-does-the-kube-scheduler-do

#### **Interviewer:**

What does the kube-scheduler do?

#### **Himanshu:**

It watches for newly created Pods that have not yet been assigned to a node and picks the best node for each one.

It considers resource availability constraints and any scheduling rules defined on that Pod.

#### **Interviewer:**

What goes into the scheduler's decision of which node is the best fit for a given Pod?

#### **Himanshu:**

- Filtering out nodes that do not have enough free CPU or memory for the Pod's requests
- Filtering based on node selectors affinity rules and taints or tolerations
- Scoring the remaining eligible nodes to pick the actual best fit among them

#### **Interviewer:**

What happens if the scheduler cannot find any node that satisfies a Pod's requirements at all?

#### **Himanshu:**

The Pod stays in a pending state and the scheduler keeps retrying periodically as cluster conditions change.

If a Cluster Autoscaler is configured it can notice that pending Pod and provision a new node specifically to fit it.

#### **Interviewer:**

Can the scheduler's default behavior be customized for workloads with unusual placement needs?

#### **Himanshu:**

Yes through custom scheduling profiles or by running a completely separate custom scheduler for specific workloads that need it.

Most teams never need this though. The default scheduler's built in affinity and taint mechanisms cover the vast majority of real world placement requirements.

#### **Interviewer:**

Have you run into a real scheduling problem where Pods would not place onto any node?

#### **Himanshu:**

Yes a batch of Pods stayed pending because their memory requests were set higher than any single node in the cluster had available.

Describing the Pod showed the exact scheduling failure reason listing insufficient memory across every node the scheduler had considered.

Lowering the memory request to a realistic value based on actual usage resolved it immediately once we redeployed.
