# What is the difference between a warning and a critical alert severity

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-a-warning-and-a-critical-alert-severity

#### **Interviewer:**

What is the actual difference between a warning and a critical alert severity?

#### **Himanshu:**

A warning signals something worth noticing but not urgently actionable at this exact moment.

A critical alert signals something requiring immediate attention often paging someone right away.

#### **Interviewer:**

Why would that distinction matter for how a team responds to alerts?

#### **Himanshu:**

- A critical alert justifies interrupting someone even outside working hours
- A warning can reasonably wait until someone checks it during normal hours
- Treating every alert as critical would defeat the entire purpose of having severity levels at all

#### **Interviewer:**

What would you do if a team consistently treated warning alerts as if they were critical?

#### **Himanshu:**

Reviewing why warnings were being escalated and either fixing the underlying issue or reclassifying the severity.

That mismatch usually points toward either a real underlying problem or a poorly calibrated severity threshold.

#### **Interviewer:**

Would you page someone for a warning severity alert under any circumstances?

#### **Himanshu:**

Generally no. Paging should stay reserved for critical severity to keep that signal meaningful and trusted.

If a warning consistently needed immediate attention it likely deserves reclassification to critical rather than an exception.

#### **Interviewer:**

Have you seen a real team's severity levels drift out of calibration and how did you fix it?

#### **Himanshu:**

Yes a team had gradually marked most alerts critical which meant on call was being paged for non urgent issues.

We reviewed and reclassified alerts based on actual urgency restoring a meaningful distinction between the two severities.

That recalibration significantly improved on call quality of life without losing any real signal.
