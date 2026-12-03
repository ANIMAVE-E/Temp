# What is deployment frequency and why is it considered a DORA metric

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-deployment-frequency-and-why-is-it-considered-a-dora-metric

#### **Interviewer:**

What is deployment frequency and why is it considered a DORA metric?

#### **Himanshu:**

Deployment frequency measures how often a team ships code to production over a given period.

It is a DORA metric because it correlates with real delivery performance. Teams shipping more frequently tend to move faster with lower actual risk per release.

#### **Interviewer:**

Why would shipping more frequently correlate with lower risk rather than higher risk?

#### **Himanshu:**

- Smaller more frequent releases contain fewer changes each
- A smaller change is easier to review test and roll back if something goes wrong
- Infrequent large releases bundle risk together making failures harder to isolate

#### **Interviewer:**

What would low deployment frequency signal about a team or organization?

#### **Himanshu:**

It often signals a slow or risky release process. Perhaps manual gates heavy approval chains or a pipeline nobody trusts.

Teams with low deployment frequency tend to batch changes together which increases risk rather than reducing it.

#### **Interviewer:**

Would you push every team toward the highest possible deployment frequency regardless of context?

#### **Himanshu:**

Not blindly. The goal is matching frequency to what the team and system can support safely rather than chasing a number.

A mature team shipping many times a day with strong automated safeguards looks very different from one rushing releases without real readiness.

#### **Interviewer:**

Have you worked with a team on improving their deployment frequency and what changed as a result?

#### **Himanshu:**

Yes a team I worked with was releasing monthly due to heavy manual approval steps in their release process.

We automated much of that approval through better testing and staged rollouts which let them move to shipping several times a week.

Incidents became easier to isolate since each release contained a much smaller set of changes than before.
