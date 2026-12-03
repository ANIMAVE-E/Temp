# What is the difference between a bulkhead and a circuit breaker

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-a-bulkhead-and-a-circuit-breaker

#### **Interviewer:**

What is the difference between a bulkhead and a circuit breaker?

#### **Himanshu:**

A bulkhead isolates resources between dependencies while a circuit breaker stops calls entirely once a dependency starts failing.

A bulkhead prevents resource exhaustion from spreading while a circuit breaker prevents continued pressure on a failing dependency.

#### **Interviewer:**

Why would a system benefit from using both of these patterns together rather than relying on just one?

#### **Himanshu:**

- A bulkhead alone still lets a struggling dependency be hammered with retries inside its own partition
- A circuit breaker alone does not prevent a slow dependency from consuming a shared resource pool before it trips
- Combined they contain both the resource exhaustion risk and the continued pressure risk

#### **Interviewer:**

Could you walk through how these two patterns would interact for a single struggling dependency?

#### **Himanshu:**

The bulkhead keeps that dependency's resource usage contained while the circuit breaker eventually stops sending it traffic at all.

Together they limit both how much damage occurs and how long the struggling dependency keeps getting hit.

#### **Interviewer:**

Which of these two patterns would you prioritize implementing first if a team could only add one initially?

#### **Himanshu:**

Circuit breakers usually give faster and more visible protection so they are often the more practical first step.

Bulkheads still matter but tend to be a natural next investment once circuit breakers are already in place.

#### **Interviewer:**

Have you implemented both patterns together for a critical dependency and seen the combined benefit?

#### **Himanshu:**

Yes a payment processor dependency got both a dedicated thread pool and a circuit breaker after a prior bad incident.

The next time that processor struggled the impact stayed contained and other unrelated services never noticed anything wrong.

That combination gave the team real confidence the same failure mode would not repeat in the same damaging way.
