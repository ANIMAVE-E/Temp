# How would you reduce the risk of a deployment causing an incident

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-reduce-the-risk-of-a-deployment-causing-an-incident

#### **Interviewer:**

How would you reduce the risk of a deployment causing an incident?

#### **Himanshu:**

Deploy gradually to a small slice of traffic first and monitor closely before expanding to everyone.

Combine that with automated rollback triggers so a bad deployment gets reverted before most users are affected.

#### **Interviewer:**

Why does gradual deployment reduce risk more effectively than deploying to all traffic simultaneously?

#### **Himanshu:**

- A small initial slice limits how many users are exposed if something goes wrong
- Problems surface with real production traffic in a contained and recoverable way
- Expanding gradually gives the team time to catch issues before the blast radius grows large

#### **Interviewer:**

What signals would you watch during a gradual rollout to decide whether to continue or roll back?

#### **Himanshu:**

Error rates latency and any business specific metrics tied directly to the feature being deployed.

Automated thresholds on those signals remove the delay of waiting for a human to notice something is wrong.

#### **Interviewer:**

Would you say deployment risk reduction is purely a tooling problem or does process matter too?

#### **Himanshu:**

Both matter since good tooling without a disciplined rollout process still leaves room for risky shortcuts.

A team needs both the automation and the cultural discipline to use it consistently.

#### **Interviewer:**

Have you reduced deployment risk on a team that previously deployed everything all at once?

#### **Himanshu:**

Yes a team used to deploy directly to full production and suffered frequent incidents from bad releases.

Introducing a gradual rollout with automated error monitoring cut deployment related incidents by more than half.

That change alone did more for the team's reliability than any single feature improvement we shipped that year.
