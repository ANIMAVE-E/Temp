# What is distributed tracing

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-distributed-tracing

#### **Interviewer:**

What is distributed tracing?

#### **Himanshu:**

Distributed tracing tracks a single request as it moves through multiple services recording the timing of each step.

It gives a visual timeline showing exactly where a request spent its time across every service it touched.

#### **Interviewer:**

Why does that visual timeline matter more than simply having logs from each service?

#### **Himanshu:**

- Logs alone require manual correlation while a trace already shows the full sequence assembled
- A trace makes parallel calls and their relative timing immediately visible
- That visibility turns a vague slow request complaint into a specific service to investigate

#### **Interviewer:**

What would you need in place across your services before distributed tracing works well?

#### **Himanshu:**

Every service needs to propagate trace context on outgoing calls so the pieces stay linked together.

A service that drops that context breaks the trace at exactly the point it stopped forwarding it.

#### **Interviewer:**

Would you instrument every single service for tracing at once or roll it out gradually?

#### **Himanshu:**

Gradually starting with the services most often involved in slow or complex request paths.

That focused rollout delivers value quickly rather than waiting for full coverage before seeing any benefit.

#### **Interviewer:**

Have you used distributed tracing to find a real performance problem?

#### **Himanshu:**

Yes a trace on a slow endpoint showed most of the time sitting inside one specific downstream call.

That call turned out to be making an unnecessary synchronous request that could run in parallel instead.

Fixing just that one step based on what the trace showed cut the overall request time significantly.
