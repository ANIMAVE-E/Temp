# What if compensation transaction also fails?

*LLD › Transactions*

Difficulty: **Hard** · Read: 9 min · Tags: compensation, saga, manual-intervention

> Retry compensation with exponential backoff, dead-letter for unresolvable sagas, and manual intervention queue.

Source: https://algorithmxlr8.io/system-design-scenario/lld-compensation-also-fails

#### **Interviewer:**

What if a compensation transaction also fails?

#### **Himanshu:**

If a compensation transaction also fails, then the system can remain in an inconsistent state even after trying to recover from the original failure.

This is a very important challenge in distributed systems because recovery logic itself is not guaranteed to succeed every time.

So systems should always assume that even rollback or compensation steps can fail.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce system.

A user places an order and:

- payment gets deducted successfully
- inventory gets reserved

But later, order creation fails.

Now the system starts compensation logic to refund the payment.

But suppose the refund service itself is temporarily down.

Now both problems exist together:

- order was not created
- customer money is still deducted

So even though the system tried to recover, compensation also failed and the workflow remains inconsistent.

#### **Interviewer:**

Why is this problem difficult in distributed systems?

#### **Himanshu:**

Because distributed systems involve multiple independent services and networks.

Any step can fail:

- original transaction
- retry mechanism
- compensation workflow
- external APIs

And failures may happen at different times.

That is why distributed recovery becomes much more complex compared to normal database rollback.

#### **Interviewer:**

So how do systems handle compensation failures safely?

#### **Himanshu:**

One important approach is retries.

Most compensation operations are retried automatically until they succeed.

For example, if refund service is temporarily unavailable, the system may retry again later instead of giving up immediately.

#### **Interviewer:**

What if retries also keep failing?

#### **Himanshu:**

Then systems usually move the failed workflow into a recovery queue or manual intervention process.

For example:

- alert operations team
- mark transaction as inconsistent temporarily
- retry asynchronously later

The goal is to ensure the failure does not become invisible.

#### **Interviewer:**

Can idempotency help here too?

#### **Himanshu:**

Yes, very importantly.

Compensation operations should always be idempotent.

Because retries may execute the same compensation multiple times.

For example, refund logic should not accidentally refund the customer twice.

So repeated execution should still produce the same correct final result.

#### **Interviewer:**

Can Saga pattern handle such situations?

#### **Himanshu:**

Yes.

Saga pattern is designed specifically for distributed transaction management.

Each step has:

- a forward action
- and a compensating action

If failures happen, the system coordinates rollback actions carefully.

But even in Saga-based systems, compensation failures still need monitoring, retries, and recovery handling.

#### **Interviewer:**

Have you seen similar issues in real projects?

#### **Himanshu:**

Yes.

While working with asynchronous workflows, I saw situations where retry or rollback steps failed temporarily because dependent services were unavailable.

We handled this by adding:

- retry mechanisms
- dead letter queues
- monitoring alerts
- idempotent compensation logic

This helped the system recover safely even when recovery operations initially failed.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, even recovery logic can fail.

So systems should never assume compensation transactions will always succeed immediately.

Reliable systems are designed with retries, monitoring, idempotency, and manual recovery mechanisms to safely handle failures at every stage of the workflow.
