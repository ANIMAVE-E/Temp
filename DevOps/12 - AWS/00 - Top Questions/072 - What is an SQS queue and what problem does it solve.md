# What is an SQS queue and what problem does it solve

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-an-sqs-queue-and-what-problem-does-it-solve

#### **Interviewer:**

What is an SQS queue and what problem does it solve?

#### **Himanshu:**

SQS is a fully managed message queue letting decoupled components communicate asynchronously without direct dependencies.

It solves the problem of tight coupling between services where a producer would otherwise need the consumer to be available immediately.

#### **Interviewer:**

Why does this decoupling matter so much for building resilient distributed systems?

#### **Himanshu:**

- A producer can keep working even if the consumer is temporarily slow or unavailable
- The queue absorbs traffic spikes that would otherwise overwhelm a directly connected consumer
- That buffering behavior protects both sides from cascading failures caused by tight synchronous coupling

#### **Interviewer:**

What would happen to messages if the consumer processing a queue fell behind during a sudden traffic spike?

#### **Himanshu:**

Messages simply accumulate in the queue until the consumer catches up rather than being lost or overwhelming the consumer directly.

That natural buffering is one of the core reliability benefits queues provide over direct synchronous communication.

#### **Interviewer:**

Would you use SQS for every kind of inter service communication or only specific scenarios?

#### **Himanshu:**

Reserve it for scenarios where asynchronous processing is acceptable rather than every interaction needing an immediate synchronous response.

A user facing request needing an instant response is a poor fit for queue based asynchronous processing.

#### **Interviewer:**

Have you introduced SQS to decouple two services and seen it improve overall system resilience?

#### **Himanshu:**

Yes a service calling another directly would fail entirely whenever the downstream service had any brief hiccup.

Introducing a queue between them let the producer keep accepting work even during those downstream hiccups without any impact.

That change turned a fragile tightly coupled dependency into a far more resilient asynchronous relationship.
