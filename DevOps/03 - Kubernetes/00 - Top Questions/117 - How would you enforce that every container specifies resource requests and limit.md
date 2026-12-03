# How would you enforce that every container specifies resource requests and limits

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-enforce-that-every-container-specifies-resource-requests-and-limits

#### **Interviewer:**

How would you enforce that every container in a namespace specifies resource requests and limits?

#### **Himanshu:**

Applying a ResourceQuota to that namespace which forces every Pod to have explicit requests before it will even be accepted.

Pairing it with a LimitRange to supply sensible defaults for anyone who forgets to set them explicitly themselves.

#### **Interviewer:**

What happens if someone tries creating a Pod without any resource requests in a namespace that has this enforcement in place?

#### **Himanshu:**

With just a ResourceQuota in place and no LimitRange the Pod creation would be rejected outright.

With a LimitRange also configured the missing values get automatically filled in with the configured defaults instead of failing.

#### **Interviewer:**

Are there other enforcement mechanisms beyond ResourceQuota and LimitRange that teams use for this same purpose?

#### **Himanshu:**

- Admission control policies through tools like OPA Gatekeeper or Kyverno
- These can enforce more nuanced custom rules beyond what LimitRange alone can express
- CI pipeline checks that validate manifests before they are ever applied to the cluster

#### **Interviewer:**

Why would a team reach for a policy engine like OPA Gatekeeper rather than just relying on LimitRange alone?

#### **Himanshu:**

Because LimitRange can only really enforce simple numeric bounds. A policy engine can express much richer custom rules.

Something like requiring specific labels alongside resource requests or enforcing different rules for different workload types is beyond what LimitRange alone was ever designed to do.

#### **Interviewer:**

Have you rolled out this kind of enforcement across a real cluster and what did it catch?

#### **Himanshu:**

Yes we rolled out a ResourceQuota and LimitRange combination across every application namespace after finding several services running with no resource requests at all.

It immediately caught a handful of Deployments that would have silently defaulted to BestEffort QoS and been first in line for eviction under any real resource pressure.

Fixing those before the enforcement mattered rather than discovering it during a real incident was exactly the point of rolling it out proactively.
