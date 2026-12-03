# What is the difference between cordon and drain

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-cordon-and-drain

#### **Interviewer:**

What is the actual difference between cordon and drain?

#### **Himanshu:**

Cordon marks a node as unschedulable so no new Pods land there. It does not touch Pods already running on it.

Drain does both. It cordons the node and then evicts the existing Pods off it as well.

#### **Interviewer:**

When would you want to cordon a node without also draining it right away?

#### **Himanshu:**

- Investigating a suspected hardware issue without disrupting currently running workloads yet
- Preparing for a maintenance window that has not started yet but you want to stop new scheduling now
- Testing whether a node issue is affecting new Pods before deciding to evict existing ones

#### **Interviewer:**

Does cordoning a node affect Pods that were already scheduled there before the cordon happened?

#### **Himanshu:**

No they keep running completely normally. Cordon only affects future scheduling decisions.

This is exactly why cordon is the safer first step when you are not yet certain you want to move workloads off a node.

#### **Interviewer:**

What would go wrong if you drained a node immediately without cordoning it first as a separate step?

#### **Himanshu:**

Nothing necessarily goes wrong since drain includes cordoning as part of its own process automatically.

The two step approach is mainly useful when you specifically want a pause between stopping new scheduling and evicting existing Pods.

#### **Interviewer:**

Have you used cordon on its own separately from drain in a real situation?

#### **Himanshu:**

Yes when investigating a node with intermittent networking issues we cordoned it first to stop new Pods landing there while we gathered diagnostics.

Once we confirmed the issue was real and needed hardware replacement we proceeded to a full drain to move the existing workloads off before taking it out of service.

That two step approach gave us time to properly diagnose the problem without rushing into evicting Pods before we were even sure it was necessary.
