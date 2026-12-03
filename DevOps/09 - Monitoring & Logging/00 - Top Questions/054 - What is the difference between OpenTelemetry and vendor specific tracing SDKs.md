# What is the difference between OpenTelemetry and vendor specific tracing SDKs

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-opentelemetry-and-vendor-specific-tracing-sdks

#### **Interviewer:**

What is the difference between OpenTelemetry and vendor specific tracing SDKs?

#### **Himanshu:**

A vendor specific SDK ties your instrumentation directly to that one vendor's proprietary format and backend.

OpenTelemetry provides a shared standard so your instrumentation code stays independent of whichever backend you use.

#### **Interviewer:**

What cost does a vendor specific SDK impose that only shows up later when you want to switch tools?

#### **Himanshu:**

- Every service instrumented with that SDK needs re-instrumentation to switch vendors
- That cost grows with the number of services already instrumented
- Teams often discover this cost only once they want to leave and find switching painful

#### **Interviewer:**

Would a vendor specific SDK ever offer something OpenTelemetry simply cannot match?

#### **Himanshu:**

Sometimes a vendor SDK exposes a proprietary feature slightly ahead of what the open standard currently supports.

That gap has been shrinking over time as OpenTelemetry has matured into the dominant standard.

#### **Interviewer:**

Would you still choose a vendor specific SDK today given that tradeoff?

#### **Himanshu:**

Rarely. The lock in cost usually outweighs a marginal feature advantage that closes over time anyway.

Starting with OpenTelemetry from the beginning avoids ever facing that migration decision later.

#### **Interviewer:**

Have you dealt with the real cost of vendor lock in from an SDK based instrumentation choice?

#### **Himanshu:**

Yes an older system used a vendor specific SDK and switching backends meant touching every single service.

That migration took months longer than it would have with vendor neutral instrumentation in place.

It became the clearest argument for standardizing on OpenTelemetry for every new system afterward.
