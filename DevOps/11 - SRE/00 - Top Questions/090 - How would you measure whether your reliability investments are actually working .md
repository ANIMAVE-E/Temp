# How would you measure whether your reliability investments are actually working over time

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-measure-whether-your-reliability-investments-are-actually-working-over-time

#### **Interviewer:**

How would you measure whether your reliability investments are working over time?

#### **Himanshu:**

Track incident frequency severity and recovery time trends before and after a given investment was made.

A real improvement should show up as a measurable trend rather than a one time anecdote about a single fixed issue.

#### **Interviewer:**

Why is trend data over time more convincing than pointing to a single incident that a fix resolved successfully?

#### **Himanshu:**

- A single fixed incident could just be coincidence or natural variation in the overall pattern
- Trends filter out that noise and reveal whether the underlying reliability is truly improving
- Leadership is far more persuaded by a sustained trend than by one isolated success story

#### **Interviewer:**

What specific metrics would you track to build this kind of longitudinal reliability picture?

#### **Himanshu:**

SLO attainment error budget consumption incident count and mean time to recovery tracked consistently every quarter.

Consistency in how those metrics are tracked over time is essential for the trend to be meaningful at all.

#### **Interviewer:**

How would you handle a situation where the data shows a reliability investment did not improve the trend as expected?

#### **Himanshu:**

Investigate honestly why the expected improvement did not materialize rather than quietly hiding the disappointing result.

That honest investigation often reveals a more effective fix or a wrong assumption worth correcting going forward.

#### **Interviewer:**

Have you tracked a reliability investment over time and used that trend data to justify further similar investment?

#### **Himanshu:**

Yes tracking incident frequency after a circuit breaker rollout showed a clear sustained drop over the following two quarters.

That trend data made it easy to justify expanding the same pattern to additional services across the platform.

It showed how much more persuasive longitudinal data is compared to a single success story told in isolation.
