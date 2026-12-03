# What if saga transaction fails midway?

*LLD › Transactions*

Difficulty: **Hard** · Read: 10 min · Tags: saga, compensation, rollback

> Compensation actions for each completed step, saga orchestrator vs choreography, and idempotent rollback.

Source: https://algorithmxlr8.io/system-design-scenario/lld-saga-fails-midway

#### **Interviewer:**

What if a Saga transaction fails midway?

#### **Himanshu:**

If a Saga transaction fails midway, then some services may already have completed their operations while other steps remain incomplete.

This can leave the system in a partially completed state.

Unlike normal database transactions, distributed systems cannot easily rollback everything automatically across multiple services.

That is why Saga pattern uses compensating actions instead of traditional rollback.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce order flow involving multiple services:

- payment service
- inventory service
- order service

Now suppose:

1. payment gets deducted successfully
2. inventory gets reserved
3. but order creation fails because of a database issue

At this point, some operations already succeeded while the final workflow failed.

Now the system must trigger compensation logic:

- refund the payment
- release reserved inventory

to bring the system back to a consistent state.

#### **Interviewer:**

Why is this difficult in distributed systems?

#### **Himanshu:**

Because every service is independent.

Each service:

- has its own database
- runs separately
- may fail independently

So there is no single global transaction manager controlling everything together like a traditional database transaction.

#### **Interviewer:**

So how does Saga pattern solve this problem?

#### **Himanshu:**

Saga pattern breaks one large distributed transaction into multiple smaller local transactions.

Each step has:

- a forward action
- and a compensating action

If a later step fails, previous successful steps are compensated to undo their effects as much as possible.

#### **Interviewer:**

Can compensation actions also fail?

#### **Himanshu:**

Yes.

That is one of the biggest challenges.

For example:

- refund service may fail
- network issues may occur
- retries may be needed

That is why Saga systems usually include retries, monitoring, and recovery workflows.

#### **Interviewer:**

Why is idempotency important in Saga workflows?

#### **Himanshu:**

Because retries are very common.

If the same compensation action executes multiple times, it should still produce the same final result safely.

For example, a refund operation should not refund money twice accidentally.

#### **Interviewer:**

Can Saga transactions guarantee strong consistency?

#### **Himanshu:**

Not always.

Saga pattern usually provides eventual consistency instead of strict immediate consistency.

For a short period, some services may temporarily have different states until all compensations finish successfully.

#### **Interviewer:**

Have you seen Saga-like workflows in real projects?

#### **Himanshu:**

Yes.

I worked with asynchronous workflows involving payments, order processing, and retries where partial failures had to be handled carefully.

We used retry mechanisms, idempotency, and recovery handling to ensure workflows eventually reached a consistent state even during failures.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, partial failures are normal.

So long-running workflows should always be designed assuming some steps may fail midway.

Saga pattern helps systems recover safely using compensation logic, retries, and eventual consistency instead of depending on traditional distributed transactions.
