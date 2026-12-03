# How would you debug a Pod stuck in Pending state

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-debug-a-pod-stuck-in-pending-state

#### **Interviewer:**

How would you debug a Pod stuck in Pending state?

#### **Himanshu:**

Pending means the scheduler has not placed it on a node yet.

Kubectl describe pod is the first step. Its events section almost always explains exactly why scheduling has not happened.

#### **Interviewer:**

What are the most common actual reasons a Pod would stay stuck in Pending?

#### **Himanshu:**

- Insufficient resources. No node currently has enough free CPU or memory to satisfy the Pod's requests
- A node selector or affinity rule that no currently available node satisfies
- A taint on every available node that the Pod lacks a matching toleration for
- An unbound PersistentVolumeClaim that cannot currently find a matching volume

#### **Interviewer:**

How would you distinguish between an insufficient resources problem and a node selector mismatch just from the events message?

#### **Himanshu:**

The scheduler's own message is usually quite explicit about the actual reason.

Insufficient resources typically says something like insufficient cpu or insufficient memory directly.

A selector or affinity mismatch instead says something like node affinity did not match. It might simply report that no nodes were available matching the specified criteria.

#### **Interviewer:**

If it does turn out to be an insufficient resources issue what would you do about it?

#### **Himanshu:**

Check whether the cluster needs more capacity or whether the Pod's own requests are simply set unrealistically high for what it needs.

If capacity truly is the real issue adding more nodes or enabling cluster autoscaling addresses it directly rather than just adjusting the Pod's own requested values.

#### **Interviewer:**

Have you debugged a real Pod stuck in Pending and what turned out to be the actual cause?

#### **Himanshu:**

Yes a Pod stayed Pending for several minutes and describe pod showed insufficient memory across every node in the cluster.

It turned out a separate unrelated batch job had temporarily consumed far more memory than expected across the cluster right around that same time.

Once that batch job finished and released its memory the Pod scheduled normally on its own without any manual intervention being needed at all.
