# How would you design an on call rotation and alerting strategy for a small team

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-design-an-on-call-rotation-and-alerting-strategy-for-a-small-team

#### **Interviewer:**

How would you design an on call rotation and alerting strategy for a small team?

#### **Himanshu:**

Keeping the alert set small and high signal so a limited number of people are not overwhelmed by noise.

Rotating on call fairly across the team while keeping escalation simple given the limited headcount available.

#### **Interviewer:**

Why does alert signal quality matter even more for a small team than a large one?

#### **Himanshu:**

- A small team has fewer people to absorb the burden of noisy low value alerts
- Burnout from excessive paging hits harder when there is nobody to spread the load across
- Keeping alerts meaningful protects the limited people available to respond

#### **Interviewer:**

What would you do about escalation if the primary on call person does not respond in time?

#### **Himanshu:**

A simple secondary escalation path even if it is just one other person as a backup.

A small team does not need an elaborate multi tier escalation chain but should have at least one fallback.

#### **Interviewer:**

Would you rotate on call weekly or use a different cadence for a small team?

#### **Himanshu:**

Weekly rotation is common and gives each person a predictable stretch of responsibility without being too disruptive.

A shorter rotation could feel constantly disruptive while a much longer one risks burning out whoever is on call.

#### **Interviewer:**

Have you designed on call for a real small team and what tradeoff mattered most in practice?

#### **Himanshu:**

Yes a team of four needed a rotation that did not burn anyone out while still covering real incidents reliably.

Keeping the alert set tight was what made that small rotation sustainable rather than exhausting.

Without that discipline on alert quality even a fair rotation schedule would have worn the team down quickly.
