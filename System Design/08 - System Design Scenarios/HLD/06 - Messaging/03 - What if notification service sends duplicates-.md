# What if notification service sends duplicates?

*HLD › Messaging*

Difficulty: **Medium** · Read: 8 min · Tags: dedup, idempotency, exactly-once

> Deduplication using idempotency tokens, at-least-once vs exactly-once delivery semantics, and client-side dedup.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-notification-duplicates

#### **Interviewer:**

What if the notification service sends duplicate notifications?

#### **Himanshu:**

If the notification service sends duplicate notifications, users may receive the same email, SMS, or push notification multiple times.

This creates poor user experience and can reduce trust in the platform.

In some cases, duplicate notifications may also increase infrastructure cost unnecessarily.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an order confirmation system.

A user places an order successfully, and the notification service sends a confirmation email.

Now suppose the notification service sends the email correctly, but before acknowledging completion, the service crashes or the network fails.

The message broker thinks the notification was never processed and sends the same event again.

Now the user receives:

- two confirmation emails
- duplicate SMS messages
- repeated push notifications

Even though the actual order happened only once.

#### **Interviewer:**

Why do duplicate notifications happen in distributed systems?

#### **Himanshu:**

Because distributed systems commonly use retries and at-least-once delivery mechanisms.

Sometimes:

- acknowledgments are lost
- consumers restart
- network failures happen
- events get retried automatically

So duplicate event delivery is very common.

#### **Interviewer:**

Why is this a problem?

#### **Himanshu:**

Because users may become confused or frustrated.

For example:

- repeated payment alerts may create panic
- duplicate OTPs may confuse users
- excessive notifications may feel spammy

Over time, user trust decreases if duplicates happen frequently.

#### **Interviewer:**

So how do companies prevent duplicate notifications?

#### **Himanshu:**

The most important solution is idempotency.

Before sending a notification, the system checks whether the same notification was already sent earlier.

Usually this is done using:

- unique event IDs
- notification tracking tables
- deduplication keys

This ensures repeated events do not trigger repeated notifications.

#### **Interviewer:**

Can retries still be used safely?

#### **Himanshu:**

Yes.

Retries are still important because failures are normal.

The goal is making retries safe.

Even if the same event arrives multiple times, the user should receive the notification only once.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I saw webhook and event-driven systems where retries occasionally triggered duplicate notifications during temporary failures.

We solved it by storing unique event IDs and checking whether notifications were already processed before sending them again.

After that, duplicate notifications reduced significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, duplicate events are normal.

So notification systems should never assume an event will arrive only once.

Good systems are always designed with idempotency and duplicate protection to ensure users receive clean and reliable communication.
