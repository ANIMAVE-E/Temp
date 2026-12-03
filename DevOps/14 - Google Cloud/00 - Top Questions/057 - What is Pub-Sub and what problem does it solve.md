# What is Pub/Sub and what problem does it solve

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-pubsub-and-what-problem-does-it-solve

#### **Interviewer:**

What is Pub/Sub and what problem does it solve?

#### **Himanshu:**

Pub/Sub is a fully managed messaging service letting decoupled components communicate asynchronously through publish subscribe patterns.

It solves the problem of tight coupling between services where a producer would otherwise need every consumer to be available immediately.

#### **Interviewer:**

Why does this decoupling matter so much for building resilient distributed systems?

#### **Himanshu:**

- A producer can keep working even if a consumer is temporarily slow or unavailable
- The service absorbs traffic spikes that would otherwise overwhelm a directly connected consumer
- That buffering behavior protects both sides from cascading failures caused by tight synchronous coupling

#### **Interviewer:**

What would happen to messages if a consumer processing a subscription fell behind during a sudden traffic spike?

#### **Himanshu:**

Messages simply accumulate until the consumer catches up rather than being lost or overwhelming the consumer directly.

That natural buffering is one of the core reliability benefits Pub/Sub provides over direct synchronous communication.

#### **Interviewer:**

Would you use Pub/Sub for every kind of inter service communication or only specific scenarios?

#### **Himanshu:**

Reserve it for scenarios where asynchronous processing is acceptable rather than every interaction needing an immediate synchronous response.

A user facing request needing an instant response is a poor fit for message based asynchronous processing.

#### **Interviewer:**

Have you introduced Pub/Sub to decouple two services and seen it improve overall system resilience?

#### **Himanshu:**

Yes a service calling another directly would fail entirely whenever the downstream service had any brief hiccup.

Introducing Pub/Sub between them let the producer keep accepting work even during those downstream hiccups without any impact.

That change turned a fragile tightly coupled dependency into a far more resilient asynchronous relationship.
