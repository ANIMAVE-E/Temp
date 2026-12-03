# What is a circuit breaker pattern and how does it prevent cascading failures

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-circuit-breaker-pattern-and-how-does-it-prevent-cascading-failures

#### **Interviewer:**

What is a circuit breaker pattern and how does it prevent cascading failures?

#### **Himanshu:**

A circuit breaker stops calls to a failing dependency after a threshold of errors rather than continuing to hammer it.

It prevents cascading failures by giving the struggling dependency room to recover instead of piling on more load.

#### **Interviewer:**

Why does continuing to call a struggling dependency make the overall situation worse rather than better?

#### **Himanshu:**

- Retried requests add load exactly when the dependency has the least capacity to handle it
- A struggling service under continued load takes longer to recover than one given breathing room
- The calling service also wastes its own resources waiting on calls that keep failing

#### **Interviewer:**

How does a circuit breaker decide when it is safe to start sending traffic to the dependency again?

#### **Himanshu:**

After a cooldown period it allows a small number of test requests through to check if the dependency has recovered.

If those test requests succeed the breaker closes again and normal traffic resumes gradually.

#### **Interviewer:**

What happens to requests that are blocked while the circuit breaker is open?

#### **Himanshu:**

They typically fail fast with a fallback response instead of waiting for a timeout that would never succeed anyway.

Failing fast protects the calling service from wasting its own resources on calls doomed to fail.

#### **Interviewer:**

Have you implemented a circuit breaker that prevented a cascading failure during a real incident?

#### **Himanshu:**

Yes a payment gateway dependency slowed down badly and our circuit breaker tripped before our own service went down with it.

Without that breaker the slow dependency would likely have exhausted our thread pool and taken down unrelated features too.

That incident is why I now treat circuit breakers as a default for any external dependency call.
