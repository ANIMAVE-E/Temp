# What is an Uptime Check in Cloud Monitoring

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-an-uptime-check-in-cloud-monitoring

#### **Interviewer:**

What is an Uptime Check in Cloud Monitoring?

#### **Himanshu:**

An Uptime Check periodically probes an endpoint from multiple global locations verifying the service responds correctly and quickly.

It gives an outside in view of availability independent of any internal metrics the service itself might report.

#### **Interviewer:**

Why does an outside in availability check matter separately from internal application metrics a service reports about itself?

#### **Himanshu:**

- Internal metrics can look healthy even while the service is unreachable from outside due to a networking or load balancer issue
- An uptime check verifies the full path a real user would take rather than just the application's internal state
- That external perspective catches failure modes internal metrics alone would completely miss

#### **Interviewer:**

What kind of failure would an uptime check catch that an internal CPU or memory metric would completely miss?

#### **Himanshu:**

A misconfigured load balancer or DNS issue blocking external traffic while the service itself runs perfectly healthy internally.

Internal metrics would show nothing wrong while real users outside could not reach the service at all.

#### **Interviewer:**

Would you rely on an uptime check alone as your complete monitoring strategy for a production service?

#### **Himanshu:**

No an uptime check is one important signal among several rather than a complete monitoring strategy by itself.

Combining it with internal metrics logs and tracing gives a far more complete picture of the service's real health.

#### **Interviewer:**

Have you used an uptime check to catch a production issue that internal metrics alone would have missed?

#### **Himanshu:**

Yes a load balancer misconfiguration blocked external traffic while every internal metric on the service continued looking perfectly healthy.

The uptime check failing from external locations was the first real signal something was wrong despite internal dashboards showing green.

That incident reinforced why an outside in perspective matters as much as internal application level monitoring.
