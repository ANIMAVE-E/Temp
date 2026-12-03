# What is the difference between graceful degradation and a hard failure

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-graceful-degradation-and-a-hard-failure

#### **Interviewer:**

What is the difference between graceful degradation and a hard failure?

#### **Himanshu:**

Graceful degradation keeps a reduced version of the service working while a hard failure takes the whole thing down.

The difference is entirely in whether the system was designed with a fallback path for that specific failure.

#### **Interviewer:**

Why would the same underlying failure result in a hard failure for one system and graceful degradation for another?

#### **Himanshu:**

- One system was designed with a fallback path and the other was not
- Tight coupling between components turns a small local failure into a system wide hard failure
- Loosely coupled systems can isolate the failed piece and keep everything else running

#### **Interviewer:**

What architectural choices push a system toward hard failure instead of graceful degradation?

#### **Himanshu:**

Synchronous blocking calls between every component with no fallback or timeout tend to produce hard failures.

Removing tight synchronous coupling and adding fallbacks is usually the fix for that kind of fragile design.

#### **Interviewer:**

Would you say every hard failure could theoretically have been turned into graceful degradation with enough design work?

#### **Himanshu:**

In most cases yes though the engineering cost is not always worth it for every single non critical failure mode.

Prioritizing that investment for the highest impact failure modes gives the best return for the effort.

#### **Interviewer:**

Have you converted a hard failure into a graceful degradation for a real system after an incident?

#### **Himanshu:**

Yes after an outage caused by a synchronous call to a slow third party service we added a timeout and fallback.

The next time that same third party had trouble our system degraded quietly instead of failing completely.

That single change turned a repeat outage risk into a non event for our users going forward.
