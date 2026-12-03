# What is the difference between Horizontal Pod Autoscaler and Cluster Autoscaler in GKE

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-horizontal-pod-autoscaler-and-cluster-autoscaler-in-gke

#### **Interviewer:**

What is the difference between Horizontal Pod Autoscaler and Cluster Autoscaler in GKE?

#### **Himanshu:**

Horizontal Pod Autoscaler adjusts the number of pod replicas for a specific workload based on observed resource usage like CPU.

Cluster Autoscaler adjusts the number of underlying nodes in the cluster based on whether pods are unable to be scheduled.

#### **Interviewer:**

Why do you need both of these different scaling mechanisms working together rather than relying on just one alone?

#### **Himanshu:**

- Horizontal Pod Autoscaler alone cannot add more pods if the cluster lacks the underlying node capacity to schedule them
- Cluster Autoscaler alone would add nodes but has no awareness of whether individual workloads truly need more replicas
- Together they scale both the workload replica count and the underlying infrastructure capacity that supports it

#### **Interviewer:**

What would happen if only Horizontal Pod Autoscaler was configured without Cluster Autoscaler also being enabled?

#### **Himanshu:**

New pods created by scaling up could remain stuck in a pending state if the cluster lacks enough node capacity to schedule them.

That gap is exactly why both autoscalers typically need to work together for scaling to function correctly under real load.

#### **Interviewer:**

Would you ever configure Horizontal Pod Autoscaler without Cluster Autoscaler for a specific reason?

#### **Himanshu:**

Yes if the cluster already has significant fixed spare node capacity that scaling pods alone can comfortably fit within.

In that case Cluster Autoscaler might add unnecessary complexity if node level scaling is truly never needed.

#### **Interviewer:**

Have you diagnosed a scaling problem that traced back to only one of these two autoscalers being properly configured?

#### **Himanshu:**

Yes pods were stuck pending during a traffic spike because Horizontal Pod Autoscaler had scaled up replicas but Cluster Autoscaler was not enabled.

Enabling Cluster Autoscaler alongside the existing pod autoscaler resolved that gap and let scaling work correctly end to end.

That incident reinforced why both mechanisms need to be configured together rather than assuming one alone covers full scaling needs.
