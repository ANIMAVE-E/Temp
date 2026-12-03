# What if transaction partially succeeds?

*LLD › Transactions*

Difficulty: **Hard** · Read: 11 min · Tags: saga, two-phase-commit, compensation

> Saga pattern with compensation, two-phase commit, outbox pattern, and idempotent rollback handlers.

Source: https://algorithmxlr8.io/system-design-scenario/lld-partial-transaction-success

#### **Interviewer:**

What if a transaction partially succeeds?

#### **Himanshu:**

If a transaction partially succeeds, it means some operations complete successfully while others fail.

This creates an inconsistent state where the system contains incomplete or incorrect data.

This problem is very common in distributed systems because a single workflow may involve multiple services, databases, or external APIs.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application.

When a user places an order, multiple things happen together.

The system may:

- deduct payment
- update inventory
- create the order
- send confirmation notification

Now suppose payment succeeds and inventory updates successfully, but order creation fails because the database crashes.

Now the customer’s money is deducted, but the order does not exist properly in the system.

This is called partial transaction success because only part of the workflow completed successfully.

#### **Interviewer:**

Why is this problem difficult in distributed systems?

#### **Himanshu:**

Because distributed systems involve multiple independent components working together.

For example:

- databases
- microservices
- external APIs
- third-party systems

Each system can fail independently at any moment.

Unlike a single database transaction, distributed operations cannot always rollback everything easily.

That is why maintaining consistency becomes much harder.

#### **Interviewer:**

Can normal database transactions solve this problem?

#### **Himanshu:**

They can help only when everything happens inside a single database.

In that case, ACID transactions can rollback all changes safely if any step fails.

But in distributed systems, workflows often involve multiple services and external systems.

For example, a payment gateway cannot always be rolled back automatically like a normal database operation.

So traditional database transactions are usually not enough for distributed workflows.

#### **Interviewer:**

So how do we handle partial failures?

#### **Himanshu:**

One common approach is using compensating transactions.

The idea is simple.

If one step fails after previous steps already succeeded, then the system performs another action to undo the completed work.

For example, if payment succeeds but order creation fails, the system may automatically refund the payment.

This helps bring the system back to a consistent state.

#### **Interviewer:**

What is the Saga pattern?

#### **Himanshu:**

Saga pattern is a common approach for handling distributed transactions.

Instead of one large transaction, the workflow is divided into multiple smaller steps.

Each step has:

- a main action
- and a compensating action

So if one step fails later, the earlier successful steps can be reversed safely.

This helps manage distributed failures more effectively.

#### **Interviewer:**

Can retries help here?

#### **Himanshu:**

Yes.

Sometimes failures are temporary.

For example:

- network timeout
- temporary service issue
- server restart

In such cases, retrying the failed operation may complete the workflow successfully.

But retries must be designed carefully because repeated execution can create duplicate operations if the system is not idempotent.

#### **Interviewer:**

What problems can happen if partial failures are not handled properly?

#### **Himanshu:**

Many serious issues can happen.

For example:

- payment deducted without order confirmation
- inventory mismatch
- duplicate transactions
- inconsistent user data

These problems directly affect user trust and business reliability.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

While handling payment-related workflows, I saw situations where some operations completed successfully but later steps failed because of temporary service issues.

We solved this by adding retries, making operations idempotent, and implementing compensating logic for failed workflows.

This helped maintain consistency even during failures.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, partial failures are completely normal.

So we should never design workflows assuming every step will always succeed perfectly.

Instead, systems should be designed to recover safely, retry intelligently, and maintain consistency even when failures happen in the middle of processing.
