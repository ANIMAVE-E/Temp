# Why is symptom based alerting generally preferred over cause based alerting

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-why-is-symptom-based-alerting-generally-preferred-over-cause-based-alerting

#### **Interviewer:**

Why is symptom based alerting generally preferred over cause based alerting?

#### **Himanshu:**

Symptom based alerting stays tied to real user impact so an alert firing always means something worth acting on.

Cause based alerting can fire for a condition that never once affects any user at all.

#### **Interviewer:**

Can you give an example of a cause based alert that fires without any real user impact?

#### **Himanshu:**

- A single instance in a large redundant pool going down with no visible effect on overall traffic
- A background job retrying briefly before succeeding on its own
- Both would page someone under cause based alerting despite causing no real problem for users

#### **Interviewer:**

Would symptom based alerting alone ever miss something worth knowing about?

#### **Himanshu:**

It can miss an early warning sign before user impact begins to show.

That is why cause based signals still have value as supporting context even without paging on their own.

#### **Interviewer:**

How would you migrate a team from mostly cause based alerting toward symptom based alerting?

#### **Himanshu:**

Starting by identifying the handful of symptoms that truly represent user impact for each service.

Then converting existing cause based alerts to supporting dashboards rather than deleting them outright.

#### **Interviewer:**

Have you led a real migration from cause based to symptom based alerting and what changed for the team?

#### **Himanshu:**

Yes our on call rotation was paging constantly for cause based alerts with no real user impact.

Moving to symptom based alerting cut unnecessary pages dramatically while still catching every real incident.

The team's trust in alerts improved noticeably once a page reliably meant something worth waking up for.
