# What is the difference between a leading indicator and a lagging indicator of reliability

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-a-leading-indicator-and-a-lagging-indicator-of-reliability

#### **Interviewer:**

What is the difference between a leading indicator and a lagging indicator of reliability?

#### **Himanshu:**

A leading indicator predicts a coming problem while a lagging indicator confirms a problem has already happened.

Saturation is a leading indicator while an actual outage or SLO breach is a lagging one after the fact.

#### **Interviewer:**

Why does a team need both types of indicators rather than relying purely on leading signals for everything?

#### **Himanshu:**

- Leading indicators are not always perfectly reliable and can sometimes give false signals
- Lagging indicators provide the objective ground truth of what happened during an incident
- Together they give both early warning and confirmed measurement of real reliability outcomes

#### **Interviewer:**

Could you give an example of a leading indicator and its corresponding lagging indicator for the same underlying problem?

#### **Himanshu:**

Rising queue depth is the leading indicator while eventual elevated request latency is the lagging one for the same root cause.

Watching both together confirms whether an early warning signal truly translated into real measurable user impact.

#### **Interviewer:**

How would you validate that a chosen leading indicator is truly predictive of the lagging outcome it is meant to warn about?

#### **Himanshu:**

Review historical incidents and check whether the leading indicator consistently moved before the lagging symptom appeared.

A leading indicator that does not reliably precede the real outcome is not a useful leading signal at all.

#### **Interviewer:**

Have you validated a leading indicator against historical incidents and found it was not truly predictive?

#### **Himanshu:**

Yes a proposed leading indicator turned out to move at the same time as the lagging symptom rather than ahead of it.

Discovering that during validation saved the team from relying on a signal that would not have provided any real early warning.

That exercise reinforced why every leading indicator needs real validation rather than being trusted purely on intuition.
