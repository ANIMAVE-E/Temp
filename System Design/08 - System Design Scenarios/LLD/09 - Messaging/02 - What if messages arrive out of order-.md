# What if messages arrive out of order?

*LLD › Messaging*

Difficulty: **Hard** · Read: 9 min · Tags: ordering, sequence-number, reorder-buffer

> Sequence numbers, reorder buffer, watermarks, and event-time processing in stream consumers.

Source: https://algorithmxlr8.io/system-design-scenario/lld-messages-out-of-order

#### **Interviewer:**

What if messages arrive out of order?

#### **Himanshu:**

If messages arrive out of order, then the system may process events in the wrong sequence, which can create inconsistent or incorrect results.

This is a very common challenge in distributed systems because messages travel across networks, queues, brokers, and multiple consumers where timing is not always predictable.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an order processing system.

Suppose two events are generated:

1. `Order Created`
2. `Order Cancelled`

Ideally, the system should process them in the same order.

But because of network delays or queue behavior, the `Order Cancelled` event may arrive before the `Order Created` event.

Now the consumer becomes confused because it receives a cancellation for an order that does not even exist yet.

This can create inconsistent business state.

#### **Interviewer:**

Why do messages arrive out of order in distributed systems?

#### **Himanshu:**

Because distributed systems process messages asynchronously.

Different messages may:

- travel through different servers
- experience different network delays
- get retried independently
- be processed by different consumers

So delivery order is not always guaranteed automatically.

#### **Interviewer:**

What problems can out-of-order messages create?

#### **Himanshu:**

Many issues can happen.

For example:

- incorrect account balances
- invalid order states
- stale data overwriting newer data
- inconsistent analytics

In real-time systems, ordering problems can become very serious if workflows depend heavily on event sequence.

#### **Interviewer:**

So how do systems handle this problem?

#### **Himanshu:**

One common solution is using sequence numbers or timestamps.

Each message carries ordering information.

For example:

- event 1
- event 2
- event 3

Now consumers can detect whether messages are arriving in the wrong order.

Some systems temporarily buffer messages until missing earlier events arrive.

#### **Interviewer:**

Can message queues guarantee ordering?

#### **Himanshu:**

Some queues provide partial ordering guarantees.

For example, Kafka guarantees ordering within a partition.

So messages with the same key can be routed to the same partition to maintain order.

But global ordering across distributed systems is usually difficult and expensive at large scale.

#### **Interviewer:**

What if an older message arrives after a newer one?

#### **Himanshu:**

Then systems usually compare timestamps or versions before applying updates.

For example:

- if version 5 is already processed
- and version 4 arrives later
- the system may ignore the older message

This prevents stale updates from overwriting newer state.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

While working with asynchronous event systems, I noticed some retry events arriving later than newer updates.

Initially, this created temporary inconsistencies.

We solved it by adding version tracking and idempotent event handling so outdated events could be identified safely.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, message ordering cannot always be assumed.

So systems should always be designed to handle delayed, duplicated, or out-of-order events safely.

Because reliable distributed systems are built assuming networks and message delivery are never perfectly predictable.
