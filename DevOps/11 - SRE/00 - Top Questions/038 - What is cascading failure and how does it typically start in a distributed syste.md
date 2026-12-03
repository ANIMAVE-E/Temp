# What is cascading failure and how does it typically start in a distributed system

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-cascading-failure-and-how-does-it-typically-start-in-a-distributed-system

#### **Interviewer:**

What is cascading failure and how does it typically start in a distributed system?

#### **Himanshu:**

A cascading failure is when one component's failure triggers failures in dependent components spreading through the system.

It typically starts with a small localized problem that overloads a downstream service which then overloads its own dependents.

#### **Interviewer:**

Why does a small localized problem so often end up spreading through the entire system this way?

#### **Himanshu:**

- Failover and retry logic can multiply load onto already struggling components
- Tight coupling between services means one slow component blocks everything waiting on it
- Without safeguards each layer passes the growing problem downstream instead of absorbing it

#### **Interviewer:**

What early warning signs would suggest a cascading failure is starting before it fully spreads?

#### **Himanshu:**

Rising latency and error rates in one service alongside growing queue depth in services that depend on it.

Catching that pattern early and isolating the struggling component can stop the cascade before it spreads wider.

#### **Interviewer:**

What design patterns specifically help prevent cascading failures in a distributed system?

#### **Himanshu:**

Circuit breakers timeouts bulkheads and load shedding all work together to contain failure within one component.

None of these patterns alone is a complete solution but combined they significantly reduce cascade risk.

#### **Interviewer:**

Have you watched a cascading failure spread through a system and had to help contain it?

#### **Himanshu:**

Yes a single overloaded cache brought down three dependent services in under ten minutes during one bad incident.

We manually shed load and isolated the failing cache which finally stopped the spread before it hit the whole platform.

That incident directly led to us adding circuit breakers across every major internal service dependency afterward.
