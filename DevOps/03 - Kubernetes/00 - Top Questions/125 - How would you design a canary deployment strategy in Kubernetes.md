# How would you design a canary deployment strategy in Kubernetes

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-design-a-canary-deployment-strategy-in-kubernetes

#### **Interviewer:**

How would you design a canary deployment strategy in Kubernetes?

#### **Himanshu:**

Run a small number of new version Pods alongside the existing stable version and route a small percentage of real traffic to them.

Monitor error rates and latency closely before gradually increasing that traffic percentage toward the new version.

#### **Interviewer:**

How would you implement that traffic split at a mechanical level using plain Kubernetes primitives?

#### **Himanshu:**

- Running two separate Deployments for stable and canary versions with matching labels for a shared Service
- Controlling the traffic split roughly through the relative replica counts of each Deployment
- A service mesh or ingress controller can give much finer grained percentage based control than replica count alone

#### **Interviewer:**

Why would replica count based traffic splitting be a fairly blunt way to control canary traffic percentage?

#### **Himanshu:**

Because Kubernetes Service load balancing is not perfectly even and replica count only gives you rough approximate control over the actual split.

A service mesh or smart ingress controller supporting explicit percentage based routing gives you much more precise and predictable control over exactly how much traffic the canary receives.

#### **Interviewer:**

What specific signals would you watch to decide whether a canary is safe to keep expanding?

#### **Himanshu:**

Error rate latency and any business specific metrics relevant to that particular service compared directly against the stable version's baseline.

Any meaningful regression in those signals should trigger an automatic or manual rollback rather than continuing to expand the canary's traffic share.

#### **Interviewer:**

Have you run a real canary deployment that caught a problem before it reached full production traffic?

#### **Himanshu:**

Yes a canary running at ten percent traffic showed a clear latency regression within minutes of rolling out.

We rolled it back immediately before it ever reached anywhere close to full traffic. Something that would have caused a much larger customer facing incident if we had deployed straight to one hundred percent.

That single catch was honestly what convinced a previously skeptical team that the extra process overhead of canary deployments was worth it.
