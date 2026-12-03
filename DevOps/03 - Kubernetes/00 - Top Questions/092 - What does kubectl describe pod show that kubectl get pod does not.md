# What does kubectl describe pod show that kubectl get pod does not

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-does-kubectl-describe-pod-show-that-kubectl-get-pod-does-not

#### **Interviewer:**

What does kubectl describe pod show that kubectl get pod does not?

#### **Himanshu:**

Kubectl get pod gives you a quick summary. Name status and a couple of other high level columns.

Kubectl describe pod gives you full detail including recent events container status and why something might currently be failing.

#### **Interviewer:**

What specific section of kubectl describe pod's output is usually the most useful when debugging a problem?

#### **Himanshu:**

- The Events section at the bottom showing recent scheduling and lifecycle events
- The Conditions section showing readiness and scheduling status
- The container status section showing the last termination reason if one recently crashed

#### **Interviewer:**

Why does that Events section disappear or become less useful after some time has passed?

#### **Himanshu:**

Because Kubernetes only retains events for a limited retention window by default before garbage collecting them.

If you are debugging something that happened hours ago the relevant events may already be gone by the time you run describe.

#### **Interviewer:**

What would you reach for if the events you needed have already expired?

#### **Himanshu:**

Cluster level logging or monitoring systems that captured and stored those events externally before Kubernetes garbage collected them.

This is honestly a strong argument for shipping cluster events to a persistent logging backend rather than relying on kubectl describe alone for anything beyond very recent debugging.

#### **Interviewer:**

Have you relied on kubectl describe pod to solve a real debugging problem?

#### **Himanshu:**

Yes a Pod was stuck pending and kubectl get pod just showed the pending status with no explanation at all.

Running kubectl describe against it showed a scheduling event explaining exactly which resource constraint was preventing it from being placed on any available node.

That single describe command turned a confusing mystery into an obvious two minute fix once we saw the actual reason spelled out in the events.
