# What is a trace context and how does it propagate across service boundaries

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-trace-context-and-how-does-it-propagate-across-service-boundaries

#### **Interviewer:**

What is a trace context and how does it propagate across service boundaries?

#### **Himanshu:**

A trace context holds the identifiers linking a span to its trace and parent span.

It propagates by being attached to outgoing request headers so the next service can continue the same trace.

#### **Interviewer:**

What would happen to a trace if a service dropped that header instead of forwarding it?

#### **Himanshu:**

- The next service would start a brand new unrelated trace
- The original trace would end abruptly at the service that dropped the header
- The investigation would show two disconnected traces instead of one continuous request

#### **Interviewer:**

How would you catch a service silently dropping trace context before it becomes a recurring problem?

#### **Himanshu:**

Monitoring trace completeness and flagging traces that end unexpectedly short compared to the expected request path.

That kind of check surfaces a propagation bug quickly rather than discovering it only during a real investigation.

#### **Interviewer:**

Would you rely on every team manually adding trace context propagation to new services?

#### **Himanshu:**

No building it into shared middleware or a common client library removes that manual responsibility entirely.

Relying on manual discipline across many teams tends to produce exactly the gaps this problem is known for.

#### **Interviewer:**

Have you found a real gap in trace context propagation and how did you catch it?

#### **Himanshu:**

Yes a newly added service was missing the propagation middleware other services already had.

Traces touching that service consistently ended there instead of continuing further downstream.

A trace completeness check flagged the pattern and pointed us straight at the missing middleware.
