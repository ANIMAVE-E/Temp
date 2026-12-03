# What are the four golden signals commonly used for service monitoring

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-are-the-four-golden-signals-commonly-used-for-service-monitoring

#### **Interviewer:**

What are the four golden signals commonly used for service monitoring?

#### **Himanshu:**

- Latency meaning how long requests take to complete
- Traffic meaning how much demand the service is handling
- Errors meaning the rate of requests failing
- Saturation meaning how close the service is to its resource limits

Together these four give a compact but fairly complete picture of a service's current state.

#### **Interviewer:**

Why would saturation matter as much as the other three that map more directly to user experience?

#### **Himanshu:**

Saturation is often the leading indicator warning of trouble before latency or errors visibly degrade.

Watching it lets a team react before users notice anything rather than only after problems surface.

#### **Interviewer:**

Would you weight all four signals equally when deciding what to alert on?

#### **Himanshu:**

Not necessarily. Errors and saturation often warrant tighter alerting since they tend to precede real user impact.

Traffic is frequently monitored for visibility rather than direct alerting since its normal range varies a lot.

#### **Interviewer:**

What would you do if a service's traffic pattern made the standard golden signal thresholds unreliable?

#### **Himanshu:**

Adjusting thresholds to account for that service's specific traffic shape rather than using one generic set everywhere.

A batch job with spiky traffic needs different thresholds than a steady high volume API.

#### **Interviewer:**

Have you used all four golden signals together to diagnose a real incident?

#### **Himanshu:**

Yes rising saturation on one signal preceded an error rate spike by several minutes during an incident.

Watching saturation gave us a head start investigating before the error rate itself had even climbed.

That early warning bought us enough time to mitigate before the issue became visible to real users.
