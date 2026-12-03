# What is a single point of failure and how would you identify one in an architecture

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-single-point-of-failure-and-how-would-you-identify-one-in-an-architecture

#### **Interviewer:**

What is a single point of failure and how would you identify one in an architecture?

#### **Himanshu:**

A single point of failure is any component whose failure alone takes down the entire system with no fallback.

Identifying one means tracing dependencies and asking what happens if each individual component disappears.

#### **Interviewer:**

Why is that tracing exercise something a team should do deliberately rather than assuming they already know the answer?

#### **Himanshu:**

- Architecture diagrams often go stale and miss dependencies added later without documentation
- Teams grow used to a system working and stop questioning what could bring it down
- A deliberate exercise surfaces hidden single points nobody thought to check recently

#### **Interviewer:**

Could you give an example of a subtle single point of failure that is easy to overlook?

#### **Himanshu:**

A shared configuration service that every microservice depends on even though each service looks independent on paper.

Nobody notices the shared dependency until that one service goes down and takes everything else with it.

#### **Interviewer:**

Once a single point of failure is identified what would you typically do about it?

#### **Himanshu:**

Add redundancy for that specific component or redesign the dependency so its failure no longer cascades.

Not every single point needs immediate fixing but each one should at least be a known and accepted risk.

#### **Interviewer:**

Have you found a serious single point of failure that nobody had previously noticed?

#### **Himanshu:**

Yes a critical authentication service turned out to run on a single unreplicated instance nobody had flagged before.

Adding redundancy for that one component closed what had quietly been the biggest risk in the entire platform.

It reinforced why regular architecture reviews matter even for systems that seem to be working fine.
