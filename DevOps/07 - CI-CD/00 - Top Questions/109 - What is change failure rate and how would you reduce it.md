# What is change failure rate and how would you reduce it

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-change-failure-rate-and-how-would-you-reduce-it

#### **Interviewer:**

What is change failure rate and how would you reduce it?

#### **Himanshu:**

Change failure rate measures what portion of deployments cause a failure requiring a rollback fix or incident response.

Reducing it means catching problems before deployment through better testing staged rollouts and smaller safer changes.

#### **Interviewer:**

Why would smaller changes help reduce change failure rate specifically?

#### **Himanshu:**

- A smaller change has less surface area for something to go wrong
- It is easier to review and test thoroughly than a large bundled change
- A smaller change is also easier to roll back cleanly if it does fail

#### **Interviewer:**

What role would staged rollouts play in reducing change failure rate?

#### **Himanshu:**

Staged rollouts expose a change to a small slice of real traffic first. A real problem gets caught before it affects everyone.

That limits the blast radius of a failure and often prevents it from even counting as a full incident.

#### **Interviewer:**

Would you consider a rollback itself as a change failure or as the fix for one?

#### **Himanshu:**

The deployment that required the rollback counts as the failure. The rollback itself is the recovery action taken in response.

Tracking it that way keeps the metric focused on catching what caused harm rather than punishing the safe response to it.

#### **Interviewer:**

Have you worked on reducing a high change failure rate on a real team?

#### **Himanshu:**

Yes a team I worked with had a high change failure rate driven mostly by large infrequent releases bundling many changes together.

Moving to smaller more frequent deployments alongside staged rollouts cut that failure rate down significantly within a few months.

Each individual change became easier to reason about which meant fewer surprises once it reached real production traffic.
