# How would you correlate a spike in error rate with a recent deployment

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-correlate-a-spike-in-error-rate-with-a-recent-deployment

#### **Interviewer:**

How would you correlate a spike in error rate with a recent deployment?

#### **Himanshu:**

Overlaying deployment timestamps directly on the error rate graph to see whether the spike lines up with a release.

A visible jump right at a deployment marker is a strong signal that release introduced the regression.

#### **Interviewer:**

Why does visual overlay work better here than manually cross referencing two separate timelines?

#### **Himanshu:**

- A visual overlay makes the correlation immediately obvious at a glance
- Manually cross referencing timestamps is slow and easy to get slightly wrong
- Speed matters most during an active incident when every minute counts

#### **Interviewer:**

What would you do if the error spike started slightly before the deployment marker rather than right after it?

#### **Himanshu:**

Treating that timing as a signal the deployment probably is not the actual cause.

A pre existing problem coincidentally overlapping with a deployment is a common false correlation worth ruling out carefully.

#### **Interviewer:**

Would you automate this deployment to error rate correlation rather than checking it manually every time?

#### **Himanshu:**

Yes an automated check comparing error rate before and after each deployment can flag a likely regression immediately.

That automation catches the correlation faster than waiting for a human to notice and manually check the graphs.

#### **Interviewer:**

Have you used deployment markers on a dashboard to catch a real regression quickly?

#### **Himanshu:**

Yes an error spike lined up precisely with a deployment marker within seconds of it happening.

That immediate visual correlation let us roll back before the team had even finished reading the alert details.

Without those markers we would have spent real time manually checking whether a deployment had just happened.
