# What is alert fatigue and how would you reduce it

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-alert-fatigue-and-how-would-you-reduce-it

#### **Interviewer:**

What is alert fatigue and how would you reduce it?

#### **Himanshu:**

Alert fatigue happens when engineers receive so many low value alerts they start ignoring or muting them.

Reducing it means removing noisy low value alerts and tuning thresholds so remaining alerts are meaningful.

#### **Interviewer:**

Why would alert fatigue become dangerous beyond just being annoying for the on call engineer?

#### **Himanshu:**

- A desensitized engineer starts treating every alert as noise by default
- That desensitization risks missing an critical alert buried among the noise
- Alert fatigue erodes trust in the entire monitoring system over time

#### **Interviewer:**

How would you identify which existing alerts are contributing to fatigue rather than providing real value?

#### **Himanshu:**

Reviewing alert history to find ones that fire frequently but rarely correlate with an actual real incident.

Those low signal alerts are the strongest candidates for either tuning or removing entirely.

#### **Interviewer:**

Would you remove a noisy alert entirely or try tuning its threshold first?

#### **Himanshu:**

Tuning first since the underlying signal might still have value with a better threshold or added conditions.

Only if tuning fails to meaningfully improve its signal would I consider removing the alert outright.

#### **Interviewer:**

Have you reduced real alert fatigue on a team and what impact did it have?

#### **Himanshu:**

Yes our on call rotation was drowning in noisy alerts that rarely correlated with real actual incidents.

Auditing and tuning those alerts cut our overall volume significantly while keeping the truly meaningful ones intact.

Engineers reported trusting alerts again once the noise had been meaningfully reduced.
