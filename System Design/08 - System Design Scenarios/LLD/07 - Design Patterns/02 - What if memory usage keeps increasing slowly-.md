# What if memory usage keeps increasing slowly?

*LLD › Design Patterns*

Difficulty: **Hard** · Read: 9 min · Tags: memory-leak, gc, profiling

> Detecting memory leaks via heap profiling, weak references, resource cleanup in try-with-resources.

Source: https://algorithmxlr8.io/system-design-scenario/lld-memory-leak

#### **Interviewer:**

What if memory usage keeps increasing slowly?

#### **Himanshu:**

If memory usage keeps increasing slowly over time, it usually indicates a memory leak or inefficient memory management.

This is dangerous because the application may look healthy initially, but after running for a long time, memory consumption keeps growing until the system eventually becomes unstable.

As memory usage increases:

- Garbage Collection becomes heavier
- application latency increases
- performance degrades
- and in worst cases, the application may crash with OutOfMemory errors

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a backend service handling user sessions.

Normally, session objects should be removed once users log out or sessions expire.

But suppose because of a bug, old session objects are never cleaned properly.

Now every day:

- new objects keep getting added
- old unused objects remain in memory

Initially, everything works fine.

But slowly over weeks, memory usage keeps increasing continuously.

Eventually:

- GC activity becomes very frequent
- APIs become slower
- the server may restart or crash because memory gets exhausted

This is a very common real-world production issue.

#### **Interviewer:**

Why are memory leaks difficult to detect?

#### **Himanshu:**

Because the problem grows slowly.

Unlike sudden crashes, memory leaks usually build gradually over time.

The application may work perfectly for hours or days before symptoms appear.

So teams may not notice the issue immediately during testing, especially under low traffic.

#### **Interviewer:**

What usually causes memory leaks?

#### **Himanshu:**

There can be many reasons.

For example:

- objects staying referenced unnecessarily
- unbounded caches
- static collections growing forever
- threads not getting cleaned properly
- listeners or callbacks not removed

Sometimes developers accidentally keep references alive, so Garbage Collection cannot free memory.

#### **Interviewer:**

How do companies identify memory leak issues?

#### **Himanshu:**

Teams usually monitor:

- heap memory usage
- GC frequency
- memory growth patterns
- application latency

If memory usage keeps growing continuously without dropping properly after GC cycles, it is usually a warning sign.

Heap dump analysis and profiling tools are also commonly used to identify which objects are consuming memory.

#### **Interviewer:**

Can Garbage Collection solve memory leaks automatically?

#### **Himanshu:**

Not always.

Garbage Collection only removes objects that are no longer referenced.

If the application still holds references accidentally, the JVM thinks those objects are still needed.

So memory keeps growing even though the data is actually useless.

#### **Interviewer:**

How do companies prevent memory issues in production?

#### **Himanshu:**

Usually by:

- limiting cache sizes
- monitoring heap usage
- using proper object cleanup
- avoiding unnecessary object retention
- load testing applications under long-running conditions

Good monitoring is extremely important because early detection prevents larger outages later.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once saw a service where memory usage slowly increased over several days because some cached objects were never getting removed properly.

Initially, everything looked normal.

But gradually GC pauses increased and API latency became worse.

We fixed the issue by improving cache eviction logic and reducing unnecessary object retention.

After that, memory usage became stable again.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Memory problems often grow slowly and silently.

A system may appear healthy for a long time before issues become visible.

So production systems should always have strong monitoring, proper cleanup mechanisms, and memory-efficient design to prevent gradual performance degradation and crashes over time.
