# How would you handle a noisy neighbor problem in a shared multi tenant infrastructure

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-handle-a-noisy-neighbor-problem-in-a-shared-multi-tenant-infrastructure

#### **Interviewer:**

How would you handle a noisy neighbor problem in a shared multi tenant infrastructure?

#### **Himanshu:**

Set resource limits and quotas per tenant so one workload cannot consume shared capacity meant for everyone else.

Monitoring per tenant resource usage also helps catch a noisy neighbor before it visibly impacts other tenants.

#### **Interviewer:**

Why does a shared infrastructure without per tenant limits create such a fragile situation for everyone using it?

#### **Himanshu:**

- One misbehaving or unusually heavy workload can silently starve every other tenant of shared capacity
- Without limits there is no fair boundary protecting tenants from each other's usage spikes
- The impact often looks confusing since the affected tenant did nothing wrong themselves

#### **Interviewer:**

What technical mechanisms would you use to enforce per tenant resource boundaries?

#### **Himanshu:**

Container resource limits network throttling and storage IO quotas depending on which resource is being shared.

The right mechanism depends on the specific shared resource causing contention in that particular infrastructure.

#### **Interviewer:**

How would you detect a noisy neighbor problem before tenants start reporting degraded performance themselves?

#### **Himanshu:**

Per tenant dashboards comparing resource consumption against their allocated quota reveal the problem early.

Catching it through monitoring rather than customer complaints protects trust in the shared platform overall.

#### **Interviewer:**

Have you diagnosed and fixed a real noisy neighbor problem affecting multiple tenants on shared infrastructure?

#### **Himanshu:**

Yes one tenant's batch job was consuming disk IO far beyond their fair share and slowing down every other tenant.

Adding IO throttling per tenant immediately restored consistent performance for everyone sharing that same infrastructure.

That incident is exactly why I now push for strict per tenant limits on any truly shared infrastructure.
