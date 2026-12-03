# What if queue processing fails midway?

*LLD › Messaging*

Difficulty: **Hard** · Read: 8 min · Tags: at-least-once, dlq, checkpoint

> At-least-once delivery, checkpointing, DLQ for failed messages, and idempotent retry handlers.

Source: https://algorithmxlr8.io/system-design-scenario/lld-queue-processing-fails-midway

#### **Interviewer:**

What if queue processing fails midway?

#### **Himanshu:**

If queue processing fails midway, then the system can end up in an inconsistent state where part of the work is completed and the remaining part is not.

This is a very common problem in distributed systems because failures can happen anytime during processing.

For example:

- the service may crash
- database connection may fail
- network may break
- external APIs may timeout
- server may restart unexpectedly

So systems should always be designed assuming processing can fail in the middle.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application.

A user places an order, and an event goes into a queue for order processing.

Now the worker starts processing the message.

Internally it does multiple steps:

- payment is completed
- inventory is updated
- invoice is generated
- confirmation email is sent

Now suppose after payment succeeds and inventory updates, the server crashes before sending the email.

So half the work is completed, but half is not.

This creates an inconsistent state.

The customer paid successfully, but may think the order failed because no confirmation came.

#### **Interviewer:**

Why is this problem dangerous in distributed systems?

#### **Himanshu:**

Because queue systems are usually asynchronous.

Once processing starts, multiple services may be involved.

If failure happens in the middle:

- duplicate operations may happen
- partial updates may occur
- data inconsistency can increase
- users may see incorrect status
- retries may create more problems

So handling partial failures correctly is very important.

#### **Interviewer:**

So how do we solve this problem?

#### **Himanshu:**

The most common solution is making queue processing idempotent.

That means even if the same message is processed multiple times, the final result should remain correct.

For example:

- every message gets a unique ID
- before processing, the system checks whether it was already completed
- if already processed, ignore duplicate execution

This prevents duplicate side effects during retries.

#### **Interviewer:**

What happens to the failed message itself?

#### **Himanshu:**

Usually the message is retried automatically.

Most queue systems like:

- Kafka
- RabbitMQ
- SQS

support retry mechanisms.

So if processing fails:

- the message stays unacknowledged
- the queue retries it later
- another worker may process it again

This helps recover from temporary failures automatically.

#### **Interviewer:**

What if the message keeps failing continuously?

#### **Himanshu:**

That situation is called a poison message problem.

For example, maybe:

- message data is corrupted
- business validation always fails
- external API is permanently broken

If we retry forever, the queue may get blocked.

So systems usually use a Dead Letter Queue (DLQ).

After a fixed number of retries:

- the failed message moves to DLQ
- normal queue processing continues
- engineers can inspect the failed message later

This prevents one bad message from affecting the entire system.

#### **Interviewer:**

Can database transactions solve midway failures?

#### **Himanshu:**

Sometimes yes, but only within a single database boundary.

For example:

- if multiple database operations happen together
- we can use transactions to rollback everything if failure occurs

But in distributed systems, processing often involves:

- databases
- external APIs
- email services
- payment gateways
- third-party systems

In such cases, one global transaction is very difficult.

So systems usually rely on:

- retries
- idempotency
- compensating actions
- eventual consistency

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

While handling webhook processing, sometimes the service failed after updating the database but before completing all remaining steps.

So retries caused duplicate processing issues.

We solved this by:

- storing event IDs
- tracking processing status
- making handlers idempotent

So even if the same event came again after failure, the system safely resumed without creating duplicate side effects.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, failures in the middle of processing are completely normal.

So queue consumers should always be designed to:

- handle retries safely
- avoid duplicate processing
- recover automatically after crashes
- maintain data consistency

Because reliable systems are not built by avoiding failures.

They are built by handling failures safely.
