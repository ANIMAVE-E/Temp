# What if event consumers process duplicate events?

*LLD › Messaging*

Difficulty: **Medium** · Read: 8 min · Tags: idempotency, dedup, exactly-once

> Idempotency keys, deduplication table with event ID, and at-least-once vs exactly-once semantics.

Source: https://algorithmxlr8.io/system-design-scenario/lld-duplicate-events

#### ****

#### **Interviewer:**

What if event consumers process duplicate events?

#### **Himanshu:**

If event consumers process duplicate events, then the same operation may happen multiple times.

This can create problems like:

- duplicate payments
- duplicate orders
- repeated notifications
- incorrect analytics

Duplicate events are very common in distributed systems because message brokers and retry mechanisms usually guarantee at-least-once delivery, not exactly-once delivery.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a payment system consuming events from a queue.

A `PaymentSuccess` event is processed successfully and the order gets marked as paid.

But before the consumer sends acknowledgment back to the broker, the consumer crashes.

Now the broker thinks the event was never processed and sends the same event again after restart.

If the consumer processes it again without validation:

- payment may get handled twice
- duplicate emails may be sent
- duplicate order updates may happen

This creates inconsistent business behavior.

#### **Interviewer:**

Why are duplicate events common in distributed systems?

#### **Himanshu:**

Because networks and systems are unreliable.

Sometimes:

- acknowledgments are lost
- consumers crash
- retries happen automatically
- messages get redelivered

So systems should always assume duplicate delivery is possible.

#### **Interviewer:**

So how do companies handle duplicate events safely?

#### **Himanshu:**

The most common solution is idempotency.

The idea is simple.

Even if the same event is processed multiple times, the final result should happen only once.

Usually every event has a unique event ID.

Before processing, the consumer checks whether that event was already handled earlier.

#### **Interviewer:**

Can databases help prevent duplicate processing?

#### **Himanshu:**

Yes.

Systems often store processed event IDs using unique constraints.

So even if the same event arrives again, duplicate updates are prevented safely.

#### **Interviewer:**

Can exactly-once delivery solve this problem completely?

#### **Himanshu:**

Exactly-once delivery is very difficult and expensive in distributed systems.

That is why many systems prefer:

- at-least-once delivery
- plus idempotent consumers

This approach is simpler and much more practical at scale.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

While working with webhook and event-driven systems, I saw duplicate events arriving because providers retried requests automatically.

We solved it by storing unique event IDs and skipping already processed events.

After that, duplicate side effects were avoided safely.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, duplicate events are normal.

So consumers should never assume an event will arrive only once.

Good event-driven systems are always designed with idempotency and duplicate protection to ensure repeated processing does not create incorrect results.
