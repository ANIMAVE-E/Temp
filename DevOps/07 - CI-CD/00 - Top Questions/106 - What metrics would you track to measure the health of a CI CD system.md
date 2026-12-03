# What metrics would you track to measure the health of a CI CD system

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-metrics-would-you-track-to-measure-the-health-of-a-ci-cd-system

#### **Interviewer:**

What metrics would you track to measure the health of a CI CD system?

#### **Himanshu:**

- Pipeline success rate to see how often builds complete cleanly
- Job duration and queue time to track speed and capacity
- Deployment frequency and change failure rate as broader delivery health signals

Together these paint a picture of whether the pipeline is fast reliable and trusted by the team using it.

#### **Interviewer:**

Why would you track deployment frequency as part of pipeline health rather than just raw pipeline speed?

#### **Himanshu:**

Because raw speed alone does not tell you whether the pipeline is being used effectively to ship real value.

Deployment frequency reflects whether the pipeline enables the team to release confidently and often rather than sitting idle.

#### **Interviewer:**

What would a low pipeline success rate tell you about the system?

#### **Himanshu:**

It signals either flaky tests unreliable infrastructure or code quality issues slipping through before ever reaching the pipeline.

Digging into which specific stage is failing most often usually reveals the actual root cause worth fixing first.

#### **Interviewer:**

Would you treat all of these metrics with equal weight or prioritize some over others?

#### **Himanshu:**

Priority depends on what is hurting the team most. A team blocked by flaky failures cares more about success rate than raw speed.

I would start by asking developers what frustrates them most about the pipeline before deciding which metric to prioritize.

#### **Interviewer:**

Have you set up this kind of health tracking for a real CI CD system before?

#### **Himanshu:**

Yes we built a dashboard tracking success rate duration queue time and deployment frequency across our pipeline.

It revealed our success rate was lower than we assumed due to a handful of consistently flaky tests dragging the average down.

Fixing those specific tests measurably improved our pipeline health metrics and developer trust in the system overall.
