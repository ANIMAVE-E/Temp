# What is OpenTelemetry and what problem does it solve

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-opentelemetry-and-what-problem-does-it-solve

#### **Interviewer:**

What is OpenTelemetry and what problem does it solve?

#### **Himanshu:**

OpenTelemetry is a vendor neutral standard and set of libraries for collecting metrics logs and traces.

It solves the problem of being locked into one vendor's proprietary instrumentation format across your entire codebase.

#### **Interviewer:**

Why would vendor lock in through instrumentation specifically be a real problem worth solving?

#### **Himanshu:**

- Switching observability vendors would otherwise mean re-instrumenting every service from scratch
- That re-instrumentation cost discourages teams from switching even when a better tool exists
- A shared standard lets the backend change without touching the instrumentation code at all

#### **Interviewer:**

What would you need to change when switching observability backends if you had already adopted OpenTelemetry?

#### **Himanshu:**

Just the exporter configuration telling the collector where to send data rather than touching application code.

That is the whole point. The application stays untouched while only the destination configuration changes.

#### **Interviewer:**

Would you recommend adopting OpenTelemetry even for a team not currently planning to switch vendors?

#### **Himanshu:**

Yes since keeping that flexibility open costs little upfront and avoids a much larger cost later.

Even without an immediate switch planned the optionality itself has real value.

#### **Interviewer:**

Have you migrated a real system to OpenTelemetry and did it deliver on that vendor flexibility?

#### **Himanshu:**

Yes we migrated our instrumentation to OpenTelemetry ahead of evaluating a new observability backend.

When we did switch backends later the application code needed no changes at all.

That smooth transition validated exactly the flexibility OpenTelemetry is designed to provide.
