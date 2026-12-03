# What is throttling in API Gateway and how would you configure it

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-throttling-in-api-gateway-and-how-would-you-configure-it

#### **Interviewer:**

What is throttling in API Gateway and how would you configure it?

#### **Himanshu:**

Throttling limits the rate of requests API Gateway accepts protecting backend services from being overwhelmed by excessive traffic.

You would configure it by setting a steady state rate limit and a burst limit at the account stage or individual method level.

#### **Interviewer:**

Why does protecting backend services from excessive traffic matter enough to justify limiting legitimate requests during a spike?

#### **Himanshu:**

- An overwhelmed backend service can degrade or fail entirely under unbounded request volume
- Throttling trades briefly rejecting excess requests for protecting the overall system's stability
- That tradeoff is usually far better than letting an unbounded spike take down the entire backend

#### **Interviewer:**

How would you decide the right throttle limits for a specific API rather than guessing at arbitrary numbers?

#### **Himanshu:**

Base limits on the backend's actual proven capacity through load testing rather than picking a number without real data.

A limit set too low unnecessarily rejects legitimate traffic while one set too high fails to protect the backend at all.

#### **Interviewer:**

What would a client experience when they exceed the configured throttle limit on an API?

#### **Himanshu:**

They receive an explicit rate limit error response rather than the request silently failing or timing out unexpectedly.

That explicit signal lets well behaved clients implement their own backoff and retry logic in response.

#### **Interviewer:**

Have you configured API Gateway throttling that protected a backend service during a real unexpected traffic spike?

#### **Himanshu:**

Yes a sudden spike in traffic triggered throttling that kept the backend service stable while excess requests were cleanly rejected.

Without that throttling configuration the backend would likely have degraded entirely rather than serving any traffic reliably.

It was a clear demonstration of how a properly configured limit protects the system even during an unplanned surge.
