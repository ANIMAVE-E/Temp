# What does the kube-controller-manager do

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-does-the-kube-controller-manager-do

#### **Interviewer:**

What does the kube-controller-manager do?

#### **Himanshu:**

It runs the various controllers that continuously reconcile actual cluster state toward the desired state stored in etcd.

Things like the Deployment controller the Node controller and the ReplicaSet controller all run inside it.

#### **Interviewer:**

Can you explain what one of those specific controllers does day to day?

#### **Himanshu:**

The ReplicaSet controller for example constantly compares how many Pods are running against how many the ReplicaSet says should exist.

If a Pod disappears it creates a replacement. If there are too many it terminates the extras. All without anyone needing to trigger it manually.

#### **Interviewer:**

Why are all these different controllers bundled into one single process rather than running independently?

#### **Himanshu:**

- Simplifies deployment and lifecycle management of the control plane
- Each controller still runs its own independent reconciliation loop internally
- They just happen to share one process and one leader election mechanism for high availability

#### **Interviewer:**

What does that reconciliation loop pattern look like at a conceptual level across all these controllers?

#### **Himanshu:**

Watch for the current state. Compare it against the desired state. Take whatever action closes the gap. Then repeat continuously forever.

This same simple loop pattern is what powers almost everything self healing about Kubernetes.

#### **Interviewer:**

Have you observed a controller reconciling drift in a real cluster?

#### **Himanshu:**

Yes someone manually deleted a Pod belonging to a Deployment during a debugging session expecting it to just stay gone.

Within seconds the ReplicaSet controller created a fresh replacement Pod automatically since the desired replica count had not changed at all.

It was a good live demonstration for a newer engineer of exactly what that reconciliation loop means in practice.
