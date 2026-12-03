# What is the difference between a canary release and a progressive rollout

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-a-canary-release-and-a-progressive-rollout

#### **Interviewer:**

What is the difference between a canary release and a progressive rollout?

#### **Himanshu:**

A canary release tests a change on a small fixed group first while a progressive rollout gradually expands the exposed traffic.

A canary is often a specific early stage within a broader progressive rollout rather than a wholly separate technique.

#### **Interviewer:**

Why would a team use both a canary stage and a broader progressive rollout together rather than choosing just one?

#### **Himanshu:**

- A canary catches obvious problems quickly with minimal exposure before anything else happens
- The broader progressive rollout then handles the safe gradual expansion once the canary passes
- Together they give both an early filter and a controlled path to full release

#### **Interviewer:**

What would make a good canary group for testing a change before wider rollout?

#### **Himanshu:**

A group representative of real production traffic patterns rather than an unusual or unrepresentative slice of users.

An unrepresentative canary group risks missing problems that only appear under typical real world conditions.

#### **Interviewer:**

Would internal employees make a good canary group for most consumer facing changes?

#### **Himanshu:**

They can help catch obvious bugs but their usage patterns often differ significantly from real customers.

Relying only on internal canary traffic risks missing issues that only surface with real customer behavior.

#### **Interviewer:**

Have you used a canary release that caught a problem a broader progressive rollout might have missed at first?

#### **Himanshu:**

Yes a canary group revealed a rare crash tied to a specific device type before it ever reached wider traffic.

That early narrow signal let us fix the bug before it could have affected a much larger population of users.

It reinforced why an early canary stage adds real value even within a broader progressive rollout strategy.
