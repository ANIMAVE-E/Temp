# What is Jaeger and what role does it play in tracing

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-jaeger-and-what-role-does-it-play-in-tracing

#### **Interviewer:**

What is Jaeger and what role does it play in tracing?

#### **Himanshu:**

Jaeger is an open source distributed tracing system that stores and visualizes trace data.

It collects spans from instrumented services and lets engineers search and view traces through a web interface.

#### **Interviewer:**

Why would a team choose Jaeger specifically rather than a proprietary tracing backend?

#### **Himanshu:**

- Jaeger is open source removing licensing cost and vendor dependency
- It pairs naturally with OpenTelemetry which many teams already standardize on
- Self hosting it gives full control over trace data retention and access

#### **Interviewer:**

What operational responsibility comes with self hosting Jaeger rather than using a managed tracing service?

#### **Himanshu:**

Running and scaling the storage backend Jaeger relies on becomes the team's own responsibility.

That includes capacity planning for trace volume growth as more services get instrumented over time.

#### **Interviewer:**

Would you recommend self hosting Jaeger for every team or only larger ones?

#### **Himanshu:**

Smaller teams often benefit more from a managed tracing backend to avoid that operational overhead.

Self hosting makes more sense once a team has the operational capacity and wants full control over the data.

#### **Interviewer:**

Have you operated a real Jaeger deployment and what challenge did it present at scale?

#### **Himanshu:**

Yes we ran Jaeger backed by a storage cluster that needed scaling as our trace volume grew significantly.

Retention tuning became important since storing every trace indefinitely was not practical at our volume.

We settled on sampling and a shorter retention window that still covered the investigations we needed.
