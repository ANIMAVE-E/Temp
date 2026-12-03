# How would you design alerting so that a single root cause does not trigger dozens of alerts

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-design-alerting-so-that-a-single-root-cause-does-not-trigger-dozens-of-alerts

#### **Interviewer:**

How would you design alerting so that a single root cause does not trigger dozens of alerts?

#### **Himanshu:**

Grouping related alerts by shared labels so Alertmanager bundles them into one notification.

Also alerting on symptoms closer to user impact rather than every individual downstream component that reacts to the same cause.

#### **Interviewer:**

Why does alerting on symptoms rather than every affected component reduce this kind of noise?

#### **Himanshu:**

- A shared dependency failure can cause dozens of downstream components to each report trouble
- Alerting on the shared root symptom avoids duplicating that same signal across every affected component
- Fewer more meaningful alerts are easier to act on during an actual incident

#### **Interviewer:**

Would you still want individual component alerts available even if you alert primarily on symptoms?

#### **Himanshu:**

Yes keeping them available for investigation matters even if they do not page anyone directly on their own.

They become useful supporting detail once someone is already responding to the primary symptom alert.

#### **Interviewer:**

How would you test whether your alert design reduces this kind of noise before trusting it in practice?

#### **Himanshu:**

Reviewing alert volume during a past incident that caused this exact problem and checking whether the new design would help.

Simulating that same failure in a test environment also confirms the grouping and symptom based rules behave as intended.

#### **Interviewer:**

Have you redesigned alerting for a real system specifically to fix this dozens of alerts problem?

#### **Himanshu:**

Yes a shared dependency outage once triggered over fifty separate alerts across our on call channel.

Redesigning around symptom based alerting and proper grouping cut that same scenario down to a handful of alerts.

The next similar incident was far easier to triage since the noise no longer buried the real signal.
