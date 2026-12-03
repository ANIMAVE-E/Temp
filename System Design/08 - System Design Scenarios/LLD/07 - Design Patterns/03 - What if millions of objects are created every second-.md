# What if millions of objects are created every second?

*LLD › Design Patterns*

Difficulty: **Hard** · Read: 9 min · Tags: object-pool, flyweight, gc-pressure

> Object pooling, Flyweight pattern, struct-of-arrays layout, off-heap allocation, and reducing GC pressure.

Source: https://algorithmxlr8.io/system-design-scenario/lld-millions-objects-per-second

#### Interviewer:

What if millions of objects are created every second?

#### Himanshu:

If millions of objects are created every second, then memory management and performance become very important concerns.

Because every object creation takes memory, and later the system also needs to clean those unused objects using Garbage Collection.

If object creation happens too frequently, the JVM may spend a lot of time doing Garbage Collection instead of actual business work.

This can increase:

- CPU usage
- memory consumption
- application latency

And in high-scale systems, this can eventually slow down the entire application.

#### Interviewer:

Can you explain this with a simple real-world example?

#### Himanshu:

Sure.

Imagine a high-traffic e-commerce application during a big sale.

Millions of users are:

- searching products
- adding items to cart
- placing orders
- refreshing pages continuously

Now suppose for every small request, the application keeps creating too many temporary objects unnecessarily.

For example:

- new response objects
- string objects
- JSON objects
- logging objects

If this happens millions of times every second, then memory fills very fast.

Now the JVM starts running Garbage Collection again and again to clean unused objects.

At some point, the application spends more time cleaning memory than serving users.

This can increase response time and reduce overall system performance.

#### Interviewer:

Why is creating too many objects considered expensive?

#### Himanshu:

Because object creation is not just about allocating memory.

Whenever objects are created:

- memory allocation happens
- object metadata is maintained
- heap memory grows
- Garbage Collection workload increases

And when objects become unused, the JVM needs to identify and remove them.

If object creation is happening at a massive scale, then Garbage Collection can become a bottleneck.

Especially in low-latency systems, frequent GC pauses can affect user experience badly.

#### Interviewer:

So how do you reduce excessive object creation?

#### Himanshu:

There are multiple ways.

One common approach is object reuse.

Instead of creating new objects repeatedly, we can reuse existing objects wherever possible.

For example:

- using object pools
- reusing buffers
- avoiding unnecessary temporary objects

Another important optimization is using primitive data types instead of wrapper objects when possible.

For example:

- `int` instead of `Integer`
- `long` instead of `Long`

Because wrapper objects create additional memory overhead.

#### Interviewer:

Can bad coding practices also increase object creation?

#### Himanshu:

Yes, very easily.

For example:

- excessive string concatenation inside loops
- creating objects inside frequently called methods
- unnecessary conversions
- returning new objects repeatedly
- using immutable objects carelessly in hot paths

All these things can silently create millions of temporary objects.

Sometimes developers do not notice this during development because the system works fine with low traffic.

But under heavy production load, performance problems start appearing.

#### Interviewer:

How does Garbage Collection behave in this situation?

#### Himanshu:

When too many short-lived objects are created, the JVM needs to clean memory very frequently.

This increases GC activity.

Minor GC may happen continuously, and if memory pressure becomes too high, major GC can also happen.

During some GC cycles, application threads may pause temporarily.

These pauses are called stop-the-world pauses.

If pauses become frequent, users may experience:

- slow APIs
- delayed responses
- increased latency
- request timeouts

So controlling object creation is very important in high-performance systems.

#### Interviewer:

How do companies handle this in real systems?

#### Himanshu:

Large-scale companies optimize object allocation very carefully.

They use:

- efficient memory management
- object pooling
- caching
- streaming instead of loading everything into memory
- optimized serialization libraries

They also continuously monitor:

- heap usage
- GC pauses
- allocation rate
- memory leaks

Because even small inefficiencies become very expensive at massive scale.

#### Interviewer:

Have you seen something similar in real projects?

#### Himanshu:

Yes.

I once noticed a service creating too many temporary JSON objects inside a frequently called API.

Under normal traffic, everything looked fine.

But under heavy load, GC activity increased a lot and response times became slower.

We optimized the code by reducing unnecessary object creation and reusing some objects where possible.

After that:

- memory usage reduced
- GC frequency decreased
- API response time improved significantly

#### Interviewer:

So what is the biggest learning here?

#### Himanshu:

The biggest learning is this:

Creating objects is easy, but creating too many objects at massive scale can hurt performance badly.

In high-scale systems, developers should always think about:

- memory usage
- allocation rate
- Garbage Collection overhead
- object lifecycle

Because small inefficiencies become very expensive when millions of requests are happening every second.
