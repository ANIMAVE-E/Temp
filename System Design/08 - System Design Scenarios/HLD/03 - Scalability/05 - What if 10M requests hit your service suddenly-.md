# What if 10M requests hit your service suddenly?

*HLD › Scalability*

Difficulty: **Hard** · Read: 12 min · Tags: auto-scaling, circuit-breaker, load-shedding

> Auto-scaling, circuit breakers, load shedding, rate limiting, and graceful degradation under traffic storms.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-10m-requests-spike

#### **Interviewer:**

What if 10 million requests hit your service suddenly?

#### **Himanshu:**

If 10 million requests suddenly hit the service, then the system may become overloaded very quickly if it is not designed for high traffic spikes.

Under sudden heavy load:

- CPU and memory usage increase rapidly
- request queues grow
- latency spikes
- servers may crash or timeout

This is a very common scalability challenge in large distributed systems.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a ticket booking platform when bookings open for a very popular concert.

Normally traffic is manageable.

But the moment bookings start, millions of users refresh the page and hit the booking APIs together.

Now suddenly:

- load balancers receive massive traffic
- APIs get overloaded
- databases receive huge query spikes
- thread pools become exhausted

Without proper scaling and protection mechanisms, the system may become extremely slow or even completely unavailable.

#### **Interviewer:**

What is the first thing that usually becomes a bottleneck?

#### **Himanshu:**

It depends on the architecture.

Sometimes:

- application servers overload first
- databases become slow
- thread pools exhaust
- caches miss heavily
- network bandwidth saturates

In distributed systems, the slowest component often becomes the bottleneck for the entire system.

#### **Interviewer:**

So how do companies handle sudden traffic spikes?

#### **Himanshu:**

One important approach is horizontal scaling.

Instead of depending on one large server, traffic is distributed across many servers using load balancers.

Autoscaling systems can also create new instances dynamically when traffic increases.

#### **Interviewer:**

Can caching help in this situation?

#### **Himanshu:**

Yes, very significantly.

Caching reduces repeated database queries and backend computation.

For example:

- popular product data
- static content
- frequently accessed responses

can be served directly from Redis or CDN instead of hitting the database repeatedly.

This reduces pressure on core systems.

#### **Interviewer:**

What if traffic becomes too large even after scaling?

#### **Himanshu:**

Then systems use protective mechanisms like:

- rate limiting
- request queuing
- load shedding
- graceful degradation

For example, non-critical features may be disabled temporarily so critical APIs continue working.

The goal is protecting system stability instead of allowing total collapse.

#### **Interviewer:**

Can databases become a major issue during such spikes?

#### **Himanshu:**

Absolutely.

Databases are often one of the biggest bottlenecks under sudden traffic surges.

Too many concurrent queries can increase:

- lock contention
- connection exhaustion
- query latency

That is why large systems use:

- read replicas
- sharding
- caching
- query optimization

to improve scalability.

#### **Interviewer:**

Have you seen traffic spike issues in real projects?

#### **Himanshu:**

Yes.

During high-traffic events, I saw APIs becoming slower because backend services and databases were receiving sudden spikes simultaneously.

We improved stability by adding better caching, scaling consumers, tuning rate limits, and optimizing slow database queries.

After that, the system handled traffic spikes much more smoothly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, sudden traffic spikes are expected.

So systems should always be designed assuming traffic can increase dramatically at any moment.

Scalability is not just about handling normal traffic.

It is about surviving extreme traffic spikes while still keeping the system stable and responsive.
