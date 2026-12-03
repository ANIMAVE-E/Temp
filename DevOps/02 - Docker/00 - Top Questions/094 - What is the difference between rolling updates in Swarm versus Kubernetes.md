# What is the difference between rolling updates in Swarm versus Kubernetes

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-rolling-updates-in-swarm-versus-kubernetes

#### **Interviewer:**

What is the difference between how rolling updates work in Swarm compared to Kubernetes?

#### **Himanshu:**

Both share the same core idea of gradually replacing old instances with new ones rather than switching everything at once.

Kubernetes offers noticeably more granular control over exactly how that rollout happens.

#### **Interviewer:**

What specific configuration options does Kubernetes offer that Swarm does not have an equivalent for?

#### **Himanshu:**

- MaxSurge controls how many extra pods beyond the desired replica count can exist temporarily during the rollout
- MaxUnavailable controls how many existing pods can be down simultaneously at any point during the rollout
- Readiness and liveness probes integrated directly into the rollout decision logic
- Fine grained control over rollout pause resume and rollback behavior at any point

#### **Interviewer:**

Does Swarm's simpler rolling update mechanism still support automatic rollback if a new version turns out to be broken?

#### **Himanshu:**

Yes. Swarm does support an automatic rollback trigger if a configured number of tasks fail during the update.

It is less sophisticated than Kubernetes's own equivalent rollback capabilities.

#### **Interviewer:**

Given Kubernetes clearly offers more capability here does that mean Swarm's rolling updates are inadequate for real production use?

#### **Himanshu:**

Not inadequate at all. For many simpler deployment scenarios Swarm's more basic mechanism is completely sufficient.

The real question is whether you specifically need Kubernetes's finer grained control.

#### **Interviewer:**

Have you operated rolling updates under both systems and did you notice a real tangible difference in practice?

#### **Himanshu:**

Yes. Under Swarm rolling updates worked reliably but we occasionally wanted more granular control over how many replicas could be briefly unavailable.

After moving to Kubernetes being able to tune maxSurge and maxUnavailable per service gave us noticeably smoother rollouts.
