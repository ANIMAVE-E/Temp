# What is the difference between Jaeger and Zipkin

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-jaeger-and-zipkin

#### **Interviewer:**

What is the difference between Jaeger and Zipkin?

#### **Himanshu:**

Both are open source distributed tracing systems solving a similar problem with somewhat different architectures.

Jaeger tends to offer more flexible storage backend options while Zipkin is often seen as simpler to run.

#### **Interviewer:**

Why would that difference in storage backend flexibility matter when choosing between them?

#### **Himanshu:**

- A team already running a specific storage system may prefer whichever tool integrates with it directly
- Jaeger's broader backend support fits teams with an existing storage preference
- Zipkin's simpler default setup fits teams wanting to get started with minimal configuration

#### **Interviewer:**

Would this choice matter much once a team has standardized on OpenTelemetry for instrumentation?

#### **Himanshu:**

Less than it used to since OpenTelemetry exports to either backend without changing application code.

That flexibility means switching between them later is mostly an operational decision rather than a rewrite.

#### **Interviewer:**

Would you pick based purely on operational simplicity or consider other factors too?

#### **Himanshu:**

Operational simplicity matters early on but community support and long term maintenance also factor in.

A tool with an active community tends to age better than one that quietly loses maintainer attention.

#### **Interviewer:**

Have you evaluated both Jaeger and Zipkin for a real project and what tipped the decision?

#### **Himanshu:**

Yes we evaluated both and picked Jaeger mainly because it fit our existing storage backend more naturally.

Zipkin would have worked too but would have meant introducing a new storage system just for tracing.

That operational simplicity of reusing existing infrastructure ended up being the deciding factor.
