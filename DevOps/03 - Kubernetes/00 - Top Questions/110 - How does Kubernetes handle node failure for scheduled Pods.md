# How does Kubernetes handle node failure for scheduled Pods

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-does-kubernetes-handle-node-failure-for-scheduled-pods

#### **Interviewer:**

How does Kubernetes handle node failure for Pods that were scheduled there?

#### **Himanshu:**

The node controller notices the node has stopped reporting a heartbeat and eventually marks it as unreachable.

After a grace period Pods that belonged to controllers like Deployments get rescheduled onto healthy nodes.

#### **Interviewer:**

Why does Kubernetes wait for a grace period rather than immediately rescheduling Pods the moment a node stops responding?

#### **Himanshu:**

Because a brief network blip could make a perfectly healthy node temporarily look unreachable.

Rescheduling too eagerly could mean running duplicate Pods if the original node comes back seconds later. The grace period avoids that kind of premature duplication.

#### **Interviewer:**

What happens to a StatefulSet's Pods differently compared to a Deployment's Pods during this same kind of node failure?

#### **Himanshu:**

- A StatefulSet is more cautious about rescheduling since it must guarantee only one instance of each Pod identity exists at a time
- It may wait longer to be certain the old Pod is truly gone before creating its replacement
- This caution exists specifically to avoid two Pods with the same stable identity running simultaneously

#### **Interviewer:**

Does the application itself notice anything different during this node failure and recovery process?

#### **Himanshu:**

From the application's perspective it just sees some replicas briefly missing until new ones come up elsewhere.

As long as the workload has enough remaining healthy replicas during that window real user traffic typically continues without any visible disruption at all.

#### **Interviewer:**

Have you experienced a real node failure and watched Kubernetes handle the recovery?

#### **Himanshu:**

Yes a node in our cluster became unreachable due to an underlying cloud provider hardware issue.

Within a few minutes the node controller marked it unhealthy and the scheduler placed replacement Pods on other healthy nodes automatically without anyone needing to intervene manually.

The whole recovery happened quickly enough that our monitoring barely registered any dip in overall service capacity.
