# What is the danger of a single point of failure in your monitoring stack

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-danger-of-a-single-point-of-failure-in-your-monitoring-stack

#### **Interviewer:**

What is the danger of a single point of failure in your monitoring stack?

#### **Himanshu:**

If that one component fails the whole team loses visibility right when they need it most.

A real system outage combined with a monitoring outage is one of the worst possible situations to end up in.

#### **Interviewer:**

Why would that combination be especially bad compared to either failure happening alone?

#### **Himanshu:**

- The team cannot see what is breaking during the real incident
- Diagnosis slows to a crawl without the dashboards and alerts the team normally relies on
- The blind incident often takes far longer to resolve than one with working monitoring in place

#### **Interviewer:**

What kind of component in a monitoring stack tends to become an overlooked single point of failure?

#### **Himanshu:**

The alerting notification path itself since metrics collection often gets redundancy while notification delivery does not.

A single notification integration going down can silence every alert even while the metrics behind them are fine.

#### **Interviewer:**

Would you fully eliminate every single point of failure or accept some given limited resources?

#### **Himanshu:**

Full elimination is rarely practical so prioritizing the most critical components for redundancy makes more sense.

Notification delivery and core metric storage are usually worth that investment before anything less critical.

#### **Interviewer:**

Have you dealt with a real single point of failure in a monitoring stack causing a blind incident?

#### **Himanshu:**

Yes our notification integration went down during an actual system outage leaving on call completely unaware.

Nobody found out until a user reported the issue directly since every alert had silently failed to deliver.

We added a redundant notification path afterward specifically to prevent that exact scenario from repeating.
