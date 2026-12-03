# What if queue backlog increases continuously?

*HLD › Messaging*

Difficulty: **Hard** · Read: 10 min · Tags: backpressure, dlq, consumer-scaling

> Consumer auto-scaling, backpressure mechanisms, priority queues, message TTL, and dead-letter queue routing.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-queue-backlog-grows

#### **Interviewer:**

What if queue backlog increases continuously?

#### **Himanshu:**

If queue backlog keeps increasing continuously, it usually means messages are entering the queue faster than they are being processed.

Over time, more and more messages remain pending inside the queue.

This is a very common scalability issue in distributed systems and usually indicates that consumers are unable to keep up with incoming traffic.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application during a big sale.

Thousands of users are placing orders every second.

Now suppose producers are continuously sending order events into the queue, but consumers are processing them slowly because of high load.

Initially, the system may still work.

But slowly:

- order confirmations become delayed
- notifications arrive late
- inventory updates take longer
- users start seeing pending statuses

And if the backlog keeps growing, the entire system may eventually become overloaded.

#### **Interviewer:**

Why does queue backlog increase?

#### **Himanshu:**

There can be multiple reasons.

Sometimes traffic suddenly increases beyond system capacity.

Sometimes consumers become slow because:

- database queries take longer
- external APIs become slow
- processing logic becomes heavy
- consumers crash frequently

Even small slowdowns can create a large backlog at scale.

#### **Interviewer:**

Why is continuous backlog dangerous?

#### **Himanshu:**

Because increasing backlog also increases processing delay.

Messages start waiting inside the queue for a long time before getting processed.

Eventually:

- response time increases
- retries become delayed
- memory or disk usage grows
- stale messages start accumulating

In some cases, old messages may lose value completely.

For example, delayed OTP messages or outdated notifications may no longer be useful.

#### **Interviewer:**

So how do we solve this problem?

#### **Himanshu:**

The first step is identifying the bottleneck.

Sometimes the issue is insufficient consumers.

Sometimes the real problem is:

- slow database queries
- external service latency
- inefficient processing logic

Once identified, we can:

- scale consumers horizontally
- optimize processing
- improve database performance
- add caching
- batch operations where possible

The goal is to increase processing speed faster than incoming traffic.

#### **Interviewer:**

Can scaling consumers alone always solve the issue?

#### **Himanshu:**

Not always.

If the actual bottleneck is the database or an external API, simply adding more consumers may create even more pressure.

For example, more consumers may generate more database queries, which can slow the system further.

So scaling should be done carefully after identifying the real bottleneck.

#### **Interviewer:**

How do companies monitor queue backlog in production?

#### **Himanshu:**

Companies usually monitor:

- queue size
- consumer lag
- processing rate
- retry count
- message age

If backlog keeps growing continuously, it usually means consumers are falling behind producers.

Many systems also use auto-scaling to automatically increase consumer instances during traffic spikes.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

During high traffic periods, I noticed background jobs becoming slower because some external APIs were responding very slowly.

As a result, queue backlog started increasing continuously.

We solved it by optimizing processing logic, improving monitoring, and increasing consumer capacity carefully.

After that, consumers were able to catch up and backlog started reducing again.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Queues help systems absorb traffic spikes, but backlog should never grow uncontrollably for long periods.

If consumers keep falling behind, eventually the entire system starts slowing down.

So distributed systems should always be designed with proper monitoring, scaling, and bottleneck handling to keep queue processing healthy.
