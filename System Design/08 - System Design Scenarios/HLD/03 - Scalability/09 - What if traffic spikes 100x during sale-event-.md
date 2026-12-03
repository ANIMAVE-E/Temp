# What if traffic spikes 100x during sale/event?

*HLD › Scalability*

Difficulty: **Hard** · Read: 13 min · Tags: pre-scaling, queue, cdn

> Pre-scaling, queue-based load leveling, virtual waiting rooms, CDN offloading, and chaos testing before events.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-traffic-spikes-100x

#### **Interviewer:**

What if traffic spikes 100x during a sale or major event?

#### **Himanshu:**

If traffic suddenly spikes 100x during a sale or major event, then the system can become overloaded very quickly if it is not designed for extreme scale.

Under such heavy load:

- APIs may become slow
- databases may overload
- queues may grow rapidly
- some requests may fail or timeout

This is very common during flash sales, ticket bookings, product launches, or viral events.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce platform during a flash sale.

Normally the system handles regular traffic comfortably.

But the moment the sale starts, millions of users open the app together and continuously refresh product pages and checkout APIs.

Suddenly:

- request volume increases massively
- databases receive huge query spikes
- payment and inventory services become overloaded

If the infrastructure is not prepared, the platform may become extremely slow or even crash completely.

#### **Interviewer:**

Why are sudden traffic spikes difficult to handle?

#### **Himanshu:**

Because systems are usually designed around normal traffic patterns.

But during massive spikes:

- concurrency increases suddenly
- resource usage grows rapidly
- bottlenecks appear very quickly

Even small inefficiencies become major problems at that scale.

#### **Interviewer:**

So how do companies prepare for such spikes?

#### **Himanshu:**

The main approach is horizontal scaling.

Instead of depending on one server, traffic gets distributed across many servers using load balancers.

Companies also use autoscaling to add more instances dynamically when traffic increases.

#### **Interviewer:**

Can caching help here too?

#### **Himanshu:**

Yes, very importantly.

Caching reduces repeated database access.

Frequently accessed data like product details or homepage content can be served directly from Redis or CDN instead of hitting backend systems repeatedly.

This reduces infrastructure pressure significantly.

#### **Interviewer:**

What if traffic still becomes too large?

#### **Himanshu:**

Then systems may temporarily:

- rate limit requests
- queue traffic
- disable non-critical features
- prioritize important operations

The goal becomes protecting overall system stability instead of allowing complete collapse.

#### **Interviewer:**

Why are queues useful during traffic spikes?

#### **Himanshu:**

Because queues help smooth sudden load bursts.

Instead of processing everything instantly, requests can be handled gradually in the background.

This prevents backend services from getting overwhelmed immediately.

#### **Interviewer:**

Have you seen similar situations in real projects?

#### **Himanshu:**

Yes.

I saw systems where traffic spikes during peak events increased API latency and database load heavily.

We improved stability using better caching, scaling strategies, queue-based processing, and optimized database queries.

After that, the system handled high traffic much more smoothly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

At large scale, traffic spikes are expected, not exceptional.

Systems should always be designed assuming traffic can increase dramatically at any moment.

Good architecture focuses on scalability, caching, graceful degradation, and load management to survive extreme traffic safely.
