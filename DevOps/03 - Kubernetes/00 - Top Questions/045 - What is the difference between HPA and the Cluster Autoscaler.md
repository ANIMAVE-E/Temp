# What is the difference between HPA and the Cluster Autoscaler

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-hpa-and-the-cluster-autoscaler

#### **Interviewer:**

What is the actual difference between HPA and the Cluster Autoscaler?

#### **Himanshu:**

HPA changes how many Pods a workload runs based on observed metrics.

The Cluster Autoscaler changes how many nodes the cluster has based on whether existing Pods can be scheduled.

#### **Interviewer:**

How do these two work together during a real traffic spike?

#### **Himanshu:**

HPA notices rising metrics and requests more Pod replicas first.

If the existing nodes do not have enough spare capacity to schedule those new Pods the Cluster Autoscaler then notices Pods stuck pending and adds new nodes to fit them.

#### **Interviewer:**

What would happen if a cluster only had HPA configured without any Cluster Autoscaler at all?

#### **Himanshu:**

- HPA would still create new Pod replicas as usual
- Those Pods would stay stuck in a pending state once existing nodes ran out of capacity
- Scaling would effectively stop working past whatever capacity the fixed node pool already had

#### **Interviewer:**

Does the Cluster Autoscaler also remove nodes when they are no longer needed rather than just adding them?

#### **Himanshu:**

Yes it continuously checks for nodes that are underutilized and could have their Pods safely rescheduled elsewhere.

If it finds one it can drain and remove that node to save cost. As long as doing so would not violate any PodDisruptionBudget.

#### **Interviewer:**

Have you seen these two systems working together in a real scaling event?

#### **Himanshu:**

Yes during a product launch traffic spike HPA scaled our API service from six replicas to over twenty within a few minutes.

The Cluster Autoscaler noticed the resulting pending Pods and added three new nodes to the pool to fit them all.

Watching both systems react automatically without any manual intervention was honestly the moment autoscaling stopped feeling theoretical to the rest of our team.
