# What is jitter in the context of retry strategies

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-jitter-in-the-context-of-retry-strategies

#### **Interviewer:**

What is jitter in the context of retry strategies?

#### **Himanshu:**

Jitter is randomness added to retry timing so that different clients do not retry at exactly the same moment.

It exists specifically to prevent synchronized retry waves from overwhelming a service that is trying to recover.

#### **Interviewer:**

Why would synchronized retries be worse than the same total number of retries spread randomly over time?

#### **Himanshu:**

- A synchronized wave arrives as a sharp spike rather than a smooth manageable stream of traffic
- Spikes are far harder for a recovering service to absorb than steady distributed load
- Spreading retries with jitter turns a dangerous spike into background noise the service can handle

#### **Interviewer:**

What are the common types of jitter used alongside exponential backoff?

#### **Himanshu:**

Full jitter picks a random delay up to the calculated maximum while equal jitter splits the delay between fixed and random parts.

Full jitter tends to spread load more evenly though the right choice depends on the specific system's needs.

#### **Interviewer:**

Would jitter alone be enough without also using exponential backoff for a retry strategy?

#### **Himanshu:**

Jitter helps but without growing delays the service still faces sustained pressure rather than progressively easing pressure.

The two techniques complement each other rather than either one being a full substitute for the other.

#### **Interviewer:**

Have you added jitter to a retry strategy that was previously causing synchronized spikes?

#### **Himanshu:**

Yes a background job scheduler retried failed jobs at a fixed interval and created a visible spike every time it fired.

Adding randomized jitter to that retry interval smoothed the spike into a flat background load within a day of deploying it.

It was a small change with a surprisingly large effect on how stable the downstream service's load pattern became.
