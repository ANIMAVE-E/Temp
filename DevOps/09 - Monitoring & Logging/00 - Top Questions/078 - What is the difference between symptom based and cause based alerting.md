# What is the difference between symptom based and cause based alerting

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-symptom-based-and-cause-based-alerting

#### **Interviewer:**

What is the difference between symptom based and cause based alerting?

#### **Himanshu:**

Symptom based alerting fires on user visible impact like elevated error rate or latency.

Cause based alerting fires on a specific underlying condition such as one particular component being down.

#### **Interviewer:**

Why would a system end up with far more cause based alerts than symptom based ones over time?

#### **Himanshu:**

- Every individual component tends to get its own dedicated cause based alert
- Symptom based alerts are fewer since they focus on overall user facing outcomes
- That imbalance is exactly what leads to alert fatigue during a shared root cause incident

#### **Interviewer:**

Would you eliminate cause based alerts entirely in favor of symptom based ones?

#### **Himanshu:**

Not entirely. Cause based alerts still help pinpoint exactly what broke once a symptom alert signals a problem exists.

The key is not paging directly on every cause based alert but keeping them available for investigation.

#### **Interviewer:**

How would you decide which cause based alerts truly deserve to page someone directly?

#### **Himanshu:**

Reserving direct paging for a cause with no reliable downstream symptom alert that would otherwise catch it.

Everything else can stay as supporting detail rather than an independent page.

#### **Interviewer:**

Have you shifted a real alerting setup from mostly cause based toward more symptom based alerting?

#### **Himanshu:**

Yes we had dozens of cause based alerts each paging independently for the same underlying dependency failure.

Consolidating around a handful of symptom based alerts cut our page volume dramatically during shared outages.

The cause based alerts stayed in place but only as supporting context rather than independent pages.
