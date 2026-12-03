# What is a ReplicaSet

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-replicaset

#### **Interviewer:**

What is a ReplicaSet?

#### **Himanshu:**

It is a controller that ensures a specified number of identical Pod replicas are running at any given time.

If a Pod it manages dies or gets deleted the ReplicaSet notices and creates a replacement to maintain the desired count.

#### **Interviewer:**

How does a ReplicaSet know which Pods it is responsible for managing?

#### **Himanshu:**

Through label selectors. The ReplicaSet defines a set of labels and considers any Pod matching those labels to be under its management.

It continuously compares the actual count of matching Pods against its desired count and creates or deletes Pods to close any gap.

#### **Interviewer:**

What would happen if you manually deleted a Pod that a ReplicaSet is managing?

#### **Himanshu:**

The ReplicaSet notices the count has dropped below its desired number almost immediately.

It creates a brand new Pod to replace the deleted one. The specific Pod you deleted is gone forever but the desired total count is restored.

#### **Interviewer:**

What would happen instead if you manually created a new Pod with labels matching an existing ReplicaSet's selector?

#### **Himanshu:**

- The ReplicaSet would notice it now has more matching Pods than its desired count
- It would delete one of the Pods to bring the count back down not necessarily the one you just created
- This is exactly why manually managing Pods that a ReplicaSet already controls tends to produce confusing surprising behavior

#### **Interviewer:**

Have you run into that exact confusing surprise from manually creating a Pod matching an existing ReplicaSet's labels?

#### **Himanshu:**

Yes I once created a test Pod using the same labels as an existing Deployment purely for a quick experiment.

The underlying ReplicaSet immediately treated my test Pod as one of its own managed replicas. It then deleted a different production Pod to keep the count correct.

That was a useful lesson in always using distinct labels for anything not meant to be managed by an existing controller.
