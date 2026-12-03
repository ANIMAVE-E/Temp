# What is an SLI

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-an-sli

#### **Interviewer:**

What is an SLI?

#### **Himanshu:**

An SLI is a service level indicator meaning a specific measurable metric reflecting how well a service is performing.

Common examples include request latency error rate and availability.

#### **Interviewer:**

Why does a metric need to be specifically defined as an SLI rather than just being one of many metrics tracked?

#### **Himanshu:**

- An SLI is chosen deliberately as the metric that best reflects real user experience
- Not every metric a system produces is a good proxy for user experience
- Designating something as an SLI signals it deserves special attention for reliability targets

#### **Interviewer:**

How would you decide which metric among many candidates deserves to become an SLI?

#### **Himanshu:**

Asking whether users would notice if that specific metric got worse.

A metric users would never perceive directly is a weaker candidate than one tied to their real experience.

#### **Interviewer:**

Would you define the same SLIs for every service in a system?

#### **Himanshu:**

Not necessarily. A batch processing service might care about throughput while a user facing API cares about latency.

The right SLIs depend on how each specific service is used.

#### **Interviewer:**

Have you defined SLIs for a real service and did picking the wrong one initially cause a problem?

#### **Himanshu:**

Yes we initially tracked average latency as our SLI which hid a meaningful slow tail affecting real users.

Switching to a high percentile latency SLI better reflected what users were experiencing.

That change made our reliability targets far more meaningful than the average had ever been.
