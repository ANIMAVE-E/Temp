# What is the difference between a rolling error budget window and a fixed calendar window

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-a-rolling-error-budget-window-and-a-fixed-calendar-window

#### **Interviewer:**

What is the difference between a rolling error budget window and a fixed calendar window?

#### **Himanshu:**

A rolling window continuously covers the most recent period like the last thirty days while a fixed window resets on a calendar boundary like each month.

A rolling window gives a constantly current view while a fixed window gives a clean predictable reset point.

#### **Interviewer:**

Why might a team prefer a rolling window over the simpler and more predictable fixed calendar window?

#### **Himanshu:**

- A rolling window always reflects the most recent real state rather than an artificial calendar boundary
- A fixed window can hide a bad start of month behind a strong finish or vice versa
- Rolling windows avoid the sudden full reset that lets a team briefly ignore recent problems

#### **Interviewer:**

What advantage does a fixed calendar window offer that makes some teams still prefer it despite that drawback?

#### **Himanshu:**

Fixed windows are simpler to communicate and align naturally with existing business reporting and planning cycles.

That alignment with familiar calendar periods makes fixed windows easier for non technical stakeholders to follow.

#### **Interviewer:**

Would you say one of these two approaches is generally better or does the right choice depend on context?

#### **Himanshu:**

It depends on context though rolling windows tend to give a more honest and continuous reliability signal overall.

Teams prioritizing simplicity of communication may still reasonably choose a fixed window despite that tradeoff.

#### **Interviewer:**

Have you switched a team from a fixed calendar error budget window to a rolling one and seen a real difference?

#### **Himanshu:**

Yes a team switched to a rolling window after noticing a fixed monthly reset was hiding a persistent recurring problem.

The rolling view immediately made that recurring pattern visible in a way the fixed window had been quietly masking.

That switch gave the team a far more honest ongoing picture of their actual reliability trend.
