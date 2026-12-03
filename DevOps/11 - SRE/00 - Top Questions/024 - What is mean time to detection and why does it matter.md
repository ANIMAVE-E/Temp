# What is mean time to detection and why does it matter

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-mean-time-to-detection-and-why-does-it-matter

#### **Interviewer:**

What is mean time to detection and why does it matter?

#### **Himanshu:**

Mean time to detection measures the average time between when a problem starts and when the team notices it.

It matters because every minute undetected is a minute of impact accumulating on users without anyone responding.

#### **Interviewer:**

Why can detection time sometimes matter more than how fast the team fixes the problem once found?

#### **Himanshu:**

- A fast fix on a late detection still means users suffered for a long undetected window
- Detection speed is often the larger lever since fixes tend to be quick once the cause is known
- Improving detection benefits every future incident not just the specific one being fixed

#### **Interviewer:**

What would you invest in to reduce mean time to detection for a service with weak monitoring?

#### **Himanshu:**

Better synthetic checks tighter alert thresholds and dashboards that surface anomalies before users complain.

Reducing noisy alerts also matters since a team that ignores alerts detects real problems slower not faster.

#### **Interviewer:**

Would you say a very low mean time to detection alone guarantees good reliability for a service?

#### **Himanshu:**

No fast detection without a fast fix still leaves users suffering for a long time after the alert fires.

Detection and recovery both need attention since either one alone leaves a real gap in the response.

#### **Interviewer:**

Have you improved mean time to detection for a service and seen the impact on real incidents?

#### **Himanshu:**

Yes adding synthetic checks on a checkout flow cut detection time from nearly an hour down to under two minutes.

The next real incident on that flow was caught and fixed before most users even noticed anything was wrong.

That improvement alone justified the investment many times over during the very first incident it caught.
