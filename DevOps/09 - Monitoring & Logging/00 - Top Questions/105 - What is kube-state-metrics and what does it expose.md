# What is kube-state-metrics and what does it expose

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-kube-state-metrics-and-what-does-it-expose

#### **Interviewer:**

What is kube-state-metrics and what does it expose?

#### **Himanshu:**

It is a service that watches the Kubernetes API and exposes cluster object state as Prometheus metrics.

That includes things like deployment replica counts pod status and resource requests across the cluster.

#### **Interviewer:**

Why is this different from the node exporter or metrics server also commonly used in Kubernetes clusters?

#### **Himanshu:**

- The node exporter reports host level resource usage rather than Kubernetes object state
- Metrics server reports live resource usage for autoscaling decisions
- Kube-state-metrics reports the declared and current state of Kubernetes objects themselves

#### **Interviewer:**

What kind of problem would kube-state-metrics data specifically help you catch?

#### **Himanshu:**

A deployment stuck with fewer ready replicas than desired for longer than expected.

That gap between desired and actual replica count is exactly the kind of state kube-state-metrics exposes directly.

#### **Interviewer:**

Would you alert directly on raw kube-state-metrics data or build derived signals from it first?

#### **Himanshu:**

Deriving a signal like desired versus ready replica mismatch tends to be more directly actionable than raw counts alone.

That derived view turns raw object state into something someone can immediately understand and act on.

#### **Interviewer:**

Have you used kube-state-metrics to catch a real deployment problem in production?

#### **Himanshu:**

Yes an alert built on replica mismatch caught a deployment stuck rolling out due to a failing readiness probe.

Without that signal the stuck rollout might have gone unnoticed until someone happened to check manually.

It became one of the first dashboards we checked whenever a deployment seemed to be taking longer than usual.
