# What is incident severity and how would you classify severities

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-incident-severity-and-how-would-you-classify-severities

#### **Interviewer:**

What is incident severity and how would you classify severities?

#### **Himanshu:**

Incident severity is a ranking of how much impact a problem has typically expressed as a numbered scale like SEV1 through SEV4.

SEV1 usually means critical widespread impact while lower numbers mean smaller or more contained problems.

#### **Interviewer:**

What factors would you weigh when deciding which severity level a given incident should get?

#### **Himanshu:**

- Number of users affected and whether the impact is partial or complete
- Whether core revenue generating functionality is involved in the disruption
- Whether there is a known workaround that limits the practical impact on users

#### **Interviewer:**

Why is having a shared severity scale important beyond just describing how bad something feels?

#### **Himanshu:**

A shared scale removes subjective disagreement about urgency and directly drives staffing and escalation decisions.

Without it every incident becomes a debate about how serious it really is before anyone even starts responding.

#### **Interviewer:**

Would you ever reclassify an incident's severity after it has already started?

#### **Himanshu:**

Yes severity should be reassessed as new information comes in rather than locked at the initial declaration.

An incident that looked minor at first can escalate quickly once the true scope becomes clear.

#### **Interviewer:**

Have you had to defend a severity classification that others disagreed with during a live incident?

#### **Himanshu:**

Yes I classified a payment delay as SEV1 while others argued it was minor since the service was technically still up.

Showing the revenue impact per minute of delay settled the disagreement and got the right people engaged fast.

That moment reinforced why severity should be tied to measurable business impact rather than gut feeling alone.
