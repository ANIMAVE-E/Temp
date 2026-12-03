# How does HPA decide when to scale Pods up or down

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-does-hpa-decide-when-to-scale-pods-up-or-down

#### **Interviewer:**

How does HPA decide when to scale Pods up or down?

#### **Himanshu:**

It polls the metrics server periodically for current resource usage across the target Pods.

It then computes a desired replica count using a ratio between current usage and the target you configured.

#### **Interviewer:**

Can you walk through the math it uses to compute that desired replica count?

#### **Himanshu:**

Desired replicas equals current replicas multiplied by current metric value divided by target metric value.

So if four replicas are running at eighty percent CPU against a target of fifty percent it would compute roughly six or seven replicas as the new desired count.

#### **Interviewer:**

Where does that current metric value come from? Is it read directly from the kubelet?

#### **Himanshu:**

- The metrics server aggregates resource usage from every node's kubelet
- HPA queries the metrics server's API rather than talking to kubelets directly
- Custom metrics come from an external metrics adapter rather than the core metrics server

#### **Interviewer:**

Why does HPA avoid scaling down aggressively the moment usage dips even briefly?

#### **Himanshu:**

Because scaling down too quickly on a brief dip could mean removing capacity right before the next spike arrives.

It applies a default stabilization window on scale down decisions specifically to smooth out that kind of noisy short term fluctuation.

#### **Interviewer:**

Have you tuned HPA behavior beyond just the basic target metric?

#### **Himanshu:**

Yes for a workload with spiky traffic we adjusted the scale up stabilization window down from its default so new capacity arrived faster during sudden spikes.

We left the scale down window at a more conservative default since removing capacity too eagerly had caused a brief capacity shortfall for us once before.

That asymmetric tuning between scale up speed and scale down caution turned out to matter a lot more than we initially expected.
