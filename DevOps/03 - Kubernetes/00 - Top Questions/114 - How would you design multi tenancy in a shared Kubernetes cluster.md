# How would you design multi tenancy in a shared Kubernetes cluster

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-design-multi-tenancy-in-a-shared-kubernetes-cluster

#### **Interviewer:**

How would you design multi tenancy in a shared Kubernetes cluster?

#### **Himanshu:**

Starting with namespace isolation per tenant combined with RBAC restricting each tenant to only their own namespace.

Adding ResourceQuotas and NetworkPolicies on top so tenants cannot starve each other of resources or reach each other's workloads.

#### **Interviewer:**

What are the actual building blocks that together make up a reasonably solid multi tenant design?

#### **Himanshu:**

- Namespace per tenant for logical separation
- RBAC scoped to each tenant's own namespace
- ResourceQuotas preventing one tenant from consuming disproportionate cluster resources
- NetworkPolicies preventing unwanted cross tenant network traffic

#### **Interviewer:**

Is namespace based isolation enough for tenants that do not trust each other at all?

#### **Himanshu:**

Not fully. Namespace isolation is a soft boundary since tenants still share the same underlying nodes and kernel.

For untrusted tenants you would need something stronger like separate node pools or even separate clusters entirely rather than relying on namespace boundaries alone.

#### **Interviewer:**

What real world scenario would push a team from soft multi tenancy toward that stronger separate cluster approach?

#### **Himanshu:**

Hosting external or competing customers where a security breach in one tenant absolutely cannot be allowed to affect another.

Internal teams within the same company can usually tolerate soft multi tenancy just fine since the trust level between them is naturally much higher.

#### **Interviewer:**

Have you designed a multi tenant setup for a real shared cluster and what tradeoff did you have to navigate?

#### **Himanshu:**

Yes for a cluster shared across several internal teams we used namespace isolation with RBAC and ResourceQuotas which worked well given the reasonably high trust between those teams.

The tradeoff was accepting that a misbehaving workload from one team could still theoretically affect node level resources shared with another team's workload if not carefully bounded.

Being upfront with every team about that limitation was important so nobody assumed a stronger isolation guarantee than what the setup provided.
